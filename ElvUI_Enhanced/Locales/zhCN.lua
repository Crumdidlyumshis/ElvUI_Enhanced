local E = unpack(ElvUI); --Import: Engine, Locales, PrivateDB, ProfileDB, GlobalDB
local L = E.Libs.ACL:NewLocale("ElvUI", "zhCN")

-- DESC locales
L["ENH_LOGIN_MSG"] = "你正在使用 |cff1784d1ElvUI|r |cff1784d1Enhanced|r |cffff8000(WotLK)|r version %s%s|r。"
L["WATCHFRAME_DESC"] = "根据个人喜好调整任务追踪框架的设置。"
L["Enhanced"] = "功能增强"

-- Incompatibility
L["GearScore '3.1.20b - Release' is not for WotLK. Download 3.1.7. Disable this version?"] = "GearScore '3.1.20b - Release'并非是为WotLK设计的，请下载版本3.1.7。要禁用此插件吗？"

-- AddOn List
L["Enable All"] = "全部启用"
L["Dependencies: "] = "依赖性："
L["Disable All"] = "全部禁用"
L["Load AddOn"] = "加载插件"
L["Requires Reload"] = "需要重载"

-- Chat
L["Filter DPS meters Spam"] = "过滤DPS统计的垃圾讯息"
L["Replaces reports from damage meters with a clickable hyperlink to reduce chat spam"] = "用可点击的超链接替换DPS统计的长篇报告，以减少聊天中的垃圾讯息。"

-- Datatext
L["Distance"] = "距离"
L["Target Range"] = "目标距离"

-- Death Recap
L["%s %s"] = true
L["%s by %s"] = "%s 来自于 %s"
L["%s sec before death at %s%% health."] = "死亡前 %s 秒，血量 %s%% 。"
L["(%d Absorbed)"] = "(%d 吸收)"
L["(%d Blocked)"] = "(%d 格挡)"
L["(%d Overkill)"] = "(%d 过量伤害)"
L["(%d Resisted)"] = "(%d 抵抗)"
L["Death Recap unavailable."] = "死因回顾不可用"
L["Death Recap"] = "死因回顾"
L["Killing blow at %s%% health."] = "血量 %s%% 时被一击致命。"
L["You died."] = "你死了。"

-- Decline Duels
L["Auto decline all duels"] = "自动拒绝决斗请求"
L["Decline Duel"] = "拒绝决斗"
L["Declined duel request from "] = "已拒绝决斗请求，发起者"

-- Enhanced Character Frame / Paperdoll Backgrounds
L["Character Background"] = "角色界面背景"
L["Companion Background"] = "小伙伴界面背景"
L["Dressing Room"] = "试衣间"
L["Enhanced Character Frame"] = "增强角色界面框架"
L["Enhanced Model Frames"] = "增强模型框架"
L["Error Frame"] = "错误信息框架"
L["Inspect Background"] = "观察界面背景"
L["Paperdoll Backgrounds"] = "纸娃娃系统背景"
L["Pet Background"] = "宠物界面背景"
L["Smooth Animations"] = "平滑动画"

-- Equipment
L["Damaged Only"] = "仅显示受损"
L["Enable/Disable the display of durability information on the character screen."] = "开启/关闭 角色界面装备耐久度显示。"
L["Enable/Disable the display of item levels on the character screen."] = "开启/关闭 角色界面物品等级显示。"
L["Quality Color"] = "品质颜色"

-- General
L["Add button to Dressing Room frame with ability to undress model."] = "在试衣间界面添加<裸体>按钮。"
L["Add button to Trainer frame with ability to train all available skills in one click."] = "在训练师界面添加<学习全部>按钮，以便一键学习所有可用技能。"
L["Alt-Click Merchant"] = "Alt-点击快速购买"
L["Already Known"] = "已经学会"
L["Animated Achievement Bars"] = "动成就画条"
L["Automatically release body when killed inside a battleground."] = "在战场中死亡后自动释放灵魂。"
L["Automatically select the quest reward with the highest vendor sell value."] = "自动选择任务奖励中售价最高的物品。"
L["Change color of item icons which already known."] = "改变已经学会的物品图标颜色。"
L["Changes the transparency of all the movers."] = "改变所有移动框架的透明度。"
L["Display quest levels at Quest Log."] = "在任务日志中显示任务等级。"
L["Hide Zone Text"] = "隐藏区域文字"
L["Holding Alt key while buying something from vendor will now buy an entire stack."] = "按下Alt键可在商人处购买整组物品。"
L["Mover Transparency"] = "移动框架透明度"
L["PvP Autorelease"] = "PVP自动释放灵魂"
L["Select Quest Reward"] = "选择任务奖励"
L["Show Quest Level"] = "显示任务等级"
L["Track Reputation"] = "声望追踪"
L["Train All Button"] = "学习全部按钮"
L["Undress Button"] = "裸体按钮"
L["Undress"] = "裸体"

-- HD Models Portrait Fix
L["Debug"] = true
L["Models to fix"] = "待修复的模型"
L["Portrait HD Fix"] = "高清头像修复"
L["Print to chat model names of units with enabled 3D portraits."] = "将可用3D头像的单位模型名称发布到聊天框中。"

-- Interrupt Tracker
L["Interrupt Tracker"] = "打断追踪"
L["Everywhere"] = "任何区域"
L["Where to show"] = "何处显示"

-- Nameplates
L["Cache Unit Class"] = "缓存单位职业"
L["Smooth Scaling"] = true
L["Smoothly change the size of a nameplate when its scale changes."] = true
L["Scaling"] = true
L["Don't Scale Text"] = true
L["Keep the size of the texts when the scale of a nameplate changes."] = true
L["Don't Scale Castbar"] = true
L["Keep the size of the castbar when the scale of a nameplate changes."] = true
L["Don't Scale Auras"] = true
L["Keep the size of the buffs and debuffs when the scale of a nameplate changes."] = true
L["Cache Unit Guilds / NPC Titles"] = "缓存单位公会/NPC头衔"

-- Minimap
L["Above Minimap"] = "小地图之上"
L["Combat Hide"] = "战斗隐藏"
L["FadeIn Delay"] = "淡入延迟"
L["Hide minimap while in combat."] = "战斗中隐藏小地图。"
L["Show Location Digits"] = "显示坐标"
L["Toggle Location Digits."] = "开关坐标"
L["Location Digits"] = "坐标"
L["Location Panel"] = "位置面板"
L["Number of digits for map location."] = "地图位置的数字坐标。"
L["The time to wait before fading the minimap back in after combat hide. (0 = Disabled)"] = "脱离战斗后小地图淡入的等待时间。(0 = 禁用)"
L["Toggle Location Panel."] = "开关位置面板。"

-- Timer Tracker
L["Timer Tracker"] = "计时器"
L["Hook DBM"] = "连接DBM"

-- Tooltip
L["Check Player"] = "检查玩家"
L["Check achievement completion instead of boss kill stats.\nSome servers log incorrect boss kill statistics, this is an alternative way to get player progress."] = true
L["Icecrown Citadel"] = "冰冠堡垒"
L["Progress Info"] = "进度信息"
L["Ruby Sanctum"] = "红玉圣殿"
L["Show/Hides an Icon for Achievements on the Tooltip."] = "在鼠标提示中显示成就图标。"
L["Show/Hides an Icon for Items on the Tooltip."] = "在鼠标提示中显示物品图标。"
L["Show/Hides an Icon for Spells on the Tooltip."] = "在鼠标提示中显示技能图标。"
L["Show/Hides an Icon for Spells and Items on the Tooltip."] = "在鼠标提示中显示技能和物品图标。"
L["Tiers"] = "阶段"
L["Tooltip Icon"] = "鼠标提示图标"
L["Trial of the Crusader"] = "十字军的试炼"
L["Ulduar"] = "奥杜尔"

-- Movers
L["Loss Control"] = "失控图标"
L["Player Portrait"] = "玩家头像"
L["Target Portrait"] = "目标头像"

-- Lose Control
L["CC"] = "控制类技能"
L["Disarm"] = "缴械类技能"
L["Lose Control"] = "失控"
L["PvE"] = "PvE"
L["Root"] = "定身类技能"
L["Silence"] = "沉默类技能"
L["Snare"] = "减速类技能"

-- Unitframes
L["Class Icons"] = "职业图标"
L["Detached Height"] = "分离后的高度"
L["Show class icon for units."] = "显示单位的职业图标。"

-- WatchFrame
L["Hidden"] = "隐藏"
L["Collapsed"] = "折叠"
L["City (Resting)"] = "城市 (休息)"
L["PvP"] = true
L["Party"] = "小队"
L["Raid"] = "团队"
L["Color quests by difficulty and progress in the Quest Tracker."] = true
L["Colorize Quests"] = true
L["All Objectives"] = "所有目标"
L["Retail Style"] = "正式服风格"
L["Shows quests and achievements in sections of their own, which can be collapsed, with quests on top."] = "将任务和成就显示在各自可折叠的分区中，任务在上方。"
L["Display quest levels at Quest Tracker."] = true

--
L["Drag"] = "拖动"
L["Left-click on character and drag to rotate."] = "左键点击角色并拖动可以旋转模型。"
L["Mouse Wheel Down"] = "鼠标滚轮向下"
L["Mouse Wheel Up"] = "鼠标滚轮向上"
L["Reset Position"] = "重置位置"
L["Right-click on character and drag to move it within the window."] = "右键点击角色并拖动可以在窗口内移动模型。"
L["Rotate Left"] = "向左旋转"
L["Rotate Right"] = "向右旋转"
L["Zoom In"] = "放大"
L["Zoom Out"] = "缩小"

--
L["Character Stats"] = "角色属性"
L["Damage Per Second"] = "DPS"
L["Equipment Manager"] = "装备管理"
L["Hide Character Information"] = "隐藏角色信息"
L["Hide Pet Information"] = "隐藏宠物信息"
L["Item Level"] = "物品等级"
L["New Set"] = "新套装"
L["Resistance"] = "抗性"
L["Show Character Information"] = "显示角色信息"
L["Show Pet Information"] = "显示宠物信息"
L["Titles"] = "头衔"
L["Total Companions"] = "所有小伙伴"
L["Total Mounts"] = "所有坐骑"


L["%d mails\nShift-Click to remove empty mails."] = true
L["Check Achievements"] = true
L["Collected "] = true
L["Collection completed."] = true
L["Collection stopped, inventory is full."] = true
L["Compact mode"] = true
L["Desaturate"] = true
L["Detached Portrait"] = true
L["Equipment Info"] = true
L["Fog of War"] = true
L["Grow direction"] = true
L["Inside Minimap"] = true
L["Key Press Animation"] = true
L["Minimap Button Grabber"] = true
L["Overlay Color"] = true
L["Reported by %s"] = true
L["Rotation"] = true
L["Set the height of Error Frame. Higher frame can show more lines at once."] = true
L["Set the width of Error Frame. Too narrow frame may cause messages to be split in several lines"] = true
L["Show Everywhere"] = true
L["Show on Arena."] = true
L["Show on Battleground."] = true
L["Take All"] = true
L["Take All Mail"] = true
L["Take Cash"] = true
L["This addon has been disabled. You should install an updated version."] = true
L["seconds"] = true

-- Options
L["Reload UI"] = true
L["Small helpers for merchants, trainers and the mailbox."] = true
L["Add buttons to the mailbox which take all items or only the money."] = true
L["Shows the durability and the item level on the slots of the character screen."] = true
L["Only show durability information for items that are damaged."] = true
L["Only used while ElvUI does not show its own item levels, which need the Enhanced Character Frame."] = true
L["Options of ElvUI"] = true
L["Shows a big icon with the time left while you are stunned, silenced or can't control your character."] = true
L["Shows the cooldowns of the interrupts used by enemy players."] = true
L["Shows big numbers in the middle of the screen before a battleground, an arena or a pull starts."] = true
L["DBM Timer Type"] = true
L["Challenge Mode"] = true
L["Player Countdown"] = true
L["Shows the last hits you took after you died."] = true
L["Shows the areas of the world map which you have not discovered yet."] = true
L["Moves the location text above the minimap, with the coordinates next to it, and hides the minimap in combat."] = true
L["Collects the minimap buttons of other addons in a bar. ElvUI leaves these buttons alone while this is enabled."] = true
L["Mouse Over"] = true
L["Quest levels in the quest log and a preselected quest reward."] = true
L["Quest Tracker"] = true
L["Social"] = true
L["Less spam from other players."] = true
L["Plays an animation on an action button when you press it."] = true
L["Corrects the camera of 3D portraits which show the wrong part of a model when HD patches are used."] = true
L["List of models with broken portrait camera. Separate each model name with a ';' symbol."] = true
L["Separates the portrait from the unit frame, so it can be moved and sized on its own."] = true
L["Separates the portrait from the unit frame and shows the class of your target as an icon."] = true
L["Size of the indicator icon."] = true
L["NamePlates"] = true
L["Remembers what the nameplates can't know by themselves and shows chat messages above them."] = true
L["Remember the class of friendly players between sessions."] = true
L["Remember guilds and NPC titles between sessions. How they look is set at the title of each unit in the nameplate options of ElvUI."] = true
L["Changes how a nameplate grows and shrinks, for example when you target it."] = true
L["Shows the raid progress of a player on the tooltip."] = true
L["BlizzUI Improvements"] = true
L["Replaces the character screen with the one of later expansions, with its stats on the side."] = true
L["Enable/Disable the display of the Cata+ character frame stats panel"] = true
L["Disabled if WotLK HD client interface enabled"] = true
L["Makes the dressing room bigger and adds a button to undress the model."] = true
L["Changes the size of the frame with the red error messages and lets you move it. The font is set in the font options of ElvUI."] = true
L["Fills the bars of the achievement window with an animation."] = true
L["Miscellaneous"] = true
L["Everything that does not fit anywhere else."] = true
L["Moved to ElvUI"] = true
L["ElvUI has these options by itself now. What you had set here was carried over."] = true
L["Error Font"] = true
L["Guilds and NPC Titles"] = true

-- Friends List, Profile Converter, Swing Bar and Visual Procs
L["These addons are part of |cffFFD100ElvUI_Enhanced|r now, the old ones were turned off:\n\n|cffFFD100%s|r\n\nReload to finish. Your settings are kept."] = true
L["SHORT_LEVEL_TEMPLATE"] = "L %s"
L["LEVEL_TEMPLATE"] = "Level %s"
L["Last seen"] = true
L["This is not a valid profile string."] = true
L["%d settings were left out because this version does not have them."] = true
L["6.09 and older"] = true
L["Automatic finds the version by the settings in the profile. Choose it yourself if the result does not look right."] = true
L["Convert from"] = true
L["Converts an exported profile from Wago, TukUI or another player to a different ElvUI version, in both directions. Settings which were renamed or have different defaults are converted too."] = true
L["Retail"] = true
L["Retail, classic clients"] = true
L["The profile is from: %s"] = true
L["This version (7)"] = true
L["This version, older text format (!E1!)"] = true
L["Converted. Copy the text below."] = true
L["Paste an exported profile below and accept it."] = true
L["Player SwingBar"] = true
L["Changes the look of your friends list, with class colors, class icons and the time a friend was last seen."] = true
L["Show Background"] = true
L["Show Status Icon"] = true
L["Status Icons Textures"] = true
L["Default"] = true
L["Zone Font"] = true
L["Enhanced Name"] = true
L["Colorize Name Only"] = true
L["Level Range Color"] = true
L["Level Text"] = true
L["Hides the 'Level' or 'L' text."] = true
L["Short Level"] = true
L["Class Text"] = true
L["Zone Text"] = true
L["Last Seen"] = true
L["Class Icon Status Color"] = true
L["Enhanced Zone"] = true
L["Enhanced Zone Color"] = true
L["Same Zone"] = true
L["Friends that are in the same area as you, have their zone info colorized green."] = true
L["Same Zone Color"] = true
L["Online Friends"] = true
L["What the friends list shows for friends who are online."] = true
L["Offline Friends"] = true
L["What the friends list shows for friends who are offline."] = true
L["Visual Procs"] = true
L["Lights up your screen and your action buttons when a proc makes one of your spells better, like in Cataclysm."] = true
L["Button Glow"] = true
L["Overlay Frame"] = true
L["Disable Sound"] = true
L["Disable playing sound on overlay proc."] = true
L["Overlay Frame Scale"] = true
L["Show/Hide Overlay"] = true
L["Swing Bar"] = true
L["Shows a bar with the time until your next weapon swing or shot."] = true
L["Show Swing Bar"] = true
L["Show Swing Bar (Dual Wield)"] = true
L["Bar"] = true
L["Profile Converter"] = true
L["Changes an exported profile into the format of another ElvUI version. ElvUI can't import profiles from before !E1! by itself."] = true
L["Convert to"] = true
L["Current (!E2!)"] = true
L["Older (!E1!)"] = true
L["Oldest (no prefix)"] = true
L["Clear"] = true
L["ElvUI Enhanced was updated. Please close the game completely and start it again."] = true
L["Lua Errors"] = true
L["The window with the lua errors like retail: a reload button, arrows to switch between the errors, and long errors are not cut off."] = true
L["Event Log"] = "事件日志"
L["Replaces the window of /etrace with the event log of retail: search, filters, pause, marks and a window you can resize."] = true
L["Log"] = true
L["Pause"] = "暂停"
L["Mark"] = true
L["Options"] = true
L["Discard All"] = true
L["Check All"] = true
L["Uncheck All"] = true
L["Show Arguments"] = true
L["Show Time"] = true
L["Log Events When Hidden"] = true
L["Restore Default Filters"] = true
L["Since the last event"] = true
L["Time"] = "时间"
L["Open"] = true
L["Frame Stack"] = true
L["Upgrades /fstack like retail: ALT picks the next frame, SHIFT shows its textures and CTRL opens a window with everything about it. That window also opens with /tinspect."] = true
L["Textures"] = "材质"
L["No textures here"] = true
L["ALT: next frame, SHIFT: textures, CTRL: inspect"] = true
L["Attributes"] = true
L["Type"] = true
L["Parent"] = "跟随框架"
L["Frame Strata"] = "框架层级"
L["Frame Level"] = "框架层次"
L["Draw Layer"] = true
L["Texture"] = "材质"
L["Text"] = "文本"
L["Width"] = "宽度"
L["Height"] = "高度"
L["Scale"] = "缩放"
L["Alpha"] = "透明度"
L["Point"] = "位置"
L["Children"] = true
L["Regions"] = true
L["Scripts"] = true
L["Values"] = true
L["Refresh"] = true

L["Friend Alerts"] = true
L["Shows a small window when a friend or guild member comes online or goes offline. Left-click whispers, SHIFT + left-click invites and right-click opens the menu. Move it with /moveui, it is called BNet Frame."] = true
L["Test"] = true
L["Guild Members"] = true
L["Needs the guild member alert of the game's social options."] = true
L["Coming Online"] = true
L["Going Offline"] = true
L["The message is shown in the chat instead when this is off."] = true
L["Look"] = true
L["Level and Zone"] = true
L["Hide Chat Message"] = true
L["Hides the message in the chat when it is shown as an alert."] = true
L["Broadcast"] = true
L["Shows the message box above your friends list. What you type there is whispered to every friend who is online."] = true
L["Animation"] = true
L["Breathing Glow"] = true
L["Moving Border"] = true
L["Border Shine"] = true
L["Border Shine and Glow"] = true
L["Sparkles"] = true
L["Effect"] = true
L["Speed"] = true
L["Plays when the alert appears."] = true
L["Uses the class color of the player instead of the custom color."] = true
L["Rainbow"] = true
L["Uses all colors of the rainbow instead of one."] = true
L["Solid Moving Border"] = true
L["Swipe"] = true
L["Solid Glow"] = true
L["AddOn List"] = true
L["AddOn Usage"] = true
L["Average CPU: %s"] = true
L["Average Memory: %s"] = true
L["Current CPU: %s"] = true
L["Current Memory: %s"] = true
L["Load out of date AddOns"] = true
L["Peak CPU: %s"] = true
L["Peak Memory: %s"] = true
L["UI Overhaul"] = true
L["Raid Control Countdown"] = true
L["Shows the numbers when you or your group leader presses Countdown in the Raid Control panel of ElvUI."] = true
L["Save settings account-wide"] = true
L["When unchecked, the features you turn on here are only saved for this character. Colors, sizes and other options are saved in your ElvUI profile."] = true
L["All characters will use the features which are turned on for this character. Continue?"] = true
L["Each character will use its own features again. Continue?"] = true

L["Loot"] = true
L["Picks up loot faster and answers the questions about loot for you."] = true
L["Faster Loot"] = true
L["Takes all items at once when auto loot is used."] = true
L["Loot Confirmation"] = true
L["Turns on the options below."] = true
L["Confirm Loot"] = true
L["Takes items which bind when picked up without asking."] = true
L["Confirm Rolls"] = true
L["Rolls for items which bind when picked up without asking."] = true
L["Auto Greed"] = true
L["Automatically rolls greed on green items."] = true
L["Auto Disenchant"] = true
L["Automatically rolls disenchant on green items, greed is only used when nobody can disenchant."] = true
L["Aura Reminder"] = true
L["Shows an icon when a buff of your class or the enchant of your weapon is missing. Move it with /moveui."] = true
L["Always"] = true
L["Hide While Resting"] = true
L["Class Buffs"] = true
L["Armors, aspects, seals, shouts and other buffs every player of your class should have."] = true
L["Weapon Enchants"] = true
L["Poisons of rogues and weapon enchants of shamans."] = true
L["More Buffs"] = true
L["Names of other buffs you want to be reminded of, separated by commas."] = true
L["Works like a macro, for example: [combat] hide; show"] = true
L["Quest Sounds"] = true
L["Plays a sound when you make progress in a quest."] = true
L["Quest Complete"] = true
L["Objective Complete"] = true
L["Progress"] = true
L["Status Background"] = true
L["Colors the background by online, away and busy."] = true
L["Show Highlight"] = true
L["Cooldown Bar"] = true
L["Modern Icons"] = "现代图标"
L["Uses the micro bar icons of the newer versions of the game."] = true
L["Shows everything that is on cooldown in one bar, the next one that is ready comes first. Move it with /moveui."] = true
L["Spells"] = true
L["Shortest Cooldown"] = true
L["Shorter cooldowns are not shown, in seconds."] = true
L["Longest Cooldown"] = true
L["Longer cooldowns are not shown, in seconds."] = true
L["Max Icons"] = true
L["Right"] = true
L["Tooltips and Clicks"] = true
L["Tooltip Position"] = "鼠标提示位置"
L["ElvUI Default"] = "ElvUI 默认"
L["Left-click tells your group, right-click hides it from the bar."] = true
L["Show Hidden Again"] = true
L["It is hidden while nothing is on cooldown."] = "没有冷却时会隐藏。"
L["Shows the bar with some of your spells for a few seconds."] = "用你的一些法术显示该条几秒钟。"
L["Mouseover Auras"] = true
L["Shows your own buffs and debuffs of the unit below your mouse next to the cursor."] = true
L["Movable Windows"] = true
L["Lets you drag the windows of the game with the left mouse button. The world map is moved by ElvUI."] = true
L["Remember Positions"] = true
L["Otherwise the windows are back at their place after a reload."] = true
L["Reset Positions"] = true
L["%s is ready in %s"] = true
L["Name of the new addon profile:"] = true
L["Addon Profiles"] = true
L["Load"] = true
L["Overwrite"] = true
L["Save as New Profile"] = true
L["Level Up"] = true
L["You've Reached"] = "你已达到"
L["Shows a banner with your new level and what you got when you level up. Move it with /moveui."] = true
L["Talent Points"] = true
L["Stats"] = true
L["Health, mana and the other stats you got."] = true
L["Take a Screenshot"] = true
L["Tracking Icons"] = true
L["Changes the icons of players, creatures, quests, herbs and ore on the minimap, so they are easier to tell apart."] = true
L["Quest Flags"] = true
L["Big Symbols"] = true
L["Bright Dots"] = true
L["Shapes"] = true
L["Glowing"] = true
L["Custom"] = true
L["The path of a texture from another addon, for example: Interface\\AddOns\\MyAddon\\ObjectIcons. It needs the same layout as the one of the game."] = true
L["Design"] = true
L["Dragon"] = true
L["Dragon Overlay"] = true
L["Modern"] = true
L["Puts a dragon around the unit frames of elite, rare and boss enemies. It fits itself to the height of the frame."] = true
L["Side"] = true
L["The dragon of your own frame is on the other side."] = true
L["Unit Frames"] = true
L["Winged Dragon"] = true
L["Layer"] = true
L["Above Text"] = true
L["Below Text"] = true
L["Behind Frame"] = true
L["Blurry"] = true
L["Round"] = true
L["Tiny"] = true
L["Wing"] = true
L["Only Classic and Modern have a dragon without wings."] = true