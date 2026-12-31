-- Conform: the single owner of formatting (manual + on-save).
-- LSP formatting is only used as a fallback when no formatter is listed below.
return {
    'stevearc/conform.nvim',
    event = { 'BufReadPre', 'BufNewFile' },
    config = function()
        local conform = require('conform')
        conform.setup({
            formatters_by_ft = {
                -- conform runs the first available formatter in the list.
                -- prettierd is a daemonized prettier (faster); falls back to prettier.
                lua = { 'stylua' },
                typescript = { 'prettierd', 'prettier' },
                typescriptreact = { 'prettierd', 'prettier' },
                javascript = { 'prettierd', 'prettier' },
                javascriptreact = { 'prettierd', 'prettier' },
                json = { 'prettierd', 'prettier' },
                markdown = { 'prettierd', 'prettier' },
                html = { 'prettierd', 'prettier' },
                yaml = { 'prettierd', 'prettier' },
                css = { 'prettierd', 'prettier' },
                sh = { 'shfmt' },
                bash = { 'shfmt' },
                python = { 'black' },
                cs = { 'csharpier' },
                sql = { 'sql_formatter' },
            },
            formatters = {
                sql_formatter = { prepend_args = { '--language', 'tsql' } },
            },

            -- Format on save (toggle with <leader>tf). lsp_format = 'fallback'
            -- means: use the LSP only for filetypes with no formatter above.
            format_on_save = function(bufnr)
                if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
                    return
                end
                -- Reformatting whole SQL scripts or Razor views makes noisy
                -- diffs; format those by hand with <leader>l.
                local ft = vim.bo[bufnr].filetype
                if ft == 'sql' or ft == 'razor' then
                    return
                end
                return { timeout_ms = 1000, lsp_format = 'fallback' }
            end,
        })

        vim.keymap.set({ 'n', 'v' }, '<leader>l', function()
            conform.format({ lsp_format = 'fallback', async = false, timeout_ms = 1000 })
        end, { desc = 'Format file (or selection)' })

        vim.keymap.set('n', '<leader>tf', function()
            vim.g.disable_autoformat = not vim.g.disable_autoformat
            vim.notify('Format on save: ' .. (vim.g.disable_autoformat and 'OFF' or 'ON'))
        end, { desc = '[T]oggle [f]ormat on save' })
    end,
}
