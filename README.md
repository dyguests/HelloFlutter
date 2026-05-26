# Hello Flutter

Flutter 示例应用：内嵌 WebView 打开 [百度](https://www.baidu.com)，支持 AppBar 后退、刷新。主打 **Android** Debug 安装到真机。

## 环境要求

- [Flutter SDK](https://docs.flutter.dev/get-started/install)（本项目使用 FVM 时：`fvm use 3.41.7` 或本机 `flutter --version` 可用即可）
- Android SDK（`flutter doctor` 中 Android toolchain 无报错）
- 真机 USB 调试已开启，或 Android 模拟器已运行

检查环境：

```bash
flutter doctor
```

## 首次运行

```bash
flutter pub get
flutter devices    # 确认已连接设备
flutter run        # 编译并安装 Debug 包
```

也可在设备已连接时使用：

```bash
flutter install
```

## 应用说明

| 项 | 值 |
|----|-----|
| 包名 | `com.example.hello_flutter` |
| 显示名 | Hello Flutter |
| 默认 URL | `https://www.baidu.com` |

- **返回**：WebView 有历史则后退，否则退出应用
- **刷新**：重新加载当前页

## 测试

```bash
flutter analyze
flutter test
```

## 排错

- 设备未列出：检查 USB 调试、数据线、运行 `adb devices`
- 依赖失败：确认网络后重试 `flutter pub get`
- WebView 空白：确认手机可访问外网，且已声明 `INTERNET` 权限（已配置）
