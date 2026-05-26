# Flutter + Android WebView（百度）设计规格

**日期：** 2026-05-26  
**状态：** 已实现  
**目标：** 在空工作区初始化标准 Flutter 工程，主打 Android 打包安装；应用内 WebView 打开 `https://www.baidu.com`，带 AppBar（返回、刷新）。

---

## 1. 背景与目标

### 1.1 背景

工作区 `HelloFlutter` 当前为空目录，无既有代码与 Git 仓库。

### 1.2 目标

- 使用 `flutter create` 生成**官方标准结构**工程
- 可构建 Android 应用并通过 USB **Debug** 安装到真机
- 单页应用：内嵌 WebView 加载百度首页
- AppBar：固定标题、WebView 历史后退、刷新

### 1.3 非目标

- Release 签名 APK / 应用商店发布
- iOS 真机验证与 iOS 专项开发
- 状态管理框架（Riverpod、Bloc、GetX 等）
- 离线缓存、广告拦截、自定义 UA、多 Tab、全屏加载动画、独立错误页
- `flutter_inappwebview` 等重型 WebView 方案

---

## 2. 已确认决策

| 主题 | 决策 |
|------|------|
| 工程结构 | 官方标准结构（方案 2：轻量文件拆分） |
| WebView 插件 | `webview_flutter` |
| UI | AppBar + 全宽 WebView（选项 B） |
| 平台 | 保留 iOS 目录；本次仅 Android 开发与验收 |
| 应用标识 | 项目名 `hello_flutter`，显示名「Hello Flutter」，包名 `com.example.hello_flutter` |
| 安装方式 | Debug（`flutter run` / `flutter install`） |
| 默认 URL | `https://www.baidu.com` |

---

## 3. 方案选型

### 3.1 候选方案

1. **单文件**：全部逻辑在 `main.dart` — 最快，不利于扩展  
2. **轻量拆分（采用）**：`main.dart` + `web_view_page.dart` — 可读、易维护，仍属简单官方结构  
3. **`flutter_inappwebview`** — 功能过剩，依赖更重  

### 3.2 结论

采用 **方案 2 + `webview_flutter`**。

---

## 4. 工程与目录结构

### 4.1 初始化命令

在空工作区根目录执行：

```bash
flutter create hello_flutter --org com.example
```

若需在现有 `HelloFlutter` 目录直接生成，使用：

```bash
flutter create . --project-name hello_flutter --org com.example
```

（实现阶段以实际目录名为准，保证 `pubspec.yaml` 中 `name: hello_flutter`。）

### 4.2 目录与职责

```
hello_flutter/
├── lib/
│   ├── main.dart              # 入口、MaterialApp、主题
│   └── web_view_page.dart     # WebView 页 + AppBar + 导航逻辑
├── android/                   # Android 配置、INTERNET 权限
├── ios/                       # 保留脚手架，本次不开发
├── test/
│   └── widget_test.dart       # 冒烟测试
├── pubspec.yaml
└── README.md                  # 环境与运行说明
```

### 4.3 依赖

- `webview_flutter`：通过 `flutter pub add webview_flutter` 添加当前稳定版
- 不添加其他业务相关第三方包

### 4.4 Android 配置

- `AndroidManifest.xml`：声明 `android.permission.INTERNET`
- `minSdk`：使用 Flutter 模板默认值（满足 `webview_flutter` 要求，通常 ≥ 21）
- 目标 URL 为 HTTPS，**不需要** `android:usesCleartextTraffic`

---

## 5. UI 与 WebView 行为

### 5.1 页面结构

```
Scaffold
├── AppBar
│   ├── leading: 返回
│   ├── title: 「百度」（固定，不跟随 document.title）
│   └── actions: 刷新图标
└── body: WebViewWidget
```

### 5.2 WebViewController

- 在 `WebViewPage` 的 `State` 中创建 `WebViewController`
- `JavaScriptMode.unrestricted`（百度页需要）
- 初始加载：`loadRequest(Uri.parse('https://www.baidu.com'))`
- 配置 `NavigationDelegate` 处理资源错误

### 5.3 返回逻辑

| 触发 | 条件 | 行为 |
|------|------|------|
| AppBar leading | `canGoBack()` | `goBack()` |
| AppBar leading | 无历史 | `SystemNavigator.pop()` |
| Android 系统返回 | 同上 | 与 AppBar 一致（`PopScope`） |

### 5.4 刷新

- AppBar `actions` 刷新按钮 → `controller.reload()`

### 5.5 加载与错误

- 不使用全屏 `CircularProgressIndicator`（未选加载态方案 C）
- `NavigationDelegate.onWebResourceError`：显示简短 `SnackBar`（如「页面加载失败」）
- 允许 WebView 内正常站内跳转，不拦截 URL，不使用外部浏览器

---

## 6. 数据流

```text
main() → MaterialApp → WebViewPage
                          → WebViewController.loadRequest(baidu)
                          → WebViewWidget 渲染
用户点击链接 → WebView 内导航 → canGoBack() 为 true
用户点返回   → goBack()
用户点刷新   → reload()
加载失败     → SnackBar
```

无本地持久化、无后端 API。

---

## 7. 测试与验收

### 7.1 环境

- Flutter SDK 已安装，`flutter doctor` Android 链路与设备无阻塞
- 真机 USB 调试或 Android 模拟器

### 7.2 自动化

| 命令 | 标准 |
|------|------|
| `flutter pub get` | 成功 |
| `flutter analyze` | 无 error |
| `flutter test` | 冒烟测试通过 |

冒烟测试：挂载 `MaterialApp`，断言存在 `WebViewPage` 或 AppBar 标题「百度」；不依赖真实网络加载百度。

### 7.3 真机手动验收

1. `flutter devices` 可见设备  
2. `flutter run` 安装启动  
3. WebView 显示百度首页  
4. AppBar 标题「百度」，有刷新按钮  
5. 站内跳转后，AppBar 返回可后退  
6. 刷新可重载当前页  
7. 系统返回键与 AppBar 返回逻辑一致  

---

## 8. README 要求

根目录 `README.md` 需包含：

- Flutter / Android 环境要求  
- `flutter pub get`  
- 连接设备后 `flutter run`  
- 可选：`flutter doctor` 排错提示  

---

## 9. 风险与假设

- 假设本机可安装 Flutter 且 PATH 可用（实现前需 `flutter doctor`）  
- 百度页面结构与网络策略可能变化，不影响架构，仅影响手动验收观感  
- WebView 在 `flutter test` 中不保证真实渲染网页，故网络相关行为以真机为准  

---

## 10. 后续步骤

实现已完成。真机验收：`flutter devices` → `flutter run`。
