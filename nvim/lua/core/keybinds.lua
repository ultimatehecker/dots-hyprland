-- Telescope
vim.keymap.set('n', '<leader>ff', function() require('telescope.builtin').find_files() end, { desc = 'Find files' })
vim.keymap.set('n', '<leader>fg', function() require('telescope.builtin').live_grep() end,  { desc = 'Grep in project' })
vim.keymap.set('n', '<leader>fb', function() require('telescope.builtin').buffers() end,    { desc = 'Open buffers' })
vim.keymap.set('n', '<leader>fr', function() require('telescope.builtin').oldfiles() end,   { desc = 'Recent files' })
vim.keymap.set('n', '<leader>fh', function() require('telescope.builtin').help_tags() end,  { desc = 'Help pages' })
vim.keymap.set('n', '<leader>fk', function() require('telescope.builtin').keymaps() end,    { desc = 'Search keymaps' })

-- Undo tree
vim.keymap.set('n', '<leader>u', function() require('telescope').extensions.undo.undo() end, { desc = 'Undo history' })

-- Non-Telescope examples
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>', { desc = 'Clear search highlight' })
