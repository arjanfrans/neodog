local config = require('neodog.config')
local mood = require('neodog.mood')
local window = require('neodog.window')

local M = {}

local highlights = {
    calm = 'NeodogCalm',
    running = 'NeodogCalm',
    happy = 'NeodogHappy',
    angry = 'NeodogAngry',
    asleep = 'NeodogAsleep',
    howling = 'NeodogCalm',
    sniffing = 'NeodogCalm',
    fetching = 'NeodogHappy',
}

local default_links = {
    NeodogCalm = 'DiagnosticWarn',
    NeodogHappy = 'DiagnosticOk',
    NeodogAngry = 'DiagnosticError',
    NeodogAsleep = 'Comment',
}

local timer
local last_face

local function face()
    local current = mood.current()
    if current == 'angry' then
        return ('UòᴥóU %d'):format(mood.error_count())
    end
    return ({
        calm = 'U･ᴥ･U',
        running = 'U･ᴥ･U/',
        happy = 'U^ᴥ^U ♥',
        asleep = 'U-ᴥ-U zZ',
        howling = 'U-ᴼ-U ♪',
        sniffing = 'U･ᴥ･U ?',
        fetching = 'U^ᴥ^U o',
    })[current]
end

local function refresh()
    local current = mood.current()
    window.draw(current, highlights[current])
    local next_face = face()
    if next_face ~= last_face then
        last_face = next_face
        vim.cmd.redrawtabline()
        vim.cmd.redrawstatus()
    end
end

local function define_highlights()
    for name, link in pairs(default_links) do
        vim.api.nvim_set_hl(0, name, { link = link, default = true })
    end
end

function M.pet()
    mood.cheer_up()
    refresh()
end

function M.toggle()
    config.window = not config.window
    refresh()
end

function M.width()
    return vim.fn.strdisplaywidth(face()) + 2
end

function M.component()
    return ('%%0@v:lua.NeodogClick@%%#%s# %s %%X'):format(highlights[mood.current()], face())
end

function _G.NeodogClick(_, _, mouse_button)
    if mouse_button == 'r' then
        M.toggle()
    else
        M.pet()
    end
end

local function fetch_yank()
    if vim.v.event.operator == 'y' then
        mood.throw_ball()
    end
end

function M.setup(options)
    for name, value in pairs(options or {}) do
        config[name] = value
    end

    define_highlights()
    mood.watch_keys()

    local group = vim.api.nvim_create_augroup('neodog', { clear = true })
    vim.api.nvim_create_autocmd('ColorScheme', { group = group, callback = define_highlights })
    vim.api.nvim_create_autocmd('BufWritePost', { group = group, callback = M.pet })
    vim.api.nvim_create_autocmd('TextYankPost', { group = group, callback = fetch_yank })
    vim.api.nvim_create_user_command('Neodog', M.toggle, { desc = 'Show or hide the dog' })

    if timer then
        timer:stop()
        timer:close()
    end
    timer = vim.uv.new_timer()
    timer:start(config.frame_duration_ms, config.frame_duration_ms, vim.schedule_wrap(refresh))
end

return M
