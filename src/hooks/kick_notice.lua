if not SilentDLC then
	dofile(ModPath .. "core.lua")
end

-- A delayed platform check can disconnect a player after joining.
Hooks:PostHook(BaseNetworkSession, "on_peer_kicked", "SilentDLC_KickNotice", function(self, peer, peer_id, message_id)
	local ok, err = pcall(function()
		if message_id == 2 or message_id == 3 then
			return
		end
		local session = managers.network and managers.network:session()
		local local_peer = session and session:local_peer()

		if not local_peer or peer ~= local_peer then
			return
		end

		local risks = SilentDLC:collect_loadout_risks(false)

		if #risks == 0 then
			return
		end

		SilentDLC:alert("Disconnected", "You were kicked while using CHEATER-risk items. You may have been auto-kicked after the host's ownership re-check; hosts can also kick manually.\n\nTo stay connected: play offline, host your own lobby, or unequip the flagged items.\n\n" .. SilentDLC:format_preflight("Playing", risks))
	end)

	if not ok then
		log("[SilentDLC] kick notice error: " .. tostring(err))
	end
end)
