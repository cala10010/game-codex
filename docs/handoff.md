# 在新电脑或新对话继续《灯塔七号》

工程在 [cala10010/game-codex](https://github.com/cala10010/game-codex) 的 `main` 分支。这里保存源代码、素材、设计决定和开发记录。打开本仓库即可接手，不依赖旧对话、云端临时目录或先前安装的编辑器缓存。

## 桌面端第一次打开

1. 用 GitHub Desktop 的 **File → Clone repository → URL**，粘贴 `https://github.com/cala10010/game-codex.git`，选择本地空目录。也可以直接运行下面的 Git 命令。
2. 在 Codex 桌面端打开包含 `project.godot` 和 `AGENTS.md` 的仓库根目录。用云端工作时，选择同一仓库与 `main`。启动一个新对话即可。
3. 用 **Godot 4.6 标准版**导入项目根目录的 `project.godot`，等待资源导入后按 F5。试玩不需要导出模板。Windows 与 Linux 的发布包需另行导出。

```sh
git clone https://github.com/cala10010/game-codex.git
cd game-codex
git status -sb
git log -3 --oneline
```

新对话可直接粘贴下面这段，并在最后一句补充本轮需求。

> 继续开发 cala10010/game-codex 的《星海拓荒 · 灯塔七号》。读取 AGENTS.md、docs/handoff.md 和 docs/design-log.md，核对当前分支、最新提交和未提交改动。以现有 Godot 4.6 工程为基础，保留原有进度和面部版本。完成后跑相关测试，并更新交接记录。本轮需求是……

## 每次换设备

- 离开前，在 GitHub Desktop 检查改动、提交并点 **Push origin**。记录分支和最新提交。只有本机提交、没有推送时，另一台设备看不到改动。
- 回来时，切到相同分支并点 **Fetch origin → Pull origin**。命令行可先 `git status -sb`，工作区干净时使用 `git pull --ff-only`。若出现分叉或本地改动，先保留各自的工作再合并。
- 若使用工作分支，明确写出分支名并推到远端。不要在两个设备上同时改同一分支的同一文件。旧标签可供回看，最新的交接资料在主分支。
- **开发进度和玩家存档分别保存。** 新版的 `journey-night.json` 和 `journey-night.json.bak` 位于本机，见[存档位置](../README.md#存档)。要迁移游戏进度，先关闭游戏，备份目标设备原档，再私下复制这两个文件。不要把个人存档上传到仓库。
- 同一 GitHub 仓库可以在不同客户端中打开。原对话是否可见由对话所在的产品、账号、工作区和客户端控制，Git 不同步聊天记录。

## 当前交接点

- **0.3.12 芦湾过桥**。main 接续 198371d。西街压条、泵站两侧甲板开口和木阶、芦湾桥面校正及岸边石座。过桥脚步触发水纹。详见[木阶](screens/147-steps.png)和[小桥](screens/147-bridge.png)。未改存档。Godot 4.6 导入，check 83、night 62（含双向移动）、water 379、sightlines 66、routes 622 全通过，复拍七处。Linux 导出首航 4765 ticks 完成。Windows 仅校验 PE，未测实体音响与个人存档。

- **0.3.11 屋檐下**。main 接续 3a43f19。三处街区用 39° 俯角，水平轴固定。面摊、芦湾小屋和礼拜堂入口按原图分段起伏，其他门面仍有平面部分。见[街景](screens/146-street.png)与[小屋](screens/146-hut.png)。未动脸部、任务与存档格式。Godot 4.6 导入、check 83、sightlines 66、skywalk 28、chapel 15、orbit 44 全通过。本轮另通过 controls 145、signs 1742、night 55、routes 622。复核 10 张实机图，Linux 导出首航 4765 ticks 完成。Windows 仅验 PE，个人旧档和实体音频未测。

- **0.3.10 正面街景**。main 接续 4d5453d。撤销水平偏转，保留俯视与人物尺寸。world/building.gd 按占地构建墙和坡屋顶，部分建筑仍为贴片。F6 调整远景宽度。Godot 4.6 导入并通过 check 83、sightlines 49、skywalk 28、chapel 15、controls 145、signs 1759、night 55、routes 622。检查泊位、泵站、芦湾、滴水镇实机画面。Linux 导出后首航 4765 帧通过，Windows 仅校验导出格式，未测实体音频与个人存档。见[街景](screens/145-street.png)。

- **0.3.9 归航礼拜堂**。main 接续 2c51027。面摊、飞船和门廊等使用烘焙的细节法线，门廊有立体门柱。西梯东侧蓝门 E 进礼拜堂，点灯、读信、休息，Esc 返回。新增 chapel_lit 和 chapel_reply 可选记忆。Godot 4.6 导入及 check 83、chapel 15、storage 112、controls 145、sightlines 39、skywalk 28、routes 622、signs 1764、orbit 44 全通过。确认法线开关、三个时段、内景与出入实机。Linux 导出首航 4765 帧通过。Windows 只验 PE，实体音频与个人旧档未测。室内为独立布景，读档仍从区域入口开始。见[入口](screens/144-entry.png)和[晨光](screens/144-morning.png)。

- **0.3.8 星光接力**。main 接续 691fc81。泊位和泵站轻微斜视，F6 临时切正面。调整角色比例、光晕、遮挡、桥下支撑。观星后 R 可接引航灯，首次完成记录 star_chime。Godot 4.6 导入与 check 83、skywalk 28、sightlines 39、controls 145、signs 1763、motion 483、orbit 44、storage 112 均通过。检查两张主地图实机画面，Linux 导出包无头跑通首航 4765 帧，Windows 只检查导出格式，未测实体音频和个人存档。保留现有立面素材，其他区域保持正面。见[实机与策划](design-log.md#143--星光接力038)。

- **0.3.7 东梯与星光**。main 接续 1971d48。泊位货运东梯接回观景廊，调整甲板衔接、陈设、镜头、人物边缘和泵站地面。望远镜按 F 观星，新增四个独立日志标记。改装台加入双星铳和回声腕甲，风息原原有巢号保留，末尾追加 den14、den15。Godot 4.6 导入后跑过 check、skywalk、kit、storage、motion、controls、paper、orbit、sightlines、routes、directions、waylights、homecoming、signs、balance、expansion，全部通过。新测试覆盖步行闭环、观星、读档和近战破印。实机见[东梯](screens/142-east.png)、[望远镜](screens/142-stars.png)和[试射](screens/142-fight.png)。Linux 导出包无头跑通高台线 4765 帧。Windows 只检查导出和 PE 格式，未测实体音频和个人旧档。按需求分轮，后续可优先复核远景、战斗反馈和重复装备图标。

- **0.3.6 交班前的留言**。main 接续 021a6a2。返港可按键或点按钮找面摊和值班簿，旧档复用 late_meal。Godot 4.6 导入，check 83、homecoming 23、intake 33、night 55、controls 145、paper 90、storage 112、expansion 434 项通过。tests/homecoming.gd 支持 -- --shots，核对了两条路线的安装、留言和面摊六张实机画面。Linux x64 导出后脚本跑通高台雾灯首航，4765 个物理帧。Windows x64 仅导出并检查格式，未测实机、实体音频和个人存档。按需分轮开发。见[交班留言](screens/141-letter.png)和[面摊](screens/141-supper.png)。

- **0.3.5 观景廊的发条**。main 接续 e71cdff。两件玩具、两条支线和日志收藏相联，旧档沿用 boat 和 rocket。重写开场与渡船、绫和四位委托相关角色的部分对白。调整东侧观景廊陈设、模型前后明暗，扩大前景窗框裁切范围，复拍确认右侧横线消失。Godot 4.6 导入，check 83、paper 90、night 55、controls 145、expansion 434、storage 112、orbit 44、sightlines 37、signs 1766 通过。窗框修订后追加复测 check、paper、sightlines、orbit 和实际出图。Linux 软件渲染，Windows 只验证导出，未测实体声卡。现阶段按用户要求分轮控制额度，收到新任务再继续。详见[实机](screens/140-model.png)和[攻略](guide.md)。

- **0.3.4 试锅的日子**。main 接续 55cb922。两地目标牌使用实际物件的贴图和投影定位，优先避开人物、互动框和战斗提示。测试脚本 tests/signs.gd 支持 -- --shots 与 BEACON_SHOTS。Godot 4.6 导入和 24 组检查全部通过，包括 check 83、signs 1766、directions 954、routes 619、expansion 434。Linux x64 导出版固定步长从新档走过雾灯、返港和交信，共 4559 个物理帧。Windows x64 验证导出及文件格式，未在 Windows 上启动。云端用软件渲染和虚拟音频。查看[背包](screens/138-pack.png)、[西岸](screens/139-west.png)、[绞盘](screens/139-lock.png)。下一步让两件观景廊纪念品回到场景里。

- **随身终端**。main 接续 b10b289。背包、蓝图、交易页现已共用库存和缺料提示，四个装备图标源文件见 tools/bake_kit.gd。保留存档格式。Godot 4.6 导入后通过 check 83、goods 895、controls 145、kitchen 455、kit 124、storage 112、expansion 434 项。Linux 云端查看背包、商店和五位数库存的实机画面，未复测 Windows。下一步处理场景浮标挤在角色身上的情况。

- **阿禾试锅的引路灯**。main 接续 20ef030（v0.3.3 已推送）。core/kitchen.gd 根据包里、罐里和地里已有的材料安排停靠点。夜班便条有自动引导，炉边和营地菜单支持 F 及鼠标找材料。旧档无新增字段。Godot 4.6 导入，check 83、kitchen 455、night 55、controls 145、water 379 项通过。两种做饭方式、取水、沿地图路线走完备料并返港交差均有检查，另看了四张实机画面。未复测 Windows。下面继续打磨背包、制作和买卖。

- **v0.3.3 给七号的回信**。main 从已推送的 0387e97 接续，当前标签 v0.3.3。舷窗进光、楼梯明暗、接触投影和船影共用行星时钟。观景廊的三艘来船可以点名呼叫、等候和回听。只保存最后一次呼叫时间，暂停航迹也暂停。这版还包括芦湾降雨、树蛙、营地和两段回信。
- 用 Godot 4.6 Linux 导入后跑过 check、motion、sentry、controls、storage、night、drizzle、water、waylights、kit、tidelens、balance、options、radio、postcards、orbit、intake、directions、routes、expansion、sightlines 共 21 组，均通过。routes 387313 个采样点，expansion 34 趟行程，orbit 44 项。重看 30 张画面，包括三个过窗镜头。Linux 正式导出包以 --headless --fixed-fps 30 --audio-driver Dummy --quit-after 3200 -- --demo --movie --full 实跑 4559 个物理步，stage 4、roof、won true。Windows 成功导出并核对 PE x64，未实机运行。视频为脚本控制的实机片段，省去中间航行，音频已检查时长和电平，未接真实设备试听。下一批继续解决面摊委托缺料时的来回折返。

- **给小夜的回信**。main 接续已推送的 98aed31。听完芦湾长椅的录音，西岸小屋与暖炉各多一个选项。旧档 shift.recorded、shift.aired 缺省为 0，按位记录两段，已播项必须来自已收项。便条、手动追踪和原录音奖励不受影响。Godot 4.6 Linux 导入，check 83、postcards 69、radio 85、sightlines 37、controls 145 项通过，已复核小屋、暖炉、短波机和面摊七张实机截图。无 Windows 和实际扬声器验证。下一批在导出前复查双地图来回操作及夜间可读性。

- **芦湾营地**。main 接续已推送的 91110d2。共用集水与预报逻辑，首次空壶接不到水可订一次提示，温室和营地有收成预告。B 和设施菜单支持 H、鼠标吃饭和退出，背包满时保留收成。没有改动存档结构。Godot 4.6 Linux 导入、check 83、water 379、night 55、controls 145 项通过。看过营地、空罐、接水、做饭和未熟作物。未测 Windows。接下来串联芦湾与港口的夜班回访。

- **芦湾的雨和蛙声**。main 从 3dc9c93（v0.3.2，已推送）接续。雨花改在地面着色器采样，泵站脚印与蛙跳水滴共用 16 个投影。蛙声属于环境音，避开雷暴，近处停步才能听清。测试用独立数据目录，不增加存档字段。Linux Godot 4.6 导入，check 83、drizzle 18、controls 145、night 55、intake 33、radio 85 项均通过，已看夜雨木桥、滤池、温室与足迹。未在 Windows 和实际扬声器复测。下一轮检查营地热饭、水壶、夜班便条的交互衔接。

- **v0.3.2 栈道交锋**。main 从已推送的 32f995d 接续。actors/motion_light.gd 负责三段近战刀光和世界空间残影，ui/sparks.gd 负责盾牌与击中火花。保留人物、立绘和任务存档。重新烘焙方法见补充策划。版本号与主菜单说明见 project.godot、README.md 和 docs/guide.md。
- Godot 4.6 Linux 导入后通过 check、motion、sentry、controls、storage、night、waylights、kit、tidelens、balance、options、radio、intake、directions、routes、expansion、sightlines。motion 有 483 项，routes 覆盖 387313 个采样点。已看三段挥刀、格挡、冲刺、受击、停机镜头。Linux x86_64 导出包命令行 --demo --movie --full 走到雾灯结局，4559 个物理步，stage 4、won true。Windows x86_64 导出成功，未上 Windows 实机。下一轮优先复查泵站的天气、脚步惊扰和角色回访。

- **栈道巡检机**。main 接续 862f920。actors/sentry.gd 与 actors/lane.gdshader 共用巡检栈道、半径和端点。改用整段检测，普通格挡不截停，精准格挡与同伴代挡能截停。临时重建场景沿用原位置与状态。Godot 4.6 导入，check 83、sentry 31、kit 124、night 55、tidelens 60 项通过。在 Linux 实拍锁定、冲锋、格挡、反击和停机，检查中远镜头下提示与生存栏位置。下一步跟随挥刀帧修正剑光与火花。

- **迟星号终端**。main 从已推送的 v0.3.1（432a8aa）接续。Esc → F4 进入设置，core/preferences.gd 读写 user://settings.cfg，重开与旧存档导入都保留设置。重开写入独立 .restart 后再切换，不能写入时留在原航程。退出会先停掉音频，等待混音器释放录音再关游戏。
- Linux Godot 4.6 已导入，check 83、options 24、controls 145、storage 112、radio 85、night 55、waylights 80 项及 balance 通过。Xvfb 下检查暂停、设置、手册、重开、失败提示。独立目录连续启动两次，验证 Q 退出后读回进度、三个音量和开关，第二次模拟系统关闭窗口。两条路径复测均未再报告 Ogg 资源滞留。Dummy 音频只检查播放状态和音量数值，未实听，Windows 未实测。下一步核对泵站上层栈道的预警宽度与冲撞判定。

- **v0.3.1 · 留给下一班的十秒钟**。从 26781fe 接续。四人交单签名、泊位短波剪辑、芦湾长椅录音、分支回访与一次性奖励见 core/radio_play.gd。shift.stamps 只记录四位委托人的签名，tape 留空或取 supper、rain，listened 只在听完最后一句时写入。v0.3.0 没有逐项记录，保留原交班数和手中便条，从新完成的交付收集签名。重放按 R。旧档读入无需手动迁移。
- Godot 4.6 Linux 下 check、radio、controls、night、storage、intake、directions、waylights、kit、balance、expansion、tidelens、sightlines 与 routes 均通过。新增 radio 85 项，controls 145 项，routes 采样 387313 个位置。取景脚本可运行 `godot --script res://tests/radio.gd -- --shots`，先指定 BEACON_SHOTS 为绝对输出目录。下一步检查暂停菜单、重开和保存异常，完成双平台导出验证。

- **沿路引灯**。main 从 1a633b1 继续。首发两地共用地图 A*，复用地形网格，在跨图和修桥后更新。新增 tests/waylights.gd，80 项通过。check 83、controls 145、directions 954、night 55、intake 33 通过。Linux 实机检查 9 个场景，含临近泄洪时的停步提示。其他 13 区沿用地图路径和目标标记。下一步关注值班簿的回访、旧档导入和支线收束。

- **列表选点**。从 feccde1 接续。地图与日志共用滚动窗口，先点高亮再点确认。连续点靠下条目时不再自动跳行。Linux / Godot 4.6 以 1280×720、1024×768、1600×760 三种窗口注入经窗口缩放的鼠标事件，均选中第 21 个地图点与第 11 项日志。check 83、controls 145、directions 954、night 55 通过。下一步验证跟随路线和出口交互。

- **v0.3.0 后续 · 视线和通行**。main 基于 f90a733，下一轮可直接从最新 main 接手。Godot 4.6 导入后先跑 check，再跑 sightlines、controls、night、directions、routes。此批分别通过 83、37、135、55、954、619 项。Linux 软件渲染检查两地 21 个可站立机位。Windows 真机待测。后续检查选单翻页和导航，勿改角色脸部。

- **v0.3.0 第二批**沿用 main 上 fa9c2b9 的芦湾和泊位。最终版见标签 v0.3.0。[实机记录](night.md)和[接单攻略](guide.md)已补齐。按 V 打开两地实景图。首航交信后，泊位值班簿有四份可重复便条。上层可呼叫三艘过境船。沿用角色脸部方案。
- 交互入口在 main.gd 与 core/jobs.gd，事件从 core/episodes.gd、tidelens.gd、night_shift.gd 汇入。保留原 29 项日志的编号。v3 的 shift.work 为 -1 或 0 到 3，shift.step 为 0 或 1。交付必须读完，对话中断应保留进度。V 地图在 ui/survey.gd 共用当前世界，改地形后要复核投影、通路和遮挡。输入命中区域见 ui/pointer.gd。
- 下一轮先走一次两地短流程。检查画面边缘的遮挡和漏光、不同分辨率的菜单点击、回程居民说过的话与便条状态是否一致。泵站夜间取景可用小屋歇到天黑，再看桥下水光和鱼群。优先处理碰到的具体问题。保留其他 13 区，其他星球继续留作星图档案。完整 NPC 日程、其他区域的实景图及 Windows 真机体验待验证。

- 当前版本 **v0.3.0 芦湾的夜班**，main。继续优先完善七号泊位和泵站。序章经 tests/movie.gd 的 --demo --movie --full 路径用按键跑通，覆盖借扳手、巡检机、打捞、雾灯、回港和旧信。新存档用 journey-night.json，导入早期版本时保留旧文件。
- 重点文件为 world/quay.gd、strand.gd、machinery.gd，core/salvage.gd、night_shift.gd 和 ui/shore.gd。测试新增 tests/night.gd，含中断、物资、浇水过夜、救援、灯位和存档。重新导入后先跑 check，再跑 night、storage、intake、directions、routes、expansion、kit、balance、tidelens。每次改地图都要实测近邻互动，温室门口曾被采集物挡住。
- 上一版本 **v0.2.3 旧滤池的夜班饭盒**，主分支 main。[改造记录](river-plan.md)中区分了实机与概念图。先逐块验收，保留已有角色和任务。下一块优先做滴水镇小范围的码头与修理铺，先测回路、遮挡和居民日常。大河谷不作为近期工程量。
- 泵站见 world/intake.gd，角色闲聊见 core/overheard.gd。正式交谈按 ↑ 回看。新记忆使用 journal.memories，与旧任务标记分开。沿用 0.2.2 的存档路径，回退旧版写档不会保留两条新记忆。
- Godot 4.6 已跑 check、intake、tidelens、storage、kit、balance、directions、expansion、routes，228 条路线通过。用图形环境检查 15 区，含面摊两个分支。近似灯光仍有穿透，部分地面有重复，NPC 暂无完整日程，Linux 导出包用模拟输入跑到序章 stage 4，Windows 未实机验证。
- 上一版本 **v0.2.2 逆流的星光**，主分支 main。新增三处水下观察点、最佳影像相册、伊芙回访、精准格挡潮纹和冲撞提示。玩家可随时按 O → F → E 开始追踪。详见 [攻略](guide.md)。
- 存档首次从 v0.2.1 的 journey.json 系列读取，在 journey-tide.json 系列写入。两版分开存储。已用旧版引擎工程生成带屋顶分支、材料和任务跟踪的存档，用新版 Linux 成品成功导入，核对两份旧文件内容未改变。
- 逻辑入口为 `core/tidelens.gd`，绘制在 `ui/tidelens.gd`，影像保存在 `core/chronicle.gd`。相册根据记录的时间重现当时的构图，未保存位图。后续更改生物轨迹和绘制规则时注意旧照片兼容。
- 归档基线 **v0.2.1**。上一轮完成了建造实物预览、材料余量与供电反馈、受击与冷却反馈、地图定位和路线跟踪。四个里程碑标签依次为 `v0.1.0`、`v0.1.1`、`v0.2.0`、`v0.2.1`。首次在 GitHub 归档时用隐私邮箱替换了旧提交中的个人邮箱，旧离线包的提交 ID 与这里不同。以此仓库为后续起点。
- 读[补充策划](design-log.md)了解实际范围。读[初稿](starfall-gdd-v0.1.md)找原始动机。初稿的六位核心伙伴与当前八名可通信伙伴属于不同阶段。文档归档没有改变玩法。
- 此前的建议是先在弥雨星跑一条完整路线，观察何时缺物资、迷路、敌人前摇不清或建造反馈不足。优先修影响推进的问题，再补伙伴任务回访、生态反馈和战斗节奏。其他六颗行星只留星图，下一颗尚未选定。这些建议可按新需求调整。
- 当前限制包括单一自动存档、区域入口恢复和键鼠操作。区域地图不预判战斗与潮水。导出的 Windows 成品尚未在 Windows 实机验证。

## 从代码定位

| 遇到的问题 | 先读 |
| --- | --- |
| 任务阶段、结局、存档 | `core/journey.gd`、`chronicle.gd`、`accord.gd`、`save_store.gd` |
| 为什么此处不能飞或路线断了 | `core/atlas.gd`、`tracker.gd`、`footpath.gd`、`landmarks.gd` |
| 对话、任务和伙伴支援 | `core/story.gd`、`episodes.gd`、`journal.gd`、`loadout.gd` |
| 冷暖、采集、生产与供电 | `core/field.gd`、`frontier.gd`、`habitat.gd`、`construction.gd` |
| 战斗动作与判定 | `actors/actor.gd`、`technique.gd`、`encounters.gd`、`fieldcraft.gd` |
| 场景、界面、素材制作 | `main.gd`、`world/`、`ui/`、`tools/` 和[美术说明](art.md) |

## 复验

在根目录运行以下命令。若可执行文件不在 PATH 中，将 godot 替换为本机 Godot 4.6 可执行文件路径。

```sh
godot --headless --path . --import
godot --headless --path . --script res://tests/check.gd
```

v0.3.0 验证使用 Godot 4.6 stable (89cea1439)。Linux x86_64 导出包以按键回放在第 4518 个物理帧到达序章 stage 4，雾灯分支。桥梁分支另做了状态和画面复查。Windows x64 只检查了导出文件和压缩包。把第二行的 `check` 换为下表脚本名即可逐组复验。

| 脚本 | 归档时结果 |
| --- | --- |
| check | 83 项基础检查通过 |
| controls | 135 项输入、投影、生态、六次委托往返和读档检查通过 |
| night | 55 项打捞、装灯、生存、雨水与农作物检查通过 |
| intake | 33 项旧滤池、对话及饭盒检查通过 |
| storage | 112 项存档检查通过 |
| kit | 124 项工坊与装备检查通过 |
| routes | 619 项通行检查通过，共采样 387634 个位置 |
| directions | 954 项导航检查通过，覆盖 244 条路径 |
| expansion | 434 项章节检查通过，含 34 次行程、189 页对话。剧情测试跳过步行。 |
| tidelens | 60 项相机与任务检查通过 |
| balance | 两处值守的模拟测试零失败 |

有图形界面时检查真实镜头、遮挡、像素边缘与输入体验。自动测试不能替代 Windows 实机试玩。[更多构建和回放命令](development.md)
