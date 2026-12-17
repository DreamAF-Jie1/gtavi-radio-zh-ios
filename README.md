# GTA6 电台字幕 · iPad/iPhone 副屏版

这是一个非官方的个人自用 App：把 iPad 或 iPhone 放在电视、音箱旁边，
**离线识别游戏里正在播放的电台、音乐、NPC 对话和警用电台，并实时显示中文字幕**。

它不需要把游戏音频上传到任何服务器，也不需要联网识别。
识别在本机完成，音频只用于当下这一瞬间的字幕匹配。

> 本项目只用于个人学习和自用测试，与 Rockstar Games 无关，也不会上架 App Store。

---

## 它适合谁

适合这些场景：

- 玩 GTA6 时不想一直盯着电视上的英文字幕；
- 听力跟不上原声电台、音乐台或 NPC 对话；
- 想用一台旧 iPad 当大字号字幕副屏；
- 想离线使用，不希望录音或上传音频。

它**不是**通用的游戏语音翻译器，也不能识别麦克风里随便说的一句话。
它只识别项目内置数据覆盖到的 GTA6 电台、音乐、NPC 台词，以及可选警用扩展包里的内容。

> 安装前请注意：需要 iOS/iPadOS 16 或更高版本；提供的是未签名 IPA，必须用你自己的 Apple ID 通过 AltStore / SideStore / Feather / Sideloadly 签名；设备识别依赖麦克风，单声道外放采集在远距离或嘈杂环境下效果会下降。

---

## 功能特色

### 大屏字幕，一眼就能看懂

- **巨幕主字幕**：识别到电台节目、音乐或 NPC 台词后，当前一句会以大字号居中显示；
  在 iPad 11 寸横屏上会按屏幕宽度自动放大，不需要一直盯着电视上的小字。
- **层级清晰**：当前句高亮放大，前后各一句降低透明度，保持画面简洁。
- **字幕语言显示**：主字幕以中文为主；部分电台与音乐场景会附原文行，设置里可切换语言显示偏好。
- **字号与位置微调**：默认按屏幕宽度自动缩放，可调整字号倍率和上下位置。
- **副屏友好**：屏幕保持常亮；无字幕时提示文字会自动淡出到纯黑，减少长时间亮屏带来的干扰和烧屏风险。

### 识别结果更丰富

- **多类音源**：内置资源库覆盖电台节目、电台音乐和本地人 NPC；每类都可以在设置里单独开关。
- **警用电台扩展**：可选导入约 2 GB 警用数据包，识别更多警用电台内容。基础 App 不依赖它也能正常使用。
- **警情提示条**：导入并启用警用扩展包后，可开启底部滚动警情提示；内置警情效果包会把已识别的警用台词整理成结构化信息。
- **状态一目了然**：顶栏显示当前音源、识别状态、票数、耗时，以及在识别到警用内容时显示的关键信息；轻点屏幕可唤出或隐藏顶栏。

### 按你的环境微调

- **识别灵敏度预设**：提供省电、均衡、极限等档位；需要时也能手动调命中票数、判定余量和步进间隔。
- **音频参数可调**：可调整麦克风增益、静音阈值和同步偏移。
- **资源库开关**：只启用你需要的字幕库，减少无关内容干扰。
- **诊断面板**：可以查看识别耗时、资源加载情况、警用库状态，以及串流连接日志。

### 语音朗读

- 可选朗读警用无线电、电台或 NPC 台词。
- 可选择中文音色、朗读音量与语速。
- 新播报会按优先级打断上一条：警用 > 本地人 > 电台。
- 麦克风模式下外放也能朗读，但朗读声会短暂盖住电视声音；戴耳机体验更好。
- 串流模式下可直接使用，不依赖麦克风采集。

### PS5 串流（实验）

- 同一局域网内可从 PS5 直接串流音频到 App，不依赖电视/音箱外放。
- 支持扫描主机，也支持手动填写主机 IP；跨网段或 Tailscale 场景可使用手动 IP。
- 需要完成 PS5 配对与本地网络授权；连接不稳定或断线时会自动回退到麦克风。

### 本地离线与隐私

- 识别在本机完成，不联网也能显示字幕。
- 音频不会上传，也不会保存为录音文件。
- 警用扩展包会排除 iCloud 备份，避免 2 GB 数据占用云空间。

---

## 基础操作

### 添加订阅源

用 AltStore / SideStore / Feather 打开下面的链接添加源。安装时仍会要求你用自己的 Apple ID 签名。
每次 iOS 构建成功并发布新版 IPA 后，`apps.json` 会自动同步；如果链接块内容没有变化，README 不会被重复改写。

<!-- altstore-source:start -->
[Add to AltStore](altstore://source?URL=https://raw.githubusercontent.com/lucaszhongsj/gtavi-radio-zh-ios/main/apps.json)
· [Add to SideStore](sidestore://source?url=https://raw.githubusercontent.com/lucaszhongsj/gtavi-radio-zh-ios/main/apps.json)
· [Add to Feather](feather://source?url=https://raw.githubusercontent.com/lucaszhongsj/gtavi-radio-zh-ios/main/apps.json)
· [AltDirect](https://altdirect.app/?url=https://raw.githubusercontent.com/lucaszhongsj/gtavi-radio-zh-ios/main/apps.json)

源地址：https://raw.githubusercontent.com/lucaszhongsj/gtavi-radio-zh-ios/main/apps.json
<!-- altstore-source:end -->

### 安装

1. 推荐：在 AltStore / SideStore / Feather 中添加上面的源，找到「GTA6 字幕」并安装。
2. 也可以从 [Releases](https://github.com/lucaszhongsj/gtavi-radio-zh-ios/releases)
   下载最新未签名 IPA，用 Sideloadly 签名安装。
3. 首次打开时允许麦克风权限，并把设备放在电视或音箱旁边。

免费 Apple ID 证书通常 7 天有效，最多同时安装 3 个自签 App；到期后用原来的签名工具重签即可。

### 警用扩展包（可选）

1. 从上游或扩展包发布处获取 `police_pack.zip`（约 2 GB，本仓库 IPA 不包含）。
2. 在「设置 → 警用电台（可选扩展包）」中导入，或在「设置 → 诊断」中从「文件 App → GTA6 字幕」目录导入。
3. 导入时需要预留约 2.3–2.4 GB 可用空间，导入后约占用 2 GB；删除 App 会一并删除扩展包。

### 更新

- 订阅源用户：在签名工具里检查更新并安装新版本。
- 手动安装用户：下载最新 IPA，用 Sideloadly 重新签名安装。

更新不会删除设置。

### 卸载

像普通 App 一样长按图标删除即可。

---

## 隐私与网络

- 麦克风采集的音频只在设备本机用于实时识别。
- 音频不会上传，也不会保存为录音文件。
- 字幕识别和字幕数据都保存在 App 内部。
- 订阅源只用于下载安装包，不参与字幕识别。
- PS5 串流功能只在你主动连接时使用，需要设备在同一局域网并完成配对。

---

## 常见问题

**Q：为什么识别不准？**<br>A：本 App 使用单麦克风识别。请靠近电视/音箱、提高外放音量、减少环境噪声，并在设置中调整识别灵敏度。

**Q：为什么用免费 Apple ID 安装的 App 几天后打不开？**<br>A：免费证书有效期通常只有 7 天。请在 AltStore / SideStore / Feather / Sideloadly 中重新签名安装。

**Q：为什么警用电台没有字幕？**<br>A：需要先导入警用扩展包，并在设置里开启警用电台。没有扩展包时，主程序只能识别内置的基础内容。

**Q：支持 Android 或电脑吗？**<br>A：这个仓库只提供 iOS/iPadOS 版本。Android 版本请查看上游项目。

**Q：可以在 App Store 下载吗？**<br>A：不可以。本项目是非官方个人移植，只提供未签名 IPA。

---

## 致谢与许可

识别算法、指纹库和字幕数据来自上游开源项目：

- [liusihang/Veyra-LocalizationPlus](https://github.com/liusihang/Veyra-LocalizationPlus)
- [cuicui-V5/gtavi-radio-zh-android](https://github.com/cuicui-V5/gtavi-radio-zh-android)

上游数据采用 GPL-3.0 许可，并涉及 Rockstar 游戏素材。
本项目仅供个人研究、学习和自用测试，不承担任何商业分发用途。
