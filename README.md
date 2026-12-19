# Linkee Studio

[English](#english) · [简体中文](#简体中文) · [Original Objective-C app](https://github.com/liamxujia/linkee-studio/tree/v1.0.0)

## English

Linkee Studio is an open-source iPhone app for solo live streamers. Preview a portrait shot, switch cameras, mute the microphone and broadcast to your own RTMP or RTMPS destination.

**2.0 developer preview.** The first build uses the iPhone camera at 720 × 1280 with a 30 fps target. DJI Osmo Pocket 3 input, switching between devices and automatic failover are planned. This build has no DJI integration.

### Run on iPhone

1. Open [LinkeeStudio.xcodeproj](LinkeeStudio.xcodeproj) in Xcode 26 or later. Swift Package Manager resolves [HaishinKit](https://github.com/HaishinKit/HaishinKit.swift).
2. Select the LinkeeStudio target, choose your signing team and use a unique bundle identifier. Run on an iPhone with iOS 17 or later.
3. Tap **Enable preview** and allow camera and microphone access. Preview stays on the device.
4. Open **Set stream destination**. Enter the server URL (for example, `rtmps://example.com/live`) and paste the stream key into the separate field. Use a test destination that you control.
5. Tap **Go live** and check the receiving end. Tap **End stream** to stop. Moving the app to the background also stops capture and streaming.

Use RTMPS on public networks. Plain RTMP sends the stream key and media in clear text. The app keeps your destination in memory for the current session. Use **Clear destination** to remove it.

## 简体中文

Linkee Studio 是为单人直播设计的开源 iPhone 应用。可以竖屏预览、切换前后摄像头、静音麦克风，并向自选的 RTMP 或 RTMPS 地址推流。

**2.0 开发预览版**使用 iPhone 摄像头，目标画面为 720 × 1280、30 帧每秒。Pocket 3 无线接入、双机位切换和断流时自动切换到手机仍在计划中。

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
