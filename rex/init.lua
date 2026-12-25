-- Rex configuration. Reload with `rex config reload` after editing.

local HOME = os.getenv("HOME")
local PROJECTS_DIR = HOME .. "/projects"
local SHELL = "com.superlogical.terminal.shell"
local TERMINAL = "com.superlogical.terminal"

local function basename(path)
  return (path:gsub("/+$", ""):match("[^/]+$")) or path
end

-- Working directory of a terminal block: the directory the shell last
-- reported, else the foreground process's cwd, else $HOME.
local function block_cwd(block_id)
  if block_id == nil then return HOME end
  local r = rex.block.call(TERMINAL, "pwd", { block_id = block_id })
  if r and r.pwd and r.pwd ~= "" then return r.pwd end
  local p = rex.block.call(TERMINAL, "process", { block_id = block_id })
  if p and p.foreground and p.foreground.cwd then return p.foreground.cwd end
  return HOME
end

local function shell_block(label, cwd, input)
  local options = { cwd = cwd }
  if input then options.initial_input = input end
  return { block = { flavor = SHELL, label = label, options = options } }
end

-- Claude (left), a shell (top right) and lazygit (bottom right). Claude
-- and lazygit run inside a shell so quitting them leaves a prompt instead
-- of closing the pane.
local function dev_layout(dir)
  return {
    split = {
      direction = "horizontal",
      before = shell_block("Claude", dir, "claude\r"),
      after = {
        split = {
          direction = "vertical",
          before = shell_block("Shell", dir),
          after = shell_block("Git", dir, "lazygit\r"),
        },
      },
    },
  }
end

rex.action{
  name = "dev_layout",
  title = "Open Dev Layout",
  description = "New tab with Claude, a shell and lazygit in the focused pane's directory.",
  keywords = "claude lazygit workspace ide",
  args = { dir = "string?" },
  run = function(ctx, args)
    local dir = args.dir or block_cwd(ctx.block_id)
    local w, err = rex.session.new_window{
      window_label = basename(dir),
      layout = dev_layout(dir),
    }
    if err ~= nil then error(err, 0) end
    return { window_id = w.window_id }
  end,
}

local function list_projects()
  local r, err = rex.exec(
    { "find", PROJECTS_DIR, "-mindepth", "1", "-maxdepth", "1", "-type", "d",
      "-not", "-name", ".*" },
    { timeout = 5 })
  if r == nil then error(err, 0) end
  if not r.ok then error(r.stderr, 0) end
  local dirs = {}
  for line in r.stdout:gmatch("[^\n]+") do dirs[#dirs + 1] = line end
  table.sort(dirs, function(a, b) return a:lower() < b:lower() end)
  return dirs
end

local function sessions_by_label()
  local r, err = rex.call("session.list")
  if r == nil then error(err, 0) end
  local by_label = {}
  for _, s in ipairs(r.sessions or {}) do
    if s.label then by_label[s.label] = s.session_id end
  end
  return by_label
end

-- Turns what was typed into an absolute path: a bare name or relative path
-- goes under PROJECTS_DIR, and "~/" expands to $HOME.
local function resolve_dir(text)
  local s = text:match("^%s*(.-)%s*$"):gsub("/+$", "")
  if s == "" then error("open_project: empty project name", 0) end
  for part in s:gmatch("[^/]+") do
    if part == ".." then error("open_project: '..' is not allowed in " .. s, 0) end
  end
  if s:sub(1, 2) == "~/" then return HOME .. s:sub(2) end
  if s:sub(1, 1) == "/" then return s end
  return PROJECTS_DIR .. "/" .. s
end

local function ensure_dir(dir)
  local r, err = rex.exec({ "mkdir", "-p", dir }, { timeout = 5 })
  if r == nil then error(err, 0) end
  if not r.ok then error(r.stderr, 0) end
end

local function show_session(session_id)
  -- Needs a client: absent when run from the CLI without Remote Control.
  local ok, err = pcall(rex.client.queue, "session.select", { session_id = session_id })
  if not ok then rex.log("warn", "open_project: cannot select session: " .. tostring(err)) end
end

rex.action{
  name = "open_project",
  title = "Open Project…",
  description = "Pick a project under ~/projects, or type a new name to create it, and open it in a session with the dev layout.",
  keywords = "repo project session switch new create",
  args = { dir = "string?" },
  run = function(ctx, args)
    local open = sessions_by_label()
    local dir = args.dir and resolve_dir(args.dir)
    if dir == nil then
      local items = {}
      for _, d in ipairs(list_projects()) do
        local name = basename(d)
        items[#items + 1] = {
          id = d,
          title = name,
          subtitle = "~" .. d:sub(#HOME + 1),
          icon = "folder",
          detail = open[name] and "open" or nil,
        }
      end
      local choice, why = rex.ui.pick{
        title = "Open project",
        placeholder = "Filter projects, or type a new name",
        confirm = "Open",
        items = items,
        allow_other = true,
      }
      if choice == nil then
        if why ~= "cancelled" then rex.log("warn", "open_project: " .. why) end
        return
      end
      -- Typed text that matched no project comes back as { text = ... }.
      dir = type(choice) == "table" and resolve_dir(choice.text) or choice
    end
    ensure_dir(dir)

    local name = basename(dir)
    local session_id = open[name]
    if session_id == nil then
      local s, err = rex.call("session.create", {
        label = name,
        initial_windows = { { window_label = name, layout = dev_layout(dir) } },
      })
      if s == nil then error(err, 0) end
      session_id = s.session_id
    end
    show_session(session_id)
    return { session_id = session_id }
  end,
}

rex.bind("shift+cmd+l", "dev_layout")
rex.bind("shift+cmd+o", "open_project")
