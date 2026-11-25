-- Build hook: (re)build treesitter parsers when nvim-treesitter is installed
-- or updated. Registered before vim.pack.add so it also fires on first install.
vim.api.nvim_create_autocmd("PackChanged", {
	callback = function(ev)
		local name, kind = ev.data.spec.name, ev.data.kind
		if name == "nvim-treesitter" and (kind == "install" or kind == "update") then
			if not ev.data.active then
				vim.cmd.packadd("nvim-treesitter")
			end
			vim.cmd("TSUpdate")
		end
	end,
})

vim.pack.add({
	{ src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },
	"https://github.com/neovim/nvim-lspconfig",
	"https://github.com/nvim-lua/plenary.nvim",
	"https://github.com/nvim-telescope/telescope.nvim",
	"https://github.com/folke/flash.nvim",
	"https://github.com/mason-org/mason.nvim",
	"https://github.com/mason-org/mason-lspconfig.nvim",
	"https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim",
	"https://github.com/rachartier/tiny-inline-diagnostic.nvim",
	"https://github.com/folke/tokyonight.nvim",
	"https://github.com/stevearc/conform.nvim",
	"https://github.com/nvim-tree/nvim-tree.lua",
	"https://github.com/nvim-tree/nvim-web-devicons",
	"https://github.com/kdheepak/lazygit.nvim",
})

-- Theme
vim.cmd.colorscheme("tokyonight")

-- Mason: installs language servers/tools the same way on macOS and Linux,
-- and puts its bin dir on PATH.
require("mason").setup()

-- Rust: report clippy lints instead of plain `cargo check`.
vim.lsp.config("rust_analyzer", {
	settings = {
		["rust-analyzer"] = {
			check = { command = "clippy" },
		},
	},
})

-- Every server Mason installs is enabled automatically (via vim.lsp.enable).
-- stylua is used as a formatter (conform), not as a language server.
require("mason-lspconfig").setup({
	automatic_enable = { exclude = { "stylua" } },
})

local tools = {
	-- Python
	"ruff",
	-- Rust (projects still need a Rust toolchain; clippy comes with rustup's default profile)
	"rust-analyzer",
	-- Java (needs JDK 21+ on PATH)
	"jdtls",
	-- Lua
	"lua-language-server",
	"stylua",
	-- nvim-treesitter builds parsers with this (also needs a C compiler)
	"tree-sitter-cli",
}
-- These install through npm. Skip them quietly when Node isn't installed;
-- they get installed on the next start after Node is.
if vim.fn.executable("npm") == 1 then
	vim.list_extend(tools, {
		"pyright", -- Python
		"typescript-language-server", -- TypeScript / JavaScript
		"eslint-lsp",
	})
end
require("mason-tool-installer").setup({ ensure_installed = tools })

-- Treesitter highlighting. Neovim only bundles C, Lua, Markdown, Vim and
-- Vimdoc parsers, so the rest come from nvim-treesitter.
local ts_parsers = {
	"python",
	"rust",
	"java",
	"javascript",
	"typescript",
	"tsx",
	"json",
	"yaml",
	"toml",
	"html",
	"css",
	"bash",
	"lua",
	"markdown",
	"markdown_inline",
	"vim",
	"vimdoc",
	"query",
}
-- Parsers are built with the tree-sitter CLI. On a brand-new machine Mason
-- installs it in the background, so wait for Mason to finish first.
if vim.fn.executable("tree-sitter") == 1 then
	require("nvim-treesitter").install(ts_parsers)
else
	vim.api.nvim_create_autocmd("User", {
		pattern = "MasonToolsUpdateCompleted",
		once = true,
		callback = function()
			require("nvim-treesitter").install(ts_parsers)
		end,
	})
end

vim.api.nvim_create_autocmd("FileType", {
	callback = function(ev)
		-- pcall: keep regex highlighting if there is no parser for this filetype.
		pcall(vim.treesitter.start, ev.buf)
	end,
})

-- Completion: Neovim's built-in completion, popping up as you type.
-- Suggestions come from the language server ("o" = omnifunc, which LSP sets)
-- plus words in open buffers. Keys are in keymaps.lua (Tab/Enter).
-- Signature help is the built-in Ctrl-S in insert mode.
vim.o.autocomplete = true
vim.o.complete = "o,.,w,b,u"
vim.o.completeopt = "menuone,noselect,popup,fuzzy"
vim.api.nvim_create_autocmd("LspAttach", {
	callback = function(ev)
		local client = vim.lsp.get_client_by_id(ev.data.client_id)
		if client and client:supports_method("textDocument/completion") then
			vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
		end
	end,
})

-- Diagnostics
vim.diagnostic.config({ virtual_text = false })
require("tiny-inline-diagnostic").setup()

-- Formatting
local conform_util = require("conform.util")

local function has_config(names)
	return function(_, ctx)
		return vim.fs.find(names, { upward = true, path = vim.fs.dirname(ctx.filename) })[1] ~= nil
	end
end

require("conform").setup({
	formatters = {
		prettier = {
			command = conform_util.from_node_modules("prettier"),
			cwd = conform_util.root_file({ "package.json" }),
			require_cwd = true,
			condition = has_config({
				".prettierrc",
				".prettierrc.json",
				".prettierrc.js",
				".prettierrc.cjs",
				".prettierrc.mjs",
				".prettierrc.yaml",
				".prettierrc.yml",
				"prettier.config.js",
				"prettier.config.cjs",
				"prettier.config.mjs",
			}),
		},
		eslint = {
			-- Plain eslint can't print fixed code to stdout, so let conform
			-- write the buffer to a temp file, run --fix on it, and read it back.
			command = conform_util.from_node_modules("eslint"),
			args = { "--fix", "$FILENAME" },
			stdin = false,
			-- eslint exits 1 when unfixable problems remain; still keep the fixes.
			exit_codes = { 0, 1 },
			cwd = conform_util.root_file({ "package.json" }),
			require_cwd = true,
			condition = has_config({
				".eslintrc",
				".eslintrc.js",
				".eslintrc.cjs",
				".eslintrc.json",
				".eslintrc.yaml",
				".eslintrc.yml",
				"eslint.config.js",
				"eslint.config.cjs",
				"eslint.config.mjs",
				"eslint.config.ts",
			}),
		},
	},
	formatters_by_ft = {
		javascript = { "eslint", "prettier" },
		typescript = { "eslint", "prettier" },
		javascriptreact = { "eslint", "prettier" },
		typescriptreact = { "eslint", "prettier" },
		json = { "prettier" },
		html = { "prettier" },
		css = { "prettier" },
		yaml = { "prettier" },
		markdown = { "prettier" },
		python = { "ruff_format" },
		lua = { "stylua" },
		-- Rust (rustfmt) and Java fall back to their language server's formatter.
	},
	format_on_save = {
		timeout_ms = 2000,
		lsp_format = "fallback",
	},
})

-- File tree
require("nvim-tree").setup()

-- Flash
require("flash").setup()
