local function build_fzf(dir)
	local ok, res = pcall(function()
		return vim.system({ 'make' }, { cwd = dir }):wait()
	end)
	if not ok then
		vim.notify('fzf-native: could not run make (is it installed?)\n' .. tostring(res), vim.log.levels.ERROR)
		return false
	end
	if res.code ~= 0 then
		vim.notify('fzf-native: make failed\n' .. (res.stderr or ''), vim.log.levels.ERROR)
		return false
	end
	return true
end

vim.api.nvim_create_autocmd('PackChanged', {
	callback = function(ev)
		local d = ev.data
		if d.spec.name == 'telescope-fzf-native.nvim'
			and (d.kind == 'install' or d.kind == 'update') then
			build_fzf(d.path)
		end
	end,
})

vim.pack.add({
	'https://github.com/nvim-lua/plenary.nvim',
	'https://github.com/debugloop/telescope-undo.nvim',
	'https://github.com/nvim-telescope/telescope-fzf-native.nvim',
	'https://github.com/nvim-telescope/telescope.nvim',
})

local fzf_dir = vim.fn.stdpath('data') .. '/site/pack/core/opt/telescope-fzf-native.nvim'
if vim.fn.filereadable(fzf_dir .. '/build/libfzf.so') == 0 then
	build_fzf(fzf_dir)
end

local ts = require('telescope')
local ts_undo = require('telescope-undo.actions')
local h_pct = 0.90
local w_pct = 0.80
local w_limit = 75

local standard_setup = {
	borderchars = { '─', '│', '─', '│', '┌', '┐', '┘', '└' },
	preview = { hide_on_startup = true },
	layout_strategy = 'vertical',
	layout_config = {
		vertical = {
			mirror = true,
			prompt_position = 'top',
			width = function(_, cols, _)
				return math.min(math.floor(w_pct * cols), w_limit)
			end,
			height = function(_, _, rows)
				return math.floor(rows * h_pct)
			end,
			preview_cutoff = 10,
			preview_height = 0.4,
		},
	},
}

local fullscreen_setup = {
	borderchars = { '─', '│', '─', '│', '┌', '┐', '┘', '└' },
	preview = { hide_on_startup = false },
	layout_strategy = 'flex',
	layout_config = {
		flex = { flip_columns = 100 },
		horizontal = {
			mirror = false,
			prompt_position = 'top',
			width = function(_, cols, _)
				return math.floor(cols * w_pct)
			end,
			height = function(_, _, rows)
				return math.floor(rows * h_pct)
			end,
			preview_cutoff = 10,
			preview_width = 0.5,
		},
		vertical = {
			mirror = true,
			prompt_position = 'top',
			width = function(_, cols, _)
				return math.floor(cols * w_pct)
			end,
			height = function(_, _, rows)
				return math.floor(rows * h_pct)
			end,
			preview_cutoff = 10,
			preview_height = 0.5,
		},
	},
}

ts.setup {
	defaults = vim.tbl_extend('error', standard_setup, {
		sorting_strategy = 'ascending',
		path_display = { 'filename_first' },
		mappings = {
			n = {
				['o'] = require('telescope.actions.layout').toggle_preview,
				['<C-c>'] = require('telescope.actions').close,
			},
			i = {
				['<C-o>'] = require('telescope.actions.layout').toggle_preview,
			},
		},
	}),
	pickers = {
		find_files = {
			find_command = {
				'fd', '--type', 'f', '-H', '--strip-cwd-prefix',
			},
		},
	},
	extensions = {
		undo = vim.tbl_extend('error', fullscreen_setup, {
			vim_diff_opts = { 
				ctxlen = 4 
			},
			preview_title = 'Diff',
			mappings = {
				i = {
					['<cr>'] = ts_undo.restore,
					['<C-cr>'] = ts_undo.restore,
					['<C-y>d'] = ts_undo.yank_deletions,
					['<C-y>a'] = ts_undo.yank_additions,
				},
				n = {
					['<cr>'] = ts_undo.restore,
					['ya'] = ts_undo.yank_additions,
					['yd'] = ts_undo.yank_deletions,
				},
			},
		}),
	},
}

local fzf_ok, fzf_err = pcall(ts.load_extension, 'fzf')
if not fzf_ok then
	vim.notify('Telescope fzf extension not loaded:\n' .. tostring(fzf_err), vim.log.levels.WARN)
end

ts.load_extension('undo')
