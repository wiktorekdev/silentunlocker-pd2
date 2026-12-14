function SilentDLC:is_progression_package(package_id, seen)
	local data = tweak_data.dlc[package_id]
	if not data then
		return false
	end
	if data.achievement_id or data.milestone_id or data.dlc == "has_stat" then
		return true
	end
	seen = seen or {}
	if seen[package_id] then
		return false
	end
	seen[package_id] = true
	return data.parent_dlc and self:is_progression_package(data.parent_dlc, seen) or false
end
