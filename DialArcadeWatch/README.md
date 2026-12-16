# 寸游 Apple Watch 1.2.0

watchOS 10.0 及以上。十款游戏、共享核心、QuickJS、材质和音效均随工程提供。使用 Xcode 打开 `DialArcadeWatch.xcodeproj`，选择 `DialArcadeWatch` scheme 和手表模拟器即可运行。真机运行前，在 Signing & Capabilities 中选择开发团队和自己的 Bundle Identifier。

## 命令行构建

在本目录执行以下命令，生成模拟器 Release 应用。

```sh
xcodebuild -project DialArcadeWatch.xcodeproj \
  -scheme DialArcadeWatch -configuration Release \
  -destination 'generic/platform=watchOS Simulator' \
  -derivedDataPath build/Simulator CODE_SIGNING_ALLOWED=NO build
```

应用位于 `build/Simulator/Build/Products/Release-watchsimulator/DialArcadeWatch.app`。将模拟器启动后安装并打开。

```sh
xcrun simctl install booted build/Simulator/Build/Products/Release-watchsimulator/DialArcadeWatch.app
xcrun simctl launch booted com.dialarcade.watch
```

选择 Xcode 中的目标手表模拟器，使用 Product → Test 可运行原生核心和 UI 流程测试。以下命令在 macOS 上检查引擎在线程迁移后仍能正确处理请求。

```sh
sh Scripts/check-engine-thread.sh
```

预期输出为 `PASS 24 sequential thread changes with pause/resume`。

## 共享核心

`SharedCore` 保留与华为 ArkTS 版相同的规则、物理和绘制逻辑。`Scripts/native-host.js` 提供 watchOS 输入与绘制桥接，`DialArcade/Resources/GameCore.js` 已生成并随源码提供。

修改共享核心或桥接后，可使用 Node.js 与 TypeScript 重新生成资源。脚本会优先使用本机 TypeScript，随后尝试 DevEco Studio 自带的 TypeScript。与华为工程放在同级时默认同步华为源码，单独解压时使用本工程 `SharedCore`。

```sh
node Scripts/sync-core.cjs
```

修改 `project.yml` 后可通过 XcodeGen 重新生成项目。

```sh
xcodegen generate
```

## 操作与验证

详细安装、十款游戏操作和验证范围见随包的《安装与玩法.txt》。棋盘支持慢拖预选、表冠微调、局部放大、确认落子和悔棋。射击支持相对瞄准、持续前进、左下区域移动、换弹和按住拆包。

本版通过 40mm、46mm 模拟器的原生及 UI 流程测试。实表安装、佩戴触感、持续帧率与续航待真机检验。watchOS 触感使用系统提供的模式，三个档位映射到模式与触发间隔。

2048 和 QuickJS 的 MIT 许可分别位于 `DialArcade/Resources/2048-MIT.txt` 和 `Vendor/QuickJS/LICENSE`。素材记录见 `DialArcade/Resources/素材与授权.txt`。
