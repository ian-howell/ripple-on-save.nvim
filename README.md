# ripple-on-save.nvim

An animated on-save sweep for Neovim that expands a smooth circle from the cursor.

## Install

Example spec format for `vim.pack`:

```lua
{
  src = "https://github.com/you/ripple-on-save.nvim",
  name = "ripple-on-save",
}
```

## Setup

```lua
require("ripple-on-save").setup({
  steps_ms = 10,
  highlight = "Visual",
  only_modified = true,
  include_special_buffers = false,
  ignore_filetypes = { help = true, qf = true },
  enabled = true,
})
```

## Options

- `steps_ms`: delay between radius steps.
- `highlight`: highlight group used for the sweep.
- `only_modified`: only flash if the buffer was modified before saving.
- `include_special_buffers`: include non-file buffers (`buftype` not empty).
- `ignore_filetypes`: table of filetypes to skip.
- `enabled`: master switch for the sweep.

## Usage

- `require("ripple-on-save").flash(opts)` to trigger manually.
- `require("ripple-on-save").toggle()` to enable/disable at runtime.
- `require("ripple-on-save").enable()` / `disable()` helpers.

## Toggle Examples

```lua
vim.keymap.set("n", "<leader>ur", function()
  require("ripple-on-save").toggle()
end, { desc = "Toggle ripple on save" })
```

```lua
vim.api.nvim_create_user_command("RippleToggle", function()
  local enabled = require("ripple-on-save").toggle()
  vim.notify("Ripple on save: " .. (enabled and "on" or "off"))
end, { desc = "Toggle ripple on save" })
```
