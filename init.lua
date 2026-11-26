-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

vim.g.mapleader = " "
vim.g.maplocalleader = "\\"
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.expandtab = false
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4

vim.keymap.set({ "n", "i", "v" }, "<C-s>", "<Esc><Cmd>w<CR>", { desc = "Save file" })
vim.keymap.set("n", "<leader>nh", "<Esc><Cmd>noh<CR>", { desc = "No highlight" })

require("lazy").setup({
  spec = {
        {
            'nvim-telescope/telescope.nvim',
			tag = '0.1.8',
            dependencies = { 'nvim-lua/plenary.nvim' },
            config = function()
                local builtin = require('telescope.builtin')
                vim.keymap.set('n', '<leader>ff', builtin.find_files, { desc = 'Telescope find files' })
                vim.keymap.set('n', '<leader>fg', builtin.live_grep, { desc = 'Telescope live grep' })
                vim.keymap.set('n', '<leader>fb', builtin.buffers, { desc = 'Telescope buffers' })
                vim.keymap.set('n', '<leader>fh', builtin.help_tags, { desc = 'Telescope help tags' })
            end
        },
        {
            'nvim-treesitter/nvim-treesitter',
			branch = "master",
--			tag = "0.10.0",
            build = ":TSUpdate",
            config = function () 
                local configs = require("nvim-treesitter.configs")
                configs.setup({
                    auto_install = true,
                    highlight = { enable = true },
                    indent = { enable = true },  
                })
            end
        },
        {
            "catppuccin/nvim",
            name = "catppuccin",
            priority = 1000
        },
		{
			"42paris/42header"
		},
        {
            "Diogo-ss/42-C-Formatter.nvim",
            cmd = "CFormat42",
            config = function()
                local formatter = require "42-formatter"
                formatter.setup({
                    formatter = 'c_formatter_42',
                    filetypes = { c = true, h = true, cpp = true, hpp = true },
                })
            end
        },
		{
			"neovim/nvim-lspconfig"
		},
		{
			"mason-org/mason.nvim",
			opts = {}
		},
		{
			"hrsh7th/nvim-cmp",
			event = "InsertEnter",
			dependencies = {
				-- Snippet Engine & its associated nvim-cmp source
				{
					"L3MON4D3/LuaSnip",
					version = "v2.*",
					build = "make install_jsregexp",
					dependencies = {
						"rafamadriz/friendly-snippets",
					},
					config = function()
						require("luasnip.loaders.from_vscode").lazy_load()
					end,
				},
				"saadparwaiz1/cmp_luasnip",

				-- Adds LSP completion capabilities
				"hrsh7th/cmp-nvim-lsp",

				-- Additional completion sources
				"hrsh7th/cmp-buffer",
				"hrsh7th/cmp-path",
			},
			config = function()
				local cmp = require("cmp")
				local luasnip = require("luasnip")

				cmp.setup({
					snippet = {
						expand = function(args)
							luasnip.lsp_expand(args.body)
						end,
					},
					completion = {
						completeopt = "menu,menuone,noinsert",
					},
					mapping = cmp.mapping.preset.insert({
						-- Scroll documentation window
						["<C-b>"] = cmp.mapping.scroll_docs(-4),
						["<C-f>"] = cmp.mapping.scroll_docs(4),

						-- Manually trigger completion menu
						["<C-Space>"] = cmp.mapping.complete(),

						-- Abort completion
						["<C-e>"] = cmp.mapping.abort(),

						-- Confirm selection
						["<CR>"] = cmp.mapping.confirm({ select = true }),

						-- Super-Tab behavior for completion and snippet jumping
						["<Tab>"] = cmp.mapping(function(fallback)
							if cmp.visible() then
								cmp.select_next_item()
							elseif luasnip.expand_or_locally_jumpable() then
								luasnip.expand_or_jump()
							else
								fallback()
							end
						end, { "i", "s" }),

						["<S-Tab>"] = cmp.mapping(function(fallback)
							if cmp.visible() then
								cmp.select_prev_item()
							elseif luasnip.locally_jumpable(-1) then
								luasnip.jump(-1)
							else
								fallback()
							end
						end, { "i", "s" }),
					}),
					sources = cmp.config.sources({
						{ name = "nvim_lsp" },
						{ name = "luasnip" },
						{ name = "path" },
					}, {
							{ name = "buffer" },
						}),
				})
			end,
		}
    },
    checker = { enabled = true },
})

vim.cmd("colorscheme catppuccin")
