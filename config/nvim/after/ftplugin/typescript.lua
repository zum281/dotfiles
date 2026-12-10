local job = require("zusk.job")
local root = vim.fs.root(0, { "tsconfig.json", "package.json" })

vim.bo.makeprg = "npx tsc --noEmit"
vim.bo.errorformat = "%f(%l\\,%c): %trror TS%n: %m,%f(%l\\,%c): %tarning TS%n: %m,%-G%.%#"

vim.api.nvim_buf_create_user_command(0, "Make", function()
	local cmd = { vim.o.shell, vim.o.shellcmdflag, vim.bo.makeprg }
	local efm = vim.bo.errorformat
	vim.notify("Make: running")
	job.run("Make", cmd, { cwd = root, text = true }, function(out)
		local origin = root and vim.fn.chdir(root)
		vim.fn.setqflist({}, " ", { title = "tsc", lines = job.lines(out), efm = efm })
		if origin then
			vim.fn.chdir(origin)
		end
		vim.cmd("copen")
	end)
end, { desc = "tsc project check" })

vim.api.nvim_buf_create_user_command(0, "Lint", function()
	vim.notify("Lint: running")
	job.run("Lint", { "npx", "eslint", ".", "--cache", "--format", "json" }, { cwd = root, text = true }, function(out)
		local ok, decoded = pcall(vim.json.decode, out.stdout)
		if not ok then
			vim.notify("ESLint: failed to parse output", vim.log.levels.ERROR)
			return
		end
		local items = {}
		for _, file in ipairs(decoded) do
			for _, msg in ipairs(file.messages) do
				table.insert(items, {
					filename = file.filePath,
					lnum = msg.line,
					col = msg.column,
					text = msg.message .. (msg.ruleId and (" [" .. msg.ruleId .. "] ") or ""),
					type = msg.severity == 2 and "E" or "W",
				})
			end
		end
		vim.fn.setqflist({}, "r", { title = "ESLint", items = items })
		vim.cmd("copen")
	end)
end, { desc = "eslint project check" })
