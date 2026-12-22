# neodog

An animated ASCII dog that lives in the corner of Neovim and reacts to what you do.

```
         woof!   <3
               __
  |           /^ \__
   \_________/  ___o)
    |  ____   |   U
    |_|_   |_|_
```

| Mood | When |
|---|---|
| Calm | Nothing special is going on |
| Running | You are typing in insert mode |
| Happy | You saved a file or petted the dog |
| Sniffing | You are typing a `/` or `?` search |
| Howling | You are recording a macro |
| Fetching | You yanked text |
| Angry | The current buffer has diagnostic errors |
| Asleep | No key was pressed for two minutes |

## Install

Developed on Neovim 0.13.

```lua
vim.pack.add({ 'https://github.com/arjanfrans/neodog' })
require('neodog').setup()
```

## Options

These are the defaults:

```lua
require('neodog').setup({
    window = true,
    sleep_after_ms = 2 * 60 * 1000,
    happy_duration_ms = 3000,
    fetch_duration_ms = 2000,
    frame_duration_ms = 250,
    min_columns = 80,
    min_lines = 20,
})
```

The dog hides when the editor is smaller than `min_columns` or `min_lines`.

## Usage

- `:Neodog` shows or hides the dog.
- `require('neodog').pet()` makes the dog happy.
- `require('neodog').component()` returns a small clickable face for your `tabline` or `statusline`. Left click pets the dog, right click shows or hides it.

## Highlights

`NeodogCalm`, `NeodogHappy`, `NeodogAngry` and `NeodogAsleep`.
