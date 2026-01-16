return {
  "mfussenegger/nvim-dap",
  dependencies = {
    "rcarriga/nvim-dap-ui",
    "nvim-neotest/nvim-nio", -- Required for dap-ui
    "williamboman/mason.nvim",
    "jay-babu/mason-nvim-dap.nvim",
    "mfussenegger/nvim-dap-python", -- specialized support for python
  },
  config = function()
    local dap = require("dap")
    local dapui = require("dapui")

    -- 1. Setup Mason integration
    require("mason-nvim-dap").setup({
      -- Automaticaly install these debuggers
      ensure_installed = { "python", "codelldb" },
      handlers = {
        -- Default handler: Setup every adapter automatically
        function(config)
          require("mason-nvim-dap").default_setup(config)
        end,
        -- Custom handler for Python (we use dap-python instead)
        python = function(config)
          -- Do nothing here, we set it up below with dap-python
        end,
      },
    })

    -- 2. Setup the UI
    dapui.setup()

    -- Auto-open UI when debugging starts
    dap.listeners.before.attach.dapui_config = function() dapui.open() end
    dap.listeners.before.launch.dapui_config = function() dapui.open() end
    dap.listeners.before.event_terminated.dapui_config = function() dapui.close() end
    dap.listeners.before.event_exited.dapui_config = function() dapui.close() end

    -- 3. Language Specific Configs

    -- PYTHON SETUP
    -- Point to the debugpy installed by Mason
    local mason_path = vim.fn.stdpath("data") .. "/mason/packages/debugpy/venv/bin/python"
    require("dap-python").setup(mason_path)

    -- C++ SETUP (CodeLLDB)
    -- mason-nvim-dap handles the adapter, but we need to tell dap how to launch the file
    dap.configurations.cpp = {
      {
        name = "Launch file",
        type = "codelldb",
        request = "launch",
        program = function()
          return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
        end,
        cwd = "${workspaceFolder}",
        stopOnEntry = false,
      },
    }
    -- Reuse the C++ config for C and Rust
    dap.configurations.c = dap.configurations.cpp
    dap.configurations.rust = dap.configurations.cpp

    -- 4. Keymaps
    vim.keymap.set("n", "<F5>", dap.continue, { desc = "Debug: Start/Continue" })
    vim.keymap.set("n", "<F10>", dap.step_over, { desc = "Debug: Step Over" })
    vim.keymap.set("n", "<F11>", dap.step_into, { desc = "Debug: Step Into" })
    vim.keymap.set("n", "<F12>", dap.step_out, { desc = "Debug: Step Out" })
    vim.keymap.set("n", "<leader>b", dap.toggle_breakpoint, { desc = "Debug: Toggle Breakpoint" })
    vim.keymap.set("n", "<leader>B", function()
      dap.set_breakpoint(vim.fn.input("Breakpoint condition: "))
    end, { desc = "Debug: Set Conditional Breakpoint" })
  end,
}
