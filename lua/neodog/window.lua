local animations = require('neodog.animations')
local config = require('neodog.config')

local M = {}

local width = 24
local height = 6

local buffer
local window
local step = 0
local last_mood

local function can_show()
    return config.window
        and #vim.api.nvim_list_uis() > 0
        and vim.o.columns >= config.min_columns
        and vim.o.lines >= config.min_lines
        and vim.fn.getcmdwintype() == ''
end

local function hide()
    if window and vim.api.nvim_win_is_valid(window) then
        vim.api.nvim_win_close(window, true)
    end
    window = nil
end

local function position()
    return {
        relative = 'editor',
        anchor = 'SE',
        row = vim.o.lines - vim.o.cmdheight - 1,
        col = vim.o.columns,
        width = width,
        height = height,
    }
end

local function is_in_current_tab()
    return window
        and vim.api.nvim_win_is_valid(window)
        and vim.api.nvim_win_get_tabpage(window) == vim.api.nvim_get_current_tabpage()
end

local function show()
    if is_in_current_tab() then
        vim.api.nvim_win_set_config(window, position())
        return
    end
    hide()
    if not (buffer and vim.api.nvim_buf_is_valid(buffer)) then
        buffer = vim.api.nvim_create_buf(false, true)
    end
    window = vim.api.nvim_open_win(buffer, false, vim.tbl_extend('force', position(), {
        style = 'minimal',
        border = 'none',
        focusable = false,
        zindex = 10,
        noautocmd = true,
    }))
    vim.wo[window].list = false
end

local function redraw_during_search()
    if vim.fn.getcmdtype():find('[/?]') then
        vim.api.nvim__redraw({ win = window, flush = true })
    end
end

function M.draw(mood, highlight)
    if not can_show() then
        hide()
        return
    end
    show()
    step = mood == last_mood and step + 1 or 0
    last_mood = mood
    local animation = animations[mood]
    local index = math.floor(step / animation.ticks) % #animation + 1
    local frame = animation[index]:gsub('\n$', '')
    vim.api.nvim_buf_set_lines(buffer, 0, -1, false, vim.split(frame, '\n'))
    vim.wo[window].winhighlight = 'NormalFloat:' .. highlight
    redraw_during_search()
end

return M
