-- lazygit in a floating window, in the focused pane's working directory --
local function pane_dir(block_id)
  local terminal = "com.superlogical.terminal"
  -- The directory the shell last reported, if it reports one
  local p = rex.block.call(terminal, "pwd", { block_id = block_id })
  if p and p.pwd and p.pwd ~= "" then return p.pwd end
  -- Otherwise the working directory of the pane's foreground program
  local proc = rex.block.call(terminal, "process", { block_id = block_id })
  if proc and proc.foreground and proc.foreground.cwd then return proc.foreground.cwd end
  return nil
end

rex.action{
  name  = "lazygit_float",
  title = "Open lazygit (floating)",
  run   = function(ctx, args)
    local _, err = rex.session.new_layer{
      bounds = { 0.05, 0.05, 0.9, 0.9 },
      focus  = true,
      layout = rex.layout.block{
        flavor  = "com.superlogical.terminal.shell",
        label   = "lazygit",
        options = { command = { "lazygit" }, cwd = pane_dir(ctx.block_id) },
      },
    }
    if err ~= nil then error(err, 0) end
  end,
}
