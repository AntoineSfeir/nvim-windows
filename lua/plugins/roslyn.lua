-- C#, Blazor (.razor) and Razor views (.cshtml), all served by Roslyn.
-- The server is installed by lsp.lua when `dotnet` is available.
return {
    {
        "seblyng/roslyn.nvim",
        -- Needs nvim 0.12+. `cond`, not `enabled`, so lazy-lock.json keeps the pin.
        cond = vim.fn.has("nvim-0.12") == 1,
        ft = { "cs", "razor" },
        opts = {},
        -- `init`, not `config`: the plugin starts the server as soon as it loads,
        -- so the settings must already be registered.
        init = function()
            vim.lsp.config("roslyn", {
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
                    ["csharp|completion"] = {
                        dotnet_show_completion_items_from_unimported_namespaces = true,
                    },
                },
            })
        end,
    },
}
