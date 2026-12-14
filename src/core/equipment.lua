-- Parts peers never verify: the factory default blueprint and skin parts.
function SilentDLC:weapon_safe_parts(crafted, weapon_id)
	local safe = {}
	local factory = managers.weapon_factory
	if not crafted or not factory then
		return safe, false
	end

	local skin_bp, is_color_skin = factory:get_cosmetics_blueprint_by_weapon_id(weapon_id or crafted.weapon_id, crafted.cosmetics and crafted.cosmetics.id)
	for _, part_id in ipairs(factory:get_default_blueprint_by_factory_id(crafted.factory_id) or {}) do
		safe[part_id] = true
	end

	for _, part_id in ipairs(skin_bp or {}) do
		safe[part_id] = true
	end

	return safe, is_color_skin
end

function SilentDLC:verify_weapon_part(crafted, part_id)
	if self:weapon_safe_parts(crafted)[part_id] then
		return self:verification_result(false)
	end

	return self:verify_item("weapon_mods", part_id)
end

function SilentDLC:verify_crafted_weapon(crafted)
	if not crafted then
		return self:verification_result(false)
	end

	local weapon_id = crafted.weapon_id
	if not weapon_id and crafted.factory_id and managers.weapon_factory then
		weapon_id = managers.weapon_factory:get_weapon_id_by_factory_id(crafted.factory_id)
	end

	local weapon_result = self:verify_item("weapon", weapon_id)
	if weapon_result.risky then
		return weapon_result
	end

	if crafted.blueprint and managers.weapon_factory then
		local cosmetics_id = crafted.cosmetics and crafted.cosmetics.id
		local safe_blueprint, is_color_skin = self:weapon_safe_parts(crafted, weapon_id)

		for _, part_id in ipairs(crafted.blueprint) do
			if not safe_blueprint[part_id] then
				local part_result = self:verify_item("weapon_mods", part_id)
				if part_result.risky then
					return part_result
				end
			end
		end

		if is_color_skin and cosmetics_id then
			local cosmetics_data = self:get_item_data("weapon_colors", cosmetics_id)
			if cosmetics_data and cosmetics_data.is_a_color_skin then
				local risky, dlc, reason = self:is_weapon_color_risky(cosmetics_id)
				if risky then
					return self:verification_result(true, reason, "weapon_colors", cosmetics_id, dlc)
				end
			end
		end
	end

	return self:verification_result(false)
end

function SilentDLC:crafted_weapon_is_risky(crafted)
	local result = self:verify_crafted_weapon(crafted)
	return result.risky, result.category, result.item_id, result.dlc, result.reason
end

function SilentDLC:verify_crafted_mask(crafted)
	if not crafted then
		return self:verification_result(false)
	end

	local mask_result = self:verify_item("masks", crafted.mask_id)
	if mask_result.risky then
		return mask_result
	end

	if crafted.blueprint then
		-- Mirrors the game's mask_blueprint_lookup. Slots the game does not
		-- know (e.g. legacy "color" entries from old saves) fail the remote
		-- peer verification and must be treated as risky here as well.
		local lookup = {
			material = "materials",
			pattern = "textures",
			color_a = "materials",
			color_b = "materials",
			color_c = "materials"
		}
		local mask_data = self:get_item_data("masks", crafted.mask_id)
		local default_blueprint = mask_data and mask_data.default_blueprint or {}

		for key, part in pairs(crafted.blueprint) do
			if part and part.id then
				local cat = lookup[key]

				if not cat then
					return self:verification_result(true, "invalid_item", "masks", part.id)
				end

				if default_blueprint[cat] ~= part.id then
					local part_result = self:verify_item(cat, part.id)
					if part_result.risky then
						return part_result
					end
				end
			end
		end
	end

	return self:verification_result(false)
end

function SilentDLC:crafted_mask_is_risky(crafted)
	local result = self:verify_crafted_mask(crafted)
	return result.risky, result.category, result.item_id, result.dlc, result.reason
end
