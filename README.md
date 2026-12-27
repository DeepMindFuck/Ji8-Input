<div align="center">

<img src="assets/app-icon.png" alt="Ji8 Input" width="96" />

# Ji8 Input · 鸡8输入法

**All-in-One Apple Silicon Offline Chinese IME, 140 Liquid Glass Skins, 20 Original Sound Themes & Optional Offline Voice Dictation.**

*140 Liquid Glass Skins · 20 Procedural Typing & Switch Sounds · Optional On-Device Voice (Zero Background When Off) · Dual-Track Stats · 10 CJK Fonts · 100% Offline*

<br />

[![Download All-in-One PKG](https://img.shields.io/badge/⬇_Download_All--in--One_PKG-609_MB_(v1.1.0)-C82636?style=for-the-badge&logo=apple&logoColor=white)](https://github.com/DeepMindFuck/Ji8-Input/releases/download/v1.1.0/Ji8-Input-v1.1.0-arm64.pkg)

[![Release](https://img.shields.io/github/v/release/DeepMindFuck/Ji8-Input?style=flat-square&color=C82636&label=Release)](https://github.com/DeepMindFuck/Ji8-Input/releases)
[![Platform](https://img.shields.io/badge/Apple_Silicon-macOS_14%E2%80%9327_Liquid_Glass-111111?style=flat-square&logo=apple&logoColor=white)](https://github.com/DeepMindFuck/Ji8-Input/releases)
[![Privacy](https://img.shields.io/badge/100%25_Offline-Zero_Telemetry-10B981?style=flat-square)](https://github.com/DeepMindFuck/Ji8-Input/releases)
[![License](https://img.shields.io/badge/License-Closed--Source_Freeware-8A1538?style=flat-square)](./LICENSE)

**English** · [简体中文](./README.zh-CN.md)

</div>

---

## One-Click Download (`v1.1.0`)

One unified offline installer — no Lite vs. Full confusion. Download from [**GitHub Releases**](https://github.com/DeepMindFuck/Ji8-Input/releases) and double-click to install:

| Package | Size | Contents | SHA-256 |
| :--- | :---: | :--- | :--- |
| **[`Ji8-Input-v1.1.0-arm64.pkg`](https://github.com/DeepMindFuck/Ji8-Input/releases/download/v1.1.0/Ji8-Input-v1.1.0-arm64.pkg)** | **609 MB** (`638,370,040 B`) | Enhanced Apple Silicon Engine + Ji8 Input Control Center (with optional offline voice) + `rime-ice` Dictionary + **366 MB Wanxiang Grammar Model** + **10 CJK Fonts** + **20 Original Sound Themes (120 WAVs)** + 140 Liquid Glass Skins | `bc66bdba3d9a4cf62feaefc67dd4b926369f76622037f291e406e7dab982be7f` |

> Only want **offline voice dictation** without changing your current keyboard IME? Grab the `662 KB` standalone edition at [**DeepMindFuck/Ji8-Voice v1.1.0**](https://github.com/DeepMindFuck/Ji8-Voice) — both editions seamlessly share your iCloud auto-learning word memory and voice character statistics.

---

## First-Time macOS Setup (1 Step)

1. Double-click **`Ji8-Input-v1.1.0-arm64.pkg`** and complete the installer (dictionaries, fonts, sounds, and engine are configured automatically).
2. Open **Ji8 Input (`鸡8输入法`)** from `/Applications`.
3. On first install, if macOS does not display the input source in your menu bar immediately, enable it once in:
   **System Settings → Keyboard → Text Input → Input Sources → Edit… → `+` → Chinese, Simplified → `鸡8输入法` (Ji8 Input)**.
4. Click the `Ji8` menu bar icon → **Settings… (`用户设定…`)** anytime to open the Control Center directly.

---

## Four Core Highlights in `v1.1.0`

| Highlight | What Ships Out of the Box |
| :--- | :--- |
| **1. 140 Native Liquid Glass Skins + 280/280 High-Contrast Palettes** | True macOS 26/27 `NSGlassEffectView` curved Fresnel refraction (with automatic translucent fallback on macOS 14–15), one slider from **Crystal (`0–20%`) → Clear (`25–45%`) → Frosted (`50–85%`)**, and 140 curated day/night themes (default **Ji8 Crimson `#C82636` / `#E03144`**). |
| **2. Built-in 100% Offline Voice Dictation (Zero Background When Off)** | Cleanly integrated inside **Typing Experience** and **Sync & Health** (4-tab minimalist UI):<br>• **Voice OFF (Default)**: closes cleanly on window close — **0 background processes, 0 menu bar icons, 0 idle RAM**;<br>• **Voice ON**: smoothly switches to `.accessory` background mode, links Launch at Login automatically, offers an optional 60 FPS Siri menu bar orb, restores your original multi-type clipboard after 400ms, and syncs correction memory & voice stats via iCloud with standalone **Ji8 Voice**. |
| **3. 20 Original Procedural Typing & CN/EN Switch Sounds** | 120 original WAVs (`CC0 1.0`) synthesized from scratch — Mahjong HiFi, Creamy Pebble, Blue/Brown/Red/Black/Low-Profile mechanical switches, Topre/HHKB, Typewriter, Mac Scissor, ThinkPad, Water Drop, Woodblock, Crystal Glass, Bamboo, Ice Clink, Shutter, **Telegraph Pulse (Default)**, Soft Synth. Plays in both Chinese and English modes, sounds only on manual CN/EN toggle (silent on per-app auto-switch), hot-swaps with 0 reload, auto-sleeps audio hardware after 2.5s, and auto-mutes during voice recording. |
| **4. Dual-Track Typing + Voice Character Statistics** | Native Swift engine counters track Chinese commits, direct English keystrokes, and offline voice characters in one unified dashboard (today, 7-day stacked chart, and streak), automatically aggregated across Macs via iCloud without ever recording or uploading input text. |

### Additional Polish
- **Zero-Stutter Async iCloud Boot**: all iCloud Drive coordination runs off the main thread so cold launch is instantaneous.
- **10 Bundled Open-Source CJK Fonts (27 Files)**: LXGW WenKai, Source Han Sans/Serif CN, Sarasa UI SC, Maple Mono CN, Glow Sans SC, LXGW Neo XiHei/ZhiSong, Zhuque Fangsong, Chill Round M — ready out of the box alongside Apple PingFang.
- **3-Tier Silent Apply**: instant hot-apply for sounds/stats (L1), instant skin/font/app-rule updates without dictionary rebuild (L2), full rebuild only when dictionary or schema changes (L3).

---

## License & Open-Source Compliance

- **Closed-Source Freeware**: **Copyright (c) 2026 DeepMindFuck. All rights reserved.** Free for personal download and daily use. Commercial sale, unauthorized redistribution, repackaging, reverse engineering, or decompilation is prohibited. Scraping, ingestion, analysis, or training by Anthropic / Claude or other restricted AI entities is strictly prohibited. See [`LICENSE`](./LICENSE).
- **GPL-3.0 Engine Patches**: All modifications to the bundled `Squirrel.app` engine are publicly available under **GNU GPL v3.0** in [`engine-gpl-patch/`](./engine-gpl-patch/).
- **Third-Party Credits**: Full attributions and upstream licenses (`rime/squirrel`, `rime-ice`, `rime-wanxiang`, `rime-color-scheme`, `CC0 1.0` sounds, `SIL OFL 1.1` fonts) are listed in [`THIRD_PARTY_NOTICES.md`](./THIRD_PARTY_NOTICES.md).
