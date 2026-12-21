vim.api.nvim_create_autocmd('PackChanged', {
	callback = function(ev)
		local d = ev.data
		if d.spec.name == 'nvim-treesitter' and d.kind == 'update' then
			if not d.active then vim.cmd.packadd('nvim-treesitter') end
			vim.cmd('TSUpdate')
		end
	end,
})

vim.pack.add({ 'https://github.com/nvim-treesitter/nvim-treesitter' })

require('nvim-treesitter').install({
	'java', 'cpp', 'rust', 'python', 'javascript', 'typescript',
	'bash', 'json', 'toml', 'yaml',
})

vim.api.nvim_create_autocmd('FileType', {
	callback = function(args)
		pcall(vim.treesitter.start, args.buf)
	end,
})
