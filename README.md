# 囚徒健身（Convict Conditioning）

一款记录《囚徒健身》第一、二部训练的跨平台健身 App，支持 Android、iOS 与 Windows 桌面。
全部数据保存在设备本地，无需注册账号，离线可用。

## 功能

- **动作库**：第一部六艺共 60 式；第二部另有 9 个专项共 61 式——悬吊八式、
  指尖俯卧撑十式、抓旗八式、扬旗八式、颈桥四式、小腿八阶，以及三诀中的
  桥式、直角式、扭转式各五式。每式都带动作要领、训练指导与初/中/高三级目标。
- **训练记录**：按天记录每个动作的组数与每组次数（倒立撑前几式为计时的秒数），
  支持从今日计划一键带入、手动添加动作、补录往期训练、编辑与删除记录。
- **训练计划**：内置四套模板，按你当前所在式自动解析出每天该练什么。
  - 新血：每周 3 练，六艺全练，适合入门；
  - 好习惯：每周 6 练，推类（俯卧撑、倒立撑、举腿）与拉类（引体、深蹲、桥）交替；
  - 老手：每周 6 练，每天专攻一艺，冲击最高标准；
  - 第二部：每周 3 练，抓握与肩颈、侧链与小腿、关节三诀三组轮换；
  - 自定义：自选每周天数与要练的项目，可混合两部书。
- **进度与进阶**：每个体系可查看完整阶梯、当前所在式、已达成标准与历史最佳；
  训练后若达到当前式的高级标准，会提示是否进阶到下一式。
- **统计**：训练次数、累计组数/次数、连续训练天数、近四周每日组数趋势，以及两部书各自的动作分布。
- **数据备份**：把训练记录、动作进度与训练计划导出为 JSON 文件；换机或误删后选文件
  覆盖式恢复（恢复前会列出备份内容并二次确认）。
- **训练指导**：每式一页完整指导——动作要点、技术解析、初/中/高训练目标与进阶提示；
  两部书全部 121 式都配有同风格的棕色剪影示意图。正文为自主改写的文字，不含原书插图。

## 技术栈

| 项目 | 选择 |
| --- | --- |
| 框架 | Flutter（单代码库编译 Android / iOS / Windows） |
| 状态管理 | Riverpod 3 |
| 本地存储 | sqflite（SQLite） |
| 路由 | go_router（底部导航用 StatefulShellRoute） |
| 图表 | fl_chart |
| 本地偏好 | shared_preferences（皮肤选择） |
| 文件对话框 | file_selector（备份导出/导入） |

## 皮肤

两套皮肤共用同一套设计语言（同源主色 + 同样的圆角与描边规则），只切换明暗：

| 皮肤 | 底色 | 卡片 | 主色 |
| --- | --- | --- | --- |
| 浅色「纸感」 | 牛皮纸暖白 `#F5F0EA` | 纯白 + 暖灰描边 | 铁锈红 `#A8431A` |
| 深色「夜铁」 | 暖黑 `#121011` | 铁灰 `#1B1817` | 亮铁锈橙 `#FF9E6B` |

默认跟随系统，也可以在首页右上角点皮肤图标，在外观面板里固定为其中一套；
选择记录在本地（`shared_preferences`），下次启动沿用。

颜色集中在 `lib/core/theme.dart` 的 `_Tokens` 中，页面层一律使用 `ColorScheme` 语义色，
新增页面无需判断明暗。皮肤偏好由 `lib/providers/theme_provider.dart` 管理。

## 目录结构

```
lib/
  core/          主题、路由、日期工具
  data/
    backup/      备份格式（JSON 编解码）与导出恢复、文件读写
    db/          SQLite 打开与建表
    models/      书目、训练体系、式、训练记录、训练计划等模型
    repositories/ 训练记录 / 进度 / 计划的读写
    seed/        第一部 60 式与第二部 61 式的动作库、指导与标准数据
  domain/        计划生成、进阶判定、统计计算（纯逻辑，可单测）
  providers/     Riverpod 状态（含皮肤偏好）
  features/      各页面：今日、记录、计划、动作库、统计、训练录入
  widgets/       通用组件（含皮肤选择面板）
test/
  domain_test.dart          动作库、进阶判定、统计与计划生成的单元测试
  repository_test.dart      数据库读写（用 sqflite ffi 跑在内存里）
  theme_provider_test.dart  皮肤偏好的读取、切换与持久化
  backup_test.dart          备份的导出、覆盖恢复与格式校验
  backup_files_test.dart    备份文件的保存 / 选取 / BOM 处理
  backup_flow_test.dart     备份页面的渲染与按钮行为
tool/
  app_icon/      应用图标母版与出图脚本（见「应用图标」一节）
```

## 运行

```bash
flutter pub get
flutter run                  # 连接设备或模拟器
flutter test                 # 运行单元测试
flutter run -d windows           # Windows 桌面（调试）
flutter build windows --release  # Windows 桌面发布包
flutter build apk --release      # Android 发布包
flutter build ios --release      # iOS（需在 macOS + Xcode 上执行）
```

### 在 Android 上运行（Windows）

Gradle 需要 **JDK 17+**；本机 `JAVA_HOME` 默认指向 Java 8，直接构建会在起步阶段失败（`Dependency requires at least JVM runtime version 11`）。把 Flutter 用的 JDK 指到本机的 JDK 17（只需设置一次）：

```powershell
flutter config --jdk-dir="E:\dev\ms-17.0.18"
```

也可以只在当前会话里临时覆盖：

```powershell
$env:JAVA_HOME = 'E:\dev\ms-17.0.18'
```

> JDK 必须是**完整版**（带 `jlink.exe`）。IDEA 自带的 `jbr` 等裁剪版会报 `jlink executable ... does not exist`；Java 26 则超出 Gradle 8.14 的支持范围。

启动模拟器并运行：

```powershell
flutter emulators                    # 列出本机模拟器
flutter emulators --launch pixel36   # 本机模拟器 id，已在运行可跳过
flutter devices                      # 确认设备已连接，如 emulator-5554
flutter run -d emulator-5554         # 运行，支持热重载
```

不用 `flutter run`、直接把 debug 包装到模拟器：

```powershell
flutter build apk --debug
adb -s emulator-5554 install -r build\app\outputs\flutter-apk\app-debug.apk
adb -s emulator-5554 shell am start -n com.ngy.ngy_zhuntifa_counter/.MainActivity
```

打包：

```bash
flutter build apk --release          # Android
flutter build appbundle --release    # Android（上架 Google Play）
flutter build ios --release          # iOS，需要在 macOS 上执行
```

> iOS 首次构建时 Flutter 会自动生成 `ios/Podfile` 并执行 `pod install`。

## 应用图标

图标是「鎏金徽章」：深墨底上一枚金色徽章——外圈细金环、内圈一圈念珠（其中六颗稍大，
暗合「六艺」），正中是金色「囚」。全部矢量式绘制：字形按实际墨迹居中缩放，比例不受
字体自带留白影响；所有平台尺寸都从同一张 1024 母版缩放，不放大小图、也不带水印。

```bash
python tool/app_icon/make_icon.py                   # 鎏金徽章（默认）
python tool/app_icon/make_icon.py --style flat       # 另一路配色：--variant rust / night
python tool/app_icon/make_icon.py --from 设计稿.png   # 用外部母版（正方形，建议 1024）
python tool/app_icon/make_icon.py --check            # 只校验三端图标
```

需要 Pillow（`pip install pillow`）。Android 侧同时生成自适应图标
（`mipmap-anydpi-v26` + 前景层 + 底色），徽章缩到 72/108 安全区，圆形裁切下不顶边。

## 发布

推 `v*` 标签即触发 GitHub Actions 自动构建 Android APK，并挂到 Releases 页供下载：

```bash
git tag v1.0.0
git push origin v1.0.0
```

标签触发的 versionName 取标签号（`v1.2.3` → `1.2.3`），versionCode 取工作流运行序号；
也可以在 Actions 页手动运行「发布构建」，手动运行只在当次运行的 Artifacts 里留存产物。
工作流见 `.github/workflows/release.yml`。

### 正式签名

release 包用正式 keystore 签名（为将来上架做准备）。签名参数从 `android/key.properties`
读取（该文件不入库）：本地构建时它指向仓库外的 keystore，CI 上由 Secrets 还原：

| Secret | 内容 |
| --- | --- |
| `KEYSTORE_BASE64` | keystore 文件的 base64 |
| `KEYSTORE_PASSWORD` | keystore 密码（store 与 key 同用） |
| `KEY_ALIAS` | 密钥别名 |

没有 `android/key.properties` 时构建会退回 debug 签名。keystore 与密码请离线备份，
丢失后无法对同一个包继续更新。

## 数据说明

- 各级标准（组 × 次数）参考《囚徒健身》与《囚徒健身2》给出的晋级标准，用于给出训练目标；
  实际训练量因人而异，训练录入时每一组的次数都可以按实际完成情况调整。
- 第一部动作标准在 `lib/data/seed/big_six_seed.dart`，第二部在
  `lib/data/seed/cc2_seed.dart`。
- 第二部多数体系原书只给「初级 / 升级」两档，中级档按两档之间补出过渡参考，
  不改变原书的晋级门槛。
- 数据库文件为本地 `convict_conditioning.db`（Windows 位于 `%APPDATA%\<厂商>\<应用名>\`），
  卸载应用会一并删除，**换机或卸载前请先在首页右上角「数据备份」里导出**。
- 备份文件为 UTF-8 的 JSON，格式与版本号集中在 `lib/data/backup/backup_data.dart`；
  导入是覆盖式的（先清空再写入，同一事务），不会与现有数据合并。

## 后续可扩展

- 每式自定义标准（覆盖内置参考值）
- 训练提醒通知
- 备份的合并导入、CSV 导出
- 自动定时备份到指定目录
- 动作示意图与视频
- 账号与云同步
