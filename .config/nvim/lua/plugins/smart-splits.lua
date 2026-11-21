return {
	'smart-splits-nvim/smart-splits.nvim',
	lazy = false, -- backend-tmux must load at startup to set @pane-is-vim
	cond = vim.env.HERDR_ENV ~= '1', -- use herdr-splits for Herdr
	config = function(_, opts)
		-- A custom `config` replaces lazy.nvim's automatic setup(opts) call,
		-- so call it explicitly; otherwise no mux backend is registered.
		require('smart-splits').setup(opts)
		-- moving between splits (crosses into tmux panes at the edge)
		vim.keymap.set('n', '<C-h>', require('smart-splits').move_cursor_left)
		vim.keymap.set('n', '<C-j>', require('smart-splits').move_cursor_down)
		vim.keymap.set('n', '<C-k>', require('smart-splits').move_cursor_up)
		vim.keymap.set('n', '<C-l>', require('smart-splits').move_cursor_right)
		-- resizing splits
		vim.keymap.set('n', '<M-h>', require('smart-splits').resize_left)
		vim.keymap.set('n', '<M-j>', require('smart-splits').resize_down)
		vim.keymap.set('n', '<M-k>', require('smart-splits').resize_up)
		vim.keymap.set('n', '<M-l>', require('smart-splits').resize_right)
		-- swapping buffers between windows
		vim.keymap.set('n', '<leader><leader>h', require('smart-splits').swap_buf_left)
		vim.keymap.set('n', '<leader><leader>j', require('smart-splits').swap_buf_down)
		vim.keymap.set('n', '<leader><leader>k', require('smart-splits').swap_buf_up)
		vim.keymap.set('n', '<leader><leader>l', require('smart-splits').swap_buf_right)
	end,
	dependencies = {
		{ 'smart-splits-nvim/backend-tmux', main = 'smart-splits-backend-tmux' },
	},
	opts = {
		mux = { backend = 'smart-splits-backend-tmux' },
		move = { at_edge = 'split' }
	}
}
