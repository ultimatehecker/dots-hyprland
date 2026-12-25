vim.pack.add({
	'https://github.com/neovim/nvim-lspconfig',
	'https://github.com/mason-org/mason.nvim',
	'https://github.com/mason-org/mason-lspconfig.nvim',
})

require('mason').setup()

vim.lsp.config('lua_ls', {
	settings = {
		Lua = { diagnostics = { globals = { 'vim' } } },
	},
})

require('mason-lspconfig').setup({
	ensure_installed = {
		'rust_analyzer',
		'clangd', -- C and C++ 
		'ts_ls', -- TypeScript / JavaScript
		'lua_ls', -- Lua
		'pyright', -- Python
		'bashls', -- Bash
		--'jdtls', -- Java
		'cssls', -- CSS
	},
})

vim.diagnostic.config({
	virtual_text = true,
	severity_sort = true,
})

vim.opt.completeopt = { 'menuone', 'noselect', 'popup' }
vim.api.nvim_create_autocmd('LspAttach', {
	callback = function(args)
		local client = vim.lsp.get_client_by_id(args.data.client_id)
		local function map(keys, fn, desc)
			vim.keymap.set('n', keys, fn, { buffer = args.buf, desc = desc })
		end

		map('gd', vim.lsp.buf.definition, 'Go to definition')
		map('<leader>lf', function() vim.lsp.buf.format({ async = true }) end, 'Format file')
		map('<leader>ld', vim.diagnostic.open_float, 'Show line diagnostics')
		map('<leader>fs', function() require('telescope.builtin').lsp_document_symbols() end, 'Symbols in file')
		map('<leader>fd', function() require('telescope.builtin').diagnostics() end, 'All diagnostics')

		-- Built-in autocomplete popup as you type
		if client and client:supports_method('textDocument/completion') then
			vim.lsp.completion.enable(true, client.id, args.buf, { autotrigger = true })
		end
	end,
})

vim.lsp.config('qmlls', {
  cmd = { 'qmlls6' },
  filetypes = { 'qml', 'qmljs' },
  root_markers = { '.git', 'CMakeLists.txt', '*.pro' },
})

vim.lsp.enable('qmlls')

vim.lsp.config('jdtls', {
	cmd_env = { JAVA_HOME = '/usr/lib/jvm/java-25-openjdk' },
	settings = {
		java = {
			configuration = {
				runtimes = {
					{ name = 'JavaSE-1.8', path = '/usr/lib/jvm/java-8-openjdk' },
					{ name = 'JavaSE-17', path = '/usr/lib/jvm/java-17-openjdk' },
					{ name = 'JavaSE-21', path = '/usr/lib/jvm/java-21-openjdk' },
					{ name = 'JavaSE-25', path = '/usr/lib/jvm/java-25-openjdk', default = true }
				},
			},
		},
	},
})

vim.lsp.config("clangd", {
    cmd = {
        "clangd",
        "--background-index",
        "--clang-tidy",
        "--query-driver=/usr/bin/arm-none-eabi-*",
    },
})

vim.lsp.enable("clangd")
