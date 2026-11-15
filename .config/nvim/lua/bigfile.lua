local max_size = 10000000
local large_size = 1500000
local max_avg_line_length = 1000

local function has_long_lines(buf, size)
  return size > max_avg_line_length * vim.api.nvim_buf_line_count(buf)
end

vim.filetype.add({
  pattern = {
    [".*"] = {
      function(_, buf)
        if not buf or vim.bo[buf].filetype == "bigfile" then
          return
        end
        local size = vim.fn.getfsize(vim.api.nvim_buf_get_name(buf))
        if size > max_size or (size > 0 and has_long_lines(buf, size)) then
          return "bigfile"
        end
      end,
      { priority = math.huge },
    },
  },
})

local group = vim.api.nvim_create_augroup("bigfile", { clear = true })

vim.api.nvim_create_autocmd("BufReadPre", {
  group = group,
  callback = function(ev)
    if vim.fn.getfsize(ev.file) > large_size then
      vim.b[ev.buf].large_file = true
      vim.opt_local.foldmethod = "manual"
    end
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = "bigfile",
  callback = function(ev)
    local path = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(ev.buf), ":p")
    if has_long_lines(ev.buf, vim.fn.getfsize(path)) then
      vim.opt_local.wrap = false
      vim.cmd("silent! NoMatchParen")
      vim.api.nvim_create_autocmd("BufEnter", { group = group, buffer = ev.buf, command = "silent! NoMatchParen" })
      vim.api.nvim_create_autocmd("BufLeave", { group = group, buffer = ev.buf, command = "silent! DoMatchParen" })
      return
    end
    local ft = vim.filetype.match({ buf = ev.buf, filename = path }) or ""
    vim.schedule(function()
      if vim.api.nvim_buf_is_valid(ev.buf) then
        vim.bo[ev.buf].syntax = ft
      end
    end)
  end,
})
