// SPDX-License-Identifier: GPL-3.0-or-later
//
//  Ji8StatsCollector.swift
//  Squirrel (Ji8 Input Enhanced Addon)
//
//  Pure-local, single-writer typing statistics collector for Ji8 Input v1.1.
//  Records both Chinese Rime commits and English direct passthrough keystrokes
//  (never records any typed text content).
//

import Foundation

final class Ji8StatsCollector {
  static let shared = Ji8StatsCollector()

  private struct DayBucket {
    var chars: Int = 0
    var commits: Int = 0
    var zhChars: Int = 0
    var enChars: Int = 0
  }

  private struct LightweightConfig: Decodable {
    var enableTypingStats: Bool?
    var deviceId: String?
  }

  private let queue = DispatchQueue(label: "org.ji8.input.stats", qos: .utility)
  private let flushDelaySeconds: Double = 3.0

  private var enabled: Bool = true
  private var deviceId: String = "local-mac"
  private var dayRecords: [String: DayBucket] = [:]
  private var isDirty: Bool = false
  private var flushTimer: DispatchSourceTimer?

  private init() {
    queue.async { [weak self] in
      self?.loadConfigAndDiskLocked(initial: true)
    }
  }

  // MARK: - Public API

  func reloadConfig() {
    queue.async { [weak self] in
      self?.loadConfigAndDiskLocked(initial: false)
    }
  }

  func recordChineseCommit(text: String) {
    let count = Self.countEffectiveCharacters(in: text)
    guard count > 0 else { return }
    let dayKey = currentDayKey()
    queue.async { [weak self] in
      guard let self = self, self.enabled else { return }
      var bucket = self.dayRecords[dayKey] ?? DayBucket()
      bucket.chars += count
      bucket.zhChars += count
      bucket.commits += 1
      self.dayRecords[dayKey] = bucket
      self.markDirtyAndScheduleFlushLocked()
    }
  }

  func recordEnglishDirect(text: String) {
    let count = Self.countEffectiveCharacters(in: text)
    guard count > 0 else { return }
    let dayKey = currentDayKey()
    queue.async { [weak self] in
      guard let self = self, self.enabled else { return }
      var bucket = self.dayRecords[dayKey] ?? DayBucket()
      bucket.chars += count
      bucket.enChars += count
      bucket.commits += 1
      self.dayRecords[dayKey] = bucket
      self.markDirtyAndScheduleFlushLocked()
    }
  }

  func flushSync() {
    queue.sync {
      self.cancelFlushTimerLocked()
      if self.isDirty {
        self.writeToDiskLocked()
      }
    }
  }

  // MARK: - Character Counting (Swift Extended Grapheme Cluster)

  private static func countEffectiveCharacters(in text: String) -> Int {
    guard !text.isEmpty else { return 0 }
    var count = 0
    for ch in text {
      if ch.isWhitespace || ch.isNewline { continue }
      if ch.unicodeScalars.allSatisfy({ CharacterSet.controlCharacters.contains($0) }) { continue }
      count += 1
    }
    return count
  }

  // MARK: - Paths & Config

  private var lightweightConfigURL: URL {
    FileManager.default.homeDirectoryForCurrentUser
      .appendingPathComponent("Library/Application Support/Ji8Input/sound_settings.json", isDirectory: false)
  }

  private var statsDirectoryURL: URL {
    SquirrelApp.userDir.appendingPathComponent("ji8_stats", isDirectory: true)
  }

  private func statsFileURL(for devId: String) -> URL {
    statsDirectoryURL.appendingPathComponent("manual_\(devId).tsv", isDirectory: false)
  }

  private func currentDayKey() -> String {
    let comps = Calendar.current.dateComponents([.year, .month, .day], from: Date())
    if let y = comps.year, let m = comps.month, let d = comps.day {
      return String(format: "%04d-%02d-%02d", y, m, d)
    }
    return "1970-01-01"
  }

  private static func sanitizeDeviceId(_ raw: String?) -> String? {
    guard let raw = raw?.trimmingCharacters(in: .whitespacesAndNewlines), !raw.isEmpty else { return nil }
    let allowed = CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-_")
    let cleaned = String(raw.unicodeScalars.filter { allowed.contains($0) })
    guard !cleaned.isEmpty else { return nil }
    return String(cleaned.prefix(36))
  }

  private func resolveDeviceIdLocked(fromConfig configId: String?) -> String {
    if let valid = Self.sanitizeDeviceId(configId) {
      return valid
    }
    let instURL = SquirrelApp.userDir.appendingPathComponent("installation.yaml", isDirectory: false)
    if let content = try? String(contentsOf: instURL, encoding: .utf8) {
      for line in content.components(separatedBy: .newlines) {
        let trimmed = line.trimmingCharacters(in: .whitespaces)
        if trimmed.hasPrefix("installation_id:") {
          let rawVal = trimmed
            .dropFirst("installation_id:".count)
            .trimmingCharacters(in: CharacterSet(charactersIn: " \t\"'"))
          if let valid = Self.sanitizeDeviceId(rawVal) {
            return valid
          }
        }
      }
    }
    return "local-mac"
  }

  private func loadConfigAndDiskLocked(initial: Bool) {
    var nextEnabled = true
    var cfgDeviceId: String? = nil

    if let data = try? Data(contentsOf: lightweightConfigURL),
       let decoded = try? JSONDecoder().decode(LightweightConfig.self, from: data) {
      if let flag = decoded.enableTypingStats {
        nextEnabled = flag
      }
      cfgDeviceId = decoded.deviceId
    }

    let nextDeviceId = resolveDeviceIdLocked(fromConfig: cfgDeviceId)

    if initial {
      deviceId = nextDeviceId
      dayRecords = loadDayRecordsLocked(for: deviceId)
    } else if nextDeviceId != deviceId {
      cancelFlushTimerLocked()
      if isDirty {
        writeToDiskLocked()
      }
      deviceId = nextDeviceId
      dayRecords = loadDayRecordsLocked(for: deviceId)
    } else {
      // Same deviceId reload (e.g. after backup restore or iCloud sync):
      // Merge disk records using element-wise max() so stale in-memory state never overwrites restored stats!
      let diskRecords = loadDayRecordsLocked(for: deviceId)
      for (day, diskVal) in diskRecords {
        let memVal = dayRecords[day] ?? DayBucket()
        dayRecords[day] = DayBucket(
          chars: max(memVal.chars, diskVal.chars),
          commits: max(memVal.commits, diskVal.commits),
          zhChars: max(memVal.zhChars, diskVal.zhChars),
          enChars: max(memVal.enChars, diskVal.enChars)
        )
      }
    }

    if !nextEnabled && isDirty {
      cancelFlushTimerLocked()
      writeToDiskLocked()
    }
    enabled = nextEnabled
  }

  // MARK: - Persistence (Single-Writer Atomic TSV)

  private func loadDayRecordsLocked(for devId: String) -> [String: DayBucket] {
    var map: [String: DayBucket] = [:]
    let url = statsFileURL(for: devId)
    guard let content = try? String(contentsOf: url, encoding: .utf8) else {
      return map
    }
    for line in content.components(separatedBy: .newlines) {
      let cols = line.components(separatedBy: "\t")
      guard cols.count >= 3,
            cols[0].count == 10,
            let chars = Int(cols[1]),
            let commits = Int(cols[2]) else { continue }
      let zh = cols.count >= 4 ? (Int(cols[3]) ?? chars) : chars
      let en = cols.count >= 5 ? (Int(cols[4]) ?? 0) : 0
      map[cols[0]] = DayBucket(chars: chars, commits: commits, zhChars: zh, enChars: en)
    }
    return map
  }

  private func markDirtyAndScheduleFlushLocked() {
    isDirty = true
    guard flushTimer == nil else { return }
    let timer = DispatchSource.makeTimerSource(queue: queue)
    timer.schedule(deadline: .now() + flushDelaySeconds)
    timer.setEventHandler { [weak self] in
      guard let self = self else { return }
      self.cancelFlushTimerLocked()
      if self.isDirty {
        self.writeToDiskLocked()
      }
    }
    flushTimer = timer
    timer.resume()
  }

  private func cancelFlushTimerLocked() {
    flushTimer?.cancel()
    flushTimer = nil
  }

  private func writeToDiskLocked() {
    let fm = FileManager.default
    do {
      try fm.createDirectory(at: statsDirectoryURL, withIntermediateDirectories: true)
    } catch {
      return
    }

    let sortedDays = dayRecords.keys.sorted()
    var lines: [String] = []
    lines.reserveCapacity(sortedDays.count)
    for day in sortedDays {
      guard let b = dayRecords[day] else { continue }
      lines.append("\(day)\t\(b.chars)\t\(b.commits)\t\(b.zhChars)\t\(b.enChars)")
    }
    let payload = lines.isEmpty ? "" : (lines.joined(separator: "\n") + "\n")

    let dstURL = statsFileURL(for: deviceId)
    let tmpURL = statsDirectoryURL.appendingPathComponent(".manual_\(deviceId).tsv.tmp", isDirectory: false)
    do {
      try payload.write(to: tmpURL, atomically: false, encoding: .utf8)
      if rename(tmpURL.path, dstURL.path) == 0 {
        isDirty = false
      } else {
        try? fm.removeItem(at: tmpURL)
      }
    } catch {
      try? fm.removeItem(at: tmpURL)
    }
  }
}
