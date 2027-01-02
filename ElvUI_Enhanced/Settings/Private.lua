local E, L, V, P, G = unpack(ElvUI)

V.enhanced = {
	animatedAchievementBars = false,
	auraReminder = false,
	cooldownBar = false,
	deathRecap = false,
	dragonOverlay = false,
	fasterLoot = false,
	friendsList = false,
	friendToasts = false,
	levelUp = false,
	lootConfirm = false,
	mouseoverAuras = false,
	movableFrames = false,
	questSounds = false,
	selectQuestReward = false,
	smoothScrolling = false,
	swingBar = false,
	switches = {}, -- the ones of the profile, see EE.ProfileSwitches
	trackingIcons = false,
	visualProcs = false,
	actionbar = {
		keyPressAnimation = false,
		modernMicroIcons = false
	},
	character = {
		enable = false,
		modelFrames = false,
		collapsed = false,
		player = {
			orderName = '',
			collapsedName = {
				ITEM_LEVEL = false,
				BASE_STATS = false,
				MELEE_COMBAT = false,
				RANGED_COMBAT = false,
				SPELL_COMBAT = false,
				DEFENSES = false,
				RESISTANCE = false
			}
		},
		pet = {
			orderName = '',
			collapsedName = {
				ITEM_LEVEL = false,
				BASE_STATS = false,
				MELEE_COMBAT = false,
				RANGED_COMBAT = false,
				SPELL_COMBAT = false,
				DEFENSES = false,
				RESISTANCE = false
			}
		}
	},
	loseControl = {
		enable = false
	},
	interruptTracker = {
		enable = false,
		everywhere = false,
		arena = true,
		battleground = false
	},
	minimapButtonGrabber = false
}