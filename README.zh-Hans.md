[English](README.md) · [Русский](README.ru.md) · **简体中文** · [Español](README.es.md) · [Português](README.pt.md)

<img align="right" width="108" src="Resources/Owl.png" alt="RedEyes">

# RedEyes

在 Codex 处理任务或通过 USB 给安卓手机充电时，让 MacBook 在合盖后也保持唤醒。

**[下载 Apple 芯片版本](https://github.com/cnc-club/RedEyes/releases/latest/download/RedEyes-Mac-arm64.zip)** · [SHA-256](https://github.com/cnc-club/RedEyes/releases/latest/download/SHA256SUMS.txt) · [0BSD](LICENSE)

| 活跃会话 | 充电定时器 |
| :---: | :---: |
| <img src="docs/screenshots/zh-Hans-active.png" width="348" alt="活跃会话"> | <img src="docs/screenshots/zh-Hans-phone.png" width="348" alt="充电定时器"> |

应用截图使用演示数据。

## 使用方法

1. 需要搭载 Apple 芯片（M1 或更新型号）的 MacBook 和 macOS 14 或更高版本。解压 ZIP，将 RedEyes.app 移到“应用程序”。此版本仅在本地签名，未经 Apple 公证。macOS 可能要求确认，也可自行从源码构建。
2. 点击程序坞或菜单栏中的猫头鹰，点击一次**设置**并在 macOS 中授权安装合盖服务。请等到显示**现在可以合上屏幕**后再合盖。
3. 启动本地 Codex 任务。定时任务、空闲标签页、已完成或已中断的任务都不会阻止睡眠。最后一个任务完成且没有充电需求时，RedEyes 会允许 Mac 睡眠。
4. 合盖前通过 USB 连接安卓手机，并在手机上确认充电状态。如果数据线仅支持充电或无法识别设备，请使用**充电定时器**，可设置 30 分钟到 4 小时。识别到手机后，Mac 会保持唤醒直到拔掉手机，即使电量已达 100%。定时器独立运行。RedEyes 无法调节 USB 功率或读取手机电量。
5. 在齿轮菜单中选择语言。默认登录时打开。关闭窗口后应用仍在运行。关闭总开关或按 ⌘Q 退出可解除睡眠限制。其他应用可能仍会阻止睡眠。

## 电源与隐私

请确保 Mac 通风良好，运行时不要放入包中。温度达到临界值，或拔掉电源且电量不高于 10% 时，RedEyes 会允许睡眠。合盖后如果内置屏幕仍然亮着，RedEyes 会请求关闭屏幕。连接外接显示器时，屏幕由 macOS 管理。

应用仅读取本地 Codex 数据库的状态信息、会话锁和 USB 设备描述，不读取聊天内容，不发送网络请求，也无需开启 USB 调试。Codex 的内部格式可能更改。如果状态不可用，请先检查再合盖。

仅辅助服务以管理员身份运行。它临时更改 SleepDisabled，并在连接断开或应用停止响应时恢复设置。重启后服务仍会保留。卸载时请关闭登录启动，在齿轮菜单中选择**移除合盖服务**，退出应用并将其移到废纸篓。

## 构建和测试

安装 Apple 命令行工具后，在项目目录中运行以下命令。

```sh
./build.sh
./test.sh
open RedEyes.app
```

## 许可

[Zero-Clause BSD](LICENSE) · [cnc-club/RedEyes](https://github.com/cnc-club/RedEyes)

如果您分发或修改 RedEyes，欢迎保留原项目链接。这完全出于自愿。
