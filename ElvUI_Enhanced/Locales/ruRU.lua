local E = unpack(ElvUI); --Import: Engine, Locales, PrivateDB, ProfileDB, GlobalDB
local L = E.Libs.ACL:NewLocale("ElvUI", "ruRU")

-- DESC locales
L["ENH_LOGIN_MSG"] = "Вы используете |cff1784d1ElvUI|r |cff1784d1Enhanced|r |cffff8000(WotLK)|r версии %s%s|r."
L["WATCHFRAME_DESC"] = "Настройте отображение списка заданий (квест лог) исходя из ваших личных предпочтений."

-- Incompatibility
L["GearScore '3.1.20b - Release' is not for WotLK. Download 3.1.7. Disable this version?"] = "GearScore '3.1.20b - Release' не для WotLK. Загрузите 3.1.7. Отключить эту версию?"

-- AddOn List
L["Enable All"] = "Включить все"
L["Dependencies: "] = "Зависимости: "
L["Disable All"] = "Отключить все"
L["Load AddOn"] = "Загрузить модификацию"
L["Requires Reload"] = "Требуется перезагрузка"

-- Chat
L["Filter DPS meters Spam"] = "Фильтровать спам DPS-метров"
L["Replaces reports from damage meters with a clickable hyperlink to reduce chat spam"] = "Заменяет отчеты счетчиков урона кликабельной ссылкой для уменьшения спама в чате"

-- Datatext
L["Distance"] = "Дистанция"
L["Target Range"] = "Дальность до цели"

-- Death Recap
L["%s %s"] = "Урон: %s %s"
L["%s by %s"] = "%s - %s"
L["%s sec before death at %s%% health."] = "%s сек. до смерти при %s%% здоровья"
L["(%d Absorbed)"] = "Поглощено: %d ед. урона."
L["(%d Blocked)"] = "Заблокировано: %d ед. урона."
L["(%d Overkill)"] = "Избыточный урон: %d ед."
L["(%d Resisted)"] = "Сопротивление %d ед. урона."
L["Death Recap unavailable."] = "Информация о смерти недоступна."
L["Death Recap"] = "Информация о смерти"
L["Killing blow at %s%% health."] = "Здоровье при смертельном ударе: %s%%"
L["You died."] = "Вы умерли."

-- Decline Duels
L["Auto decline all duels"] = "Автоматически отклонять все дуэли."
L["Decline Duel"] = "Отклонять дуэли"
L["Declined duel request from "] = "Дуэль отклонена от "

-- Enhanced Character Frame / Paperdoll Backgrounds
L["Character Background"] = "Фон окна персонажа"
L["Enhanced Character Frame"] = "Улучшенное окно персонажа"
L["Enhanced Model Frames"] = "Улучшенные окна моделей"
L["Inspect Background"] = "Фон окна осмотра"
L["Paperdoll Backgrounds"] = "Фон куклы персонажа"
L["Pet Background"] = "Фон окна питомца"

-- Equipment
L["Damaged Only"] = "Только поврежденные"
L["Enable/Disable the display of durability information on the character screen."] = "Включить/выключить отображение информации о прочности предметов в окне персонажа."
L["Enable/Disable the display of item levels on the character screen."] = "Включить/выключить отображение уровня предмета в окне персонажа."
L["Quality Color"] = "Цвет качества"

-- General
L["Add button to Dressing Room frame with ability to undress model."] = "Добавить в примерочную кнопку раздевания модели."
L["Add button to Trainer frame with ability to train all available skills in one click."] = "Добавить кнопку в окно учителя для изучения всех доступных навыков в один клик."
L["Alt-Click Merchant"] = "Alt-клик у торговца"
L["Already Known"] = "Уже изучено"
L["Animated Achievement Bars"] = "Анимированные полосы достижений"
L["Automatically release body when killed inside a battleground."] = "Автоматически покидать тело после смерти на полях боя."
L["Automatically select the quest reward with the highest vendor sell value."] = "Автоматически выбирать самую дорогую награду за задание."
L["Change color of item icons which already known."] = "Окрашивать значки предметов, которые уже изучены."
L["Changes the transparency of all the movers."] = "Изменяет прозрачность фиксаторов."
L["Display quest levels at Quest Log."] = "Отображать уровень заданий в журнале заданий."
L["Hide Zone Text"] = "Скрыть текст зоны"
L["Holding Alt key while buying something from vendor will now buy an entire stack."] = "Удержание клавиши Alt при покупке у торговца покупает полную стопку предметов."
L["Mover Transparency"] = "Прозрачность фиксаторов"
L["PvP Autorelease"] = "Автовыход из тела"
L["Select Quest Reward"] = "Выбор награды за задание"
L["Show Quest Level"] = "Уровень заданий"
L["Track Reputation"] = "Отслеживание репутации"
L["Train All Button"] = "Кнопка «Обучить всему»"
L["Undress Button"] = "Кнопка «Раздеть»"
L["Undress"] = "Раздеть"

-- HD Models Portrait Fix
L["Debug"] = "Отладка"
L["Models to fix"] = "Модели для исправления"
L["Portrait HD Fix"] = "Исправление HD-портретов"
L["Print to chat model names of units with enabled 3D portraits."] = "Выводить в чат имена моделей для целей с включенными 3D-портретами."

-- Interrupt Tracker
L["Interrupt Tracker"] = "Отслеживание сбивания кастов"

-- Nameplates
L["Cache Unit Class"] = "Кэшировать класс цели"
L["Smooth Scaling"] = true
L["Smoothly change the size of a nameplate when its scale changes."] = true
L["Scaling"] = true
L["Don't Scale Text"] = true
L["Keep the size of the texts when the scale of a nameplate changes."] = true
L["Don't Scale Castbar"] = true
L["Keep the size of the castbar when the scale of a nameplate changes."] = true
L["Don't Scale Auras"] = true
L["Keep the size of the buffs and debuffs when the scale of a nameplate changes."] = true

-- Minimap
L["Above Minimap"] = "Над миникартой"
L["Combat Hide"] = "Скрывать в бою"
L["FadeIn Delay"] = "Задержка появления"
L["Hide minimap while in combat."] = "Скрывать миникарту во время боя."
L["Show Location Digits"] = "Показывать координаты цифрами"
L["Toggle Location Digits."] = "Включить/выключить отображение координат цифрами."
L["Location Digits"] = "Цифры координат"
L["Location Panel"] = "Панель локации"
L["Number of digits for map location."] = "Количество знаков после запятой в координатах."
L["The time to wait before fading the minimap back in after combat hide. (0 = Disabled)"] = "Время ожидания перед повторным отображением миникарты после выхода из боя (0 = выключено)."
L["Toggle Location Panel."] = "Включить/выключить панель локации."

-- Timer Tracker
L["Timer Tracker"] = "Отслеживание таймеров"
L["Hook DBM"] = "Перехват DBM"

-- Tooltip
L["Check Player"] = "Проверить игрока"
L["Check achievement completion instead of boss kill stats.\nSome servers log incorrect boss kill statistics, this is an alternative way to get player progress."] = "Проверять выполнение достижений вместо статистики убийств боссов.\nНекоторые серверы некорректно ведут статистику боссов, это альтернативный способ узнать прогресс игрока."
L["Icecrown Citadel"] = "Цитадель Ледяной Короны"
L["Progress Info"] = "Прогресс"
L["Ruby Sanctum"] = "Рубиновое святилище"
L["Show/Hides an Icon for Achievements on the Tooltip."] = "Показать/скрыть значок достижений во всплывающей подсказке."
L["Show/Hides an Icon for Items on the Tooltip."] = "Показать/скрыть значок предметов во всплывающей подсказке."
L["Show/Hides an Icon for Spells on the Tooltip."] = "Показать/скрыть значок заклинаний во всплывающей подсказке."
L["Show/Hides an Icon for Spells and Items on the Tooltip."] = "Показать/скрыть значок заклинаний и предметов во всплывающей подсказке."
L["Tiers"] = "Уровни/Тиры"
L["Tooltip Icon"] = "Значок подсказки"
L["Trial of the Crusader"] = "Испытание крестоносца"
L["Ulduar"] = "Ульдуар"

-- Movers
L["Loss Control"] = "Потери контроля"
L["Player Portrait"] = "Портрет игрока"
L["Target Portrait"] = "Портрет цели"

-- Loss Control
L["CC"] = "Контроль"
L["Disarm"] = "Разоружение"
L["Lose Control"] = "Иконка потери контроля"
L["PvE"] = "Рейдовые"
L["Root"] = "Обездвиживание"
L["Silence"] = "Немота"
L["Snare"] = "Замедление"

-- Unitframes
L["Class Icons"] = "Иконки классов"
L["Detached Height"] = "Высота при откреплении"
L["Show class icon for units."] = "Показывать иконку класса на рамках боевых единиц."

-- WatchFrame
L["City (Resting)"] = "Город (отдых)"
L["Collapsed"] = "Свернуть"
L["Hidden"] = "Скрыть"
L["Party"] = "Группа"
L["PvP"] = "PvP"
L["Raid"] = "Рейд"
L["Color quests by difficulty and progress in the Quest Tracker."] = "Окрашивать задания в списке отслеживания в зависимости от сложности и прогресса."
L["Colorize Quests"] = "Окрашивать задания"
L["All Objectives"] = "Все цели"
L["Retail Style"] = "Стиль Retail"
L["Shows quests and achievements in sections of their own, which can be collapsed, with quests on top."] = "Показывает задания и достижения в отдельных разделах, которые можно свернуть, задания сверху."
L["Display quest levels at Quest Tracker."] = "Отображать уровни заданий в списке отслеживания заданий."

--
L["Drag"] = "Перетащить"
L["Left-click on character and drag to rotate."] = "Зажмите левую кнопку мыши и тяните курсор, чтобы вращать модель."
L["Mouse Wheel Down"] = "Колесо мыши вниз"
L["Mouse Wheel Up"] = "Колесо мыши вверх"
L["Reset Position"] = "Сбросить позицию"
L["Right-click on character and drag to move it within the window."] = "Зажмите правую кнопку мыши и тяните курсор, чтобы переместить модель в окне."
L["Rotate Left"] = "Вращение влево"
L["Rotate Right"] = "Вращение вправо"
L["Zoom In"] = "Приблизить"
L["Zoom Out"] = "Отдалить"

--
L["Character Stats"] = "Характеристики"
L["Damage Per Second"] = "Урон в секунду"
L["Equipment Manager"] = "Комплекты экипировки"
L["Hide Character Information"] = "Скрыть информацию о персонаже"
L["Hide Pet Information"] = "Скрыть информацию о питомце"
L["Item Level"] = "Уровень предметов"
L["New Set"] = "Новый комплект"
L["Resistance"] = "Сопротивление"
L["Show Character Information"] = "Показать информацию о персонаже"
L["Show Pet Information"] = "Показать информацию о питомце"
L["Titles"] = "Звания"
L["Total Companions"] = "Всего спутников"
L["Total Mounts"] = "Всего средств передвижения"


L["%d mails\nShift-Click to remove empty mails."] = "%d писем\nShift-клик для удаления пустых писем."
L["Cache Unit Guilds / NPC Titles"] = "Кэшировать гильдии игроков / звания НИП"
L["Check Achievements"] = "Проверять достижения"
L["Collected "] = "Собрано: "
L["Collection completed."] = "Сбор завершен."
L["Collection stopped, inventory is full."] = "Сбор остановлен, сумки переполнены."
L["Compact mode"] = "Компактный режим"
L["Companion Background"] = "Фон спутников"
L["Desaturate"] = "Обесцветить"
L["Detached Portrait"] = "Открепленный портрет"
L["Dressing Room"] = "Примерочная"
L["Enhanced"] = "Улучшения"
L["Equipment Info"] = "Инфо об экипировке"
L["Error Frame"] = "Окно ошибок"
L["Everywhere"] = "Везде"
L["Fog of War"] = "Туман войны"
L["Grow direction"] = "Направление роста"
L["Inside Minimap"] = "Внутри миникарты"
L["Key Press Animation"] = "Анимация нажатия клавиш"
L["Minimap Button Grabber"] = "Сборщик кнопок миникарты"
L["Overlay Color"] = "Цвет наложения"
L["Reported by %s"] = "Сообщено от %s"
L["Rotation"] = "Вращение"
L["Set the height of Error Frame. Higher frame can show more lines at once."] = "Задает высоту окна ошибок. Высокое окно может отображать больше строк одновременно."
L["Set the width of Error Frame. Too narrow frame may cause messages to be split in several lines"] = "Задает ширину окна ошибок. Слишком узкое окно может переносить сообщения на несколько строк."
L["Show Everywhere"] = "Показывать везде"
L["Show on Arena."] = "Показывать на арене."
L["Show on Battleground."] = "Показывать на полях боя."
L["Smooth Animations"] = "Плавные анимации"
L["Smooth Scrolling"] = true
L["Lists and pages glide when you use the mouse wheel. Lists that only show whole rows, like the auction house, stay as they are."] = true
L["Take All"] = "Забрать все"
L["Take All Mail"] = "Забрать всю почту"
L["Take Cash"] = "Забрать деньги"
L["This addon has been disabled. You should install an updated version."] = "Эта модификация была отключена. Вам следует установить обновленную версию."
L["Where to show"] = "Где отображать"
L["seconds"] = "сек."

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
L["SHORT_LEVEL_TEMPLATE"] = "%s-го ур."
L["LEVEL_TEMPLATE"] = "%s-го уровня"
L["Last seen"] = "Не всети"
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
L["Zone Font"] = "Шрифт локации"
L["Enhanced Name"] = true
L["Colorize Name Only"] = true
L["Level Range Color"] = true
L["Level Text"] = "Текст уровня"
L["Hides the 'Level' or 'L' text."] = true
L["Short Level"] = "Короткий текст уровеня"
L["Class Text"] = "Текст класса"
L["Zone Text"] = "Текст локации"
L["Last Seen"] = "Последний вход"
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
L["Convert to"] = true
L["Clear"] = true
L["ElvUI Enhanced was updated. Please close the game completely and start it again."] = true
L["Lua Errors"] = true
L["The window with the lua errors like retail: a reload button, arrows to switch between the errors, and long errors are not cut off."] = true
L["Event Log"] = "Журнал событий"
L["Replaces the window of /etrace with the event log of retail: search, filters, pause, marks and a window you can resize."] = true
L["Log"] = true
L["Pause"] = "Пауза"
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
L["Time"] = "Время"
L["Open"] = true
L["Frame Stack"] = true
L["Upgrades /fstack like retail: ALT picks the next frame, SHIFT shows its textures and CTRL opens a window with everything about it. That window also opens with /tinspect."] = true
L["Textures"] = "Текстуры"
L["No textures here"] = true
L["ALT: next frame, SHIFT: textures, CTRL: inspect"] = true
L["Attributes"] = true
L["Type"] = true
L["Parent"] = "Родительский элемент"
L["Frame Strata"] = "Слой рамки"
L["Frame Level"] = "Уровень слоя рамки"
L["Draw Layer"] = true
L["Texture"] = "Текстура"
L["Text"] = "Текст"
L["Width"] = "Ширина"
L["Height"] = "Высота"
L["Scale"] = "Масштаб"
L["Alpha"] = "Прозрачность"
L["Point"] = "Точка привязки"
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
L["Modern Icons"] = "Современные значки"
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
L["Tooltip Position"] = "Положение подсказки"
L["ElvUI Default"] = "По умолчанию ElvUI"
L["Left-click tells your group, right-click hides it from the bar."] = true
L["Show Hidden Again"] = true
L["It is hidden while nothing is on cooldown."] = "Она скрыта, пока ничего не восстанавливается."
L["Shows the bar with some of your spells for a few seconds."] = "Показывает панель с несколькими вашими заклинаниями на несколько секунд."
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
L["You've Reached"] = "Вы достигли"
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