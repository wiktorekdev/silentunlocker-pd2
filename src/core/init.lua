SilentDLC = SilentDLC or {}

SilentDLC.MOD_PATH = SilentDLC.MOD_PATH or ModPath
SilentDLC.SAVE_PATH = SavePath .. "silent_dlc_unlocker.json"
SilentDLC.DLC_LIST_PATH = SavePath .. "silent_dlc_unlocker_dlcs.txt"

function SilentDLC:load_dlc_selection()
	local file, err, code = io.open(self.DLC_LIST_PATH, "r")
	if not file then
		if code and code ~= 2 then
			log("[SilentDLC] Cannot read DLC selection: " .. tostring(err))
			return {}
		end
		return nil
	end
	local ids, active, first = {}, false, true
	for line in file:lines() do
		if first then line = line:gsub("^\239\187\191", ""); first = false end
		line = line:gsub("#.*$", ""):match("^%s*(.-)%s*$")
		if line ~= "" then
			active = true
			if line:match("^%d+$") then
				ids[line] = true
			else
				log("[SilentDLC] Invalid DLC ID in selection: " .. line)
			end
		end
	end
	file:close()
	return active and ids or nil
end

function SilentDLC:dlc_data_selected(data)
	return not self.selected_apps or data and data.app_id and self.selected_apps[tostring(data.app_id)] or false
end

SilentDLC.MODE = {
	SAFE = "safe",
	NORMAL = "normal",
	RISKY = "risky"
}

SilentDLC.settings = SilentDLC.settings or {
	mode = SilentDLC.MODE.NORMAL,
	hide_risky_heists = false
}

SilentDLC._pass_guard = false

function SilentDLC:normalize_mode(mode)
	if mode == self.MODE.SAFE or mode == self.MODE.NORMAL or mode == self.MODE.RISKY then
		return mode
	end

	-- Older saves used "all" for risky mode. "mark" maps to the default.
	if mode == "all" then
		return self.MODE.RISKY
	end

	return self.MODE.NORMAL
end

function SilentDLC:save()
	local file = io.open(self.SAVE_PATH, "w")
	if not file then
		return
	end

	file:write(json.encode({
		mode = self.settings.mode,
		hide_risky_heists = self.settings.hide_risky_heists
	}))
	file:close()
end

function SilentDLC:load()
	local file = io.open(self.SAVE_PATH, "r")
	if not file then
		return
	end

	local raw = file:read("*all")
	file:close()

	if not raw or raw == "" then
		return
	end

	local ok, data = pcall(json.decode, raw)
	if not ok or type(data) ~= "table" then
		return
	end

	if data.mode then
		self.settings.mode = self:normalize_mode(data.mode)
	end

	if data.hide_risky_heists ~= nil then
		self.settings.hide_risky_heists = data.hide_risky_heists and true or false
	end
end

function SilentDLC:set_mode(mode)
	mode = self:normalize_mode(mode)
	self.settings.mode = mode
	self:save()
end

function SilentDLC:is_safe_mode()
	return self.settings.mode == self.MODE.SAFE
end

function SilentDLC:is_normal_mode()
	return self.settings.mode == self.MODE.NORMAL
end

function SilentDLC:is_risky_mode()
	return self.settings.mode == self.MODE.RISKY
end

function SilentDLC:should_mark_risky()
	return not self:is_risky_mode()
end

SilentDLC.selected_apps = SilentDLC:load_dlc_selection()
SilentDLC:load()
