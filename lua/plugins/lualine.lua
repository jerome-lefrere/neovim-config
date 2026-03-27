return {
  "nvim-lualine/lualine.nvim",
  opts = function(_, opts)

    local rules = {
      { match = "/devenv/.*CLEAN", bg = "#b71c1c", txt = "CLEAN" },
      { match = "/devenv/", bg = "#1cb71c", txt = "DEV" },
    }

    local default_bg = "#1cb71c"

    local function buf_path()
      return vim.api.nvim_buf_get_name(0) or ""
    end

    local function bg_for_path(path)
      path = (path or "")
      for _, r in ipairs(rules) do
        if path:match(r.match) then
          return r.bg
        end
      end
      return default_bg
    end

    local function should_display()
      local path = buf_path()
      for _, r in ipairs(rules) do
        if path:match(r.match) then
          return true
        end
      end
      return false
    end

    local function env_component()
      local path = buf_path()
      for _, r in ipairs(rules) do
        if path:match(r.match) then
          return r.txt
        end
      end
      return ""
    end

    local function env_color_bg()
      return { bg = bg_for_path(buf_path()) }
    end

    opts.sections = opts.sections or {}
    opts.sections.lualine_a = {
      { "mode", separator = { right = "" } },
      {
        env_component,
        color = env_color_bg,
        icon = "󱗆",
        cond = should_display,
        separator = { left = "", right = "" },
      },
    }

  end,
}
