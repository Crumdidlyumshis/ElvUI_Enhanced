local E = unpack(ElvUI); --Import: Engine, Locales, PrivateDB, ProfileDB, GlobalDB
local L = E.Libs.ACL:NewLocale("ElvUI", "ptBR")

-- DESC locales
L["ENH_LOGIN_MSG"] = "Você está a usar |cff1784d1ElvUI|r |cff1784d1Enhanced|r |cffff8000(WotLK)|r versão %s%s|r."
L["WATCHFRAME_DESC"] = "Adjust the settings for the visibility of the watchframe (questlog) to your personal preference."

-- Incompatibility
L["GearScore '3.1.20b - Release' is not for WotLK. Download 3.1.7. Disable this version?"] = "GearScore '3.1.20b - Release' não é para o WotLK. Baixe a versão 3.1.7. Desativar esta versão?"

-- AddOn List
L["Enable All"] = "Habilitar Todos"
L["Dependencies: "] = "Dependências: "
L["Disable All"] = "Desabilitar Todos"
L["Load AddOn"] = "Carregar AddOn"
L["Requires Reload"] = "Requer Recarregamento"

-- Chat
L["Filter DPS meters Spam"] = "Filtrar Spam de Medidores de DPS"
L["Replaces reports from damage meters with a clickable hyperlink to reduce chat spam"] = "Substitui relatórios de medidores de dano por um hyperlink clicável para reduzir o spam no bate-papo"

-- Datatext
L["Distance"] = "Distância"
L["Target Range"] = "Distância do Alvo"

-- Death Recap
L["%s %s"] = "%s %s"
L["%s by %s"] = "%s de %s"
L["%s sec before death at %s%% health."] = "%s seg antes da morte com %s%% de vida."
L["(%d Absorbed)"] = "(%d Absorvido)"
L["(%d Blocked)"] = "(%d Bloqueado)"
L["(%d Overkill)"] = "(%d de Excesso)"
L["(%d Resisted)"] = "(%d Resistido)"
L["Death Recap unavailable."] = "Resumo da Morte indisponível."
L["Death Recap"] = "Resumo da Morte"
L["Killing blow at %s%% health."] = "Golpe fatal com %s%% de vida."
L["You died."] = "Você morreu."

-- Decline Duels
L["Auto decline all duels"] = "Recusar automaticamente todos os duelos"
L["Decline Duel"] = "Recusar Duelo"
L["Declined duel request from "] = "Pedido de duelo recusado de "

-- Enhanced Character Frame / Paperdoll Backgrounds
L["Character Background"] = "Fundo do Personagem"
L["Enhanced Character Frame"] = "Quadro de Personagem Aprimorado"
L["Enhanced Model Frames"] = "Quadros de Modelo Aprimorados"
L["Inspect Background"] = "Fundo de Inspeção"
L["Paperdoll Backgrounds"] = "Fundos da Janela do Personagem"
L["Pet Background"] = "Fundo do Mascote"

-- Equipment
L["Damaged Only"] = "Só Danificados"
L["Enable/Disable the display of durability information on the character screen."] = "Activar/desactivar a informação de durabilidade no ecrã de informação do personagem."
L["Enable/Disable the display of item levels on the character screen."] = "Habilitar/Desabilitar a exibição do nível dos itens na janela do personagem."
L["Quality Color"] = "Cor de Qualidade"

-- General
L["Add button to Dressing Room frame with ability to undress model."] = "Adiciona um botão à janela do Provador com a capacidade de despir o modelo."
L["Add button to Trainer frame with ability to train all available skills in one click."] = "Adiciona um botão à janela do Treinador com a capacidade de treinar todas as habilidades disponíveis em um clique."
L["Alt-Click Merchant"] = "Alt-Clique no Vendedor"
L["Already Known"] = "Já Conhecido"
L["Animated Achievement Bars"] = "Barras de Conquistas Animadas"
L["Automatically release body when killed inside a battleground."] = "Automaticamente libertar o corpo quando morto num campo de batalha."
L["Automatically select the quest reward with the highest vendor sell value."] = "Selecionar automaticamente a recompensa de missão com o maior valor de venda ao vendedor."
L["Change color of item icons which already known."] = "Mudar a cor dos ícones de itens já conhecidos."
L["Changes the transparency of all the movers."] = "Muda a transparência de todos os movedores."
L["Display quest levels at Quest Log."] = "Mostrar o nível das missões no Registro de Missões."
L["Hide Zone Text"] = "Esconder o Texto de Zona"
L["Holding Alt key while buying something from vendor will now buy an entire stack."] = "Segurar a tecla Alt ao comprar algo de um vendedor agora comprará uma pilha inteira."
L["Mover Transparency"] = "Transparência dos Movedores"
L["PvP Autorelease"] = "Auto-libertar em JxJ"
L["Select Quest Reward"] = "Selecionar Recompensa de Missão"
L["Show Quest Level"] = "Mostrar Nível das Missões"
L["Track Reputation"] = "Controlar Reputação"
L["Train All Button"] = "Botão de Treinar Tudo"
L["Undress Button"] = "Botão de Despir"
L["Undress"] = "Despir"

-- HD Models Portrait Fix
L["Debug"] = "Depuração"
L["Models to fix"] = "Modelos a corrigir"
L["Portrait HD Fix"] = "Correção de Retratos HD"
L["Print to chat model names of units with enabled 3D portraits."] = "Imprime no bate-papo os nomes dos modelos das unidades com retratos 3D habilitados."

-- Interrupt Tracker
L["Interrupt Tracker"] = "Rastreador de Interrupções"

-- Nameplates
L["Cache Unit Class"] = "Armazenar Classe das Unidades em Cache"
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
L["Above Minimap"] = "Acima do Minimapa"
L["Combat Hide"] = "Esconder em Combate"
L["FadeIn Delay"] = "Atraso para Reaparecer"
L["Hide minimap while in combat."] = "Esconder o minimapa durante o combate."
L["Show Location Digits"] = "Mostrar Dígitos da Localização"
L["Toggle Location Digits."] = "Alternar os Dígitos da Localização."
L["Location Digits"] = "Dígitos da Localização"
L["Location Panel"] = "Painel de Localização"
L["Number of digits for map location."] = "Número de dígitos para a localização no mapa."
L["The time to wait before fading the minimap back in after combat hide. (0 = Disabled)"] = "O tempo de espera antes de o minimapa reaparecer após ser escondido em combate. (0 = Desabilitado)"
L["Toggle Location Panel."] = "Alternar o Painel de Localização."

-- Timer Tracker
L["Timer Tracker"] = "Rastreador de Temporizadores"
L["Hook DBM"] = "Integrar com o DBM"

-- Tooltip
L["Check Player"] = "Verificar Jogador"
L["Check achievement completion instead of boss kill stats.\nSome servers log incorrect boss kill statistics, this is an alternative way to get player progress."] = "Verificar a conclusão de conquistas em vez das estatísticas de chefes mortos.\nAlguns servidores registram estatísticas incorretas de chefes mortos, esta é uma forma alternativa de obter o progresso do jogador."
L["Icecrown Citadel"] = "Cidadela da Coroa de Gelo"
L["Progress Info"] = "Informações de Progresso"
L["Ruby Sanctum"] = "Santuário Rubi"
L["Show/Hides an Icon for Achievements on the Tooltip."] = "Mostra/Esconde um Ícone para Conquistas na Dica."
L["Show/Hides an Icon for Items on the Tooltip."] = "Mostra/Esconde um Ícone para Itens na Dica."
L["Show/Hides an Icon for Spells on the Tooltip."] = "Mostra/Esconde um Ícone para Feitiços na Dica."
L["Show/Hides an Icon for Spells and Items on the Tooltip."] = "Mostra/Esconde um Ícone para Feitiços e Itens na Dica."
L["Tiers"] = "Tiers"
L["Tooltip Icon"] = "Ícone da Dica"
L["Trial of the Crusader"] = "Provação do Cruzado"
L["Ulduar"] = "Ulduar"

-- Movers
L["Loss Control"] = "Perda de Controle"
L["Player Portrait"] = "Retrato do Jogador"
L["Target Portrait"] = "Retrato do Alvo"

-- Loss Control
L["CC"] = "CC"
L["Disarm"] = "Desarme"
L["Lose Control"] = "Perda de Controle"
L["PvE"] = "JxA"
L["Root"] = "Enraizamento"
L["Silence"] = "Silêncio"
L["Snare"] = "Lentidão"

-- Unitframes
L["Class Icons"] = "Ícones de Classe"
L["Detached Height"] = "Altura Desanexada"
L["Show class icon for units."] = "Mostrar o ícone de classe para as unidades."

-- WatchFrame
L["Hidden"] = "Escondido"
L["Collapsed"] = "Recolhido"
L["City (Resting)"] = "Cidade (Descansando)"
L["PvP"] = "JxJ"
L["Party"] = "Grupo"
L["Raid"] = "Raide"
L["Color quests by difficulty and progress in the Quest Tracker."] = "Colorir as missões por dificuldade e progresso no Rastreador de Missões."
L["Colorize Quests"] = "Colorir Missões"
L["All Objectives"] = "Todos os objetivos"
L["Retail Style"] = "Estilo retail"
L["Shows quests and achievements in sections of their own, which can be collapsed, with quests on top."] = "Mostra missões e conquistas em seções próprias, que podem ser recolhidas, com as missões no topo."
L["Display quest levels at Quest Tracker."] = "Mostrar o nível das missões no Rastreador de Missões."

--
L["Drag"] = "Arrastar"
L["Left-click on character and drag to rotate."] = "Clique com o botão esquerdo no personagem e arraste para girar."
L["Mouse Wheel Down"] = "Roda do Mouse para Baixo"
L["Mouse Wheel Up"] = "Roda do Mouse para Cima"
L["Reset Position"] = "Redefinir Posição"
L["Right-click on character and drag to move it within the window."] = "Clique com o botão direito no personagem e arraste para movê-lo dentro da janela."
L["Rotate Left"] = "Girar para a Esquerda"
L["Rotate Right"] = "Girar para a Direita"
L["Zoom In"] = "Aproximar"
L["Zoom Out"] = "Afastar"

--
L["Character Stats"] = "Atributos do Personagem"
L["Damage Per Second"] = "DPS"
L["Equipment Manager"] = "Gerenciador de Equipamento"
L["Hide Character Information"] = "Esconder Informações do Personagem"
L["Hide Pet Information"] = "Esconder Informações do Mascote"
L["Item Level"] = "Nível de Item"
L["New Set"] = "Novo Conjunto"
L["Resistance"] = "Resistência"
L["Show Character Information"] = "Mostrar Informações do Personagem"
L["Show Pet Information"] = "Mostrar Informações do Mascote"
L["Titles"] = "Títulos"
L["Total Companions"] = "Total de Companheiros"
L["Total Mounts"] = "Total de Montarias"


L["%d mails\nShift-Click to remove empty mails."] = "%d correios\nShift-Clique para remover correios vazios."
L["Cache Unit Guilds / NPC Titles"] = "Armazenar Guildas das Unidades / Títulos de NPCs em Cache"
L["Check Achievements"] = "Verificar Conquistas"
L["Collected "] = "Coletado "
L["Collection completed."] = "Coleta concluída."
L["Collection stopped, inventory is full."] = "Coleta interrompida, o inventário está cheio."
L["Compact mode"] = "Modo compacto"
L["Companion Background"] = "Fundo do Companheiro"
L["Desaturate"] = "Desaturar"
L["Detached Portrait"] = "Retrato Desanexado"
L["Dressing Room"] = "Provador"
L["Enhanced"] = "Enhanced"
L["Equipment Info"] = "Informações de Equipamento"
L["Error Frame"] = "Quadro de Erros"
L["Everywhere"] = "Em Todo Lugar"
L["Fog of War"] = "Névoa de Guerra"
L["Grow direction"] = "Direção de crescimento"
L["Inside Minimap"] = "Dentro do Minimapa"
L["Key Press Animation"] = "Animação ao Pressionar Tecla"
L["Minimap Button Grabber"] = "Agrupador de Botões do Minimapa"
L["Overlay Color"] = "Cor da Sobreposição"
L["Reported by %s"] = "Reportado por %s"
L["Rotation"] = "Rotação"
L["Set the height of Error Frame. Higher frame can show more lines at once."] = "Define a altura do Quadro de Erros. Um quadro mais alto pode mostrar mais linhas de uma vez."
L["Set the width of Error Frame. Too narrow frame may cause messages to be split in several lines"] = "Define a largura do Quadro de Erros. Um quadro muito estreito pode fazer com que as mensagens sejam divididas em várias linhas"
L["Show Everywhere"] = "Mostrar em Todo Lugar"
L["Show on Arena."] = "Mostrar na Arena."
L["Show on Battleground."] = "Mostrar no Campo de Batalha."
L["Smooth Animations"] = "Animações Suaves"
L["Take All"] = "Pegar Tudo"
L["Take All Mail"] = "Pegar Todo o Correio"
L["Take Cash"] = "Pegar Dinheiro"
L["This addon has been disabled. You should install an updated version."] = "Este addon foi desativado. Você deve instalar uma versão atualizada."
L["Where to show"] = "Onde mostrar"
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
L["Event Log"] = "Registros de Eventos"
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
L["Time"] = "Tempo"
L["Open"] = true
L["Frame Stack"] = true
L["Upgrades /fstack like retail: ALT picks the next frame, SHIFT shows its textures and CTRL opens a window with everything about it. That window also opens with /tinspect."] = true
L["Textures"] = "Texturas"
L["No textures here"] = true
L["ALT: next frame, SHIFT: textures, CTRL: inspect"] = true
L["Attributes"] = true
L["Type"] = true
L["Parent"] = "Parente"
L["Frame Strata"] = "Camada do Quadro"
L["Frame Level"] = "Quadro de Level"
L["Draw Layer"] = true
L["Texture"] = "Textura"
L["Text"] = "Texto"
L["Width"] = "Comprimento"
L["Height"] = "Altura"
L["Scale"] = "Escala"
L["Alpha"] = "Transparência"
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
L["Modern Icons"] = "Ícones modernos"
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
L["Tooltip Position"] = "Posição da dica"
L["ElvUI Default"] = "Padrão do ElvUI"
L["Left-click tells your group, right-click hides it from the bar."] = true
L["Show Hidden Again"] = true
L["It is hidden while nothing is on cooldown."] = "Fica oculta enquanto nada estiver em recarga."
L["Shows the bar with some of your spells for a few seconds."] = "Mostra a barra com alguns dos seus feitiços por alguns segundos."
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
L["You've Reached"] = "Você alcançou"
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