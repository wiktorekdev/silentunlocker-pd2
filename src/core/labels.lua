function SilentDLC:item_display_name(result)
	if not result or not result.item_id then
		return "unknown item"
	end

	local data
	if result.category == "characters" then
		data = tweak_data.blackmarket and tweak_data.blackmarket.characters and tweak_data.blackmarket.characters[result.item_id]
	elseif result.category == "heists" then
		data = tweak_data.narrative and tweak_data.narrative:job_data(result.item_id)
	else
		data = self:get_item_data(result.category, result.item_id)
	end

	if data and data.name_id and managers and managers.localization then
		local name = managers.localization:text(data.name_id)
		if name and name ~= "" and name ~= data.name_id and not string.find(name, "ERROR:", 1, true) then
			return name
		end
	end

	return tostring(result.item_id)
end

function SilentDLC:dlc_display_name(dlc, fallback)
	local global_value = tweak_data and tweak_data.lootdrop and tweak_data.lootdrop.global_values and tweak_data.lootdrop.global_values[dlc]
	local dlc_data = tweak_data and tweak_data.dlc and tweak_data.dlc[dlc]
	local name_id = global_value and global_value.name_id or dlc_data and dlc_data.name_id

	if name_id and managers and managers.localization then
		local name = managers.localization:text(name_id)
		if name and name ~= name_id and not string.find(name, "ERROR:", 1, true) then
			return name
		end
	end

	return fallback or "required DLC"
end

function SilentDLC:slot_data_is_risky(data)
	if not data or self:is_risky_mode() then
		return false
	end

	if data.empty_slot or data.locked_slot then
		return false
	end

	local category = data.category
	local name = data.name

	if not category or name == "empty" then
		return false
	end

	-- Safe categories never mark
	if self.SAFE_CATEGORIES[category] then
		return false
	end

	-- Crafted weapons (primary/secondary slots)
	if category == "primaries" or category == "secondaries" then
		-- Mod and skin rows reuse the weapon's category/slot; judge the row's
		-- own item, not the whole crafted weapon (issue #8).
		if data.cosmetic_id then
			return self:is_weapon_color_risky(data.cosmetic_id)
		end

		if name and tweak_data.weapon.factory.parts[name] then
			local crafted = data.slot and managers.blackmarket and managers.blackmarket:get_crafted_category_slot(category, data.slot)
			return self:verify_weapon_part(crafted, name).risky
		end

		-- Shop rows use slot for the purchase destination, not the displayed
		-- weapon. Stock populate_buy_weapon marks these as not_moddable.
		if data.not_moddable then
			return self:is_item_risky("weapon", name)
		end

		if data.slot and managers.blackmarket and managers.blackmarket.get_crafted_category_slot then
			local crafted = managers.blackmarket:get_crafted_category_slot(category, data.slot)
			if crafted then
				return self:crafted_weapon_is_risky(crafted)
			end

			return false
		end

		-- Fallback: name as weapon id
		if name then
			return self:is_item_risky("weapon", name)
		end

		return false
	end

	-- Mask slots (crafted)
	if category == "masks" and data.slot and managers.blackmarket and managers.blackmarket.get_crafted_category_slot then
		local crafted = managers.blackmarket:get_crafted_category_slot("masks", data.slot)
		if crafted and crafted.mask_id then
			return self:crafted_mask_is_risky(crafted)
		end
	end

	if category == "characters" or category == "character" then
		return self:verify_character(name).risky
	end

	if category == "melee_weapons" then
		return self:is_melee_risky(name)
	end

	if category == "weapon_mods" or category == "mod" then
		return self:is_weapon_mod_risky(name)
	end

	if category == "weapon_skins" or category == "weapon_colors" then
		return self:is_weapon_color_risky(name)
	end

	if category == "materials" or category == "textures" or category == "colors" or category == "mask_colors" then
		return self:is_item_risky(category, name)
	end

	if category == "masks" then
		return self:is_mask_risky(name)
	end

	return false
end
