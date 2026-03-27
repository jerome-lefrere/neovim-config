return {
  -- no actual plugin, just config:
  -- `lazy = true` so it doesn't do anything until used
  dir = "~/.config/nvim/lua/jerome/",
  dev = true,
  -- lazy = true,
  config = function()
    require("jerome.favorites").setup()
    -- vim.keymap.set("n", "<leader>ff", function() require("jerome.favorites").pick() end, { desc = "Pick favorite file" })
    -- vim.keymap.set("n", "<leader>fa", function() require("jerome.favorites").add() end, { desc = "Add favorite" })
    -- vim.keymap.set("n", "<leader>fr", function() require("jerome.favorites").remove() end, { desc = "Remove favorite" })
  end,
}
