-- Run from the repository root with: nvim -u NONE -i NONE --headless -l tests/neovim.lua
local root = "dotfiles/home/.config/nvim/"
local failures = 0

local function test(name, fn)
  local ok, err = xpcall(fn, debug.traceback)
  if ok then
    print("PASS " .. name)
  else
    failures = failures + 1
    print("FAIL " .. name .. "\n" .. err)
  end
end

local function with_debugger(fn)
  local old_dap = package.loaded.dap
  local old_input, old_confirm = vim.fn.input, vim.fn.confirm
  local old_system, old_notify = vim.system, vim.notify
  local state = { inputs = {}, confirms = {}, calls = {}, notifications = {}, result = { code = 0 } }
  local dap = { adapters = {}, configurations = {}, listeners = { on_config = {} }, ABORT = {} }
  package.loaded.dap = dap
  vim.fn.input = function()
    assert(#state.inputs > 0, "unexpected input prompt")
    return table.remove(state.inputs, 1)
  end
  vim.fn.confirm = function()
    assert(#state.confirms > 0, "unexpected confirmation prompt")
    return table.remove(state.confirms, 1)
  end
  vim.system = function(args, opts)
    table.insert(state.calls, { args = args, opts = opts })
    return {
      wait = function()
        return state.result
      end,
    }
  end
  vim.notify = function(message, level)
    table.insert(state.notifications, { message = message, level = level })
  end

  local ok, err = xpcall(function()
    dofile(root .. "lua/plugins/debugging.lua")[1].config()
    fn(dap, state)
  end, debug.traceback)

  package.loaded.dap = old_dap
  vim.fn.input, vim.fn.confirm = old_input, old_confirm
  vim.system, vim.notify = old_system, old_notify
  assert(ok, err)
end

test("Lua syntax", function()
  local files = vim.fn.glob(root .. "lua/**/*.lua", false, true)
  table.insert(files, root .. "init.lua")
  for _, file in ipairs(files) do
    local chunk, err = loadfile(file)
    assert(chunk, err)
  end
end)

test("LSP options preserve capabilities and shortcuts", function()
  local spec = dofile(root .. "lua/plugins/lsp.lua")
  local old_blink = package.loaded["blink.cmp"]
  local old_exepath, old_executable = vim.fn.exepath, vim.fn.executable
  vim.fn.exepath = function()
    return ""
  end
  vim.fn.executable = function()
    return 0
  end
  package.loaded["blink.cmp"] = {
    get_lsp_capabilities = function(caps, include_defaults)
      assert(include_defaults)
      caps.textDocument = { completion = { snippetSupport = true } }
      return caps
    end,
  }
  local opts = {
    servers = {
      ["*"] = { capabilities = { workspace = { fileOperations = { didRename = true } } }, keys = {} },
      gopls = { settings = {} },
      jsonls = {},
      lua_ls = {},
    },
  }
  local ok, err = xpcall(function()
    assert(spec[2].config == nil, "LazyVim LSP config must not be replaced")
    spec[2].opts(nil, opts)
    assert(opts.servers.pyright and opts.servers.html and opts.servers.bashls)
    assert(opts.servers.gopls and opts.servers.jsonls and opts.servers.lua_ls)
    assert(opts.servers.powershell_es.enabled == false, "missing pwsh must not enable PowerShell LSP")
    assert(opts.servers.ts_ls.enabled == false and opts.servers.roslyn.enabled == false)
    assert(opts.servers["*"].capabilities.workspace.fileOperations.didRename)
    assert(opts.servers["*"].capabilities.textDocument.completion.snippetSupport)
    local keys = opts.servers["*"].keys
    assert(keys[1][1] == "<leader>cr" and keys[1][2] == vim.lsp.buf.references)
    assert(keys[2][1] == "<leader>cR" and keys[2][2] == vim.lsp.buf.rename)
    assert(vim.tbl_contains(spec[1].opts.ensure_installed, "ts_ls"))
    assert(vim.tbl_contains(spec[1].opts.ensure_installed, "powershell_es"))
    assert(vim.tbl_contains(spec[3].opts.ensure_installed, "shellcheck"))

    vim.fn.exepath = function()
      return "/usr/bin/pwsh"
    end
    local present = { servers = { ["*"] = { capabilities = {}, keys = {} } } }
    spec[2].opts(nil, present)
    assert(present.servers.powershell_es.shell == "/usr/bin/pwsh")
    assert(present.servers.powershell_es.enabled ~= false)

    vim.fn.exepath = function()
      return ""
    end
    vim.fn.executable = function(path)
      assert(path == vim.fn.expand("~/.local/bin/pwsh"))
      return 1
    end
    local local_install = { servers = { ["*"] = { capabilities = {}, keys = {} } } }
    spec[2].opts(nil, local_install)
    assert(local_install.servers.powershell_es.shell == vim.fn.expand("~/.local/bin/pwsh"))
  end, debug.traceback)
  package.loaded["blink.cmp"] = old_blink
  vim.fn.exepath, vim.fn.executable = old_exepath, old_executable
  assert(ok, err)
end)

test("normal t and type definition mapping", function()
  vim.g.mapleader = " "
  dofile(root .. "lua/config/keymaps.lua")
  assert(vim.fn.maparg("t", "n") == "")
  assert(vim.fn.maparg("<Space>cD", "n", false, true).desc == "Type definition")
end)

test("Razor virtual HTML bridge remains configured", function()
  local old_roslyn = package.loaded.roslyn
  local old_start = vim.lsp.start
  local old_autocmd = vim.api.nvim_create_autocmd
  local bridge, started, buf
  package.loaded.roslyn = { setup = function() end }
  vim.lsp.config("roslyn", { cmd = function() end, filetypes = { "cs", "razor" } })
  vim.lsp.config("html", { cmd = function() end, filetypes = { "html" }, root_dir = "/tmp/opencode" })
  vim.lsp.start = function(config, opts)
    started = { name = config.name, buf = opts.bufnr, loaded = vim.api.nvim_buf_is_loaded(opts.bufnr) }
  end
  vim.api.nvim_create_autocmd = function(event, opts)
    local id = old_autocmd(event, opts)
    if event == "BufNew" and opts.pattern == "*__virtual.html" then
      bridge = id
    end
    return id
  end
  local ok, err = xpcall(function()
    dofile(root .. "lua/plugins/roslyn.lua")[1].config(nil, {})
    assert(bridge and vim.lsp.is_enabled("roslyn"))
    vim.lsp.enable("html")
    buf = vim.uri_to_bufnr("file:///tmp/opencode/dotfiles-test__virtual.html")
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "<div>test</div>" })
    assert(
      vim.wait(1000, function()
        return started ~= nil
      end),
      "HTML LSP was not started"
    )
    assert(vim.bo[buf].filetype == "html")
    assert(started.name == "html" and started.buf == buf and started.loaded)
  end, debug.traceback)
  vim.lsp.enable({ "html", "roslyn" }, false)
  if bridge then
    vim.api.nvim_del_autocmd(bridge)
  end
  if buf and vim.api.nvim_buf_is_valid(buf) then
    vim.api.nvim_buf_delete(buf, { force = true })
  end
  package.loaded.roslyn = old_roslyn
  vim.lsp.start = old_start
  vim.api.nvim_create_autocmd = old_autocmd
  assert(ok, err)
end)

test("manual .NET build passes paths as arguments", function()
  with_debugger(function(dap, state)
    state.confirms = { 1 }
    state.inputs = { "/tmp/My App/Project.csproj", "/tmp/My App/bin/App.dll" }
    local program = dap.configurations.cs[1].program()
    assert(program == "/tmp/My App/bin/App.dll")
    assert(vim.deep_equal(state.calls[1].args, { "dotnet", "build", "-c", "Debug", "/tmp/My App/Project.csproj" }))
    assert(state.calls[1].opts.text == true)
    assert(dap.configurations.fsharp[1].type == "coreclr")
  end)
end)

test("failed or cancelled .NET builds abort the launch", function()
  with_debugger(function(dap, state)
    state.confirms = { 1 }
    state.inputs = { "/tmp/project.csproj" }
    state.result = { code = 1, stderr = "build failed" }
    assert(dap.configurations.cs[1].program() == dap.ABORT)
    assert(state.notifications[1].message:find("build failed", 1, true))
  end)
  with_debugger(function(dap, state)
    state.confirms = { 1 }
    state.inputs = { "" }
    assert(dap.configurations.cs[1].program() == dap.ABORT)
    assert(#state.calls == 0)
  end)
  with_debugger(function(dap, state)
    state.confirms = { 2 }
    state.inputs = { "" }
    assert(dap.configurations.cs[1].program() == dap.ABORT)
    assert(#state.calls == 0)
  end)
end)

test("unexecuted VS Code tasks are reported", function()
  with_debugger(function(dap, state)
    local config = { type = "coreclr", preLaunchTask = "build" }
    assert(dap.listeners.on_config["dotfiles.coreclr_prelaunch"](config) == config)
    assert(state.notifications[1].message:find("was not run", 1, true))
  end)
end)

test("Python debug adapter reports a missing environment", function()
  local old_dap, old_python = package.loaded.dap, package.loaded["dap-python"]
  local old_executable, old_notify = vim.fn.executable, vim.notify
  local old_env = vim.env.NVIM_DEBUGPY_PYTHON
  local dap = { adapters = {} }
  local called, message = false, nil
  package.loaded.dap = dap
  package.loaded["dap-python"] = {
    setup = function(python)
      assert(python == "/missing/debugpy/bin/python")
      dap.adapters.python = function()
        called = true
      end
    end,
  }
  vim.env.NVIM_DEBUGPY_PYTHON = "/missing/debugpy/bin/python"
  vim.fn.executable = function()
    return 0
  end
  vim.notify = function(msg)
    message = msg
  end
  local ok, err = xpcall(function()
    dofile(root .. "lua/plugins/debugging.lua")[3].config()
    dap.adapters.python(function() end, { request = "launch" })
    assert(not called and message:find("not found", 1, true))
    dap.adapters.debugpy(function() end, { request = "attach" })
    assert(called, "attach must not require a local debugpy executable")
    called = false
    vim.fn.executable = function()
      return 1
    end
    dap.adapters.python(function() end, { request = "launch" })
    assert(called, "an installed debugpy adapter should be used")
  end, debug.traceback)
  package.loaded.dap, package.loaded["dap-python"] = old_dap, old_python
  vim.fn.executable, vim.notify = old_executable, old_notify
  vim.env.NVIM_DEBUGPY_PYTHON = old_env
  assert(ok, err)
end)

test("snippets, parsers, and theme settings", function()
  local completion = dofile(root .. "lua/plugins/completions.lua")
  assert(completion.opts.sources.providers.snippets.opts.friendly_snippets)
  local treesitter = dofile(root .. "lua/plugins/treesitter.lua")[1]
  assert(vim.tbl_contains(treesitter.opts.ensure_installed, "c_sharp"))
  assert(treesitter.build == nil and treesitter.opts.auto_install == nil)
  local colors = dofile(root .. "lua/plugins/colorscheme.lua")
  assert(colors[1].opts.colorscheme == "vscode")
  dofile(root .. "lua/config/options.lua")
  assert(vim.o.background == "dark")
  for i = 2, #colors do
    assert(colors[i].lazy == true)
  end
  assert(dofile(root .. "lua/plugins/statusline.lua")[1].enabled == false)
end)

if failures > 0 then
  vim.cmd.cquit(1)
end
print("All Neovim configuration tests passed")
