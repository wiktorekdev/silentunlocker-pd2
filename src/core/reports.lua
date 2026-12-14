function SilentDLC:begin_grant_report()
	self.last_grant_report = {
		added = 0,
		repaired = 0,
		skipped = 0,
		errors = {}
	}
end

function SilentDLC:record_grant(kind, detail)
	if not self.last_grant_report then
		self:begin_grant_report()
	end

	if kind == "added" or kind == "repaired" or kind == "skipped" then
		self.last_grant_report[kind] = self.last_grant_report[kind] + 1
	end

	if detail and #self.last_grant_report.errors < 20 then
		table.insert(self.last_grant_report.errors, tostring(detail))
	end
end

function SilentDLC:grant_report_text()
	local report = self.last_grant_report
	if not report then
		return "No package grant has run in this session."
	end

	return "Package grant: " .. tostring(report.added) .. " added, " .. tostring(report.repaired) .. " repaired, " .. tostring(report.skipped) .. " skipped. See the SuperBLT log for details."
end

function SilentDLC:finish_grant_report()
	local report = self.last_grant_report
	if not report then
		return
	end

	log("[SilentDLC] " .. self:grant_report_text())
	for _, detail in ipairs(report.errors) do
		log("[SilentDLC] package detail: " .. detail)
	end
end
