return {

  {
    "Tsuzat/NeoSolarized.nvim",
    opts = {
      transparent = false
    }
  },
  {
    "catppuccin/nvim",
    opts = {
      transparent_background = true
    }
  },
  {
    "folke/tokyonight.nvim",
    opts = {
      style = "night",
      transparent = true
    }
  },
  {
    "rebelot/kanagawa.nvim",
    opts = {
      transparent = true,
      colors = {
        theme = {
          all = {
            ui = {
              bg_gutter = "none"
            }
          }
        }
      }
    }
  },
  {
    "neanias/everforest-nvim",
    config = function ()
      require("everforest").setup({
        italics = true,
        transparent_background_level = 1,
      })
    end
  },
  -- Configure LazyVim to load gruvbox
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "everforest",
    },
  },
}
