-- nvim-treesitter (main branch rewrite).
-- Parsers are installed with :TSInstall / auto-installed below; highlighting
-- and indentation are enabled per buffer via the FileType autocmd.
local parsers = {
    "c",
    "c_sharp",
    "cpp",
    "lua",
    "vim",
    "vimdoc",
    "query",
    "markdown",
    "markdown_inline",
    "python",
    "tsx",
    "typescript",
    "javascript",
    "php",
    "html",
    "css",
    "json",
    "yaml",
    "xml",
    "bash",
    "dockerfile",
    "dart",
}

return {
    'nvim-treesitter/nvim-treesitter',
    branch = 'main',
    build = ':TSUpdate',
    lazy = false,
    config = function()
        -- Installing parsers compiles C: only auto-install when a compiler
        -- exists (zig/gcc/clang/MSVC). Without one, buffers quietly fall back
        -- to regex syntax highlighting via the pcall below.
        local has_compiler = false
        for _, cc in ipairs({ 'cc', 'gcc', 'clang', 'cl', 'zig' }) do
            if vim.fn.executable(cc) == 1 then
                has_compiler = true
                break
            end
        end
        if has_compiler then
            -- Install any missing parsers (no-op for ones already installed)
            require('nvim-treesitter').install(parsers)
        end

        vim.api.nvim_create_autocmd('FileType', {
            group = vim.api.nvim_create_augroup('treesitter.start', {}),
            callback = function(ev)
                -- Start highlighting if a parser exists for this filetype
                if pcall(vim.treesitter.start, ev.buf) then
                    vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
                end
            end,
        })
    end,
}
