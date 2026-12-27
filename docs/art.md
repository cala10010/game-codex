# 美术参考与资源说明

## 本轮制作方法

三视图、人物立绘、天空图、泊位和打捞物图集采用为本作生成的原创美术。游戏内使用 Godot 生成的独立人物帧和实时几何、光照材质、镜头、粒子效果。v0.2.3 起使用原创生成的 assets/terrain.png 四种材质，旧 tools/pixel.py 只用于复现原版甲板。详见[场景重构记录](river-plan.md)。游戏包含原创生成的钢琴、雨季配乐、厨房与水泵环境声，脚步与交互音效使用合成波形。0.3.0 的夜班、灯具、芦湾和桥梁图集，以及两地的地面纹理为本作生成。概念封面只用于策划案。

正常镜头下主角约为画面高度的九分之一。先按剪影检查头、手、脚的间距，再对齐帧内眉眼位置。脚掌落地时按世界位移推进步幅，摆动腿随膝关节抬起。对话另取较大的肖像，固定取样网格，避免五官与头发出现两种颗粒。武器光弧独立绘制。

## 对照的游戏画面

下表链接均指向开发商在 Steam 的公开商店演示。仅作画面研究。本工程不分发这些游戏的角色、场景、音乐或宣传截图。

| 参考 | 观察与应用 |
| --- | --- |
| [Dusk City](https://store.steampowered.com/app/2973120/) | 对话肖像的面部层次、外套的暗轮廓。关键光源落在人物旁边，行动时可见完整步幅。 |
| [八方旅人Ⅱ](https://store.steampowered.com/app/1971650/) | 以主角脚下为清晰区，前后层次和灯光色温区分远近。 |
| [雨世界](https://store.steampowered.com/app/312520/) | 大量垂直构件、管道和桥梁，植物沿旧结构生长。 |
| [REPLACED](https://store.steampowered.com/app/1663850/) | 工业设施的磨损与灯箱边缘，冷暗雨景里保留局部暖色。 |
| [星之海](https://store.steampowered.com/app/1244090/) | 小体量角色的重心和战斗预备姿势。 |
| [风来之国](https://store.steampowered.com/app/977880/) | 街边日用品与小像素角色的轮廓区分。 |
| [纪元 变异](https://store.steampowered.com/app/1368030/) | 照明沿道路方向延伸，脚下保留轻微反射。 |
| [星之海洋 第二个故事 R](https://store.steampowered.com/app/2238900/) | 像素人物在立体舞台中的占比，战斗特效的可见范围。 |

## 工具与授权

Godot 4.6 负责渲染和图集生成，GDToolkit 负责整理 GDScript 格式，FFmpeg 负责录像编码。普通用户只需要解压试玩包。Godot 授权、运行时第三方声明和 Noto 字体声明随包提供。

## 试玩版 v0.1.1 的检查方法

在夜班泊位按两次 C 进入近景。主角、绫和后排的居民应有清晰的像素边缘。用 F3 开关景深，检查远景亮点和前景货箱的变化。亮灯的辉光独立保留。按 F2 可以隐藏任务栏。

地图居民的眼睛位置记录在 actors/actor.gd 的 IRIS 表里，坐标使用原始图集的像素。更换素材时，先确定两个瞳孔的中心，再看最近镜头下是否对齐。actors/pixel.gdshader 把眼睛、衣料和单格描边放在同一采样网格上。ui/portrait.gdshader 单独控制对话立绘的网格。主角的动作图集由 tools/rig.gd 生成，修改居民坐标不会改变主角的动作帧。

## 0.2.0 补充

本版增加了原创植被与设施图集 uplands、solstice，远景 ring，居民 voyagers，装备 modules。素材通过图像生成辅助制作，使用工程中的图集区域与着色器显示。角色动作、怪物骨架轨迹和帧序在 tools 目录，运行时由 actors 目录调度。游戏风格参考未直接作为游戏素材使用。开发参考 Godot 官方示例 https://github.com/godotengine/godot-demo-projects 和官方文档 https://docs.godotengine.org/en/4.6/tutorials/io/saving_games.html 。

## 0.3.0 的文字与界面

标题、键帽和部分短标签采用 [TakWolf / Fusion Pixel Font 缝合像素字体](https://github.com/TakWolf/fusion-pixel-font/releases/tag/2026.11.10) 的 12 像素简体中文比例字宽 TTF 版本。保留原字体数据，授权和来源字体声明见 [licenses/FusionPixel](../licenses/FusionPixel)。长段对话与说明继续使用 Noto Sans CJK SC 子集。窗口、地图、背包与支线卡共用深色底、黄铜角钉、浅色键帽和青色状态提示。地图底图取自 Godot 的第二台正交相机，素材图标与场景道具共用图集。
