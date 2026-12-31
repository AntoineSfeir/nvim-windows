-- GitHub Copilot: inline ghost-text suggestions + a chat pane.
-- For work machines where Claude isn't allowed; claudecode.lua stays for
-- machines where it is. First use: run :Copilot auth (device-code login).
return {
    {
        "zbirenbaum/copilot.lua",
        cmd = "Copilot",
        event = "InsertEnter",
        opts = {
            -- Use the prebuilt copilot-language-server binary instead of the
            -- Node.js one: locked-down machines often have no Node.
            server = { type = "binary" },
            suggestion = {
                enabled = true,
                auto_trigger = true,
                keymap = {
                    -- Tab/CR belong to blink.cmp; Copilot lives on Alt keys
                    accept = "<M-l>",
                    accept_word = "<M-w>",
                    accept_line = "<M-j>",
                    next = "<M-]>",
                    prev = "<M-[>",
                    dismiss = "<C-]>",
                },
            },
            panel = { enabled = false }, -- ghost text + chat is enough
        },
    },
    {
        "CopilotC-Nvim/CopilotChat.nvim",
        branch = "main",
        dependencies = {
            "zbirenbaum/copilot.lua",
            "nvim-lua/plenary.nvim",
        },
        -- tiktoken speeds up token counting but needs make; skip where absent
        build = (vim.fn.has("win32") == 0 and vim.fn.executable("make") == 1)
            and "make tiktoken" or nil,
        cmd = { "CopilotChat", "CopilotChatToggle", "CopilotChatModels" },
        opts = {
            window = { border = "rounded" },
        },
        keys = {
            { "<leader>Pc", "<cmd>CopilotChatToggle<cr>",        desc = "Toggle Copilot chat" },
            { "<leader>Pm", "<cmd>CopilotChatModels<cr>",        desc = "Select Copilot model" },
            {
                "<leader>Pq",
                function()
                    vim.ui.input({ prompt = "Copilot quick chat: " }, function(input)
                        if input and input ~= "" then
                            require("CopilotChat").ask("#buffer:active " .. input)
                        end
                    end)
                end,
                desc = "Quick chat (about buffer)",
            },
            { "<leader>Pe", "<cmd>CopilotChatExplain #buffer:active<cr>", desc = "Explain code (buffer)" },
            { "<leader>Pe", ":CopilotChatExplain<cr>", mode = "x", desc = "Explain code (selection)" },
            { "<leader>Pr", "<cmd>CopilotChatReview #buffer:active<cr>", desc = "Review code (buffer)" },
            { "<leader>Pr", ":CopilotChatReview<cr>", mode = "x", desc = "Review code (selection)" },
            { "<leader>Pf", "<cmd>CopilotChatFix #buffer:active<cr>", desc = "Fix code (buffer)" },
            { "<leader>Pf", ":CopilotChatFix<cr>", mode = "x", desc = "Fix code (selection)" },
            { "<leader>Pt", "<cmd>CopilotChatTests #buffer:active<cr>", desc = "Generate tests (buffer)" },
            { "<leader>Pt", ":CopilotChatTests<cr>", mode = "x", desc = "Generate tests (selection)" },
            { "<leader>Pd", "<cmd>CopilotChatDocs #buffer:active<cr>", desc = "Generate docs (buffer)" },
            { "<leader>Pd", ":CopilotChatDocs<cr>", mode = "x", desc = "Generate docs (selection)" },
        },
    },
}
