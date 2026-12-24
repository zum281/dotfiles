vim.lsp.inlay_hint.enable(true)

-- per project root: does nearest package.json depend on tailwindcss
local tailwind_roots = {}
local function uses_tailwind(bufnr)
	local root = vim.fs.root(bufnr, "package.json")
	if not root then
		return false
	end
	if tailwind_roots[root] == nil then
		local ok, pkg = pcall(vim.json.decode, table.concat(vim.fn.readfile(root .. "/package.json"), "\n"))
		tailwind_roots[root] = ok
			and type(pkg) == "table"
			and ((pkg.dependencies or {}).tailwindcss or (pkg.devDependencies or {}).tailwindcss) ~= nil
	end
	return tailwind_roots[root]
end

vim.filetype.add({
	extension = {
		-- css in tailwind projects gets its own ft so tailwind_css_ls attaches instead of css_ls
		css = function(_, bufnr)
			return uses_tailwind(bufnr) and "tailwindcss" or "css"
		end,
	},
})

vim.lsp.enable({
	"bash_ls",
	"clang_ls",
	"lua_ls",
	"ts_ls",
	"emmet_ls",
	"css_ls",
	"css_vars_ls",
	"tailwind_ls",
	"tailwind_css_ls",
	"sql_ls",
	"rust_analyzer",
	"gopls",
	"pyright",
	"ruff",
})

vim.diagnostic.config({
	-- virtual_lines = { current_line = true },
	virtual_text = {
		spacing = 4,
		source = "if_many",
		prefix = "●",
		format = function(diagnostic)
			return string.format("%s (%s: %s)", diagnostic.message, diagnostic.source, diagnostic.code)
		end,
	},
	severity_sort = true,
})

vim.api.nvim_create_autocmd("LspAttach", {
	callback = function(args)
		local client = vim.lsp.get_client_by_id(args.data.client_id)
		if not (client and client.server_capabilities.completionProvider) then
			return
		end
		vim.lsp.completion.enable(true, client.id, args.buf, {
			convert = function(item)
				return { abbr = item.label:gsub("%b()", "") }
			end,
		})
		vim.keymap.set("i", "<C-j>", function()
			if vim.fn.complete_info({ "mode" }).mode == "eval" then
				vim.api.nvim_feedkeys(vim.keycode("<C-n>"), "n", false)
			else
				vim.lsp.completion.get()
			end
		end, { buffer = args.buf, desc = "LSP completion/cycle" })
	end,
})

-- no option borders the completion docs popup yet (neovim/neovim#38248)
vim.api.nvim_create_autocmd("CompleteChanged", {
	callback = function()
		vim.schedule(function()
			local winid = vim.fn.complete_info({ "selected" }).preview_winid
			if winid and vim.api.nvim_win_is_valid(winid) then
				vim.api.nvim_win_set_config(winid, { border = "single" })
			end
		end)
	end,
})
