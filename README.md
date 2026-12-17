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

---

## 主要功能

- **实时字幕**：识别到电台节目、音乐、NPC 台词后，在屏幕上大字显示对应字幕。
- **中英显示**：可以在设置里切换中文、原文或双语显示。
- **歌词式排版**：当前一句最大、最清楚，前后几句渐隐；可以上下滑动回看，松手后自动回到当前句。
- **大屏适配**：字号会按屏幕宽度自动缩放，也可以手动调节字号和上下位置。
- **语音朗读**：可选开启警用无线电、电台或 NPC 台词的中文朗读；音色、语速和音量可调。
- **警用电台扩展包**：可选导入约 2 GB 的 `police_pack.zip`，扩展警用电台内容的识别。
- **PS5 串流（实验）**：支持把 PS5 音频直接串到 App；也可直接使用设备麦克风采集电视/音箱外放。

---

## 先了解限制

购买或安装前请先看清这些限制：

- **只支持 iOS/iPadOS 16.0 或更高版本**。
- 提供的是**未签名 IPA**，需要用你自己的 Apple ID 通过 AltStore、SideStore、Feather 或 Sideloadly 签名安装。
- 免费 Apple ID 签名的 App 通常 **7 天后会过期**，届时需要在签名工具里重新签名。
- **识别依赖设备麦克风**。iPad/iPhone 对外只提供单声道音频，远距离、小音量或环境嘈杂时，识别效果会明显下降。
- 建议把设备靠近电视或音箱，避免放在会共振的桌面上。
- 警用扩展包解压后约需 **2.3 GB 可用空间**，建议预留 **2.4 GB 以上**；导入前请确认设备容量足够。
- PS5 串流目前仍是实验功能，需要同一局域网、正确配对和本地网络权限；不稳定时会自动回退到麦克风。
- 本项目不是官方应用，也不提供 App Store 版本。

---

## 一键添加自动更新源

推荐用 AltStore / SideStore / Feather 添加下面的源。
之后 App 发布新版本时，可以直接在签名工具里更新，不需要每次重新下载 IPA。

<!-- altstore-source:start -->
[Add to AltStore](altstore://source?URL=https://raw.githubusercontent.com/lucaszhongsj/gtavi-radio-zh-ios/main/apps.json)
· [Add to SideStore](sidestore://source?url=https://raw.githubusercontent.com/lucaszhongsj/gtavi-radio-zh-ios/main/apps.json)
· [Add to Feather](feather://source?url=https://raw.githubusercontent.com/lucaszhongsj/gtavi-radio-zh-ios/main/apps.json)
· [AltDirect](https://altdirect.app/?url=https://raw.githubusercontent.com/lucaszhongsj/gtavi-radio-zh-ios/main/apps.json)

源地址：https://raw.githubusercontent.com/lucaszhongsj/gtavi-radio-zh-ios/main/apps.json
<!-- altstore-source:end -->

源文件会在每次 iOS 构建成功并发布新版 IPA 后自动更新。
历史版本最多保留 8 个，每条记录都带有 SHA-256 校验值。

---

## 安装到 iPhone 或 iPad

### 方式一：通过 AltStore / SideStore / Feather（推荐）

1. 在设备上安装 AltStore、SideStore 或 Feather。
2. 打开上面的对应一键添加链接，或手动添加页面里的源地址。
3. 在源里找到「GTA6 字幕」。
4. 选择最新版本并安装。
5. 按签名工具的提示输入你的 Apple ID，完成签名。

如果源里没有立即出现新版本，稍等几分钟再刷新源即可。

### 方式二：通过 Sideloadly 手动安装

1. 在电脑上安装 Sideloadly，并用数据线连接 iPhone/iPad。
2. 从本仓库的 [Releases](https://github.com/lucaszhongsj/gtavi-radio-zh-ios/releases)
   下载最新的 `GTA6RadioSubs-<版本>-unsigned.ipa`。
3. 把 IPA 拖进 Sideloadly，填入你自己的 Apple ID 并开始签名。
4. 首次签名需要输入 Apple ID 密码和双重认证验证码。
5. 签名完成后，在设备的「设置 → 通用 → VPN 与设备管理」中信任你的 Apple ID。
6. 回到主屏幕打开 App。

免费 Apple ID 通常最多同时安装 3 个自签 App，证书一般 7 天有效。
付费 Apple Developer Program 可以显著延长有效期，但本项目没有内置付费签名流程。

---

## 第一次使用

1. 打开 App，允许麦克风权限。
2. 把 iPad/iPhone 放在电视或音箱旁边。
3. 播放游戏声音，App 会自动开始识别。
4. 屏幕中央会显示当前字幕；上下滑动可以查看前后句。
5. 轻点屏幕唤出顶栏，再点击右上角齿轮进入设置。常见设置包括：
   - 字幕语言：中文、原文或双语；
   - 字号、上下位置、字号倍率；
   - 识别灵敏度；
   - 麦克风增益、静音阈值、同步偏移；
   - 电台节目 / 电台音乐 / 本地人 NPC 等资源库开关；
   - 语音朗读开关、音色、语速和音量。

如果一直不显示字幕，请按这个顺序检查：

1. 设置 → 隐私与安全性 → 麦克风，确认已经允许本 App；
2. 游戏声音是否真的从电视/音箱外放出来；
3. 音量是否太小，或环境是否太吵；
4. 设备是否离音源太远；
5. 设置里的“电台节目 / 电台音乐 / 本地人 NPC”是否已开启；
6. 等待几秒，让资源库加载完成。

---

## 警用扩展包（可选）

警用扩展包是额外约 2 GB 的数据，不是使用主程序所必需的。

安装步骤：

1. 从上游项目或扩展包发布处获取 `police_pack.zip`；本仓库的 IPA 不包含这 2 GB 数据。
2. 把文件保存到 iPhone/iPad 的「文件 App → 我的 iPad/iPhone → GTA6 字幕」目录，
   或者通过电脑的文件共享把文件传入 App 的 Documents 目录。
3. 打开本 App → 轻点屏幕唤出顶栏 → 点右上角齿轮 →「警用电台（可选扩展包）」→
   「导入 police_pack.zip」，在文件选择器里选中压缩包。
4. 也可以把 ZIP 或解压后的 `police` 文件夹放到上述「GTA6 字幕」目录后，
   在「设置 → 诊断」里点「从文件 App → 字幕导入警用包」。
5. 等待导入完成，首次加载需要几秒。

导入后会占用约 2.3 GB 空间，建议预留 2.4 GB 以上，并排除 iCloud 备份。
不需要时可以在设置里删除扩展包，删除后会释放空间并关闭警用电台识别。

---

## 更新与卸载

### 更新

- 使用订阅源的：打开 AltStore / SideStore / Feather，检查源里的新版本并直接更新。
- 手动安装的用户：到 GitHub Releases 下载最新未签名 IPA，再用原来的签名工具重新安装。

更新不会删除你的设置；但删除 App 会同时删除已导入的警用扩展包，需要重新导入。

### 卸载

像普通 App 一样长按图标删除即可。
如果使用免费 Apple ID 签名，证书过期后 App 也会无法打开，需要重新签名安装。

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
