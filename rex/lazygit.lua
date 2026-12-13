-- lazygit in a floating window, in the focused pane's working directory --
local terminal = "com.superlogical.terminal"

local function pane_dir(block_id)
  -- The directory the shell last reported, if it reports one
  local p = rex.block.call(terminal, "pwd", { block_id = block_id })
  if p and p.pwd and p.pwd ~= "" then return p.pwd end
  -- Otherwise the working directory of the pane's foreground program
  local proc = rex.block.call(terminal, "process", { block_id = block_id })
  if proc and proc.foreground and proc.foreground.cwd then return proc.foreground.cwd end
  return nil
end

-- A reported directory can be a file:// URL; turn it into a plain path
local function to_path(dir)
  if not dir then return nil end
  local path = dir:match("^file://[^/]*(/.*)$") or dir
  return (path:gsub("%%(%x%x)", function(h) return string.char(tonumber(h, 16)) end))
end

-- The root of the git repo containing dir, or dir itself outside a repo
local function repo_root(dir)
  local path = to_path(dir)
  if not path then return nil end
  local r = rex.exec({ "git", "-C", path, "rev-parse", "--show-toplevel" }, { timeout = 2 })
  if r and r.ok then return r.stdout:gsub("%s+$", "") end
  return path
end

-- The floating lazygit layer for root in the window holding block_id, if there is one
local function find_lazygit_layer(block_id, root)
  local view = rex.session.view{}
  if not view or not view.windows then return nil end
  for _, window in ipairs(view.windows) do
    local in_window = false
    local candidates = {}
    for _, layer in ipairs(window.layers or {}) do
      for _, block in ipairs(layer.blocks or {}) do
        if block.block_id == block_id then in_window = true end
        if layer.kind ~= "tiled" and block.label == "lazygit" then
          table.insert(candidates, { layer_id = layer.layer_id, block_id = block.block_id })
        end
      end
    end
    if in_window then
      for _, c in ipairs(candidates) do
        local proc = rex.block.call(terminal, "process", { block_id = c.block_id })
        local cwd = proc and proc.foreground and proc.foreground.cwd
        if cwd and repo_root(cwd) == root then return c.layer_id end
      end
      return nil
    end
  end
  return nil
end

rex.action{
  name  = "lazygit_float",
  title = "Open lazygit (floating)",
  run   = function(ctx, args)
    local dir = pane_dir(ctx.block_id)

    -- Bring back this repo's lazygit, minimised or not, rather than starting another
    local layer_id = find_lazygit_layer(ctx.block_id, repo_root(dir))
    if layer_id then
      local _, err = rex.session.set_layer_state{
        session_id = ctx.session_id,
        layer_id   = layer_id,
        state      = "normal",
        focus      = true,
      }
      if err ~= nil then error(err, 0) end
      return
    end

    local _, err = rex.session.new_layer{
      bounds = { 0.05, 0.05, 0.9, 0.9 },
      focus  = true,
      layout = rex.layout.block{
        flavor  = "com.superlogical.terminal.shell",
        label   = "lazygit",
        options = { command = { "lazygit" }, cwd = dir },
      },
    }
    if err ~= nil then error(err, 0) end
  end,
}
