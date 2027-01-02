local E = unpack(ElvUI); --Import: Engine, Locales, PrivateDB, ProfileDB, GlobalDB
local L = E.Libs.ACL:NewLocale("ElvUI", "deDE")

-- DESC locales
L["ENH_LOGIN_MSG"] = "Sie verwenden |cff1784d1ElvUI|r |cff1784d1Enhanced|r |cffff8000(WotLK)|r Version %s%s|r."
L["WATCHFRAME_DESC"] = "Passen Sie die Einstellungen des Watchframe (Questlog) nach ihren Wünschen an."

-- Incompatibility
L["GearScore '3.1.20b - Release' is not for WotLK. Download 3.1.7. Disable this version?"] = true

-- AddOn List
L["Enable All"] = "Alle aktivieren"
L["Dependencies: "] = "Abhängigkeiten"
L["Disable All"] = "Alle deaktivieren"
L["Load AddOn"] = "Lade AddOn"
L["Requires Reload"] = "Benötigt Reload"

-- Chat
L["Filter DPS meters Spam"] = "Spam von DPS-Metern filtern"
L["Replaces reports from damage meters with a clickable hyperlink to reduce chat spam"] = true

-- Datatext
L["Distance"] = "Entfernung"
L["Target Range"] = "Zielreichweite"

-- Death Recap
L["%s %s"] = true
L["%s by %s"] = "%s durch %s"
L["%s sec before death at %s%% health."] = "%s Sekunden vor Tod bei %s%% Gesundheit."
L["(%d Absorbed)"] = "(%d Absorbiert)"
L["(%d Blocked)"] = "(%d Geblockt)"
L["(%d Overkill)"] = "(%d Über dem Tod)"
L["(%d Resisted)"] = "(%d Widerstanden)"
L["Death Recap unavailable."] = "Todesursache nicht verfügbar."
L["Death Recap"] = "Todesursache"
L["Killing blow at %s%% health."] = "Todesstoß bei %s%% Gesundheit."
L["You died."] = "Du bist gestorben."

-- Decline Duels
L["Auto decline all duels"] = "Auto-Ablehnen von allen Duellen"
L["Decline Duel"] = "Duell ablehnen"
L["Declined duel request from "] = "Duellaufforderung abgelehnt von "

-- Enhanced Character Frame / Paperdoll Backgrounds
L["Character Background"] = true
L["Enhanced Character Frame"] = true
L["Enhanced Model Frames"] = true
L["Inspect Background"] = true
L["Paperdoll Backgrounds"] = true
L["Pet Background"] = true

-- Equipment
L["Damaged Only"] = "Nur Beschädigte"
L["Enable/Disable the display of durability information on the character screen."] = "Anzeige der Haltbarkeit im Charakterfenster."
L["Enable/Disable the display of item levels on the character screen."] = "Anzeige von Gegenstandsstufen im Charakterfenster aktivieren / deaktivieren."
L["Quality Color"] = "Qualitätsfarbe"

-- General
L["Add button to Dressing Room frame with ability to undress model."] = true
L["Add button to Trainer frame with ability to train all available skills in one click."] = true
L["Alt-Click Merchant"] = true
L["Already Known"] = true
L["Animated Achievement Bars"] = true
L["Automatically release body when killed inside a battleground."] = "Gibt automatisch Ihren Geist frei, wenn Sie auf dem Schlachtfeld getötet wurden."
L["Automatically select the quest reward with the highest vendor sell value."] = "Wählt automatisch die Questbelohnung mit dem höchsten Wiederverkaufswert beim Händler"
L["Change color of item icons which already known."] = true
L["Changes the transparency of all the movers."] = "Ändere die Transparenz aller Ankerpukte"
L["Display quest levels at Quest Log."] = "Questlevel im Questlog anzeigen."
L["Hide Zone Text"] = "Zonentext verstecken"
L["Holding Alt key while buying something from vendor will now buy an entire stack."] = true
L["Mover Transparency"] = "Transparenz Ankerpunkte"
L["PvP Autorelease"] = "Automatische Freigabe im PvP"
L["Select Quest Reward"] = "Wähle Questbelohnung"
L["Show Quest Level"] = "Zeige Questlevel"
L["Track Reputation"] = "Ruf beobachten"
L["Train All Button"] = true
L["Undress Button"] = true
L["Undress"] = "Ausziehen"

-- HD Models Portrait Fix
L["Debug"] = true
L["Models to fix"] = true
L["Portrait HD Fix"] = true
L["Print to chat model names of units with enabled 3D portraits."] = true

-- Interrupt Tracker
L["Interrupt Tracker"] = true

-- Nameplates
L["Cache Unit Class"] = true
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
L["Above Minimap"] = "Oberhalb der Minimap"
L["Combat Hide"] = true
L["FadeIn Delay"] = "Einblendungsverzögerung"
L["Hide minimap while in combat."] = "Ausblenden der Minimap während des Kampfes."
L["Show Location Digits"] = "Koordinaten einblenden"
L["Toggle Location Digits."] = "Koordinaten ein- oder ausblenden."
L["Location Digits"] = "Koordinaten Nachkommastellen"
L["Location Panel"] = "Standort-Panel"
L["Number of digits for map location."] = "Anzahl der Nachkommastellen der Koordinaten."
L["The time to wait before fading the minimap back in after combat hide. (0 = Disabled)"] = "Die Zeit vor dem wieder Einblenden der Minimap nach dem Kampf. (0 = deaktiviert)"
L["Toggle Location Panel."] = "Umschalten des Standort-Panels"

-- Timer Tracker
L["Timer Tracker"] = true
L["Hook DBM"] = true

-- Tooltip
L["Check Player"] = true
L["Check achievement completion instead of boss kill stats.\nSome servers log incorrect boss kill statistics, this is an alternative way to get player progress."] = true
L["Icecrown Citadel"] = true
L["Progress Info"] = true
L["Ruby Sanctum"] = true
L["Show/Hides an Icon for Achievements on the Tooltip."] = "Icon für Erfolge am Tooltip anzeigen oder ausblenden."
L["Show/Hides an Icon for Items on the Tooltip."] = "Icon für Gegenstände am Tooltip anzeigen oder ausblenden."
L["Show/Hides an Icon for Spells on the Tooltip."] = "Icon für Zauber am Tooltip anzeigen oder ausblenden."
L["Show/Hides an Icon for Spells and Items on the Tooltip."] = "Icon für Zauber oder Gegenstände am Tooltip anzeigen oder ausblenden."
L["Tiers"] = true
L["Tooltip Icon"] = true
L["Trial of the Crusader"] = true
L["Ulduar"] = true

-- Movers
L["Loss Control"] = "Kontrollverlust"
L["Player Portrait"] = "Spieler-Portrait"
L["Target Portrait"] = "Ziel-Portrait"

-- Loss Control
L["CC"] = "CC"
L["Disarm"] = "Entwaffnen"
L["Lose Control"] = true
L["PvE"] = "PvE"
L["Root"] = "Wurzeln"
L["Silence"] = "Stille"
L["Snare"] = "Verlangsamung"

-- Unitframes
L["Class Icons"] = "Klassensymbole"
L["Detached Height"] = "Höhe loslösen"
L["Show class icon for units."] = "Zeige Klassensymbole für Einheiten"

-- WatchFrame
L["City (Resting)"] = "Stadt (erholend)"
L["Collapsed"] = "Eingeklappt"
L["Hidden"] = "Versteckt"
L["Party"] = "Gruppe"
L["PvP"] = "PvP"
L["Raid"] = "Schlachtzug"
L["Color quests by difficulty and progress in the Quest Tracker."] = true
L["Colorize Quests"] = true
L["All Objectives"] = "Alle Ziele"
L["Retail Style"] = "Retail-Stil"
L["Shows quests and achievements in sections of their own, which can be collapsed, with quests on top."] = "Zeigt Quests und Erfolge in eigenen Abschnitten, die sich einklappen lassen, mit den Quests oben."
L["Display quest levels at Quest Tracker."] = true

--
L["Drag"] = true
L["Left-click on character and drag to rotate."] = true
L["Mouse Wheel Down"] = true
L["Mouse Wheel Up"] = true
L["Reset Position"] = "Position zurücksetzen"
L["Right-click on character and drag to move it within the window."] = true
L["Rotate Left"] = true
L["Rotate Right"] = true
L["Zoom In"] = true
L["Zoom Out"] = true

--
L["Character Stats"] = true
L["Damage Per Second"] = "DPS"
L["Equipment Manager"] = true
L["Hide Character Information"] = true
L["Hide Pet Information"] = true
L["Item Level"] = "Itemlevel"
L["New Set"] = true
L["Resistance"] = true
L["Show Character Information"] = true
L["Show Pet Information"] = true
L["Titles"] = true
L["Total Companions"] = true
L["Total Mounts"] = true


L["%d mails\nShift-Click to remove empty mails."] = true
L["Cache Unit Guilds / NPC Titles"] = true
L["Check Achievements"] = true
L["Collected "] = true
L["Collection completed."] = true
L["Collection stopped, inventory is full."] = true
L["Compact mode"] = true
L["Companion Background"] = true
L["Desaturate"] = true
L["Detached Portrait"] = true
L["Dressing Room"] = true
L["Enhanced"] = true
L["Equipment Info"] = true
L["Error Frame"] = true
L["Everywhere"] = true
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
L["Smooth Animations"] = true
L["Take All"] = true
L["Take All Mail"] = true
L["Take Cash"] = true
L["This addon has been disabled. You should install an updated version."] = true
L["Where to show"] = true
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
L["Event Log"] = "Eventlog"
L["Replaces the window of /etrace with the event log of retail: search, filters, pause, marks and a window you can resize."] = true
L["Log"] = true
L["Pause"] = true --No need to translate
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
L["Time"] = "Zeit"
L["Open"] = true
L["Frame Stack"] = true
L["Upgrades /fstack like retail: ALT picks the next frame, SHIFT shows its textures and CTRL opens a window with everything about it. That window also opens with /tinspect."] = true
L["Textures"] = "Texturen"
L["No textures here"] = true
L["ALT: next frame, SHIFT: textures, CTRL: inspect"] = true
L["Attributes"] = true
L["Type"] = true
L["Parent"] = true --No need to translate
L["Frame Strata"] = "Fensterschicht"
L["Frame Level"] = "Fensterebene"
L["Draw Layer"] = true
L["Texture"] = "Textur"
L["Text"] = "Text"
L["Width"] = "Breite"
L["Height"] = "Höhe"
L["Scale"] = "Skalierung"
L["Alpha"] = "Transparenz"
L["Point"] = true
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
L["Modern Icons"] = "Moderne Symbole"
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
L["Tooltip Position"] = "Tooltip-Position"
L["ElvUI Default"] = "ElvUI-Standard"
L["Left-click tells your group, right-click hides it from the bar."] = true
L["Show Hidden Again"] = true
L["It is hidden while nothing is on cooldown."] = "Sie ist ausgeblendet, solange keine Abklingzeit läuft."
L["Shows the bar with some of your spells for a few seconds."] = "Zeigt die Leiste für ein paar Sekunden mit einigen deiner Zauber."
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
L["You've Reached"] = "Ihr habt erreicht"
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