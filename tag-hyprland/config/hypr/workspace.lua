-------------------------
---- workspace rules ----
-------------------------

-- Refer to https://wiki.hypr.land/Configuring/Basics/Variables/
hl.config({
    group = {
        groupbar = {
        },
    },
})

-- -- Ref https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/
-- hl.workspace_rule({
--     workspace = "special:terminal",
--     -- on_created_empty = "[silent] " .. Terminal
-- })

local workspace_programs = {
    ["2"] = { "codium", { } },
    ["special:terminal"] = { Terminal, { } },
}
hl.on("workspace.created", function(ws)
	if not ws.is_empty then return end

	-- use programs associated with window id by default
	local program = ws.id and workspace_programs[tostring(ws.id)]
		or workspace_programs[ws.name]
	if program == nil then return end

	local cmd, provided_rules = table.unpack(program)
	-- shallow-copy the rules table so we can add the workspace to it
	local rules = {}
	if provided_rules ~= nil then
		-- for k, v in provided_rules do rules[k] = v end
        for k, v in next, provided_rules do rules[k] = v end
	end
	-- force program to open on desired workspace, even if focus is moved to another
	-- workspace before the program window appears
	rules.workspace = (ws.id and tostring(ws.id) or ws.name) .. " silent"
	-- run it!
	hl.exec_cmd(cmd, rules)
end)

-- hl.workspace_rule({
--     workspace = "3",
--     layout_opts = { direction = "right" }
-- })
