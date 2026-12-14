SilentDLC.real_owned = SilentDLC.real_owned or {}
SilentDLC.owned_by_app = SilentDLC.owned_by_app or {}
SilentDLC._ownership_ready = SilentDLC._ownership_ready or false

function SilentDLC:is_product_owned(product_id)
	local key = tostring(product_id)
	if self.owned_by_app[key] == nil then
		local owned
		if SystemInfo:distribution() == Idstring("STEAM") and Steam and Steam.is_product_owned then
			owned = Steam:is_product_owned(product_id)
		elseif Distribution and Distribution.is_product_owned then
			owned = Distribution:is_product_owned(product_id)
		end
		self.owned_by_app[key] = owned and true or false
	end

	return self.owned_by_app[key]
end

-- Read platform ownership only. Local .verified flags are never evidence
-- of ownership, because dlc_unlock.lua changes them to unlock content.
-- Steam checks app_id and Epic checks epic_id, like WinSteamDLCManager.
function SilentDLC:query_real_ownership(dlc_data)
	local distribution = SystemInfo:distribution()
	local id_key = distribution == Idstring("STEAM") and "app_id" or distribution == Idstring("EPIC") and "epic_id"
	if not dlc_data or dlc_data.external or not id_key then
		return true
	end

	local product_id = dlc_data[id_key]
	if not product_id then
		-- Content without any product (e.g. Steam group rewards) is not
		-- checked; content sold only on the other platform cannot be owned.
		return not (dlc_data.app_id or dlc_data.epic_id)
	end

	local full_game = Global.dlc_manager.all_dlc_data.full_game
	if full_game and tostring(product_id) == tostring(full_game[id_key]) then
		return true
	end

	return self:is_product_owned(product_id)
end

function SilentDLC:refresh_real_ownership(force)
	if not Global or not Global.dlc_manager or not Global.dlc_manager.all_dlc_data then
		return
	end

	local distribution = SystemInfo:distribution()
	if force or self._ownership_distribution ~= distribution then
		self.owned_by_app = {}
	end
	self._ownership_distribution = distribution
	local owned = {}

	for dlc_name, dlc_data in pairs(Global.dlc_manager.all_dlc_data) do
		owned[dlc_name] = self:query_real_ownership(dlc_data)
	end

	self.real_owned = owned
	self._ownership_ready = true
end

function SilentDLC:is_dlc_really_owned(dlc_name)
	if not dlc_name or dlc_name == "" then
		return true
	end

	if not self._ownership_ready or self._ownership_distribution ~= SystemInfo:distribution() then
		self:refresh_real_ownership()
	end

	if self.real_owned[dlc_name] ~= nil then
		return self.real_owned[dlc_name]
	end

	local dlc_data = Global and Global.dlc_manager and Global.dlc_manager.all_dlc_data and Global.dlc_manager.all_dlc_data[dlc_name]
	local owned = self:query_real_ownership(dlc_data)
	-- Unknown names are not cached: their DLC data may become available later.
	if dlc_data then
		self.real_owned[dlc_name] = owned
	end
	return owned
end
