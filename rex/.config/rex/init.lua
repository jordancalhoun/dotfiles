-- Rex config: https://www.superlogical.com/rex/docs/customize/config
-- Reload with `rex config reload` (or ctrl+b r).
--
-- Keybinds mirror ~/.tmux.conf so muscle memory carries over:
-- ctrl+b is the prefix, and ctrl+h/j/k/l move between panes unless
-- vim/fzf is in the foreground, in which case the key goes to the program.

local P = "ctrl+b>"

-- Prefix passthrough: ctrl+b twice sends one ctrl+b to the terminal
rex.bind(P .. "ctrl+b", "pane.send_key", { key = "ctrl+b" })

-- Reload config (tmux: bind r source-file)
rex.bind(P .. "r", "client.config.reload")

-- Splits (tmux: " and %)
rex.bind(P .. "shift+'", "pane.split", { direction = "down" })
rex.bind(P .. "shift+5", "pane.split", { direction = "right" })

-- Pane focus with prefix (tmux: bind-key h/j/k/l select-pane)
rex.bind(P .. "h", "pane.focus", { direction = "left" })
rex.bind(P .. "j", "pane.focus", { direction = "down" })
rex.bind(P .. "k", "pane.focus", { direction = "up" })
rex.bind(P .. "l", "pane.focus", { direction = "right" })

-- Common tmux defaults
rex.bind(P .. "c", "client.tab.new")
rex.bind(P .. "n", "client.tab.next")
rex.bind(P .. "p", "client.tab.previous")
rex.bind(P .. ",", "client.tab.rename")
rex.bind(P .. "shift+7", "client.tab.close") -- &
rex.bind(P .. "z", "pane.zoom")
rex.bind(P .. "x", "pane.close")
rex.bind(P .. "o", "pane.focus_next")
rex.bind(P .. "[", "pane.copy_mode.enter")
rex.bind(P .. "s", "session.switch")
rex.bind(P .. "shift+4", "session.rename") -- $
rex.bind(P .. "left", "pane.focus", { direction = "left" })
rex.bind(P .. "down", "pane.focus", { direction = "down" })
rex.bind(P .. "up", "pane.focus", { direction = "up" })
rex.bind(P .. "right", "pane.focus", { direction = "right" })
-- base-index 1: ctrl+b 1..9 go to tabs 1..9
for i = 1, 9 do
  rex.bind(P .. tostring(i), "client.tab.goto", { index = i })
end

-- vim-tmux-navigator: ctrl+h/j/k/l without the prefix
local terminal = "com.superlogical.terminal"
local vim_names = {
  vi = true, vim = true, nvim = true, view = true, lvim = true,
  vimx = true, nvimx = true, fzf = true,
}

local function is_vim(ctx)
  local ok, info = pcall(rex.block.call, terminal, "process", { block_id = ctx.block_id })
  if not ok or type(info) ~= "table" or not info.foreground then
    return false
  end
  local name = (info.foreground.name or ""):gsub("%-wrapped$", ""):gsub("diff$", "")
  return vim_names[name] or vim_names[name:gsub("^g", "")] or false
end

local function navigate(direction)
  return function(ctx)
    if is_vim(ctx) then
      return false -- unhandled: the key goes to vim/fzf
    end
    rex.client.perform{ action = "pane.focus", args = { direction = direction } }
    return true
  end
end

rex.bind("ctrl+h", navigate("left"))
rex.bind("ctrl+j", navigate("down"))
rex.bind("ctrl+k", navigate("up"))
rex.bind("ctrl+l", navigate("right"))
