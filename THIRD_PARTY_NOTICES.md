# Third-Party Notices & Open-Source Compliance

**Ji8 Input (鸡8输入法)** is distributed as closed-source freeware (`Copyright (c) 2026 DeepMindFuck. All rights reserved.`) while strictly honoring every upstream open-source license and publishing all required `GPL-3.0` engine modifications openly.

---

## 1. rime/squirrel — Enhanced Input Method Engine (`GPL-3.0`)

- **Upstream Repository**: https://github.com/rime/squirrel
- **License**: GNU General Public License v3.0 (full text in [`engine-gpl-patch/LICENSE-GPL-3.0.txt`](./engine-gpl-patch/LICENSE-GPL-3.0.txt))
- **Role**: The macOS Rime input method engine (`Squirrel.app` + `librime`).
- **Public GPL-3.0 Patch Files** (all included in [`engine-gpl-patch/`](./engine-gpl-patch/)):
  - `engine-gpl-patch/ji8-liquid-glass.patch` — native macOS 26/27 `NSGlassEffectView` curved highlight & three-tier optical glass (`crystal` / `clear` / `regular`), `Settings...` routing to `Ji8 Input.app`, custom `Ji8` menu bar icon wiring, `InputSource.swift` GUI enablement hardening, and Sparkle removal.
  - `engine-gpl-patch/Ji8SoundEngine.swift` — low-latency `AVAudioEngine` typing & manual CN/EN switch sound playback with 2.5s idle hardware sleep and voice-capture muting.
  - `engine-gpl-patch/Ji8StatsCollector.swift` — native Swift CN/EN dual-state character counter.

---

## 2. iDvel/rime-ice — Simplified Chinese Dictionary & Schemas (`GPL-3.0`)

- **Repository**: https://github.com/iDvel/rime-ice
- **License**: GNU General Public License v3.0 (GPL-3.0)
- **Role**: Offline Simplified Chinese Pinyin dictionary, schemas, and Lua ecosystem bundled into the installer.

---

## 3. amzxyz/rime-wanxiang — Offline Grammar Model (`CC-BY-4.0`)

- **Repository**: https://github.com/amzxyz/rime-wanxiang
- **Data Releases**: https://github.com/amzxyz/rime-wanxiang-data
- **License**: Creative Commons Attribution 4.0 International (CC-BY-4.0)
- **Role**: Pure local offline Simplified Chinese grammar model (`wanxiang-lts-zh-hans.gram`, 366 MB) bundled out of the box for whole-sentence accuracy without cloud requests.

---

## 4. nevertoday/rime-color-scheme — 20 Classic Brand Color Schemes (`MIT License`)

- **Repository**: https://github.com/nevertoday/rime-color-scheme
- **License**: MIT License
- **Role**: 20 curated classic brand-inspired palettes adapted for macOS Liquid Glass. Original MIT notice preserved verbatim below:

```text
MIT License

Copyright (c) 2026 xxd

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

---

## 5. Original Procedural Sound Assets (`CC0 1.0 Public Domain`)

- **Location**: Installed to `/Library/Application Support/Ji8Input/Sounds/` (20 themes × 6 WAVs = 120 original procedural audio files, zero third-party samples).
- **License**: **CC0 1.0 Universal (Public Domain Dedication)** (`LICENSE-SOUNDS-CC0.txt` bundled inside the installed Sounds directory).

---

## 6. Bundled Open-Source CJK Fonts (`SIL OFL 1.1`)

All 10 bundled Chinese/CJK open-source font families (27 weight files installed into `~/Library/Fonts/Ji8Fonts/`) are distributed under the **SIL Open Font License 1.1**:

| # | Font Family | Chinese Name | Upstream Project | Weights Included |
| :---: | :--- | :--- | :--- | :--- |
| 1 | **LXGW WenKai** | 霞鹜文楷 | https://github.com/lxgw/LxgwWenKai | Light, Regular, Medium |
| 2 | **Source Han Sans CN** | 思源黑体 | https://github.com/adobe-fonts/source-han-sans | Light, Regular, Medium, Bold |
| 3 | **Source Han Serif CN** | 思源宋体 | https://github.com/adobe-fonts/source-han-serif | Light, Regular, Medium, SemiBold |
| 4 | **Sarasa UI SC** | 更纱黑体 UI | https://github.com/be5invis/Sarasa-Gothic | Light, Regular, SemiBold, Bold |
| 5 | **Maple Mono CN** | Maple Mono CN | https://github.com/subframe7536/maple-font | Light, Regular, Medium, SemiBold |
| 6 | **Glow Sans SC** | 未来荧黑 | https://github.com/welai/glow-sans | Light, Regular, Medium, Bold |
| 7 | **LXGW Neo XiHei** | 霞鹜新晰黑 | https://github.com/lxgw/LxgwNeoXiHei | Regular |
| 8 | **LXGW Neo ZhiSong** | 霞鹜致宋 | https://github.com/lxgw/LxgwNeoZhiSong | Regular |
| 9 | **Zhuque Fangsong** | 朱雀仿宋 | https://github.com/TrionesType/zhuque | Regular |
| 10 | **Chill Round M** | 寒蝉全圆 | https://github.com/Warren2060/ChillRound | Regular |

---

## 7. Sister Project — DeepMindFuck/Ji8-Voice (`MITNC-1.1`)

- **Repository**: https://github.com/DeepMindFuck/Ji8-Voice
- **License**: Open-Source under `MITNC-1.1` (`Copyright (c) 2026 DeepMindFuck`, prohibits Anthropic / Claude capture)
- **Relationship**: Open-source standalone lightweight offline voice-only edition sharing iCloud auto-learning correction memory and voice character statistics seamlessly with Ji8 Input.
