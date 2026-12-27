// SPDX-License-Identifier: GPL-3.0-or-later
//
//  Ji8SoundEngine.swift
//  Squirrel (Ji8 Input Enhanced Addon)
//
//  Ultra-low-latency keystroke & language-switch audio engine for Ji8 Input v1.1.
//  Pre-decodes 1 active theme (6 PCM buffers) in memory, mixes via 6-node AVAudioPlayerNode
//  ring pool, auto-pauses hardware after 2.5s idle, and mutes cleanly during voice dictation.
//

import AVFoundation
import Foundation
import QuartzCore

final class Ji8SoundEngine {
  static let shared = Ji8SoundEngine()

  enum SoundKeyType: String, CaseIterable {
    case key = "key"
    case space = "space"
    case `return` = "return"
    case delete = "delete"
    case toZh = "to_zh"
    case toEn = "to_en"
  }

  private struct LightweightConfig: Decodable {
    var soundEnabled: Bool?
    var keySoundEnabled: Bool?
    var switchSoundEnabled: Bool?
    var soundThemeId: String?
    var volume: Double?
  }

  private let queue = DispatchQueue(label: "org.ji8.input.audio", qos: .userInteractive)
  private let playerPoolCount = 6
  private let idlePauseSeconds: Double = 2.5
  private let repeatThrottleSeconds: Double = 0.050
  private let minBurstIntervalSeconds: Double = 0.012
  private let targetFormat = AVAudioFormat(standardFormatWithSampleRate: 44_100, channels: 2)!

  // Runtime flags mirrored for zero-overhead fast-path checks
  private var soundEnabled: Bool = true
  private var keySoundEnabled: Bool = true
  private var switchSoundEnabled: Bool = true
  private var soundThemeId: String = "telegraph_pulse"
  private var volume: Float = 0.65
  private var isMutedForVoice: Bool = false

  private var loadedThemeId: String? = nil
  private var buffers: [SoundKeyType: AVAudioPCMBuffer] = [:]

  private var engine: AVAudioEngine?
  private var playerNodes: [AVAudioPlayerNode] = []
  private var nextNodeIndex: Int = 0
  private var idleTimer: DispatchSourceTimer?
  private var lastPlayTime: CFTimeInterval = 0
  private var lastRepeatTime: CFTimeInterval = 0
  private var configObserver: NSObjectProtocol?

  private init() {
    queue.async { [weak self] in
      self?.reloadConfigLocked(forceBufferReload: true)
    }
  }

  // MARK: - Public API

  func reloadConfig() {
    queue.async { [weak self] in
      self?.reloadConfigLocked(forceBufferReload: false)
    }
  }

  func setVoiceMuted(_ muted: Bool) {
    queue.async { [weak self] in
      guard let self = self else { return }
      self.isMutedForVoice = muted
      if muted {
        self.pauseEngineLocked()
      }
    }
  }

  func playKey(_ type: SoundKeyType, isRepeat: Bool) {
    queue.async { [weak self] in
      guard let self = self else { return }
      guard self.soundEnabled, self.keySoundEnabled, !self.isMutedForVoice, self.volume > 0.001 else { return }

      let now = CACurrentMediaTime()
      if isRepeat {
        if now - self.lastRepeatTime < self.repeatThrottleSeconds { return }
        self.lastRepeatTime = now
      } else {
        if now - self.lastPlayTime < self.minBurstIntervalSeconds { return }
      }
      self.lastPlayTime = now

      let gain = isRepeat ? (self.volume * 0.65) : self.volume
      self.triggerBufferLocked(type, volume: gain)
    }
  }

  func playSwitch(toEnglish: Bool) {
    let target: SoundKeyType = toEnglish ? .toEn : .toZh
    queue.async { [weak self] in
      guard let self = self else { return }
      guard self.soundEnabled, self.switchSoundEnabled, !self.isMutedForVoice, self.volume > 0.001 else { return }
      self.lastPlayTime = CACurrentMediaTime()
      self.triggerBufferLocked(target, volume: self.volume)
    }
  }

  // MARK: - Config Loading & Pre-decoding

  private var lightweightConfigURL: URL {
    FileManager.default.homeDirectoryForCurrentUser
      .appendingPathComponent("Library/Application Support/Ji8Input/sound_settings.json", isDirectory: false)
  }

  private func candidateSoundDirectories(for themeId: String) -> [URL] {
    let fm = FileManager.default
    return [
      URL(fileURLWithPath: "/Library/Application Support/Ji8Input/Sounds", isDirectory: true)
        .appendingPathComponent(themeId, isDirectory: true),
      fm.homeDirectoryForCurrentUser
        .appendingPathComponent("Library/Application Support/Ji8Input/Sounds", isDirectory: true)
        .appendingPathComponent(themeId, isDirectory: true),
      URL(fileURLWithPath: "/Applications/Ji8 Input.app/Contents/Resources/Sounds", isDirectory: true)
        .appendingPathComponent(themeId, isDirectory: true),
      Bundle.main.resourceURL?.appendingPathComponent("Sounds/\(themeId)", isDirectory: true)
    ].compactMap { $0 }
  }

  private func reloadConfigLocked(forceBufferReload: Bool) {
    var nextSoundEnabled = true
    var nextKeyEnabled = true
    var nextSwitchEnabled = true
    var nextThemeId = "telegraph_pulse"
    var nextVolume: Float = 0.65

    if let data = try? Data(contentsOf: lightweightConfigURL),
       let decoded = try? JSONDecoder().decode(LightweightConfig.self, from: data) {
      if let v = decoded.soundEnabled { nextSoundEnabled = v }
      if let v = decoded.keySoundEnabled { nextKeyEnabled = v }
      if let v = decoded.switchSoundEnabled { nextSwitchEnabled = v }
      if let t = decoded.soundThemeId?.trimmingCharacters(in: .whitespacesAndNewlines), !t.isEmpty {
        nextThemeId = t
      }
      if let vol = decoded.volume {
        nextVolume = Float(max(0.0, min(1.0, vol)))
      }
    }

    soundEnabled = nextSoundEnabled
    keySoundEnabled = nextKeyEnabled
    switchSoundEnabled = nextSwitchEnabled
    soundThemeId = nextThemeId
    volume = nextVolume

    if !soundEnabled {
      pauseEngineLocked()
      return
    }

    if forceBufferReload || loadedThemeId != soundThemeId || buffers.isEmpty {
      loadThemeBuffersLocked(themeId: soundThemeId)
    }
  }

  private func loadThemeBuffersLocked(themeId: String) {
    let fm = FileManager.default
    guard let themeDir = candidateSoundDirectories(for: themeId).first(where: { fm.fileExists(atPath: $0.path) }) else {
      buffers = [:]
      loadedThemeId = nil
      return
    }

    var nextBuffers: [SoundKeyType: AVAudioPCMBuffer] = [:]
    let extensions = ["caf", "wav", "m4a", "aiff"]
    for keyType in SoundKeyType.allCases {
      for ext in extensions {
        let fileURL = themeDir.appendingPathComponent("\(keyType.rawValue).\(ext)", isDirectory: false)
        if fm.fileExists(atPath: fileURL.path), let buf = decodeToTargetFormat(url: fileURL) {
          nextBuffers[keyType] = buf
          break
        }
      }
    }

    // Fallback: if any special key file is missing, reuse primary key sound
    if let fallbackKey = nextBuffers[.key] {
      for special in [SoundKeyType.space, .return, .delete] where nextBuffers[special] == nil {
        nextBuffers[special] = fallbackKey
      }
    }

    buffers = nextBuffers
    loadedThemeId = nextBuffers.isEmpty ? nil : themeId
  }

  private func decodeToTargetFormat(url: URL) -> AVAudioPCMBuffer? {
    guard let file = try? AVAudioFile(forReading: url) else { return nil }
    let srcFormat = file.processingFormat
    let frameCount = AVAudioFrameCount(file.length)
    guard frameCount > 0,
          let srcBuffer = AVAudioPCMBuffer(pcmFormat: srcFormat, frameCapacity: frameCount) else {
      return nil
    }
    do {
      try file.read(into: srcBuffer)
    } catch {
      return nil
    }

    if srcFormat.sampleRate == targetFormat.sampleRate &&
       srcFormat.channelCount == targetFormat.channelCount &&
       srcFormat.commonFormat == targetFormat.commonFormat &&
       srcFormat.isInterleaved == targetFormat.isInterleaved {
      return srcBuffer
    }

    guard let converter = AVAudioConverter(from: srcFormat, to: targetFormat) else { return nil }
    let ratio = targetFormat.sampleRate / srcFormat.sampleRate
    let outCapacity = AVAudioFrameCount(ceil(Double(srcBuffer.frameLength) * ratio)) + 64
    guard let outBuffer = AVAudioPCMBuffer(pcmFormat: targetFormat, frameCapacity: outCapacity) else {
      return nil
    }

    var consumed = false
    var convError: NSError?
    let status = converter.convert(to: outBuffer, error: &convError) { _, outStatus in
      if consumed {
        outStatus.pointee = .endOfStream
        return nil
      }
      consumed = true
      outStatus.pointee = .haveData
      return srcBuffer
    }

    if status == .error || convError != nil || outBuffer.frameLength == 0 {
      return nil
    }
    return outBuffer
  }

  // MARK: - Engine Lifecycle & Mixing

  private func ensureEngineBuiltLocked() {
    if engine != nil && playerNodes.count == playerPoolCount {
      return
    }
    teardownEngineLocked()

    let eng = AVAudioEngine()
    var nodes: [AVAudioPlayerNode] = []
    nodes.reserveCapacity(playerPoolCount)
    for _ in 0..<playerPoolCount {
      let node = AVAudioPlayerNode()
      eng.attach(node)
      eng.connect(node, to: eng.mainMixerNode, format: targetFormat)
      nodes.append(node)
    }
    eng.prepare()

    configObserver = NotificationCenter.default.addObserver(
      forName: .AVAudioEngineConfigurationChange,
      object: eng,
      queue: nil
    ) { [weak self] _ in
      self?.queue.async { [weak self] in
        self?.teardownEngineLocked()
      }
    }

    engine = eng
    playerNodes = nodes
    nextNodeIndex = 0
  }

  private func triggerBufferLocked(_ type: SoundKeyType, volume gain: Float) {
    if buffers.isEmpty && loadedThemeId == nil {
      loadThemeBuffersLocked(themeId: soundThemeId)
    }
    guard let buffer = buffers[type] ?? buffers[.key] else { return }

    ensureEngineBuiltLocked()
    guard let eng = engine, !playerNodes.isEmpty else { return }

    if !eng.isRunning {
      do {
        try eng.start()
      } catch {
        // Retry once after clean rebuild if hardware route changed
        teardownEngineLocked()
        ensureEngineBuiltLocked()
        guard let freshEng = engine else { return }
        do {
          try freshEng.start()
        } catch {
          return
        }
      }
    }

    let node = playerNodes[nextNodeIndex]
    nextNodeIndex = (nextNodeIndex + 1) % playerNodes.count

    node.volume = gain
    node.scheduleBuffer(buffer, at: nil, options: .interrupts, completionHandler: nil)
    if !node.isPlaying {
      node.play()
    }

    scheduleIdlePauseLocked()
  }

  private func scheduleIdlePauseLocked() {
    idleTimer?.cancel()
    let timer = DispatchSource.makeTimerSource(queue: queue)
    timer.schedule(deadline: .now() + idlePauseSeconds)
    timer.setEventHandler { [weak self] in
      self?.pauseEngineLocked()
    }
    idleTimer = timer
    timer.resume()
  }

  private func pauseEngineLocked() {
    idleTimer?.cancel()
    idleTimer = nil
    for node in playerNodes where node.isPlaying {
      node.stop()
    }
    if let eng = engine, eng.isRunning {
      eng.pause()
    }
  }

  private func teardownEngineLocked() {
    idleTimer?.cancel()
    idleTimer = nil
    if let obs = configObserver {
      NotificationCenter.default.removeObserver(obs)
      configObserver = nil
    }
    for node in playerNodes {
      node.stop()
    }
    engine?.stop()
    engine = nil
    playerNodes = []
    nextNodeIndex = 0
  }
}
