# 新新魔塔2 · 主塔、魔塔、侧塔、密室、城外、皇宫与白银挑战

本地单机试玩工程采用 Ludork MOTA C++ Source 模板。用 Ludork 编辑器打开 [Main.proj](Main.proj) 并运行当前源码。[试玩说明与验证记录](Review/README.md) 包含存档位置、路线和蓝图性能测试。

## 操作

| 功能 | 键鼠 | 手柄 |
| --- | --- | --- |
| 移动与选择 | 方向键、点击地图 | 十字键或左摇杆 |
| 确认、继续对白 | Enter、空格、点击 | A |
| 菜单、返回 | Esc、右键、点击头像 | 菜单键、B |
| 存档、读档 | `[`、`]` | 从菜单进入 |
| 快速存档、快速读档 | `{`、`}`（Shift 加方括号） | — |
| 查看指令 | L 或点击 Press L | 视图键 |
| 切换音乐 | S | 从设置进入 |
| 查看成就、剑技、防御术 | P、W、H | 从菜单进入 |
| 心镜、传送器、随意门、快捷商店 | D、F、T、V | X、Y、RB、LB |
| 背包、道具袋 | I、B | 菜单内的背包、按下左摇杆 |
| 会心、剑技、防御术、深呼吸、撤退 | C、Z、X、V、Q | X、Y、LB、RB、B |

Debug 客户端在普通或特殊战斗中按一次 Space 即可保持 10 倍速。再次按下不会切换速度。胜利、战败、撤退或离开战斗会恢复先前速度。特殊战斗仍可用 2 或 Enter 操作中间按键。此功能只看客户端构建配置，与实时调试开关无关。

地图点击和轻触默认按路线行走。在 [Gameplay 配置](Data/Configs/Gameplay.json) 中将 `instantClickMove` 的 `value` 设为 `true` 后，一次点击或轻触即可沿可达路线瞬移。

鼠标和触摸都可直接选择标题选项。点击地图左上角的勇者头像打开菜单，点击右下角的 Press L 查看当前设备的操作说明。指令表下方可直接选择心镜、楼层传送器、快捷商店和随意门。战斗中可点右侧技能图标或左下角的撤退。

按 F 选择楼层，再选择走过的[楼梯点位](Review/Images/StairPoints.png)。同层的不同楼梯可分别选择，往返同一座楼梯不会重复记点。自动记录的楼梯、回程法阵和[随意门揭开的暗道](Review/Images/HiddenPortal.png)统一按点位编号显示。

**从背包使用道具**。点击左上角勇者头像，打开「物品道具」，也可以在地图上按 I。触摸时先选中道具，再轻触一次确认。随意门排在常用道具的最前面，使用前先面向目标墙。选择冒险袋、能量转换器或技能书会打开相应窗口，技能书直接定位到对应技能。

普通存档和快速存档成功后会显示短消息。确认后继续游戏。随意门数量在商店和使用确认框中显示。

先选中手册中的怪物再确认，即可查看详情。黄金色羽根需要在第 5 层修复。随意门只作用于勇士正前方一格。确认拆墙消耗一件随意门，露出黄门时才需要另外用黄钥匙开门。第 12 层可取得镜膜盾，第 23 层的另一条路线可取得结晶盾。装备后战斗中按 X 或 LB 使用。公主加入后，顶层老人识别能量转换器，按 G、手柄右摇杆或点击公主头像打开。标题的「白银之间」直接开始独立挑战。

战斗胜利后，金币和经验栏显示 0.3 秒，随后自动结算并返回地图。撤退会保留战前的 HP、状态、气息格和充能进度，也不会提交战斗期间的成就。同一局内每种地图道具仅在首次拾取时弹窗。重复拾取仍会播放音效并应用道具效果。

成就解锁沿用原作的入场、展示、淡出节奏和两段音效。战斗、对白及其他窗口关闭后，待播成就依次显示。[查看动画](Review/Images/Achievement.mp4)

第 25 层的暗黑魔法师和返回第 1 层后出现的格勒第都能封锁传送器与快捷商店。击败对应首领后，两项功能同时恢复。

### 踩格事件

入塔对白、红史莱姆密道、魔神登场、妖精之泉、锻造魔法阵、宝石锄头拾取和恶龙变身都和熔岩一样使用 `onOverlap`。勇者按正常步速走到目标格后，由蓝图的 `MeetPlayer` 检查触发者，再执行剧情条件。没有对应道具时可正常通过，之后带着道具重新进入即可触发。[查看锻造、拾取与恶龙变身](Review/Images/Arrival.mp4)

### 熔岩与脸书

走到熔岩格后，勇者失去 50 体力。持有永恒冰结晶时只损失 10 体力，并清除该格熔岩。中毒时按通常规则另扣 5 点。普通地板和熔岩的步速相同。

主塔 3 层初见脸书时先对话。再次交谈，可选择「前往盐铁桶子的空间」。网页版会在浏览器新标签页打开 [B 站个人空间](https://space.bilibili.com/8183775)，游戏保留在原标签页。支持内嵌网页的客户端仍在游戏内打开。没有自订分享框和 Facebook 账号栏。

魔塔 25 层救助中心提供三次救助，每次增加 1,000 体力。打开请求获接受时结算，后续网页加载结果不影响奖励。取消或浏览器拦截弹窗都不消耗次数。若弹窗被拦截，可允许游戏站点打开弹窗后再次交谈。

### 随意门和隐藏内容

在编辑器里关闭 `default` 层可检查 `floor` 层的黄门、传送阵和道具。比如[密室 15](Data/Maps/X15.json)的 (10, 2)，上层是可移除的墙，下层是锄头。墙体蓝图统一继承 `BP_PortableWall`。操作时通过 Ludork 的 `GetPlayerFrontPosition` 和碰撞查询选取当前朝向的最上层墙，确认时复查，仅记录墙的销毁。密室 14 的泉水事件由[蓝图](Data/Blueprints/XX2/Events/BP_Fountain.json)查找并替换水墙，`springFrozen` 控制冰墙和结晶显隐。

[星空墙](Data/AutoTiles/XX2Stars.json)和[水墙](Data/AutoTiles/XX2Water.json)用解包的两帧图案。岩浆墙复用 MOTA 的 [lava](Data/AutoTiles/lava.json) 和四帧纹理，本项目将倒影材质留空。三种墙都由引擎同步播放并阻挡通行。战斗窗口的 `EnemyArt` 使用 `CharacterView` 播放敌人的角色纹理。[查看实机演示](Review/Images/Walls.mp4)

## 从主塔进入魔塔

第 25 层击败暗黑魔法师后会出现下楼梯。穿过熔岩救出公主，返回第 1 层击败魔王，再到第 25 层找老人。老人让路后打开守卫门，抵达通往魔塔的魔法阵。踏上魔法阵后到达魔塔第 25 层。原地离开再走回来可返回主塔。

主塔入口的史莱姆若被击败，魔塔第 25 层的红色史莱姆就不会出现。放过它时可以在魔塔左上角与它交谈一次。对话后左上方打开密道，通往密室 15。

## 侧塔与密室

从魔塔 12 层右上角进入侧塔。三件神器分布在侧塔 10 层的三个角落，要走不同的楼梯路线。集齐后，HUD 下方会亮起三枚印记。白银系战斗按 1、2、3 或方向键左、下、右操作。鼠标、触摸可以直接选轨道或点击图案，手柄可以用方向键和 A。Q 或返回键可撤退。

八种特殊战斗都先进入普通战斗窗口。勇者先挥剑，通常无法击穿 9999 点防御。攻击动画结束、轮到怪物时才展开对应的小游戏。未破防不会消耗怪物体力，开场即可撤退。

挑战白银史莱姆时，按顺序接齐四段剑身，进入光柱后按 2 发射。挑战黄金史莱姆时，等金边浅蓝色外框缩到与内框接近再按对应数字。两种战斗每次命中扣 1 HP，拿到强剑之首饰后一次命中即可击败敌人。[查看拼剑和方框判定演示](Review/Images/SlimeTrials.mp4)

[白银史莱姆王和黄金史莱姆王演示](Review/Images/SlimeKings.mp4)中，白银王的波形展开到约三成时，对应印记开始发光。及时按下印记即可反击。黄金王显示五颗大球，下面的小点表示待补位的球。从最左端开始按图案输入。输错会受伤，超时会重置这一组。两位王均有 7 点体力。

密室 1～4、5～6、8～13、16～17 组成四张 Ludork 复合地图，游戏里统一显示为「密室」。原作中相对边界上互通的出口可以直接走过。每条通道都有一处白色碎石，踩上去会闪过一道浅金色光圈，碎石变黄。每份存档只在首次激活时弹出说明。

修好黄金色羽根后，按 F 可传送到当前复合地图里已激活的通道，按 V 可打开快捷商店。当前小房间有邪眼时仍可激活传送点，清除该房间所有邪眼后才能使用 F 和 V。独立密室继续显示编号并禁用这两项功能。详见[密室传送点](Review/README.md#密室传送点)。

魔塔第 23 层的妖精会给冒险袋。拿到之前，拾取草药精华和高级草药精华会立即使用。拿到之后，拾取时会放进背包。按 I 可直接给勇者用药，按 B 或点击 [Press L 下方的空白处](Review/Images/TrinityHUD.png)可选择勇者或公主，两处共用同一份库存。

邪眼和魔神会同时封锁 F 和 V。清除这一层全部邪眼或击败魔神后解锁。魔塔第 1 层击败魔神后会出现回程楼梯和风之翼。

## 从魔塔离开，返回皇宫

击败魔塔 1 层的魔神‧些多后拾取风之翼，沿新楼梯和传送阵回到主塔 25 层，找识别老人。再回主塔 1 层，第一次交谈听他说明，准备好后再次交谈确认离塔。少于 4 个随意门或 3 把蓝钥匙时会出现补给提醒。两样都没有也能确认起飞，飞行不会消耗这些道具。

飞抵城外后无法回到两座塔，塔内的快捷商店记录也会清空。林道西口通商铺，下方通皇宫。在城外和皇宫新访问的商店会重新记入列表，进入皇宫后可用 V 打开。城外金币商店沿用魔塔的涨价进度。皇宫地下的盗贼按每把 10、50、200 金币回收黄、蓝、红钥匙。

[皇宫主区](Data/Maps/Palace1/_world.json)由 10 间原图组成，[水墙分隔的地下区](Data/Maps/Palace5/_world.json)由 4 间组成。[查看皇宫全图](Review/Images/PalaceWorlds.png)。主区的 9 条通道和地下区的 3 条通道各有一处白色碎石，踩过变黄。按 F 只能传送到当前区域的已激活点位。主区保留城外点位，地下区只列出本区的通道和楼梯。当前房间有邪眼时仍可激活点位，清除后才能使用羽根和快捷商店。

两组楼梯连接主区和地下区，主区的落穴能直达地下。第 14 间通往[决战厅](Data/Maps/P15.json)的入口为单向通行，进去之前请先做好准备。

拾取亡灵之火补充一颗气息，已有五颗时补满充能条。柏奇依次使用镜膜盾、结晶盾、反射盾，反射盾将本次伤害的四分之一反弹给勇者，结果四舍五入。决战厅两名守卫分别守着两侧的奖励，击败两人后可以打开中央门挑战古顿。片尾可点击 SKIP 或用确认、返回键跳过，结束后回到标题。

### 白银之穴与白银之间

- **白银之穴** · 在皇宫第 8 间右上角与白银史莱姆交谈。听完介绍，再次交谈后在[向导菜单](Review/Images/SilverCaveMenu.png)选「进去！」。需要三相之力，建议先存档。连续通过 15 层，在奖励室领取幻之史莱姆虹币。走到传送阵前恢复入洞时的体力，回到皇宫后不能再次挑战。
- **白银之间** · 标题第四项开启独立游戏。初始体力 5000，三枚印记齐全。第 5、10、15、20、25、30 层前会进入休息室。向右找白银史莱姆查看[四种战斗说明](Review/Images/SilverAdvice.png)，向左可与脸书交谈。通过 30 层后领取虹币，走进法阵查看本局战斗奖励，确认后回到标题。没有在线排名。
- 两种模式共用随机生成的 11×11 单通路地图。上层失血情况影响下一层伤药的出现概率。楼层传送器和快捷商店均不可用，落穴不记录传送点。存读档只在独立挑战的休息室开放，包括普通和快速存读档。
- 按 P 或从菜单进入「成就」。独立挑战显示 6 项通用成就和 5 项专属成就，主线仍有 45 项。向导菜单可以用方向键和确认键、手柄十字键和 A，或直接点击、轻触选项。按 Esc 或手柄 B 取消。

#### 白银之间专属战斗

[查看八种特殊战斗窗口及攻防变化](Review/CombatUI.md)。战斗中，攻防上升时会以蓝色显示增量，降低时以红色显示减量。特殊战斗的攻击栏包含勇者防御，实际伤害仍按原有规则计算。

这四种敌人从独立挑战第 6 层起有机会出现。战斗使用原作每秒 26 个逻辑帧的节奏。生成判定有机会落空，实际间隔会更长。

| 敌人 | 初始 HP | 出招规律 | 应对 |
| --- | ---: | --- | --- |
| 白银史莱姆法师 | 3 | 最快每 11 帧发一球，弹速每秒 130～234 像素 | 同色球可抵消来球。抵消紫球可延长敌人冷却，趁机用与护盾相反的火球或冰球攻击。 |
| 黄金史莱姆战士 | 7 | 满血时每 26 帧判定一次，剩 1 HP 时缩短至 9 帧。宝石下落速度始终是每秒 52 像素 | 按右侧配方输入三色组合，先处理最早落下的宝石。 |
| 白银史莱姆爆弹 | 9 | 每 11 帧判定一次。剩 5～9 HP 时需按 1～2 次，剩 1～4 HP 时需按 3～4 次，引信也更短 | 等数字出现后按对应颜色。没有该色目标时按键会受伤。 |
| 黄金史莱姆牧师 | 3 | 每 11～40 帧判定一次。跑道初速每秒约 130 像素，随后逐渐加快，有些排会留空 | 接石头攻击，接药瓶回复体力，火墙到达前开冰盾。换道会解除冰盾。 |

### 通行和传送记录

楼梯、落穴、魔法阵和羽根传送共用[「魔塔」过场](Data/UI/RegionTitle.json)。画面盖住地图后切换落点，原有 HUD 保持可见。直接步行穿过接缝时不播放过场。

楼梯和半阴影通道播放脚步声，魔法阵和楼层传送器播放传送音。侧塔第 2～8 层的 10 个落穴播放下落音，出发格和落地格都不加入楼层传送器。皇宫落穴同样不记点。正常楼梯记录两端，皇宫主区和地下区各自保留本侧的楼梯点位。城外与决战厅禁止使用传送器和快捷商店，皇宫其他房间由所在房间的邪眼决定是否封锁。[试听与复测](Review/README.md#音效与侧塔落穴)

## 工程组织

- [快捷键配置](Scripts/Source/Configs/HotKey.lua)用 `casual` 和 `battle` 区分地图与战斗。V 在地图上打开快捷商店，在战斗中深呼吸。只有 `DEBUG` 为真才注册战斗空格键。
- `Reference/xxmt2` 与 `Reference/xxmt2_output` 保存用户提供的 SWF 和解包资料。运行时不依赖 Flash，打包时不带参考目录。
- `Data/Maps/M1.json` 至 `M25.json` 是实际楼层。第 6～9 层和第 21～23 层各一张图，Ludork 用 `hideDisconnectedRegions` 按地形分隔显示。楼梯继承 Ludork 的 `BP_Upstair` 和 `BP_Downstair` 蓝图，每次通行时按楼层和坐标记录两端的传送点。第 1 层的 `normal`、`gledi` 和 `departure` 图层分别保存初始场景、格勒第和离塔场景。常驻的无纹理 Actor `BP_Entrance` 在 `onCreate` 中读取 `mageDead` 与 `flightReady`，用 Ludork 的 `SetLayerVisible` 节点切换。第 25 层的后续变化使用持久化地形与 Actor 记录。
- `Tools/Import/rooms.py` 从原作传送表计算拼接坐标。密室与皇宫分别在 `Data/Maps/Vault*/_world.json` 和 `Data/Maps/Palace*/_world.json` 记录子图位置。特殊战斗共用 `Scripts/Source/XX2/Silver.lua`，战斗胜利后由敌人蓝图处理掉落。
- 魔塔地图为 `Data/Maps/R25.json` 至 `R1.json`，独立区域为 `Magic`。
- [RegionDict](Scripts/Source/Configs/RegionDict.lua) 把四组拼合密室分别列为 `Vault1`、`Vault5`、`Vault8` 和 `Vault16`。每个区域只包含自己的世界地图。共用的[接缝蓝图](Data/Blueprints/XX2/Events/BP_VaultPoint.json)通过 `Mota.RecordTelepoint` 记录世界坐标及地块标签，传送器按模板规则列出当前区域的点位。
- [道具表](Data/General/Item.json)管理随意门、冒险袋、能量转换器、技能书、三件神器、剧情道具和兑换物等。可主动使用的道具由 `onUse` 节点图接入现有窗口。地图事件通过 `Player.AddItem`、`Player.HasItem` 和 `Player.RemoveItem` 节点读写库存。商店、快捷键与背包共用这份库存。
- [道具导入表](Tools/Import/inventory.py)把原作道具映射到 Ludork 物品 ID。存档直接保存物品数量和已装备的技能。
- 恶龙、黄金龙、毒龙和魔界八爪鱼各用一个敌人 Actor。下排中格保留战斗入口和伤害提示，`Body` 组件的八个实例只阻挡移动。各部位使用四列图集，`onLateTick` 在主精灵换帧时同步列号。编辑器预览也沿用宿主的帧列。
- 主塔 17 层的 `BP_DragonPath` 在条件满足后消耗一把宝石锄头，将恶龙替换为黄金龙。击败黄金龙后生成八枚金币和一件强剑之首饰，各格独立拾取并保存。
- `Data/General/Enemy.json` 管理属性、经验、金币和攻击表现。普通敌人继承 `Source.MapActors.Enemy`，胜利后统一结算。独有事件可使用 `onDefeat`。
- [怪物特性](Data/General/Special.json)由[导入表](Tools/Import/specials.py)把原作的 `special` 和 `effect` 拆成可复用的条目。心镜列表优先使用图标，详细分析按条目显示名称和说明。二代怪物保留原来的魔攻和连击注册，状态、技能与重生分别由战斗脚本和击败事件结算。
- [敌人元数据](Scripts/Source/MapActors/Enemy_meta.lua)在 `Meta.Components` 中声明了名为 `DamageText` 的子 Actor 组件。所有怪物都继承它。[伤害提示](Scripts/Source/MapActors/EnemyDamageText.lua)跟随怪物一起休眠和唤醒。属性、背包或可见性改变时，模板的[更新队列](Scripts/Source/MapActors/EnemyDamageUpdates.lua)会在绘制前合并刷新请求。二代还监听衰弱减值、攻防临界值和公主状态，继续使用同一次战斗预估返回的伤害与临界值。[皇宫实机对照](Review/README.md#地图伤害与心镜)记录了两种刷新问题。
- 蓝图在顶层 `components` 数组中声明组件。要调整某个怪物的提示位置，在地图的 Actor 属性中编辑 `DamageText` 的 `relativePosition`。编辑器会将像素偏移保存到该 Actor 的 `BPClassVarChanged` 记录下的 `componentOverrides.DamageText`。组件名也用于子 Actor 的存档路径。二代[勇士蓝图](Data/Blueprints/Players/BP_Bravor.json)保持无光源。
- `Data/Maps/X21.json` 至 `X24.json` 为白银挑战的起点、休息室和两处奖励室。[SilverMaze.lua](Scripts/Source/XX2/SilverMaze.lua) 在每次进入 [Z.json](Data/Maps/Z.json) 时生成一层，沿用普通敌人、伤药和落穴蓝图。上一层的临时 Actor 记录在离开时清理。
- `Data/Blueprints/XX2` 管理入口、对白、物品、门和商店事件。两份 `Data/CommonFunctions/XX2*.json` 计算预估与单次交锋。Lua 处理窗口、输入和战斗判定，画布负责帧动画播放。
- 黄门、蓝门和铁门直接继承模板的 `BP_Door_Y`、`BP_Door_B`、`BP_Door_General`，复用模板的门脚本。守卫门由条件节点调用 `DoorBase.openDoor`。
- `Data/UI` 保存界面。[Locale.xlsx](Data/Locale/Locale.xlsx) 管理运行时文案。设置中的「臸娥语」沿用 XXMT1 对 Big5 字节的错读方式，覆盖地图标题、怪物与特性、状态、道具、技能和成就的动态文字。图片、剧情对白、商店、复刻版教程与新增传送名称保留原貌。
- 编辑器打开「独立窗口」和「实时调试」后，运行时加载 `LudorkLiveDebug` 原生模块。实时移动勇士会取消自动寻路，修改 Actor 条件后立即刷新条件监听。

## GitHub 打包与发布

在 Actions 中选择 [Build XXMT2 Standalone Project](.github/workflows/package-standalone.yml)，点击 **Run workflow**，即可并行生成 Windows x64 和 macOS ARM64 两份可编辑的 Standalone 工程。两个平台使用同一次 Ludork 构建的工具，各自上传一个 ZIP。下载对应平台的 ZIP 并解压，用 Ludork 打开 `XXMT2/Main.proj`。该工作流仅手动运行，产物保留 7 天，不发布 Release 或部署网站。

[全平台工作流](.github/workflows/package-game.yml)仅从 Ludork 的 [Export BuildTools](https://github.com/JasonLeon01/Ludork/actions/workflows/export-buildtools.yml) 选择同一次成功运行的 Windows 和 macOS 工具，并验证下载文件的 SHA-256。也可在 Actions 中单独运行 [Windows x64](.github/workflows/package-windows.yml)、[macOS ARM64](.github/workflows/package-macos.yml) 或 [WebGL](.github/workflows/package-webgl.yml)。手动运行只打包，构建产物保留 7 天。

推送 `v*` 标签才会触发正式发布。三个平台都成功后，GitHub Release 和 WebGL 部署并行执行。Release 含三个 ZIP，使用工作流自带的 `GITHUB_TOKEN`。部署先传带内容哈希的文件，最后替换首页，并保留仍被访问的旧资源。

WebGL 开启虚拟摇杆，沿用 Ludork 原生 CSS 自适应视口。手机竖屏时旋转画面，浏览器可用高度改变时自动调整。窄屏上摇杆可能覆盖部分画面。打包时使用 [系统配置](Data/Configs/System.json) 的图标生成 `favicon.<hash>.png`，CI 会核对文件内容和首页引用。无需游戏服务端。首次部署请按[发布配置](Tools/Deploy/README.md)准备 Apple 凭据、`webgl` 环境和 `lcloud`。

## 构建与运行

在本机已初始化的 Ludork 开发环境中，从本项目根目录运行以下命令。生成的蓝图 Lua 与元数据由完整 Export 管理。

```sh
export LUDORK="$HOME/Development/Ludork"
project="$PWD"
toolchain="$LUDORK/.tools/Toolchain/ludork-toolchain"
"$toolchain" build native-build "$project" Debug
(cd "$LUDORK" && dotnet run --project Ludork.csproj -- --export-project "$project")
"$toolchain" pack content validate-exports "$project"
"$toolchain" assets ui-assets validate "$project"
./bin/Debug/Main
```

`Tools/Import` 中的 Python 脚本用于从参考资料重新生成初始编辑资源，依赖 Pillow、openpyxl 和 opencc-python-reimplemented。它们会重建同名地图、蓝图、界面和语言表，日常构建无需运行。新增标题图片字用 `swift Tools/Import/TitleInk.swift` 从随附的马善政字体子集生成，许可见 [MaShanZheng-OFL.txt](Tools/Import/Fonts/MaShanZheng-OFL.txt)。

重新生成各区域数据时依次运行 `tower.py`、`graphs.py`、`interface.py`，再用 Ludork 导出项目。`tower.py` 读取 [SilverStats.json](Tools/Import/SilverStats.json)，用补充工程 `project/enemys.js` 中特殊战斗 80～83 的数值覆盖 SWF 对应记录。H5 魔塔版未收录独立挑战的四种专属敌人，m86～m89 仅覆盖[初始体力](#白银之间专属战斗)。重建 HUD、道具袋、计时条等静态底图时，先从项目根目录执行 `python3 Tools/Import/achievement.py /path/to/ffdec.jar`。

### 清理资源

新检出的项目在使用 Ludork 的资源清理插件前，先把[动态引用清单](Tools/Import/ResourceCleanupKeep.list)合并到插件的额外保留路径。插件会将其保存在本机的 `EditorCache/ResourceCleanupKeep.list`。战斗动画、成就图标、部分音效和运行时生成的蓝图依赖这份清单。新增动态资源时请一并更新。

清理在本地完成，CI 打包已检查的资源。插件不会删除通用数据成员，调整 `Data/General` 时需检查脚本中的枚举、蓝图和存档引用，再导出工程。

## 音效资源

[音效导入器](Tools/Import/sounds.py)读取原作的帧标签、起止采样点和 MP3 编码延迟。播放整段时复用解包 MP3，需要裁切时导出 PCM WAV，文件名依次为原作编号、起始采样点和结束采样点。相同片段只保存一份。存档成功使用完整的消息提示音，读档成功使用同一素材的短版 `ok`。

[音频配置](Data/Configs/Audio.json)管理共用音效。传送和开门使用蓝图的 `stairSE`、`gateSE`，两种草药的 `onUse` 节点图负责播放恢复音。战斗特效的声音跟随 Ludork 动画时间轴。成就和通关演出的音效由 UI 动画完成回调触发，跳过片尾时会停止放电循环。

重建时先运行 `python3 Tools/Import/tower.py` 和下方的动画导入命令，再从 Ludork 导出工程。导入音效需要 FFmpeg。

## 动画资源

[中毒、衰弱和属性上升](Review/Images/BattleStatus.mp4)使用 `Battle_gpoison`、`Battle_gweak`、`Battle_gupstat`。战斗窗口的 `StatusEffects` 画布与 `Strikes` 分开播放，受击动作与状态效果可以同时显示。状态仍在胜利后写入角色。

在 Ludork 的 UI 编辑器中可直接调整以下动画。各轨道按秒插值，控制器只负责播放、跳过、音效和结束后的操作。

| UI 资产 | 动画与目标 |
| --- | --- |
| [Title](Data/UI/Title.json) | `Opening` 控制森林渐显和题字滑入。菜单出现时沿用森林和题字，仅加入版本、按钮和页脚。`Prologue` 控制卷起背景与序章淡入。 |
| [TowerOverlay](Data/UI/TowerOverlay.json) | `Defeat` 保留战斗面板，隐藏撤退提示，在第 3 帧播放战败音效。题字上浮、停留并淡出后回到标题。 |
| [TowerOverlay](Data/UI/TowerOverlay.json) | `Victory` 展开胜利条，显示金币和经验 0.3 秒后自动结束。`Award` 控制成就的光晕、徽章、标题和名称。 |
| [DamageNumber](Data/UI/Parts/TowerOverlay/DamageNumber.json) | `Hit` 让各位数字依次放大、变色和收回。怪物、勇者和公主共用该组件，分别播放。 |
| [TimingBox](Data/UI/Parts/TowerOverlay/TimingBox.json) | `Open`、`Trace` 和 `Success` 控制黄金史莱姆的三个判定框。目标尺寸和收缩判定由战斗逻辑提供。 |
| [TrialFlash](Data/UI/Parts/TowerOverlay/TrialFlash.json) | 七个特殊战斗面板共用 `Hurt` 颜色轨道，法师的紫球抵消使用 `Delay`。 |
| [WindowTutorial](Data/UI/WindowTutorial.json) | `Open` 按高亮区域收拢遮罩，`Flash` 闪动边框。收拢时长可用 `tutorialShrinkDuration` 调整。 |
| [Ending](Data/UI/Ending.json) | `Finale` 控制裂纹、放电、明暗过渡和剑的静画，随后依次播放 `Roll` 与 `Close`。 |

菜单光标使用单个关键帧保持选中位置。战斗回血、战败演出、按键高亮、瞄准光柱及宝石入槽都在 `TowerOverlay` 中编辑。人物头像使用 `CharacterView`。碰撞位置、判定尺寸和实时进度由游戏状态驱动。

战斗、熔岩和冰块的帧动画采用 60 FPS。用 Ludork 打开 [Battle_g17](Data/Animations/Battle_g17.json) 可查看多层受击动画。[KingReturn](Data/Animations/KingReturn.json)、[KingMiss](Data/Animations/KingMiss.json) 和 [SwordShoot](Data/Animations/SwordShoot.json) 的 `impact` 标签控制伤害时点。

[SilverElite.lua](Scripts/Source/XX2/SilverElite.lua) 控制四种专属战斗的输入、移动和碰撞。法师施法、弹道和抵消分别使用原作元件的时间轴。牧师跑道用独立的滚动背景和遮罩，角色、火墙和护盾的绘制顺序固定。爆弹按剩余次数更新数字，战士的第三个槽位亮起后按 `release` 标签发射宝石。

在工程根目录运行 `python3 Tools/Import/animations.py /path/to/ffdec.jar` 重建战斗动画和 UI 的独立元件图，再运行 `python3 Tools/Import/interface.py` 写入 [UI 轨道](Tools/Import/ui_tracks.py)，最后通过 Ludork 导出。导入时需要 Java、FFDec 和 ffprobe。战斗动画按绝对时间换算画面、音效和标签。相邻画面段的结束点提前万分之一帧，避开渲染器同时采样前后两段的边界。
