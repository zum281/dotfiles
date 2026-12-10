vim.api.nvim_create_user_command("Format", function()
	require("conform").format({ async = true, lsp_fallback = true })
end, { desc = "Format current buffer" })

-- :Compile {cmd} runs a command async into quickfix; :Recompile re-runs it.
-- A new run cancels one still in progress
local job = require("zusk.job")
local last_compile_cmd = nil

local function compile(cmd)
	cmd = (cmd and cmd ~= "") and cmd or last_compile_cmd
	if not cmd or cmd == "" then
		vim.notify("Compile: no command (and none remembered)", vim.log.levels.WARN)
		return
	end
	last_compile_cmd = cmd

	vim.notify("Compile: " .. cmd)

	job.run("Compile", { vim.o.shell, vim.o.shellcmdflag, cmd }, { text = true }, function(out)
		vim.fn.setqflist({}, " ", { title = "Compile: " .. cmd, lines = job.lines(out) })
		vim.cmd("cwindow")
		vim.notify(
			("Compile finished (exit %d): %s"):format(out.code, cmd),
			out.code == 0 and vim.log.levels.INFO or vim.log.levels.ERROR
		)
	end)
end

vim.api.nvim_create_user_command("Compile", function(o)
	compile(o.args)
end, { nargs = "*", complete = "shellcmd", desc = "Run a command into quickfix (M-x compile)" })

vim.api.nvim_create_user_command("Recompile", function()
	compile(nil)
end, { desc = "Re-run the last :Compile command (recompile)" })

-- :Grep {pattern} searches with 'grepprg' into quickfix; defaults to <cword>.
vim.api.nvim_create_user_command("Grep", function(o)
	local pattern = o.args ~= "" and o.args or vim.fn.expand("<cword>")
	vim.cmd("silent grep! " .. vim.fn.shellescape(pattern))
	vim.cmd("cwindow")
end, { nargs = "*", desc = "Project grep into quickfix (rgrep)" })

-- :Imenu lists this file's LSP symbols in the location list (jump within file).
vim.api.nvim_create_user_command("Imenu", function()
	if not next(vim.lsp.get_clients({ bufnr = 0, method = "textDocument/documentSymbol" })) then
		vim.notify("Imenu: no LSP with document symbols here", vim.log.levels.WARN)
		return
	end
	vim.lsp.buf.document_symbol({
		on_list = function(o)
			vim.fn.setloclist(0, {}, " ", o)
			vim.cmd.lopen()
		end,
	})
end, { desc = "File symbols in location list (imenu)" })
