---
name: flutter-run-android
description: >-
  Build and run HelloFlutter on a connected Android device via command line
  (FVM Flutter, domestic mirrors, device detection). Use when the user asks to
  install/run on Android phone, flutter run, 打包运行, 装到手机, or debug on device.
---

# HelloFlutter：命令行打包并运行 Android

## 何时用

- 改了 `lib/` 下 Dart，要在真机上看效果
- 用户要「装到手机 / flutter run / 重新打包运行」
- **不要**为纯 Dart 改动去改 `android/`；只有原生配置变更才动 Android 工程

## 执行方式（优先）

在**项目根目录**执行封装脚本（Agent 必须实际运行，不要只贴命令）：

```bash
bash .cursor/skills/flutter-run-android/scripts/run-android.sh
```

指定设备（可选）：

```bash
DEVICE_ID=HQHAEANRWGQWOVEU bash .cursor/skills/flutter-run-android/scripts/run-android.sh
```

只编译安装并启动（不挂 `flutter run` 调试会话）：

```bash
MODE=install bash .cursor/skills/flutter-run-android/scripts/run-android.sh
```

## 脚本做了什么

1. 使用 FVM Flutter：`/Users/dygu/fvm/versions/3.41.7/bin`
2. `ANDROID_HOME`：`/Users/dygu/Library/Android/sdk`
3. 国内 Pub / Flutter 存储镜像（可选加速）
4. `flutter pub get` → `flutter devices` → `flutter run` 到第一台 Android 真机

## 手动等价命令

```bash
export PATH="/Users/dygu/fvm/versions/3.41.7/bin:$PATH"
export ANDROID_HOME="/Users/dygu/Library/Android/sdk"
export PUB_HOSTED_URL="https://pub.flutter-io.cn"
export FLUTTER_STORAGE_BASE_URL="https://storage.flutter-io.cn"
cd <项目根>
flutter pub get
flutter run -d <device_id>
```

## 热更新

已在 `flutter run` 会话中：

- `r` — 热重载（小改 UI）
- `R` — 热重启（改 `initState`、SSL 回调等建议用）
- `q` — 退出

## 仅安装不挂调试

```bash
flutter build apk --debug
flutter install --debug -d <device_id>
```

## 排错

| 现象 | 处理 |
|------|------|
| 无设备 | USB 调试、`adb devices`、换线 |
| Gradle/NDK 慢 | 项目已配阿里云 Maven + 腾讯云 Gradle；NDK 用 `sdkmanager "ndk;28.2.13676358"` |
| `ERR_PROXY_CONNECTION_FAILED` | 关错误代理；Charles 需手机代理 + 证书 |
| SSL / Charles | Debug 下 `web_view_page.dart` 已 `onSslAuthError` → `proceed()` |
| 不要用只打开 `android/` 代替 Flutter Run | 应打开**项目根**或本 skill 脚本 |

## 验证

运行成功后终端出现 `Flutter run key commands`，手机上 App 启动且 WebView 可加载。
