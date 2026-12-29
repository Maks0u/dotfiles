vim.pack.add({
    'https://github.com/stevearc/conform.nvim',
})

local biome_or_prettier = { 'biome-check', 'prettier', stop_after_first = true }

local conform = require('conform')

conform.setup({
    default_format_opts = {
        lsp_format = 'fallback',
    },
    formatters_by_ft = {
        bash = { 'shfmt' },
        javascript = biome_or_prettier,
        json = biome_or_prettier,
        lua = { 'stylua' },
        markdown = { 'prettier' },
        sh = { 'shfmt' },
        typescript = biome_or_prettier,
        yaml = { 'prettier' },
        zsh = { 'shfmt' },
    },
})

vim.keymap.set({ 'n', 'v' }, '<Leader>f', function()
    conform.format({ async = false, timeout = 1000 })
end, { desc = '[F]ormat' })
