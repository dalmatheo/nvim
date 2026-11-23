local M = {}

function M.load(path)
  path = path or vim.fn.expand("~/.config/nvim/.env")

  local file = io.open(path, "r")
  if not file then
    return
  end

  for line in file:lines() do
    if line:match("%S") and not line:match("^%s*#") then
      local key, value = line:match("^%s*([%w_]+)%s*=%s*(.-)%s*$")
      if key and value then
        value = value:gsub('^"(.*)"$', "%1"):gsub("^'(.*)'$", "%1")
        vim.env[key] = value
      end
    end
  end

  file:close()
end

return M
