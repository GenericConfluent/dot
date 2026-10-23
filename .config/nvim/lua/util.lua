local function banner(opts)
  local width = vim.bo.textwidth > 0 and vim.bo.textwidth or 80
  local text = " " .. opts.args .. " "
  local pad = width - vim.fn.strdisplaywidth(text)
  if pad < 2 then
    vim.notify("Banner: text too long for width " .. width, vim.log.levels.WARN)
    return
  end
  local left = math.floor(pad / 2)
  vim.api.nvim_set_current_line(("="):rep(left) .. text .. ("="):rep(pad - left))
end

vim.api.nvim_create_user_command("Banner", banner, { nargs = "+" })
