-- lua/favorites.lua
local M = {}

local data_file = vim.fn.stdpath("data") .. "/favorites.json"

-- ---------- persistence ----------
local function read_file(path)
  local f = io.open(path, "r")
  if not f then return nil end
  local s = f:read("*a")
  f:close()
  return s
end

local function write_file(path, s)
  local f = assert(io.open(path, "w"))
  f:write(s)
  f:close()
end

local function load()
  local s = read_file(data_file)
  if not s or s == "" then return {} end
  local ok, decoded = pcall(vim.json.decode, s)
  if not ok or type(decoded) ~= "table" then return {} end
  return decoded
end

local function save(items)
  -- keep it stable/deterministic
  write_file(data_file, vim.json.encode(items))
end

local function normalize(path)
  if not path or path == "" then return nil end
  return vim.fs.normalize(vim.fn.fnamemodify(path, ":p"))
end

local function uniq_push(list, item)
  for _, v in ipairs(list) do
    if v == item then return list end
  end
  table.insert(list, item)
  return list
end

-- ---------- public API ----------
function M.list()
  return load()
end

function M.add(path)
  path = normalize(path or vim.api.nvim_buf_get_name(0))
  if not path or path == "" then
    vim.notify("No file to add", vim.log.levels.WARN)
    return
  end
  local items = load()
  uniq_push(items, path)
  save(items)
  vim.notify("Added favorite: " .. path)
end

function M.remove(path)
  path = normalize(path or vim.api.nvim_buf_get_name(0))
  if not path then return end
  local items = load()
  local out = {}
  for _, v in ipairs(items) do
    if v ~= path then table.insert(out, v) end
  end
  save(out)
  vim.notify("Removed favorite: " .. path)
end

function M.clear()
  save({})
  vim.notify("Favorites cleared")
end

-- ---------- Snacks picker integration ----------
function M.pick()
  local ok, snacks = pcall(require, "snacks")
  if not ok then
    vim.notify("snacks.nvim not found", vim.log.levels.ERROR)
    return
  end

  local items = load()
  if #items == 0 then
    vim.notify("No favorites yet. Use :FavAdd", vim.log.levels.INFO)
    return
  end

  -- snacks.picker interface can vary a bit across versions; this shape works for most:
  snacks.picker({
    title = "Favorites",
    items = vim.tbl_map(function(p)
      local name = vim.fn.fnamemodify(p, ":t")
      local dir = vim.fn.fnamemodify(p, ":h")
      return {
        text = name .. "  " .. dir,
        file = p,
      }
    end, items),
    confirm = function(picker, item)
      picker:close()
      if not item then return end
      vim.cmd.edit(vim.fn.fnameescape(item.file or item.path))
    end,
    -- optional: quick delete from the list:works 
    actions = {
      delete = function(item)
        if not item then return end
        M.remove(item.file or item.path)
        M.pick() -- reopen refreshed
      end,
    },
    -- optional keymap for delete inside the picker (depends on snacks version)
    keys = {
      ["<C-d>"] = "delete",
    },
  })
end

-- ---------- commands ----------
function M.setup()
  vim.api.nvim_create_user_command("FavAdd", function(opts)
    M.add(opts.args ~= "" and opts.args or nil)
  end, { nargs = "?", complete = "file" })

  vim.api.nvim_create_user_command("FavRemove", function(opts)
    M.remove(opts.args ~= "" and opts.args or nil)
  end, { nargs = "?", complete = "file" })

  vim.api.nvim_create_user_command("FavPick", function()
    M.pick()
  end, {})

  vim.api.nvim_create_user_command("FavClear", function()
    M.clear()
  end, {})
end

return M
