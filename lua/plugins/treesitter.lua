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
    config = function(plugin)
        -- nvim-treesitter only links its queries into the runtimepath when it
        -- compiles a parser. The prebuilt DLLs in windows-runtime/ skip that
        -- step, so expose the queries directly. Must precede $VIMRUNTIME,
        -- whose own queries target different grammar revisions.
        if vim.fn.has('win32') == 1 then
            vim.opt.rtp:prepend(plugin.dir .. '/runtime')

            -- nvim 0.11 rejects one pattern in the C++ query ("Impossible
            -- pattern"), which would disable C++ highlighting entirely.
            if vim.fn.has('nvim-0.12') == 0 then
                local text = {}
                for _, f in ipairs(vim.treesitter.query.get_files('cpp', 'highlights')) do
                    vim.list_extend(text, vim.fn.readfile(f))
                end
                local query = table.concat(text, '\n'):gsub('%(using_declaration.-%] @module%)', '')
                pcall(vim.treesitter.query.set, 'cpp', 'highlights', query)
            end
        end

        -- Installing parsers compiles C: only auto-install when a compiler
        -- exists (zig/gcc/clang/MSVC). Without one, Windows uses the
        -- prebuilt DLLs and other systems fall back to regex highlighting.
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
