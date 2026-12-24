require("mason").setup({})

-- LSP servers + formatters
local ensure_installed = {
	"bash-language-server", -- bash_ls
	"clangd", -- clang_ls
	"lua-language-server", -- lua_ls
	"typescript-language-server", -- ts_ls
	"emmet-language-server", -- emmet_ls
	"css-lsp", -- css_ls  (vscode-css-language-server)
	"css-variables-language-server", -- css_vars_ls
	"tailwindcss-language-server", -- tailwind_ls
	"sqls", -- sql_ls
	"rust-analyzer", -- rust_analyzer
	"gopls", -- gopls
	"pyright", -- pyright (python types)
	"ruff", -- ruff (python lint LSP + formatter)

	-- formatters
	"stylua",
	"prettierd",
	"clang-format",
	"shfmt",
	"gofumpt",
}

local registry = require("mason-registry")
registry.refresh(function()
	for _, name in ipairs(ensure_installed) do
		local ok, pkg = pcall(registry.get_package, name)
		if ok and not pkg:is_installed() then
			pkg:install()
		end
	end
end)
