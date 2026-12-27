# 工程结构与验证

使用 Godot 4.6 stable 官方标准版，构建号 89cea1439。渲染方式为 Compatibility。所有项目路径都相对于 project.godot，运行时没有联网请求。

## 入口与职责

| 文件 | 负责的事 |
| --- | --- |
| main.tscn 和 main.gd | 组装镜头、地点、输入和交互。进入地点时由存档事实还原场景。 |
| core/journey.gd | 任务状态、灯的互斥选择和存档。任务物资由阶段派生，确认装配才结算。 |
| core/story.gd | 说话人、交互动词和根据进度返回的对白。台词结束时才结算交谈。 |
| core/sound.gd | 在本地生成提示声、港口三音和泵站雨声。 |
| actors/actor.gd | 地图角色、贴图区域、步长累计、攻击姿势和接触阴影。 |
| actors/sentry.gd | 巡逻、锁定、冲撞、冷却。伤害独立于显示帧率。 |
| world/hangar.gd | 批量构造工业设施、甲板、栏杆、灯光和碰撞范围。移动使用 XZ 平面上的通行规则。 |
| world/props.gd | 图集坐标、色键材质和独立景物。 |
| core/jobs.gd、core/night_shift.gd | 可重复便条、交付、短波、暖炉、蓄水与天气。存档格式 v3。 |
| ui/survey.gd、ui/maps.gd、core/footpath.gd | 共享 3D 世界的区域相机，按当地高度投影的标记和步行路径。 |
| ui/pointer.gd、ui/trim.gd | 面板点击与按键共用命令。边框和标题统一由像素主题绘制。 |
| world/shoal.gd | 旧滤池的鱼与芦湾夜虫，跟随场景更新，打开菜单时暂停。 |
| ui/display.gd | 任务、地点、对话、日志、天气与战斗反馈。 |
| tools/rig.gd | 使用三视图建立关节姿势，按方向投影。离线生成行走和攻击图集。 |

地图由代码生成。按 F5 运行后可以在 Godot 的远程场景树中查看。简化场景使用真实的 3D 网格和正交相机，人物、飞船、面摊与部分景物采用独立的图像平面，远景随相机轻微移动。七号、旧滤池和芦湾以 XZ 平面确定地块，再用各自的台阶高度放置角色和物品。相同 XZ 上暂不叠放两层可走地面。

## 角色动画

assets/model.png 是岑野的正侧背比例参考。assets/pilot_steps.png 每格 104 × 128 像素，八行依次为朝下、右下、右、右上、上、左上、左、左下。每行第一格待机，随后 16 格行走、8 格刀击。行走相位按角色实际走过的距离更新。镜头移动不计入步长。攻击范围由战斗逻辑判定。

更换三视图时需要在 tools/rig.gd 里重新标定贴图区域与关节。需要重建时，在有图形显示设备的环境中执行以下命令。已经提供生成结果，直接试玩不用执行。

```sh
godot --path . --script res://tools/render_rig.gd
godot --headless --path . --import
```

## 复现验证

```sh
godot --headless --path . --import
godot --headless --path . --script res://tests/check.gd
godot --headless --path . --fixed-fps 30 -- --demo --movie --full
godot --path . --resolution 1440x810 --fixed-fps 30 -- --demo
godot --path . --resolution 1280x720 --write-movie tour.avi --fixed-fps 30 -- --demo --movie --full
```

测试模式隔离玩家存档。check.gd 检查任务状态、路径、撤退、读档校验、支线、建造互斥、战斗、落败和重返港口。screens.gd 移动到指定场景和对话，输出 16 张真实视口图像。默认写入用户数据目录的 shots 文件夹，环境变量 BEACON_SHOTS 可覆盖。

movie.gd 给游戏发送移动和交互输入。完整录像从新档走到屋顶结局，包含触发战斗、拾取、确认、返回和来信。固定帧率录制可在软件显卡上慢于实际播放速度。省略 --full 会改录一段约 18 秒的动作片段。

导出前安装匹配 4.6 的官方导出模板，并在根目录创建 build 文件夹。

```sh
godot --headless --path . --export-release Windows build/BeaconSeven.exe
godot --headless --path . --export-release Linux build/BeaconSeven.x86_64
```

## 扩展约定

新增 NPC 时需要稳定编号、立绘及其取样网格、出生点、交互范围和对白。新道具尽量将静态定义放入 Resource，存档仅记录编号与可变数量。存档格式有变更时先写迁移和旧版本测试。新增关卡优先拆出独立的地点脚本，复用现有角色和交互逻辑。

assets/NotoSansSC.otf 为简体中文字体子集。新增台词前可用本机 Noto Sans CJK SC 完整字体替换，或用 FontTools 重新生成子集。

## 0.2.0 补充

core/tracker.gd 和 core/footpath.gd 分别处理跨区路线和区域内寻路。战斗时序在 actors/technique.gd，遭遇在 actors/encounters.gd、hunt.gd、tidekeeper.gd、watch.gd。core/field.gd 管理资源，habitat.gd 存储营地，construction.gd 管理输入。loadout.gd 保存装备和通信，actors/fieldcraft.gd 应用技能。core/accord.gd 管理长夏号与星门公约，save_store.gd 负责写入和备用档恢复。

以 Godot 4.6 在工程根目录执行 godot --headless --import，随后执行 godot --headless --script res://tests/check.gd。将 check 依次换成 controls、night、storage、intake、kit、balance、routes、directions、expansion、tidelens 可复核其他系统。剧情联测通过真实菜单与交互推进，省去走路。独立场景截图使用预设进度。复现序章按键回放使用 godot --headless --fixed-fps 30 --quit-after 3000 -- --demo --movie --full。测试不使用正常玩家档。
