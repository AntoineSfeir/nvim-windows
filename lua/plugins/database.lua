-- SQL: browse databases and run queries. SQL Server needs `sqlcmd` on PATH.
return {
    {
        "kristijanhusak/vim-dadbod-ui",
        dependencies = {
            "tpope/vim-dadbod",
            "kristijanhusak/vim-dadbod-completion",
        },
        cmd = { "DBUI", "DBUIToggle", "DBUIAddConnection", "DBUIFindBuffer" },
        ft = { "sql", "mysql", "plsql" },
        init = function()
            vim.g.db_ui_use_nerd_fonts = 1
            -- Saved connections can contain credentials: keep them out of this repo.
            vim.g.db_ui_save_location = vim.fn.stdpath("data") .. "/db_ui"
            -- The default runs the query on :w, too easy to trigger by accident.
            vim.g.db_ui_execute_on_save = 0
        end,
        keys = {
            { "<leader>Bb", "<cmd>DBUIToggle<cr>",        desc = "Toggle database browser" },
            { "<leader>Ba", "<cmd>DBUIAddConnection<cr>", desc = "Add connection" },
            { "<leader>Bf", "<cmd>DBUIFindBuffer<cr>",    desc = "Attach buffer to a database" },
            { "<leader>Br", "<Plug>(DBUI_ExecuteQuery)",  mode = { "n", "x" }, ft = "sql", desc = "Run query (or selection)" },
        },
    },
}
