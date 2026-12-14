function SilentDLC:confirm(title, text, on_confirm)
	title = title or "Silent DLC Unlocker"
	text = text or "Continue?"

	local function run_yes()
		if on_confirm then
			on_confirm()
		end
	end

	if QuickMenu and QuickMenu.new then
		QuickMenu:new(title, text, {
			{
				text = "Yes",
				callback = run_yes
			},
			{
				text = "No",
				is_cancel_button = true
			}
		}, true)

		return
	end

	if managers and managers.system_menu then
		managers.system_menu:show({
			title = title,
			text = text,
			button_list = {
				{
					text = "Yes",
					callback_func = run_yes
				},
				{
					text = "No",
					cancel_button = true
				}
			}
		})

		return
	end

	-- last resort: do not auto-accept risky actions
	self:notify(title .. ": " .. text .. " (no UI to confirm)")
end

function SilentDLC:alert(title, text)
	title = title or "Silent DLC Unlocker"
	text = text or ""

	if managers and managers.system_menu then
		managers.system_menu:show({
			title = title,
			text = text,
			button_list = {
				{
					text = "OK",
					is_cancel_button = true
				}
			}
		})

		return
	end

	self:notify(title .. ": " .. text)
end

function SilentDLC:notify(text)
	local message = "[SilentDLC] " .. tostring(text)
	if managers and managers.chat then
		managers.chat:feed_system_message(ChatManager.GAME, message)
	else
		log(message)
	end
end
