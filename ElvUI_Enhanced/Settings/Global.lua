local E, L, V, P, G = unpack(ElvUI)

G.enhanced = {
	accountWide = false,
	addonProfiles = {},
	private = E:CopyTable({}, V.enhanced), -- used by all characters with the setting above
	eventLog = false,
	frameStack = false,
	luaErrors = false
}
