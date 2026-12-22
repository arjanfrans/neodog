local config = require('neodog.config')

local M = {}

local last_key_at = vim.uv.now()
local happy_until = 0
local fetching_until = 0

local function idle_ms()
    return vim.uv.now() - last_key_at
end

local function is_typing()
    return vim.api.nvim_get_mode().mode:sub(1, 1) == 'i' and idle_ms() < 1000
end

local function is_searching()
    local cmdline_type = vim.fn.getcmdtype()
    return cmdline_type == '/' or cmdline_type == '?'
end

local function is_recording()
    return vim.fn.reg_recording() ~= ''
end

function M.watch_keys()
    vim.on_key(function(_, typed)
        if typed and typed ~= '' then
            last_key_at = vim.uv.now()
        end
    end, vim.api.nvim_create_namespace('neodog'))
end

function M.cheer_up()
    happy_until = vim.uv.now() + config.happy_duration_ms
end

function M.throw_ball()
    fetching_until = vim.uv.now() + config.fetch_duration_ms
end

function M.error_count()
    return vim.diagnostic.count(0)[vim.diagnostic.severity.ERROR] or 0
end

function M.current()
    if vim.uv.now() < happy_until then
        return 'happy'
    end
    if idle_ms() > config.sleep_after_ms then
        return 'asleep'
    end
    if is_searching() then
        return 'sniffing'
    end
    if is_recording() then
        return 'howling'
    end
    if vim.uv.now() < fetching_until then
        return 'fetching'
    end
    if M.error_count() > 0 then
        return 'angry'
    end
    return is_typing() and 'running' or 'calm'
end

return M
