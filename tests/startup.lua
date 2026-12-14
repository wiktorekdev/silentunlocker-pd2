-- Load the installed scripts in manifest order with a minimal SuperBLT test harness.
ModPath = "SilentDLCUnlocker/"
SavePath = assert(arg[1])
BlackMarketGuiSlotItem, BlackMarketManager, BaseNetworkSession = {}, {}, {}
GenericDLCManager, WINDLCManager, AchievmentManager = {}, {}, {}
MenuCallbackHandler = {}
function Color(...) return { ... } end

local events, controls = {}, {}
local function register_hook(_, class, method, id, callback)
	assert(class and method and id and type(callback) == "function")
end
Hooks = { PreHook = register_hook, PostHook = register_hook }
function Hooks:Add(event, id, callback)
	assert(not events[event], "duplicate event " .. event)
	events[event] = callback
end

local function register_control(_, data)
	assert(MenuCallbackHandler[data.callback], "missing callback " .. data.callback)
	controls[data.id] = data
end
MenuHelper = {
	AddMultipleChoice = register_control,
	AddToggle = register_control,
	AddButton = register_control
}

for i = 2, #arg do
	dofile(ModPath .. arg[i])
end

events.MenuManagerInitialize()
events.MenuManagerPopulateCustomMenus()
assert(SilentDLC:is_normal_mode() and controls.silent_dlc_mode.value == 2)
assert(SilentDLC:normalize_mode("all") == "risky")
assert(SilentDLC:normalize_mode("mark") == "normal")

local saves = 0
function SilentDLC:save() saves = saves + 1 end
for index, mode in ipairs({ "safe", "normal", "risky" }) do
	MenuCallbackHandler:silent_dlc_set_mode({ value = function() return index end })
	assert(SilentDLC.settings.mode == mode)
	events.MenuManagerPopulateCustomMenus()
	assert(controls.silent_dlc_mode.value == index)
end
assert(saves == 3)

tweak_data = { dlc = {
	parent = { achievement_id = "award" },
	child = { parent_dlc = "parent" },
	a = { parent_dlc = "b" },
	b = { parent_dlc = "a" }
} }
assert(SilentDLC:is_progression_package("child"))
assert(not SilentDLC:is_progression_package("a"))
assert(not SilentDLC:is_progression_package("missing"))

SilentDLC:record_grant("skipped", "example")
SilentDLC:record_grant("added")
assert(SilentDLC.last_grant_report.added == 1)
assert(SilentDLC.last_grant_report.skipped == 1)
assert(SilentDLC.last_grant_report.errors[1] == "example")
SilentDLC:begin_grant_report()
assert(SilentDLC.last_grant_report.added == 0 and #SilentDLC.last_grant_report.errors == 0)
