-- keybinds --
rex.bind("cmd+s", "session.switch")
rex.bind("cmd+g", "pane.go_to_directory")

-- actions --
require("lazygit")

rex.bind("cmd+l", "lazygit_float")
