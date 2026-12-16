# 寸游 · DialArcade

面向 HUAWEI WATCH 5 和 Apple Watch 的十款离线小游戏，提供圆屏界面、表冠操作、物理碰撞、声音与触感反馈。当前版本为 1.2.0。

![华为手表与 Apple Watch 界面](docs/双平台最终界面.png)

## 游戏

绒面台球、碎星巡航、气垫对决、黄铜弹珠、袖珍果岭、木盒 2048、灰港行动、枫木五子棋、翻面黑白棋、珐琅打砖块。

台球、冰球、弹珠、高尔夫和打砖块使用固定时间步长的运动与碰撞计算。《灰港行动》包含第一人称场景、移动碰撞、射线命中、后坐力和守卫行为。棋盘提供慢拖预选、表冠选位、局部放大、确认落子和悔棋。

## 目录

| 路径 | 内容 |
| --- | --- |
| `DialArcade/` | 华为手表 ArkTS 工程 |
| `DialArcadeWatch/` | Apple Watch 原生工程、共享游戏核心和 QuickJS 源码 |
| `preview/index.html` | 图片、声音和游戏逻辑均内嵌的离线网页试玩 |
| `docs/` | 安装与玩法、界面预览 |

## 网页试玩

下载仓库后，用 Chrome 打开 `preview/index.html`。鼠标模拟单指，滚轮模拟表冠，Esc 暂停或返回，方向键可操作 2048。点击顶部「游戏库」选择游戏，再点击「开玩」。

## 华为手表

1. 使用 DevEco Studio 打开 `DialArcade/`。工程使用 HarmonyOS SDK API 23 编译，最低兼容 API 18，设备类型为 `wearable`。
2. 在手表开发者选项中开启 WLAN 调试，让电脑与手表连接同一网络，并在 DevEco Studio 中完成设备连接。
3. 在 Signing Configs 中登录华为开发者账号，为目标手表配置调试签名。
4. 选择 `entry` 和目标手表，运行工程。

## Apple Watch

使用 Xcode 打开 `DialArcadeWatch/DialArcadeWatch.xcodeproj`，选择 `DialArcadeWatch` scheme 和手表模拟器运行。最低部署版本为 watchOS 10.0。真机运行前，在 Signing & Capabilities 中选择开发团队和自己的 Bundle Identifier。

在仓库根目录执行以下命令构建模拟器 Release 应用。

```sh
xcodebuild -project DialArcadeWatch/DialArcadeWatch.xcodeproj \
  -scheme DialArcadeWatch -configuration Release \
  -destination 'generic/platform=watchOS Simulator' \
  -derivedDataPath DialArcadeWatch/build/Simulator \
  CODE_SIGNING_ALLOWED=NO build
```

以下检查验证游戏引擎在线程迁移和暂停恢复后的请求处理。

```sh
sh DialArcadeWatch/Scripts/check-engine-thread.sh
```

预期输出为 `PASS 24 sequential thread changes with pause/resume`。共享核心同步和原生测试说明见 [Apple Watch README](DialArcadeWatch/README.md)。

## 安装包与验证范围

GitHub Releases 提供 1.2.0 的华为 HAP、Apple Watch 模拟器包、Apple Watch 设备构建、两平台源码压缩包和单文件网页试玩。

华为 HAP 为 `debug` 模式的未签名构建，安装前需要签名。Apple Watch 设备包为未签名 Release 构建，真机运行可通过源码工程配置签名。

已完成的验证覆盖华为 466×466 原生圆屏预览、离线浏览器输入，以及 Apple Watch 40mm、46mm 模拟器中的渲染与交互。实表安装、佩戴触感、持续帧率、温度和续航仍待真机检验。详细操作见 [安装与玩法](docs/安装与玩法.txt)。

## 素材与许可

2048 的移植保留 Gabriele Cirulli 的 MIT 许可。Apple Watch 使用的 QuickJS 保留其 MIT 许可。素材来源和生成记录见 [素材与授权](DialArcade/素材与授权.txt)。

- [2048 MIT 许可](DialArcade/entry/src/main/resources/rawfile/licenses/2048-MIT.txt)
- [QuickJS MIT 许可](DialArcadeWatch/Vendor/QuickJS/LICENSE)
