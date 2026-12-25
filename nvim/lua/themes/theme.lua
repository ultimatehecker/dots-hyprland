vim.pack.add({
	{ src = "https://github.com/folke/tokyonight.nvim" }
})

vim.opt.termguicolors = true

require("tokyonight").setup({
    transparent = true,

    styles = {
        sidebars = "transparent",
        floats = "dark",
    },
})

vim.cmd.colorscheme('tokyonight-night')
