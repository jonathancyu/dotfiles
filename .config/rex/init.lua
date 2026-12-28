-- Project sessions for Rex. Expand the globs on each invocation so new repos appear immediately.
local function projects()
  local result = assert(rex.exec{"/bin/zsh", "-f", "-c", [=[
    cd "$HOME" || exit 1
    typeset -aU dirs
    dirs=(workspace(N-/) dotfiles(N-/) obsidian(N-/)
          workspace/reference(N-/) workspace/open-source(N-/))
    for dir in workspace/*(N-/); do
      if [[ -e "$dir/.git" ]]; then
        dirs+=("$dir")
      else
        dirs+=("$dir"/*(N-/))
      fi
    done
    dirs+=(dotfiles/.config/*(N-/) dotfiles/.local/*/*(N-/))
    (( $#dirs )) && printf '%s\0' "$dirs[@]"
  ]=]})
  assert(result.ok, "Cannot list project directories: " .. result.stderr)
  local items, counts = {}, {}
  for path in result.stdout:gmatch("[^%z]+") do
    local name = path:match("[^/]+$"):gsub("%.", "_")
    counts[name] = (counts[name] or 0) + 1
    items[#items+1] = { id = path, title = name, subtitle = "~/" .. path, icon = "folder" }
  end
  for _, item in ipairs(items) do
    if counts[item.title] > 1 then item.title = item.id:gsub("%.", "_") end
  end
  return items
end

local function sessions()
  local by_name = {}
  for _, s in ipairs(assert(rex.call("session.list")).sessions or {}) do
    by_name[s.label] = s.session_id
  end
  return by_name
end

rex.action{
  name = "sessionizer",
  title = "Sessionizer: Open Project…",
  run = function()
    local items, running, names = projects(), sessions(), {}
    for _, item in ipairs(items) do
      names[item.id] = item.title
      if running[item.title] then item.detail = "Open" end
    end
    local path = rex.ui.pick{title="Sessionizer", placeholder="Find a project", items=items}
    if not path then return end
    local label = assert(names[path])
    local id = sessions()[label]
    if not id then
      local layout = rex.layout.block{
        flavor = "com.superlogical.terminal.shell",
        options = { cwd = os.getenv("HOME") .. "/" .. path },
      }
      id = assert(rex.call("session.create", {
        label = label, initial_windows = {{layout = layout}},
      })).session_id
    end
    rex.client.queue("session.select", {session_id = id})
  end,
}
rex.bind("alt+s", "sessionizer")

rex.action{
  name = "lazygit",
  title = "Open LazyGit in New Tab",
  run = function()
    local process = rex.block.call("com.superlogical.terminal", "process", {})
    local fg = process.foreground or process.child
    rex.session.new_window{
      window_label = "LazyGit",
      layout = rex.layout.block{
        flavor = "com.superlogical.terminal.shell",
        options = { cwd = fg.cwd, command = { "lazygit" } },
      },
    }
  end,
}
rex.bind("ctrl+g", "lazygit")

-- Let editors and nested multiplexers handle their own split navigation.
local handles_splits = { nvim = true, vim = true, tmux = true, zellij = true }
for key, direction in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
  rex.bind("ctrl+" .. key, function(ctx)
    if not ctx.block_id then return false end
    local process = rex.block.call("com.superlogical.terminal", "process", {})
    local fg = process and process.foreground
    if not fg or handles_splits[fg.name] then return false end
    rex.session.focus_direction{ direction = direction }
    return true
  end)
end
