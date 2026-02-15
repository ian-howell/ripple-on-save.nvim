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
})
```

## Options

- `steps_ms`: delay between radius steps.
- `highlight`: highlight group used for the sweep.
- `only_modified`: only flash if the buffer was modified before saving.
- `include_special_buffers`: include non-file buffers (`buftype` not empty).
- `ignore_filetypes`: table of filetypes to skip.

## Usage

- `require("ripple-on-save").flash(opts)` to trigger manually.
