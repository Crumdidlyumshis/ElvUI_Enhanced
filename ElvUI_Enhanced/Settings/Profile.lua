local E, L, V, P, G = unpack(ElvUI)

P.enhanced = {
	general = {
		pvpAutoRelease = false,
		altBuyMaxStack = false,
		moverTransparancy = 0.8,
		showQuestLevel = false,
		declineduel = false,
		trainAllSkills = false,
		undressButton = false,
		alreadyKnown = false,
	},
	actionbar = {
		keyPressAnimation = {
			color = {r = 1, g = 1, b = 1},
			scale = 1.5,
			rotation = 90,
		}
	},
	auraReminder = {
		when = "ALWAYS",
		hideResting = true,
		classBuffs = true,
		weapons = true,
		custom = "",
		size = 40,
		spacing = 4,
		sound = "None"
	},
	blizzard = {
		dressUpFrame = {
			enable = false,
			multiplier = 1.25
		},
		errorFrame = {
			enable = false,
			width = 512,
			height = 60
		},
		takeAllMail = false
	},
	chat = {
		dpsLinks = false,
	},
	cooldownBar = {
		spells = true,
		pet = true,
		items = true,
		minDuration = 3,
		maxDuration = 600,
		size = 32,
		spacing = 4,
		maxIcons = 12,
		growth = "RIGHT",
		tooltips = true,
		tooltipAnchor = "ANCHOR_RIGHT",
		ignored = {}
	},
	friendToasts = {
		friends = true,
		guild = true,
		online = true,
		offline = true,
		combat = true,
		details = true,
		classIcon = true,
		animation = "SHINE",
		animationSpeed = 1,
		animationClassColor = false,
		animationRainbow = false,
		animationColor = {r = 1, g = 1, b = 1},
		sound = true,
		duration = 4,
		hideChat = true,
		broadcast = false
	},
	character = {
		animations = false,
		characterBackground = false,
		petBackground = false,
		inspectBackground = false,
		companionBackground = false,
		desaturateCharacter = false,
		desaturatePet = false,
		desaturateInspect = false,
		desaturateCompanion = false
	},
	equipment = {
		enable = false,
		font = "Homespun",
		fontSize = 10,
		fontOutline = "MONOCHROMEOUTLINE",
		itemlevel = {
			enable = true,
			qualityColor = true,
			position = "BOTTOMLEFT",
			xOffset = 1,
			yOffset = 4
		},
		durability = {
			enable = false,
			onlydamaged = true,
			position = "TOPLEFT",
			xOffset = 1,
			yOffset = 0
		}
	},
	map = {
		fogClear = {
			enable = false,
			color = {r = 0.5, g = 0.5, b = 0.5, a = 1}
		}
	},
	minimap = {
		location = false,
		showlocationdigits = true,
		locationdigits = 1,
		hideincombat = false,
		fadeindelay = 5,
		buttonGrabber = {
			backdrop = false,
			backdropSpacing = 1,
			mouseover = false,
			alpha = 1,
			buttonSize = 22,
			buttonSpacing = 0,
			buttonsPerRow = 1,
			growFrom = "TOPLEFT",
			strata = "LOW",
			visibility = "show",
			insideMinimap = {
				enable = true,
				position = "TOPLEFT",
				xOffset = -1,
				yOffset = 1
			}
		}
	},
	dragonOverlay = {
		design = "Classic",
		side = "RIGHT",
		layer = "BELOW",
		scale = 1,
		xOffset = 0,
		yOffset = 0,
		units = {
			target = true,
			focus = true,
			boss = true,
			player = false
		},
		elite = {style = "DRAGON", color = {r = 1, g = 0.78, b = 0.31}},
		rareelite = {style = "WINGED", color = {r = 0.8, g = 0.84, b = 0.9}},
		rare = {style = "DRAGON", color = {r = 0.8, g = 0.84, b = 0.9}},
		worldboss = {style = "WINGED", color = {r = 1, g = 0.78, b = 0.31}},
		player = {style = "WINGED", color = {r = 1, g = 0.78, b = 0.31}}
	},
	levelUp = {
		stats = true,
		talents = true,
		screenshot = false,
		scale = 1,
		duration = 5,
		font = "Expressway",
		fontOutline = "SHADOW",
		classColor = false,
		color = {r = 1, g = 0.82, b = 0}
	},
	trackingIcons = {
		texture = "Flags",
		custom = ""
	},
	lootConfirm = {
		confirmLoot = true,
		confirmRolls = true,
		autoGreed = false,
		autoDisenchant = false
	},
	mouseoverAuras = {
		buffs = true,
		debuffs = true,
		size = 24,
		spacing = 2,
		maxIcons = 8,
		xOffset = 20,
		yOffset = 20
	},
	movableFrames = {
		save = true,
		positions = {}
	},
	questSounds = {
		complete = "Quest Complete",
		objective = "Objective Complete",
		progress = "None"
	},
	nameplates = {
		smoothScale = true,
		keepTextSize = false,
		keepCastBarSize = false,
		keepAuraSize = false,
		classCache = false,
		chatBubbles = false,
		rememberTitles = false
	},
	tooltip = {
		tooltipIcon = {
			enable = false,
			tooltipIconSpells = true,
			tooltipIconItems = true,
			tooltipIconAchievements = true
		},
		progressInfo = {
			enable = false,
			checkAchievements = false,
			checkPlayer = false,
			modifier = "SHIFT",
			tiers = {
				["RS"] = true,
				["ICC"] = true,
				["ToC"] = true,
				["Ulduar"] = true
			}
		}
	},
	loseControl = {
		iconSize = 60,
		compactMode = false,
		CC = true,
		PvE = true,
		Silence = true,
		Disarm = true,
		Root = false,
		Snare = false
	},
	timerTracker = {
		enable = false,
		countdown = true,
		dbm = true,
		dbmTimerType = 3
	},
	interruptTracker = {
		size = 32,
		text = {
			enable = true,
			font = "PT Sans Narrow",
			fontSize = 10,
			fontOutline = "OUTLINE",
			position = "CENTER",
			xOffset = 0,
			yOffset = 0,
		}
	},
	unitframe = {
		portraitHDModelFix = {
			enable = false,
			debug = false,
			modelsToFix = ""
		},
		detachPortrait = {
			player = {
				enable = false,
				width = 54,
				height = 54
			},
			target = {
				enable = false,
				width = 54,
				height = 54
			}
		},
		units = {
			target = {
				classicon = {
					enable = false,
					size = 28,
					xOffset = -58,
					yOffset = -22
				}
			}
		}
	},
	watchframe = {
		enable = false,
		level = false,
		color = false,
		retail = false,
		city = "COLLAPSED",
		pvp = "HIDDEN",
		arena = "HIDDEN",
		party = "COLLAPSED",
		raid = "COLLAPSED"
	}
}

-- these were addons of their own, the names stay so that saved settings still work
P.visualProcs = {
	overlay = {
		enable = true,
		scale = 0.8,
		disableSound = false,
	},
	buttonGlow = {
		enable = true,
	},
}

P.unitframe.units.player.swingbar = {
	enable = true,
	width = 270,
	height = 18,
	spacing = 0,
	color = {r = 0.31, g = 0.31, b = 0.31},
	backdropColor = {r = 0.31, g = 0.31, b = 0.31},
	spark = true,
	verticalOrientation = false,
	text = {
		enable = true,
		position = "CENTER",
		xOffset = 0,
		yOffset = 2,
		font = "Homespun",
		fontSize = 10,
		fontOutline = "MONOCHROMEOUTLINE",
		color = {r = 1, g = 1, b = 1}
	}
}

P.enhanceFriendsList = {
	-- General
	showBackground = true,
	statusBackground = false,
	showHighlight = true,
	showStatusIcon = true,
	statusIcons = "Default",
	nameFont = "PT Sans Narrow",
	nameFontSize = 12,
	nameFontOutline = "SHADOW",
	zoneFont = "PT Sans Narrow",
	zoneFontSize = 12,
	zoneFontOutline = "SHADOW",

	Online = {
		enhancedName = false,
		colorizeNameOnly = false,
		enhancedZone = false,
		enhancedZoneColor = {r = 1, g = 0.96, b = 0.45},
		classText = true,
		level = true,
		levelColor = false,
		levelText = true,
		shortLevel = false,
		zoneText = true,
		sameZone = false,
		sameZoneColor = {r = 0.3, g = 1.0, b = 0.3},
		classIcon = false,
		classIconStatusColor = false,
	},
	Offline = {
		enhancedName = false,
		colorizeNameOnly = false,
		classText = false,
		level = false,
		levelColor = false,
		levelText = false,
		shortLevel = false,
		zoneText = true,
		lastSeen = true,
		classIcon = false,
	}
}
