vim.loader.enable()

require "plugins"
require "dapconfig"
require "keybindings"
require "autocmds"
require "lsp"

vim.cmd "set nowrap"
vim.cmd.colorscheme("neopywal")
vim.o.number = true
vim.o.relativenumber = true
vim.o.termguicolors = true
vim.o.completeopt = "menu,menuone,noselect"
vim.g.mapleader = " "
-- vim.opt.clipboard:append("unnamedplus")

require("nvim-autopairs").setup()
require("trouble").setup()
require("neopywal").setup()

require("colorizer").setup {
  "*",
  css = {rgb_fn = true}
}

require("lualine").setup {
	extensions = {"trouble"},
	sections = {
		lualine_c = {"filename", "lsp_status"}
	}
}

require("bufferline").setup {
	options = {
		diagnostics = "nvim_lsp",
	}
}

require("yazi").setup {
	open_for_directories = false,
	keymaps = {
		show_help = "<f1>",
	},
}

require("blink.cmp").setup {
	snippets = {preset = "vsnip"},
	sources = { default = {"lsp", "path", "snippets", "buffer"} },
	completion = {
		list = {
			selection = {preselect = false, auto_insert = true}
		},
		documentation = {
			auto_show = true,
		}
	},
	signature = {
		enabled = true
	},
	keymap = {
		preset = "default",
		["<Tab>"] = {"select_next", "fallback"},
		["<S-Tab>"] = {"select_prev", "fallback"},
		["<C-Tab>"] = {"show", "show_documentation", "hide_documentation", "fallback"},
		["<CR>"] = {"select_and_accept", "fallback"},
		["<C-Up>"] = {"scroll_documentation_up", "fallback"},
		["<C-Down>"] = {"scroll_documentation_down", "fallback"},
	}
}
