-- [[ Markdown ]]
-- markdown-preview: live preview of markdown files in the browser

local gh = require('custom.util').gh

-- The build step (downloading the prebuilt preview server) is handled in `custom/pack.lua`.
--
-- Commands: `:MarkdownPreview`, `:MarkdownPreviewStop`, `:MarkdownPreviewToggle`
vim.pack.add { gh 'iamcco/markdown-preview.nvim' }

vim.api.nvim_create_autocmd('FileType', {
  pattern = 'markdown',
  callback = function(ev) vim.keymap.set('n', '<leader>tm', '<cmd>MarkdownPreviewToggle<CR>', { desc = '[T]oggle [M]arkdown preview', buf = ev.buf }) end,
})
