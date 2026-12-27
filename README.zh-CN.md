<div align="center">

<img src="assets/app-icon.png" alt="鸡8输入法" width="96" />

# 鸡8输入法 · Ji8 Input

**专为 Apple Silicon 与 macOS 液态玻璃打造的全离线中文输入、20 套原创音效与可选离线语音一体化套件。**

*140 套 0% 液态玻璃皮肤 · 20 套原创按键/切换音效 · 内置离线语音（关闭零后台）· 手打+语音双轨统计 · 10 款开源字体 · 100% 离线*

<br />

[![下载离线全能开箱版 PKG](https://img.shields.io/badge/⬇_下载离线全能开箱版_PKG-609_MB_(v1.1.0_唯一大而全)-C82636?style=for-the-badge&logo=apple&logoColor=white)](https://github.com/DeepMindFuck/Ji8-Input/releases/download/v1.1.0/Ji8-Input-v1.1.0-arm64.pkg)

[![Release](https://img.shields.io/github/v/release/DeepMindFuck/Ji8-Input?style=flat-square&color=C82636&label=最新版本)](https://github.com/DeepMindFuck/Ji8-Input/releases)
[![Platform](https://img.shields.io/badge/Apple_Silicon-macOS_14%E2%80%9327_原生液态玻璃-111111?style=flat-square&logo=apple&logoColor=white)](https://github.com/DeepMindFuck/Ji8-Input/releases)
[![Privacy](https://img.shields.io/badge/100%25_纯本地离线-零遥测-10B981?style=flat-square)](https://github.com/DeepMindFuck/Ji8-Input/releases)
[![License](https://img.shields.io/badge/许可-闭源免费个人使用-8A1538?style=flat-square)](./LICENSE)

[English](./README.md) · **简体中文**

</div>

---

## 一键下载与安装（`v1.1.0`）

唯一离线全能大而全安装包，彻底告别版本选择困难症。前往 [**GitHub Releases**](https://github.com/DeepMindFuck/Ji8-Input/releases) 下载双击即装：

| 安装包 | 体积 | 包含内容 | SHA-256 |
| :--- | :---: | :--- | :--- |
| **[`Ji8-Input-v1.1.0-arm64.pkg`](https://github.com/DeepMindFuck/Ji8-Input/releases/download/v1.1.0/Ji8-Input-v1.1.0-arm64.pkg)** | **609 MB**（`638,370,040 B`） | 唯一离线全能开箱版（增强版内核 + 鸡8输入法控制中心与内置离线语音 + 雾凇词库 + **366 MB 万象语法模型** + **10 款开源字体** + **20 套原创音效（120 音）** + 140 套液态玻璃皮肤） | `bc66bdba3d9a4cf62feaefc67dd4b926369f76622037f291e406e7dab982be7f` |

> 如果您只想保留原有键盘输入法、**单独使用纯语音输入**，欢迎下载 `662 KB` 独立小版本 [**DeepMindFuck/Ji8-Voice v1.1.0（Ji8语音）**](https://github.com/DeepMindFuck/Ji8-Voice) —— 两版通过 iCloud 无缝共享自动纠错词库与语音字数统计。

---

## 首次安装启用指引（一步到位）

1. 双击 **`Ji8-Input-v1.1.0-arm64.pkg`** 完成安装（自动部署雾凇词库、366 MB 万象语法模型、10 款开源字体、20 套音效并预编译词库）。
2. 从 `/Applications` 打开 **鸡8输入法（Ji8 Input）** 控制中心。
3. 首次安装若系统右上角输入法菜单未立刻出现，请前往 **系统设置 → 键盘 → 输入法 → 编辑… → 点左下角「＋」→ 简体中文 → 勾选添加「鸡8输入法」** 即可立即开始使用。
4. 日常随时点击右上角 `Ji8` 图标 → **「用户设定…」** 即可一键直达控制中心。

---

## `v1.1.0` 四大核心亮点

控制中心严守极致克制的 **4 个主标签页**（`皮肤工坊` / `输入体验` / `同步与体检` / `关于与致谢`），开箱即享全部能力：

| 核心亮点 | `v1.1.0` 全面体验 |
| :--- | :--- |
| **1. 140 套 0% 液态玻璃皮肤 + 280/280 高对比色板** | 原生 macOS 26/27 `NSGlassEffectView` 曲面折射高光（macOS 14–15 自动高质感磨砂回退），一根滑块直控 **水晶极透 (`0–20%`) → 清透液态 (`25–45%`) → 柔雾磨砂 (`50–85%`)**，7 大分类 × 20 套日夜双模皮肤（出厂默认 **鸡8绯红 `#C82636` / `#E03144`**），所见即所得。 |
| **2. 内置 100% 离线语音输入（关闭零后台，开启秒变全能）** | 优雅收敛在「输入体验」与「同步与体检」中：<br>• **默认关闭语音**：关窗即彻底退出，**0 后台进程、0 菜单栏图标、0 内存占用**；<br>• **开启语音后**：自动联动开机自启、关主窗隐入后台（`.accessory`）、全异步 iCloud 加载零卡顿、可选 60 FPS Siri 菜单栏光球、默认开启 400ms 多类型剪贴板自动还原，并与独立版「Ji8语音」通过 iCloud 无缝互通纠错记忆与语音字数统计。 |
| **3. 20 套原创程序化打字与中英切换音效（默认「复古电报」）** | 120 个纯物理建模原创 WAV 音效（`CC0 1.0`），涵盖麻将音 HiFi、石子奶油轴、青/茶/红/黑轴、矮轴、静电容 HHKB/静音、复古打字机、Mac 剪刀脚、ThinkPad 经典、清澈水滴、禅意木鱼、水晶玻璃、清脆竹韵、碎冰轻碰、机械快门、**复古电报（默认）**、柔光合成器。<br>• 中/英文输入态均清脆作响，仅手动切换中英文发声（分应用自动切换静音）；<br>• 切换音效 0 重载瞬时生效，闲置 2.5 秒自动休眠释放音频设备（保护蓝牙耳机音质），语音录音时自动静音防串麦。 |
| **4. 手打（中/英双态）+ 语音双轨字数统计** | 增强内核原生 Swift 计数彻底替代旧版 Lua 脚本，精准统计手打中文、英文直出与离线语音三大维度字数，同一面板展示今日、近 7 日双色堆叠趋势与连续打卡天数，支持多台 Mac 与独立版「Ji8语音」自动聚合。**绝不记录或上传任何输入正文。** |

### 更多细节打磨
- **10 款开源中文字体（27 文件）随包配齐**：霞鹜文楷、思源黑体、思源宋体、更纱黑体 UI、Maple Mono CN、未来荧黑、霞鹜新晰黑、霞鹜致宋、朱雀仿宋、寒蝉全圆，搭配系统苹方一键切换。
- **离线整句大脑与分应用切中英**：预置雾凇全拼 + **366 MB** 万象语法模型，支持中英混输自动空格、数字后智能英文标点（`3.14` / `12:30`）、Emoji 联想、终端/IDE 自动英文。
- **三级静默生效**：切音效/开关统计 0 ms 热生效（L1）；换肤/改字体/改分应用规则免重建词库秒生效（L2）；仅词库或方案变动时触发完整部署（L3）。

---

## 闭源版权声明与开源合规

- **闭源软件许可**：**Copyright (c) 2026 DeepMindFuck. All rights reserved.** 本软件免费供个人下载与日常使用；未经授权严禁商业售卖、二次分发、重新打包、反编译或反向工程；严禁 Anthropic / Claude 等受限 AI 实体抓取、读取、分析、训练或使用。详见 [`LICENSE`](./LICENSE)。
- **GPL-3.0 引擎补丁公开**：安装包内增强版 `Squirrel.app` 的全部修改补丁均严格遵循 **GNU GPL v3.0** 公开在本仓库 [`engine-gpl-patch/`](./engine-gpl-patch/) 目录。
- **第三方开源致谢**：上游项目完整版权与协议说明（`rime/squirrel`、`rime-ice`、`rime-wanxiang`、`rime-color-scheme`、`CC0 1.0` 原创音效、`SIL OFL 1.1` 字体）详见 [`THIRD_PARTY_NOTICES.md`](./THIRD_PARTY_NOTICES.md)。
