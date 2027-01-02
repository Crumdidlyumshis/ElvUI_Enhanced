local E = unpack(ElvUI); --Import: Engine, Locales, PrivateDB, ProfileDB, GlobalDB
local L = E.Libs.ACL:NewLocale("ElvUI", "esMX")

-- DESC locales
L["ENH_LOGIN_MSG"] = "You are using |cff1784d1ElvUI Enhanced|r |cffff8000(WotLK)|r version %s%s|r."
L["WATCHFRAME_DESC"] = "Adjust the settings for the visibility of the watchframe (questlog) to your personal preference."

-- Incompatibility
L["GearScore '3.1.20b - Release' is not for WotLK. Download 3.1.7. Disable this version?"] = "GearScore '3.1.20b - Release' no es para WotLK. Descarga la 3.1.7. ¿Desactivar esta versión?"

-- AddOn List
L["Enable All"] = "Habilitar Todo"
L["Dependencies: "] = "Dependencias: "
L["Disable All"] = "Deshabilitar Todo"
L["Load AddOn"] = "Cargar AddOn"
L["Requires Reload"] = "Requiere Recargar"

-- Chat
L["Filter DPS meters Spam"] = "Filtrar Spam de los Medidores de DPS"
L["Replaces reports from damage meters with a clickable hyperlink to reduce chat spam"] = "Reemplaza los reportes de los medidores de daño con un hipervínculo clicable para reducir el spam del chat"

-- Datatext
L["Distance"] = "Distancia"
L["Target Range"] = "Alcance del Objetivo"

-- Death Recap
L["%s %s"] = "%s %s"
L["%s by %s"] = "%s de %s"
L["%s sec before death at %s%% health."] = "%s seg antes de la muerte con %s%% de salud."
L["(%d Absorbed)"] = "(%d Absorbido)"
L["(%d Blocked)"] = "(%d Bloqueado)"
L["(%d Overkill)"] = "(%d de Exceso)"
L["(%d Resisted)"] = "(%d Resistido)"
L["Death Recap unavailable."] = "Resumen de Muerte no disponible."
L["Death Recap"] = "Resumen de Muerte"
L["Killing blow at %s%% health."] = "Golpe de gracia con %s%% de salud."
L["You died."] = "Has muerto."

-- Decline Duels
L["Auto decline all duels"] = "Rechazar automáticamente todos los duelos"
L["Decline Duel"] = "Rechazar Duelo"
L["Declined duel request from "] = "Duelo rechazado de "

-- Enhanced Character Frame / Paperdoll Backgrounds
L["Character Background"] = "Fondo de Personaje"
L["Enhanced Character Frame"] = "Marco de Personaje Mejorado"
L["Enhanced Model Frames"] = "Marcos de Modelo Mejorados"
L["Inspect Background"] = "Fondo de Inspección"
L["Paperdoll Backgrounds"] = "Fondos del Panel de Personaje"
L["Pet Background"] = "Fondo de Mascota"

-- Equipment
L["Damaged Only"] = "Sólo Dañados"
L["Enable/Disable the display of durability information on the character screen."] = "Habilitar/Deshabilitar la visualización de la información de durabilidad en la ventana de personaje."
L["Enable/Disable the display of item levels on the character screen."] = "Habilitar/Deshabilitar la visualización de los niveles de objeto en la ventana de personaje."
L["Quality Color"] = "Color de Calidad"

-- General
L["Add button to Dressing Room frame with ability to undress model."] = "Añade un botón al marco del Probador con la capacidad de desvestir al modelo."
L["Add button to Trainer frame with ability to train all available skills in one click."] = "Añade un botón al marco del Entrenador con la capacidad de entrenar todas las habilidades disponibles en un clic."
L["Alt-Click Merchant"] = "Alt-Clic en el Mercader"
L["Already Known"] = "Ya Conocido"
L["Animated Achievement Bars"] = "Barras de Logros Animadas"
L["Automatically release body when killed inside a battleground."] = "Libera automáticamente el espíritu cuando te matan dentro de un campo de batalla."
L["Automatically select the quest reward with the highest vendor sell value."] = "Selecciona automáticamente la recompensa de misión con el mayor valor de venta al vendedor."
L["Change color of item icons which already known."] = "Cambia el color de los iconos de los objetos ya conocidos."
L["Changes the transparency of all the movers."] = "Cambia la transparencia de todos los fijadores."
L["Display quest levels at Quest Log."] = "Muestra los niveles de las misiones en el Registro de Misiones."
L["Hide Zone Text"] = "Ocultar Texto de Zona"
L["Holding Alt key while buying something from vendor will now buy an entire stack."] = "Mantener la tecla Alt al comprar algo de un vendedor ahora comprará un montón completo."
L["Mover Transparency"] = "Transparencia de los Fijadores"
L["PvP Autorelease"] = "Liberación Automática en PvP"
L["Select Quest Reward"] = "Seleccionar Recompensa de Misión"
L["Show Quest Level"] = "Mostrar Nivel de Misión"
L["Track Reputation"] = "Seguimiento de Reputación"
L["Train All Button"] = "Botón de Entrenar Todo"
L["Undress Button"] = "Botón de Desvestir"
L["Undress"] = "Desvestir"

-- HD Models Portrait Fix
L["Debug"] = "Depuración"
L["Models to fix"] = "Modelos a corregir"
L["Portrait HD Fix"] = "Corrección de Retratos HD"
L["Print to chat model names of units with enabled 3D portraits."] = "Imprime en el chat los nombres de los modelos de las unidades con retratos 3D habilitados."

-- Interrupt Tracker
L["Interrupt Tracker"] = "Rastreador de Interrupciones"

-- Nameplates
L["Cache Unit Class"] = "Guardar en Caché la Clase de las Unidades"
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
L["Above Minimap"] = "Encima del Minimapa"
L["Combat Hide"] = "Ocultar en Combate"
L["FadeIn Delay"] = "Retraso de Aparición"
L["Hide minimap while in combat."] = "Oculta el minimapa mientras estás en combate."
L["Show Location Digits"] = "Mostrar Dígitos de Ubicación"
L["Toggle Location Digits."] = "Mostrar/Ocultar los dígitos de ubicación."
L["Location Digits"] = "Dígitos de Ubicación"
L["Location Panel"] = "Panel de Ubicación"
L["Number of digits for map location."] = "Número de dígitos para la ubicación en el mapa."
L["The time to wait before fading the minimap back in after combat hide. (0 = Disabled)"] = "El tiempo de espera antes de que el minimapa reaparezca después de ocultarse en combate. (0 = Desactivado)"
L["Toggle Location Panel."] = "Mostrar/Ocultar el Panel de Ubicación."

-- Timer Tracker
L["Timer Tracker"] = "Rastreador de Temporizadores"
L["Hook DBM"] = "Enganchar DBM"

-- Tooltip
L["Check Player"] = "Comprobar Jugador"
L["Check achievement completion instead of boss kill stats.\nSome servers log incorrect boss kill statistics, this is an alternative way to get player progress."] = "Comprueba los logros completados en lugar de las estadísticas de jefes matados.\nAlgunos servidores registran estadísticas de muertes de jefes incorrectas; esta es una forma alternativa de obtener el progreso del jugador."
L["Icecrown Citadel"] = "Ciudadela de la Corona de Hielo"
L["Progress Info"] = "Información de Progreso"
L["Ruby Sanctum"] = "El Sagrario Rubí"
L["Show/Hides an Icon for Achievements on the Tooltip."] = "Muestra/Oculta un icono para los logros en la descripción emergente."
L["Show/Hides an Icon for Items on the Tooltip."] = "Muestra/Oculta un icono para los objetos en la descripción emergente."
L["Show/Hides an Icon for Spells on the Tooltip."] = "Muestra/Oculta un icono para los hechizos en la descripción emergente."
L["Show/Hides an Icon for Spells and Items on the Tooltip."] = "Muestra/Oculta un icono para los hechizos y objetos en la descripción emergente."
L["Tiers"] = true
L["Tooltip Icon"] = "Icono de Descripción Emergente"
L["Trial of the Crusader"] = "Prueba del Cruzado"
L["Ulduar"] = "Ulduar"

-- Movers
L["Loss Control"] = "Pérdida de Control"
L["Player Portrait"] = "Retrato del Jugador"
L["Target Portrait"] = "Retrato del Objetivo"

-- Loss Control
L["CC"] = "CC"
L["Disarm"] = "Desarme"
L["Lose Control"] = "Pérdida de Control"
L["PvE"] = "PvE"
L["Root"] = "Inmovilice"
L["Silence"] = "Silencio"
L["Snare"] = "Trampa"

-- Unitframes
L["Class Icons"] = "Iconos de Clase"
L["Detached Height"] = "Altura de Separación"
L["Show class icon for units."] = "Muestra el icono de clase para las unidades."

-- WatchFrame
L["Hidden"] = "Oculto"
L["Collapsed"] = "Contraído"
L["City (Resting)"] = "Ciudad (Descansando)"
L["PvP"] = "PvP"
L["Party"] = "Grupo"
L["Raid"] = "Banda"
L["Color quests by difficulty and progress in the Quest Tracker."] = "Colorea las misiones por dificultad y progreso en el Rastreador de Misiones."
L["Colorize Quests"] = "Colorear Misiones"
L["All Objectives"] = "Todos los objetivos"
L["Retail Style"] = "Estilo retail"
L["Shows quests and achievements in sections of their own, which can be collapsed, with quests on top."] = "Muestra las misiones y los logros en secciones propias que se pueden contraer, con las misiones arriba."
L["Display quest levels at Quest Tracker."] = "Muestra los niveles de las misiones en el Rastreador de Misiones."

--
L["Drag"] = "Arrastrar"
L["Left-click on character and drag to rotate."] = "Haz clic izquierdo en el personaje y arrastra para rotarlo."
L["Mouse Wheel Down"] = "Rueda del Ratón hacia Abajo"
L["Mouse Wheel Up"] = "Rueda del Ratón hacia Arriba"
L["Reset Position"] = "Reestablecer Posición"
L["Right-click on character and drag to move it within the window."] = "Haz clic derecho en el personaje y arrastra para moverlo dentro de la ventana."
L["Rotate Left"] = "Rotar a la Izquierda"
L["Rotate Right"] = "Rotar a la Derecha"
L["Zoom In"] = "Acercar"
L["Zoom Out"] = "Alejar"

--
L["Character Stats"] = "Estadísticas de Personaje"
L["Damage Per Second"] = "DPS"
L["Equipment Manager"] = "Gestor de Equipamiento"
L["Hide Character Information"] = "Ocultar Información del Personaje"
L["Hide Pet Information"] = "Ocultar Información de la Mascota"
L["Item Level"] = "Nivel de Objeto"
L["New Set"] = "Nuevo Conjunto"
L["Resistance"] = "Resistencia"
L["Show Character Information"] = "Mostrar Información del Personaje"
L["Show Pet Information"] = "Mostrar Información de la Mascota"
L["Titles"] = "Títulos"
L["Total Companions"] = "Total de Compañeros"
L["Total Mounts"] = "Total de Monturas"


L["%d mails\nShift-Click to remove empty mails."] = "%d correos\nShift-Clic para eliminar los correos vacíos."
L["Cache Unit Guilds / NPC Titles"] = "Guardar en Caché Hermandades de Unidades / Títulos de PNJ"
L["Check Achievements"] = "Comprobar Logros"
L["Collected "] = "Recogido "
L["Collection completed."] = "Recogida completada."
L["Collection stopped, inventory is full."] = "Recogida detenida, el inventario está lleno."
L["Compact mode"] = "Modo compacto"
L["Companion Background"] = "Fondo de Compañero"
L["Desaturate"] = "Desaturar"
L["Detached Portrait"] = "Retrato Separado"
L["Dressing Room"] = "Probador"
L["Enhanced"] = true
L["Equipment Info"] = "Información de Equipamiento"
L["Error Frame"] = "Marco de Errores"
L["Everywhere"] = "En Todas Partes"
L["Fog of War"] = "Niebla de Guerra"
L["Grow direction"] = "Dirección de crecimiento"
L["Inside Minimap"] = "Dentro del Minimapa"
L["Key Press Animation"] = "Animación al Presionar Teclas"
L["Minimap Button Grabber"] = "Recolector de Botones del Minimapa"
L["Overlay Color"] = "Color de Recubrimiento"
L["Reported by %s"] = "Reportado por %s"
L["Rotation"] = "Rotación"
L["Set the height of Error Frame. Higher frame can show more lines at once."] = "Establece la altura del Marco de Errores. Un marco más alto puede mostrar más líneas a la vez."
L["Set the width of Error Frame. Too narrow frame may cause messages to be split in several lines"] = "Establece el ancho del Marco de Errores. Un marco demasiado estrecho puede hacer que los mensajes se dividan en varias líneas"
L["Show Everywhere"] = "Mostrar en Todas Partes"
L["Show on Arena."] = "Mostrar en Arena."
L["Show on Battleground."] = "Mostrar en Campo de Batalla."
L["Smooth Animations"] = "Animaciones Suaves"
L["Take All"] = "Recoger Todo"
L["Take All Mail"] = "Recoger Todo el Correo"
L["Take Cash"] = "Recoger el Dinero"
L["This addon has been disabled. You should install an updated version."] = "Este addon ha sido desactivado. Deberías instalar una versión actualizada."
L["Where to show"] = "Dónde mostrar"
L["seconds"] = "segundos"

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
L["Event Log"] = "Registro de Eventos"
L["Replaces the window of /etrace with the event log of retail: search, filters, pause, marks and a window you can resize."] = true
L["Log"] = true
L["Pause"] = true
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
L["Time"] = "Tiempo"
L["Open"] = true
L["Frame Stack"] = true
L["Upgrades /fstack like retail: ALT picks the next frame, SHIFT shows its textures and CTRL opens a window with everything about it. That window also opens with /tinspect."] = true
L["Textures"] = "Texturas"
L["No textures here"] = true
L["ALT: next frame, SHIFT: textures, CTRL: inspect"] = true
L["Attributes"] = true
L["Type"] = true
L["Parent"] = true
L["Frame Strata"] = true
L["Frame Level"] = true
L["Draw Layer"] = true
L["Texture"] = "Textura"
L["Text"] = "Texto"
L["Width"] = "Anchura"
L["Height"] = "Altura"
L["Scale"] = true
L["Alpha"] = "Transparencia"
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
L["Modern Icons"] = "Iconos modernos"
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
L["Tooltip Position"] = "Posición del tooltip"
L["ElvUI Default"] = "Predeterminado de ElvUI"
L["Left-click tells your group, right-click hides it from the bar."] = true
L["Show Hidden Again"] = true
L["It is hidden while nothing is on cooldown."] = "Se oculta mientras no haya nada en reutilización."
L["Shows the bar with some of your spells for a few seconds."] = "Muestra la barra con algunos de tus hechizos durante unos segundos."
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
L["You've Reached"] = "Has alcanzado"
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