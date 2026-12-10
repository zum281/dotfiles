local M = {}

---@type table<string, vim.async.Task>
local tasks = {}

---Run `cmd` without blocking. A new run with the same `name` kills the previous one.
---@param name string Task name, used in error messages
---@param cmd string[] Command and arguments
---@param opts vim.SystemOpts
---@param on_exit fun(out: vim.SystemCompleted) Called on the main loop when `cmd` exits
function M.run(name, cmd, opts, on_exit)
	if tasks[name] then
		tasks[name]:close()
	end
	tasks[name] = vim.async.run(function()
		local ok, out = vim.async.pawait(3, vim.system, cmd, opts)
		vim.async.await(1, vim.schedule)
		if not ok then
			vim.notify(("%s: %s"):format(name, out), vim.log.levels.ERROR)
			return
		end
		on_exit(out)
	end)
end

---Split stdout and stderr of `out` into lines.
---@param out vim.SystemCompleted
---@return string[]
function M.lines(out)
	return vim.split((out.stdout or "") .. (out.stderr or ""), "\n", { trimempty = true })
end

return M
