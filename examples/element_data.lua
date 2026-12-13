---@namespace Glib
storage = storage --[[@as Storage]] ---@type Storage

local glib = require("glib")
local e = defines.events

script.on_init(function()
    ---@class Storage
    storage = {
        ---@type table<uint64, any>
        gui_data = {}
    }
end)

local handlers = {}

function handlers.close(element, data)
    data.demo_frame.destroy()
end

glib.register_handlers(handlers, function(event, handler)
    local element = event.element
    local reg_id = element.tags.__registration_number --[[@as uint64]]
    local data = storage.gui_data[reg_id]
    handler(event, data)
end)

script.on_event(e.on_object_destroyed, function(event)
    storage.gui_data[event.registration_number] = nil
end)

script.on_event(e.on_player_created, function(event)
    local player = game.get_player(event.player_index) --[[@as LuaPlayer]]

    ---@class DemoData
    local data = {}

    local function callback(element)
        local reg_id = script.register_on_object_destroyed(element)
        storage.gui_data[reg_id] = data
    end

    glib.add(player.gui.screen, {
        args = {type = "frame", name = "demo_frame", direction = "vertical"},
        children = {{
            args = {type = "label", caption = "bruh"}
        }, {
            args = {type = "button", caption = "Click me!"},
            callback = callback,
            _click = handlers.close,
        }}
    }, data)
end)