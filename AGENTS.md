# AGENTS.md（GoldPrice）

跨仓库契约以 `Felix2yu/.github` 为准，尤其是 `docs/code-style.md`、`docs/makefile.md`、
`docs/repo-baseline.md`、`docs/dependabot.md`。本仓由 fork 演化为自研维护的 Swift 菜单栏应用
（登记名 `GoldPrice`，`lang=swift`）；`README.md` 中的上游致谢与来源说明必须保留。

## 项目概览

GoldPrice 是 macOS 12+ 的菜单栏黄金价格监控应用（Swift 5.9，AppKit / Cocoa，零第三方依赖）：
菜单栏实时显示国内金价（京东金融·民生银行积存金）与国际金价（新浪财经·伦敦金 XAU / 纽约金 GC）及涨跌幅，
悬浮窗带 24 小时迷你走势图与日内高低价，历史价格本地持久化。无 Docker 镜像：`docker` 目标按
`NO_DOCKER` 豁免；CI 走 `macos-15` runner（自建 `.github/workflows/ci.yml`），`ci_exempt` 已登记。

## 目录

- `Sources/`：单 target 可执行程序
  - `main.swift`、`App/AppDelegate.swift`：入口与主逻辑
  - `Models/`：价格模型；`Services/`：行情抓取与历史存取；`Views/`、`UI/`：卡片、走势图与悬浮窗
- `Resources/`：应用图标（icns 与 iconset）、截图
- `Info.plist`：应用清单（LSUIElement，无 Dock 图标）
- `build.sh`：用系统 `swiftc` 编出 `GoldPrice.app`（`Info.plist`、图标与 `PkgInfo` 一并拷入）
- `Package.swift`：SwiftPM 清单（macOS 12+；方便编辑器索引；正式打包仍以 `build.sh` 为准）
- `CLAUDE.md`：历史遗留的助手说明，部分路径已过时（提到 `JDGold.app`）；构建事实以 `build.sh` 与 `Makefile` 为准
- `.swift-format` / `.editorconfig` / `.gitattributes`：格式基线，由 `Felix2yu/.github` 分发，**禁止手改**
- `Makefile`：统一命令入口

## 命令

```bash
make build        # ./build.sh，产出 GoldPrice.app
make dev          # 构建后打开 GoldPrice.app
make test         # 校验 GoldPrice.app 内可执行文件与 Info.plist（本仓暂无单元测试）
make lint         # 编译期类型检查（./build.sh）
make lint-strict  # 追加 xcrun swift-format lint -r --strict Sources
make fmt          # xcrun swift-format format -i -r Sources
make clean        # 删除 GoldPrice.app 与 .build
```

- `build.sh` 用 `swiftc -O -target arm64-apple-macos12.0` 直接编译全部 `Sources/*.swift` 并链接 `Cocoa`；
  新增源文件放在 `Sources/` 下即可自动纳入，无需改脚本或工程文件。
- 统一用 `xcrun swift-format`，不要用 `command -v swift-format` 判空。

## Swift 代码约定

- 缩进 4 空格、行宽 120；`NeverForceUnwrap` / `NeverUseForceTry` / `NeverUseImplicitlyUnwrappedOptionals` 已启用。
- UI 在 AppKit 主线程更新；行情请求与历史写入不要在界面回调里同步阻塞。
- 涨跌配色遵循国内习惯：**涨红跌绿**（`README.md` 已写明）；不要改成美股配色。
- 行情接口响应与状态码要容错（网络失败保留上次数据并提示），不要在无数据时显示 0 或崩溃地址。
- 面向用户的文案用自然中文；错误提示不要直接暴露 URLSession 底层错误原文。
- 本地历史/设置不写进仓库；测试与调试不要硬编码个人路径或真实证书。

## 改动后自查

1. `make build`（或直接 `./build.sh`）
2. `make test` 与 `make dev` 目视确认菜单栏、悬浮窗、走势图与快捷键（⌘F / ⌘R / ⌘Q）
3. 新增/修改的 Swift 文件：`xcrun swift-format lint -r --strict Sources` 不应新增告警
4. 在 `~/Git/.github` 下跑 `python3 scripts/check-repo-hygiene.py GoldPrice` 与
   `python3 scripts/check-repo-baseline.py GoldPrice` 保持全绿

## 不要做

- 不要手改 `.swift-format` / `.editorconfig` / `.gitattributes`。
- 不要提交 `GoldPrice.app/`、`.build/`、`*.o`、`*.d`、`docs/` 等产物或本机缓存。
- 不要删除 `README.md` 里对上游客（PiaoyangGuohai1/GoldPrice）的致谢与 MIT 许可说明。
- 不要为了省事写死行情价格或接口返回；不要引入第三方依赖（零依赖是有意设计）。
