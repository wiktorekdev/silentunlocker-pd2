-- Mirrors NetworkPeer outfit verification categories.
SilentDLC.TAG_CATEGORIES = {
	masks = true,
	materials = true,
	textures = true,
	colors = true,
	mask_colors = true,
	weapon = true,
	weapons = true,
	weapon_mods = true,
	weapon_skins = true,
	weapon_colors = true,
	melee_weapons = true,
	-- blackmarket gui categories
	primaries = true,
	secondaries = true
}

SilentDLC.SAFE_CATEGORIES = {
	player_styles = true,
	suit_variations = true,
	gloves = true,
	armor_skins = true,
	projectiles = true,
	grenades = true,
	armors = true,
	deployables = true
}

function SilentDLC:normalize_category(category)
	if not category then
		return nil
	end

	if category == "primaries" or category == "secondaries" then
		return "weapon"
	end

	if category == "weapon_skins" then
		return "weapon_colors"
	end

	if category == "colors" or category == "mask_colors" then
		return "materials"
	end

	if category == "weapons" then
		return "weapon"
	end

	return category
end

function SilentDLC:get_item_data(category, item_id)
	if not category or not item_id or item_id == "empty" or item_id == "" then
		return nil
	end

	category = self:normalize_category(category)

	if category == "weapon" then
		return tweak_data.weapon and tweak_data.weapon[item_id]
	end

	if category == "weapon_colors" or category == "weapon_skins" then
		return tweak_data.blackmarket and tweak_data.blackmarket.weapon_skins and tweak_data.blackmarket.weapon_skins[item_id]
	end

	if category == "weapon_mods" then
		return tweak_data.blackmarket and tweak_data.blackmarket.weapon_mods and tweak_data.blackmarket.weapon_mods[item_id]
	end

	local bucket = tweak_data.blackmarket and tweak_data.blackmarket[category]
	return bucket and bucket[item_id]
end

-- SOME weapon mods skip ownership in NetworkPeer:_verify_content
function SilentDLC:item_data_skips_ownership(item_data)
	if not item_data then
		return false
	end

	if item_data.unlocked or item_data.is_a_unlockable or item_data.is_an_unlockable or item_data.skip_cheat_verification then
		return true
	end

	return false
end

function SilentDLC:collect_item_dlcs(item_data)
	local found = {}
	local list = {}

	local function add(dlc)
		if dlc and dlc ~= "" and not found[dlc] then
			found[dlc] = true
			table.insert(list, dlc)
		end
	end

	if not item_data then
		return list
	end

	add(item_data.dlc or item_data.global_value and managers.dlc and managers.dlc:global_value_to_dlc(item_data.global_value))

	if item_data.dlc_list then
		for _, dlc in pairs(item_data.dlc_list) do
			add(dlc)
		end
	end

	return list
end

-- Peers skip names without DLC data (NetworkPeer:_verify_item_data).
function SilentDLC:dlc_is_risky(dlc)
	local all_dlc_data = Global.dlc_manager and Global.dlc_manager.all_dlc_data
	return dlc and all_dlc_data and all_dlc_data[dlc] and not self:is_dlc_really_owned(dlc) or false
end

function SilentDLC:item_data_is_risky(item_data)
	if not item_data then
		return true, nil, "invalid_item"
	end

	if item_data.unatainable then
		return true, nil, "unattainable_item"
	end

	if self:item_data_skips_ownership(item_data) then
		return false
	end

	local dlc_list = self:collect_item_dlcs(item_data)
	if #dlc_list == 0 then
		return false
	end

	for _, dlc in ipairs(dlc_list) do
		if self:dlc_is_risky(dlc) then
			return true, dlc, "unowned_dlc"
		end
	end

	return false
end

function SilentDLC:verification_result(risky, reason, category, item_id, dlc)
	return {
		risky = risky and true or false,
		reason = reason,
		category = category,
		item_id = item_id,
		dlc = dlc
	}
end

function SilentDLC:verify_item(category, item_id)
	if not category or not item_id or item_id == "empty" or item_id == "" then
		return self:verification_result(false)
	end

	local raw = category
	category = self:normalize_category(category)

	if self.SAFE_CATEGORIES[category] or self.SAFE_CATEGORIES[raw] then
		return self:verification_result(false)
	end

	if not self.TAG_CATEGORIES[category] and not self.TAG_CATEGORIES[raw] then
		return self:verification_result(false)
	end

	local item_data = self:get_item_data(category, item_id)
	if category == "masks" and item_data and item_data.name_id == "bm_msk_cheat_error" then
		return self:verification_result(true, "invalid_item", category, item_id)
	end

	local risky, dlc, reason = self:item_data_is_risky(item_data)
	return self:verification_result(risky, reason, category, item_id, dlc)
end

function SilentDLC:is_item_risky(category, item_id)
	local result = self:verify_item(category, item_id)
	return result.risky, result.dlc, result.reason
end

function SilentDLC:is_weapon_mod_risky(part_id)
	return self:is_item_risky("weapon_mods", part_id)
end

function SilentDLC:is_melee_risky(melee_id)
	return self:is_item_risky("melee_weapons", melee_id)
end

function SilentDLC:is_mask_risky(mask_id)
	return self:is_item_risky("masks", mask_id)
end

function SilentDLC:is_weapon_color_risky(color_id)
	local item_data = self:get_item_data("weapon_colors", color_id)
	if not item_data or not item_data.is_a_color_skin then
		return false
	end

	local risky, dlc = false, nil
	for _, candidate in ipairs(self:collect_item_dlcs(item_data)) do
		if self:dlc_is_risky(candidate) then
			risky, dlc = true, candidate
			break
		end
	end

	return risky, dlc, risky and "unowned_dlc" or nil
end
