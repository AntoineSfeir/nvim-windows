return {
    {
        "seblyng/roslyn.nvim",
        -- current roslyn.nvim needs nvim 0.12+; on older nvim (e.g. a Windows
        -- box stuck on 0.11) skip it cleanly — treesitter highlighting and
        -- everything else still works, just no C# LSP until nvim is updated.
        -- `cond`, not `enabled`, so lazy-lock.json keeps the pins.
        cond = vim.fn.has("nvim-0.12") == 1,
        ft = { "cs", "razor" },
        dependencies = {
            "tris203/rzls.nvim", -- Razor LSP, needed for .razor/.cshtml
        },
        config = function()
            require("rzls").setup({})

            require("roslyn").setup({
                config = {
                    capabilities = require("blink.cmp").get_lsp_capabilities(),
                    settings = {
                        ["csharp|inlay_hints"] = {
                            csharp_enable_inlay_hints_for_implicit_object_creation = true,
                            csharp_enable_inlay_hints_for_implicit_variable_types = true,
                            csharp_enable_inlay_hints_for_lambda_parameter_types = true,
                            csharp_enable_inlay_hints_for_types = true,
                            dotnet_enable_inlay_hints_for_indexer_parameters = true,
                            dotnet_enable_inlay_hints_for_literal_parameters = true,
                            dotnet_enable_inlay_hints_for_object_creation_parameters = true,
                            dotnet_enable_inlay_hints_for_other_parameters = true,
                            dotnet_enable_inlay_hints_for_parameters = true,
                        },
                        ["csharp|code_lens"] = {
                            dotnet_enable_references_code_lens = true,
                        },
                    },
                },
            })
        end,
    },
    -- NOTE: install the C# language servers once with :MasonInstall roslyn rzls
}
