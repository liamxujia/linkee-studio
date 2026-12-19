# Linkee Studio

**One Creator. Multiple Cameras. One Studio.**

[English](#english) · [简体中文](#简体中文) · [Original Objective-C app](https://github.com/liamxujia/linkee-studio/tree/v1.0.0)

## English

Linkee Studio is an open-source mobile live production studio for solo creators. Our goal is to let one person run a multicamera livestream from an iPhone, wherever they go.

**The 2.0 developer preview supports only the iPhone's built-in cameras.** Preview a portrait shot, switch between the front and rear cameras, mute the microphone and stream to an RTMP or RTMPS destination. The target is 720 × 1280 at 30 fps.

### An iPhone and one external camera (planned)

Show a street market with a pocket gimbal camera or mount an action camera above a workbench for a close-up. Tap to switch to the iPhone's front camera when you want to answer a viewer's question.

We plan to test the **DJI Osmo Pocket 3** first, then verify other models across brands. The aim is to make the same controls work with any supported camera.

- **Connect the camera.** Linkee Studio sets up both shots without asking you to build scenes or enter a local RTMP address.
- **Rehearse before going live.** Choose a backup shot and simulate a camera disconnect in the local preview. Check what viewers would see and which microphone they would hear.
- **Switch with one hand.** See the live shot, active microphone and connection status on one screen.
- **Stay on air if the camera disconnects.** Switch automatically to the backup shot. When the camera reconnects, preview it and decide when to cut back.

The backup shot can keep you on air only while your iPhone stays connected to the streaming platform.

### Run on iPhone

1. Open [LinkeeStudio.xcodeproj](LinkeeStudio.xcodeproj) in Xcode 26 or later. Swift Package Manager resolves [HaishinKit](https://github.com/HaishinKit/HaishinKit.swift).
2. Select the LinkeeStudio target, choose your signing team and use a unique bundle identifier. Run on an iPhone with iOS 17 or later.
3. Tap **Enable preview** and allow camera and microphone access. Preview stays on the device.
4. Open **Set stream destination**. Enter the server URL (for example, `rtmps://example.com/live`) and paste the stream key into the separate field. Use a test destination that you control.
5. Tap **Go live** and check the receiving end. Tap **End stream** to stop. Moving the app to the background also stops capture and streaming.

Use RTMPS on public networks. Plain RTMP sends the stream key and media in clear text. The app keeps your destination in memory for the current session. Use **Clear destination** to remove it.

## 简体中文

**一个人，多个机位，一个导播台。**

Linkee Studio 是一款面向个人创作者的开源移动导播台。我们的目标是让一个人用一部 iPhone，随时随地完成多机位直播。

**2.0 开发预览版目前仅支持 iPhone 内置摄像头。** 可以竖屏预览、切换前后摄像头、静音麦克风，并向自选的 RTMP 或 RTMPS 地址推流。目标画面为 720 × 1280、每秒 30 帧。

### 一部 iPhone 搭配一台外接相机（规划中）

逛市集时，用口袋云台相机拍沿途的摊位。做手工时，把运动相机架在工作台上方，俯拍操作细节。想露脸回答观众的问题，点一下就能切到 iPhone 前置摄像头。

我们计划先用 **DJI Osmo Pocket 3** 做真机验证，再逐款测试其他品牌和型号。目标是让你换了相机，依然能用熟悉的方式开播和切换机位。

- **连接相机后**，Linkee Studio 自动设置两个机位，省去手动创建场景和填写本地 RTMP 地址的步骤。
- **开播前**，选好备用机位，在本地预览里模拟一次相机掉线，确认届时观众会看到什么画面、听到哪支麦克风的声音。
- **直播中**，单手切换机位，在同一个界面上查看当前播出的画面、正在使用的麦克风和连接状态。
- **相机掉线时**，自动切到备用机位。相机恢复后，先预览画面，再由你决定何时切回。

要在相机掉线时继续直播，iPhone 仍需与直播平台保持连接。

### 真机运行

1. 使用 Xcode 26 或更高版本打开 [LinkeeStudio.xcodeproj](LinkeeStudio.xcodeproj)，等待 Swift Package Manager 解析依赖。
2. 在 LinkeeStudio 的签名设置中选择开发团队，设置唯一的 Bundle ID，运行到 iOS 17 或更高版本的 iPhone。
3. 点击 **Enable preview** 并允许访问相机和麦克风。预览画面仅在本机显示。
4. 点击 **Set stream destination**，分别填写推流服务器地址和推流密钥。第一次测试建议使用自己控制的测试直播间。
5. 点击 **Go live**，在接收端确认声音和画面。点击 **End stream** 或将应用切到后台即可停止推流。

公网推流请使用 RTMPS。普通 RTMP 会明文传输密钥和音视频。推流设置仅保存在当前会话的内存中，可通过 **Clear destination** 清除。

## Legacy

The original iOS live-streaming demo is preserved on [master](https://github.com/liamxujia/linkee-studio/tree/master) and tagged [v1.0.0](https://github.com/liamxujia/linkee-studio/tree/v1.0.0). Its external services and manual dependencies are obsolete.

[MIT License](LICENSE)
