return {
  -- Core debugging
  {
    "mfussenegger/nvim-dap",
    lazy = true,
    dependencies = {
      "nvim-neotest/nvim-nio",
    },
    config = function()
      local dap = require("dap")

      -- .NET debugging adapter
      local netcoredbg_command = vim.fn.expand("~/.local/share/netcoredbg/netcoredbg")
      if vim.fn.executable(netcoredbg_command) ~= 1 then
        netcoredbg_command = vim.fn.exepath("netcoredbg")
      end
      if netcoredbg_command == "" then
        netcoredbg_command = "/usr/local/bin/netcoredbg/netcoredbg"
      end

      dap.adapters.coreclr = {
        type = "executable",
        command = netcoredbg_command,
        args = { "--interpreter=vscode" },
      }

      local last_project_path
      local last_dll_path

      local function build_project()
        local path = vim.fn.input("Path to your *proj file: ", last_project_path or (vim.fn.getcwd() .. "/"), "file")
        if path == "" then
          return false
        end
        last_project_path = path

        local ok, result = pcall(function()
          return vim.system({ "dotnet", "build", "-c", "Debug", path }, { text = true }):wait()
        end)
        if not ok then
          vim.notify("Could not start dotnet build: " .. tostring(result), vim.log.levels.ERROR)
          return false
        end
        if result.code ~= 0 then
          local output = vim.trim(result.stderr or "")
          if output == "" then
            output = vim.trim(result.stdout or "")
          end
          vim.notify("dotnet build failed (exit " .. tostring(result.code) .. ")\n" .. output, vim.log.levels.ERROR)
          return false
        end
        vim.notify("dotnet build succeeded", vim.log.levels.INFO)
        return true
      end

      local function get_dll_path()
        if last_dll_path then
          local choice = vim.fn.confirm("Change the DLL path?\n" .. last_dll_path, "&yes\n&no", 2)
          if choice == 0 then
            return dap.ABORT
          elseif choice == 2 then
            return last_dll_path
          end
        end
        local path = vim.fn.input("Path to dll: ", last_dll_path or (vim.fn.getcwd() .. "/bin/Debug/"), "file")
        if path == "" then
          return dap.ABORT
        end
        last_dll_path = path
        return path
      end

      -- nvim-dap reads launch.json itself, but does not execute VS Code tasks.
      dap.listeners.on_config["dotfiles.coreclr_prelaunch"] = function(config)
        if config.type == "coreclr" and config.preLaunchTask then
          vim.notify(
            'VS Code preLaunchTask "' .. config.preLaunchTask .. '" was not run; run it manually before debugging.',
            vim.log.levels.WARN
          )
        end
        return config
      end

      local fallback = {
        {
          type = "coreclr",
          name = "launch - netcoredbg (choose DLL)",
          request = "launch",
          program = function()
            local choice = vim.fn.confirm("Should I recompile first?", "&yes\n&no", 2)
            if choice == 0 or (choice == 1 and not build_project()) then
              return dap.ABORT
            end
            return get_dll_path()
          end,
        },
      }
      dap.configurations.cs = fallback
      dap.configurations.fsharp = vim.deepcopy(fallback)
    end,
  },
  -- DAP UI - visual debugger interface
  {
    "rcarriga/nvim-dap-ui",
    dependencies = {
      "mfussenegger/nvim-dap",
    },
    config = function()
      local dap = require("dap")
      local dapui = require("dapui")

      dapui.setup()

      -- Auto open/close UI
      dap.listeners.before.attach.dapui_config = function()
        dapui.open()
      end
      dap.listeners.before.launch.dapui_config = function()
        dapui.open()
      end
      dap.listeners.before.event_terminated.dapui_config = function()
        dapui.close()
      end
      dap.listeners.before.event_exited.dapui_config = function()
        dapui.close()
      end
    end,
  },

  -- Python debugging support
  {
    "mfussenegger/nvim-dap-python",
    dependencies = {
      "mfussenegger/nvim-dap",
    },
    ft = "python",
    config = function()
      local python = vim.env.NVIM_DEBUGPY_PYTHON
      if not python or python == "" then
        python = vim.fn.stdpath("data") .. "/debugpy/bin/python"
      end
      python = vim.fn.expand(python)
      require("dap-python").setup(python)

      local dap = require("dap")
      local adapter = dap.adapters.python
      local function checked_adapter(callback, config)
        if config.request ~= "attach" and vim.fn.executable(python) ~= 1 then
          vim.notify(
            "Python debug adapter not found: " .. python .. ". See the Neovim README for setup.",
            vim.log.levels.ERROR
          )
          return
        end
        adapter(callback, config)
      end
      dap.adapters.python = checked_adapter
      dap.adapters.debugpy = checked_adapter
    end,
  },
}
