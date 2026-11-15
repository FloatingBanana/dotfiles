vim.api.nvim_create_autocmd("PackChanged", {
	callback = function(ev)
		local name, kind = ev.data.spec.name, ev.data.kind

		if name == "nvim-treesitter" and kind == "update" then
			if not ev.data.active then vim.cmd.packadd("nvim-treesitter") end
			vim.cmd("TSUpdate")
		end

		if name == "blink.cmp" and kind == "update" then
			require("blink.cmp").build():pwait()
		end
	end
})

vim.pack.add {
	"https://github.com/nvim-tree/nvim-web-devicons",
	"https://github.com/nvim-lua/plenary.nvim",
	"https://github.com/hrsh7th/vim-vsnip",
	"https://codeberg.org/FelipeLema/bink-cmp-vsnip.git",
	"https://github.com/Saghen/blink.lib",

	"https://github.com/numToStr/FTerm.nvim",
	"https://github.com/lewis6991/gitsigns.nvim",
	"https://github.com/nvim-lualine/lualine.nvim",
	"https://github.com/norcalli/nvim-colorizer.lua",
	"https://github.com/mfussenegger/nvim-dap",
	"https://github.com/neovim/nvim-lspconfig",
	"https://github.com/Saghen/blink.cmp",
	"https://github.com/akinsho/bufferline.nvim",
	"https://github.com/windwp/nvim-autopairs",
	"https://github.com/nvim-treesitter/nvim-treesitter",
	"https://github.com/navarasu/onedark.nvim",
	"https://github.com/nvim-telescope/telescope.nvim",
	"https://github.com/folke/trouble.nvim",
	"https://github.com/folke/which-key.nvim",
	"https://github.com/ziglang/zig.vim",
	{src = "https://github.com/RedsXDD/neopywal.nvim", name = "neopywal"},

	{src = "https://github.com/mikavilpas/yazi.nvim", version = vim.version.range("*")},
}
