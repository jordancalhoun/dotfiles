-- Ctrl-h/j/k/l moves between Neovim splits, and past the edge into the
-- neighboring multiplexer pane: tmux via vim-tmux-navigator, or Rex via
-- `rex focus` when running directly in Rex (REX_BLOCK set, not inside tmux).
local in_rex = vim.env.REX_BLOCK ~= nil and vim.env.TMUX == nil

if in_rex then
  local function navigate(wincmd, direction)
    return function()
      local win = vim.api.nvim_get_current_win()
      vim.cmd.wincmd(wincmd)
      if vim.api.nvim_get_current_win() == win then
        vim.system({ "rex", "focus", direction, "-s", vim.env.REX_BLOCK })
      end
    end
  end

  vim.keymap.set("n", "<c-h>", navigate("h", "left"), { desc = "Navigate left (Rex)" })
  vim.keymap.set("n", "<c-j>", navigate("j", "down"), { desc = "Navigate down (Rex)" })
  vim.keymap.set("n", "<c-k>", navigate("k", "up"), { desc = "Navigate up (Rex)" })
  vim.keymap.set("n", "<c-l>", navigate("l", "right"), { desc = "Navigate right (Rex)" })
  vim.keymap.set("n", "<c-\\>", "<c-w>p", { desc = "Previous window" })
end

return {
  "christoomey/vim-tmux-navigator",
  -- Stays installed, but only loads outside Rex
  cond = not in_rex,
  cmd = {
    "TmuxNavigateLeft",
    "TmuxNavigateDown",
    "TmuxNavigateUp",
    "TmuxNavigateRight",
    "TmuxNavigatePrevious",
    "TmuxNavigatorProcessList",
  },
  keys = {
    { "<c-h>", "<cmd><C-U>TmuxNavigateLeft<cr>" },
    { "<c-j>", "<cmd><C-U>TmuxNavigateDown<cr>" },
    { "<c-k>", "<cmd><C-U>TmuxNavigateUp<cr>" },
    { "<c-l>", "<cmd><C-U>TmuxNavigateRight<cr>" },
    { "<c-\\>", "<cmd><C-U>TmuxNavigatePrevious<cr>" },
  },
}
