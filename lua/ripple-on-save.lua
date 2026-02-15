local M = {}

local defaults = {
  steps_ms = 10,
  highlight = "Visual",
  only_modified = true,
  include_special_buffers = false,
  ignore_filetypes = {},
  enabled = true,
}

local namespace = vim.api.nvim_create_namespace("ripple-on-save")

local function clamp(value, min, max)
  if value < min then
    return min
  end
  if value > max then
    return max
  end
  return value
end

local function get_window_bounds(win)
  local start_line = vim.fn.line("w0", win)
  local end_line = vim.fn.line("w$", win)
  local width = vim.api.nvim_win_get_width(win)

  return start_line, end_line, math.max(width - 1, 0)
end

local function get_center(win)
  local cursor = vim.api.nvim_win_get_cursor(win)
  return cursor[1], cursor[2]
end

local function should_flash(buf, opts)
  if not opts.enabled then
    return false
  end
  if opts.only_modified and not vim.b[buf].ripple_on_save_modified then
    return false
  end

  if not opts.include_special_buffers then
    if vim.bo[buf].buftype ~= "" then
      return false
    end
  end

  local filetype = vim.bo[buf].filetype
  if filetype ~= "" and opts.ignore_filetypes[filetype] then
    return false
  end

  return true
end

local function cancel_previous(buf)
  local token = (vim.b[buf].ripple_on_save_token or 0) + 1
  vim.b[buf].ripple_on_save_token = token
  return token
end

local function clear_namespace(buf)
  if vim.api.nvim_buf_is_valid(buf) then
    vim.api.nvim_buf_clear_namespace(buf, namespace, 0, -1)
  end
end

local function highlight_circle(buf, win, token, opts, start_line, end_line, max_col)
  local center_line, center_col = get_center(win)
  local clamped_center_line = clamp(center_line, start_line, end_line)
  local clamped_center_col = clamp(center_col, 0, max_col)
  local max_row_radius = math.max(clamped_center_line - start_line, end_line - clamped_center_line)
  local max_left = clamped_center_col
  local max_right = math.max(max_col - clamped_center_col, 0)
  local max_col_radius = math.max(max_left, max_right)
  local max_radius = math.max(max_row_radius, max_col_radius)

  local function can_continue()
    if not vim.api.nvim_buf_is_valid(buf) or not vim.api.nvim_win_is_valid(win) then
      return false
    end
    return vim.b[buf].ripple_on_save_token == token
  end

  local function step(radius)
    if not can_continue() then
      return
    end
    if radius > max_radius then
      clear_namespace(buf)
      return
    end

    clear_namespace(buf)
    local radius_sq = radius * radius
    local left_edge = clamp(clamped_center_col - radius, 0, max_col)
    local right_edge = clamp(clamped_center_col + radius, 0, max_col)

    for col = left_edge, right_edge do
      local dx = col - clamped_center_col
      local dx_sq = dx * dx
      if dx_sq <= radius_sq then
        local dy = math.floor(math.sqrt(radius_sq - dx_sq) + 0.5)
        local top_line = clamp(clamped_center_line - dy, start_line, end_line)
        local bottom_line = clamp(clamped_center_line + dy, start_line, end_line)
        vim.api.nvim_buf_add_highlight(buf, namespace, opts.highlight, top_line - 1, col, col + 1)
        if bottom_line ~= top_line then
          vim.api.nvim_buf_add_highlight(buf, namespace, opts.highlight, bottom_line - 1, col, col + 1)
        end
      end
    end

    vim.defer_fn(function()
      step(radius + 1)
    end, opts.steps_ms)
  end

  step(0)
end

function M.flash(opts)
  opts = vim.tbl_extend("force", defaults, opts or {})
  local buf = opts.buf or vim.api.nvim_get_current_buf()
  local win = opts.win or vim.fn.bufwinid(buf)
  if win == -1 then
    return
  end
  win = tonumber(win)

  if not should_flash(buf, opts) then
    vim.b[buf].ripple_on_save_modified = nil
    return
  end

  local start_line, end_line, max_col = get_window_bounds(win)
  local token = cancel_previous(buf)

  highlight_circle(buf, win, token, opts, start_line, end_line, max_col)
  vim.b[buf].ripple_on_save_modified = nil
end

function M.setup(opts)
  opts = vim.tbl_extend("force", defaults, opts or {})
  opts.ignore_filetypes = opts.ignore_filetypes or {}
  M._options = opts

  local group = vim.api.nvim_create_augroup("ripple-on-save", { clear = true })
  vim.api.nvim_create_autocmd("BufWritePre", {
    desc = "Capture modified state before save",
    group = group,
    callback = function(args)
      vim.b[args.buf].ripple_on_save_modified = vim.bo[args.buf].modified
    end,
  })
  vim.api.nvim_create_autocmd("BufWritePost", {
    desc = "Ripple sweep on save",
    group = group,
    callback = function(args)
      M.flash(vim.tbl_extend("force", M._options, { buf = args.buf }))
    end,
  })
end

function M.enable()
  M._options = vim.tbl_extend("force", M._options or defaults, { enabled = true })
end

function M.disable()
  M._options = vim.tbl_extend("force", M._options or defaults, { enabled = false })
end

function M.toggle()
  local enabled = true
  if M._options and M._options.enabled ~= nil then
    enabled = M._options.enabled
  end

  if enabled then
    M.disable()
  else
    M.enable()
  end

  return (M._options and M._options.enabled) and true or false
end

return M
