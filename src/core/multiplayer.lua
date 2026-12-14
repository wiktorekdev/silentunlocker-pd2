function SilentDLC:is_multiplayer_active()
	if Global and Global.game_settings and Global.game_settings.single_player then
		return false
	end

	return managers and managers.network and managers.network:session() ~= nil or false
end

-- returns: "allow" | "deny" | "pending"
function SilentDLC:gate_risky(message, on_allow)
	if self._pass_guard or self:is_risky_mode() then
		return "allow"
	end

	if self:is_safe_mode() then
		self:notify("Blocked: " .. tostring(message))
		self:alert("Blocked by Safe mode", tostring(message) .. "\n\nSafe mode blocks the detected multiplayer risks. Unequip the listed items or pick another mode in Mod Options - Silent DLC Unlocker. You can equip these items offline.")

		return "deny"
	end

	-- normal: confirm
	self:confirm("CHEATER risk", tostring(message) .. "\n\nContinue anyway?", function()
		self._pass_guard = true
		local ok, err = pcall(on_allow)

		self._pass_guard = false

		if not ok then
			log("[SilentDLC] gate callback error: " .. tostring(err))
		end
	end)

	return "pending"
end

function SilentDLC:verify_character(character_id)
	if not character_id or not tweak_data or not tweak_data.blackmarket or not tweak_data.blackmarket.characters then
		return self:verification_result(false)
	end

	local character_data = tweak_data.blackmarket.characters[character_id]
	local dlc = character_data and character_data.dlc
	local dlc_data = dlc and Global.dlc_manager and Global.dlc_manager.all_dlc_data and Global.dlc_manager.all_dlc_data[dlc]
	-- NetworkPeer:verify_character skips DLC data without a Steam app ID.
	if dlc_data and dlc_data.app_id and not self:is_dlc_really_owned(dlc) then
		return self:verification_result(true, "unowned_dlc", "characters", character_id, dlc)
	end

	return self:verification_result(false)
end

function SilentDLC:verify_job_to_host(job_id)
	if not job_id or not tweak_data or not tweak_data.narrative then
		return self:verification_result(false)
	end

	local job_tweak = tweak_data.narrative:job_data(job_id)
	if not job_tweak or not job_tweak.dlc then
		return self:verification_result(false)
	end

	if self:dlc_is_risky(job_tweak.dlc) then
		return self:verification_result(true, "unowned_dlc", "heists", job_id, job_tweak.dlc)
	end

	return self:verification_result(false)
end

function SilentDLC:is_job_risky_to_host(job_id)
	local result = self:verify_job_to_host(job_id)
	return result.risky, result.dlc, result.reason
end

function SilentDLC:should_hide_risky_heists()
	return self.settings.hide_risky_heists and true or false
end

function SilentDLC:should_mark_risky_heists()
	return self:should_mark_risky()
end

function SilentDLC:add_preflight_risk(risks, label, result)
	if result and result.risky then
		result.label = label
		table.insert(risks, result)
	end
end

function SilentDLC:collect_loadout_risks(include_host_character, job_id)
	local risks = {}
	if not managers or not managers.blackmarket then
		return risks
	end

	if managers.blackmarket.equipped_primary then
		self:add_preflight_risk(risks, "Primary", self:verify_crafted_weapon(managers.blackmarket:equipped_primary()))
	end

	if managers.blackmarket.equipped_secondary then
		self:add_preflight_risk(risks, "Secondary", self:verify_crafted_weapon(managers.blackmarket:equipped_secondary()))
	end

	if managers.blackmarket.equipped_mask then
		self:add_preflight_risk(risks, "Mask", self:verify_crafted_mask(managers.blackmarket:equipped_mask()))
	end

	if managers.blackmarket.equipped_melee_weapon then
		local melee_id = managers.blackmarket:equipped_melee_weapon()
		self:add_preflight_risk(risks, "Melee", self:verify_item("melee_weapons", melee_id))
	end

	if include_host_character and managers.blackmarket.equipped_character then
		self:add_preflight_risk(risks, "Host character", self:verify_character(managers.blackmarket:equipped_character()))
	end

	if job_id then
		self:add_preflight_risk(risks, "Hosted contract", self:verify_job_to_host(job_id))
	end

	return risks
end

function SilentDLC:format_preflight(action, risks)
	if #risks == 1 and risks[1].category == "heists" then
		local contract = risks[1]
		local heist_name = self:item_display_name(contract)
		return table.concat({
			"Hosting this heist without owning its DLC can give you the CHEATER tag:",
			"",
			heist_name,
			"Required DLC: " .. self:dlc_display_name(contract.dlc, heist_name .. " DLC")
		}, "\n")
	end

	local lines = {
		tostring(action) .. " with these risks can give you the CHEATER tag:",
		""
	}

	for _, result in ipairs(risks) do
		local detail = ""
		if result.category == "heists" then
			local heist_name = self:item_display_name(result)
			detail = " (unowned heist DLC: " .. self:dlc_display_name(result.dlc, heist_name .. " DLC") .. ")"
		elseif result.dlc then
			detail = " (unowned DLC: " .. self:dlc_display_name(result.dlc) .. ")"
		elseif result.reason then
			local reasons = {
				invalid_item = "invalid item or component",
				unattainable_item = "unavailable content"
			}
			detail = " (" .. tostring(reasons[result.reason] or result.reason) .. ")"
		end
		table.insert(lines, "• " .. tostring(result.label or "Item") .. ": " .. self:item_display_name(result) .. detail)
	end

	return table.concat(lines, "\n")
end

function SilentDLC:guard_multiplayer(action, include_host_character, job_id, on_allow)
	if self._pass_guard or self:is_risky_mode() then
		return "allow"
	end

	local risks = self:collect_loadout_risks(include_host_character, job_id)
	if #risks == 0 then
		return "allow"
	end

	return self:gate_risky(self:format_preflight(action, risks), on_allow)
end
