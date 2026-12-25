local c = dofile('modules/bulky.lua')
local config = {
    trash = { model = 11 },
    barrel = { model = 12 },
    bulky = { model = 13, bulky = true, disableKeys = { disableSprint = true }, dict = 'box', anim = 'idle' },
}
local inventory = { [8] = { name = 'barrel' }, [4] = { name = 'trash' } }
assert(c.selectItem(config, inventory) == 'trash')
inventory[9] = { name = 'bulky' }
assert(c.selectItem(config, inventory) == 'bulky')
inventory[9].count = 0
assert(c.selectItem(config, inventory) == 'trash')
local function yes()
    return true
end
local function noop() end
local threads, handlers, events, alive = {}, {}, {}, {}
local current, nextEntity, speed, frames = 100, 0, nil, 0
local state = {}
function state:set(key, value)
    self[key] = value
    handlers[key]('player:1', key, value)
end
cache = { ped = 100, serverId = 1, resource = 'carry' }
LocalPlayer = { state = state }
function Player()
    return LocalPlayer
end
function PlayerId()
    return 0
end
function CreateThread(fn)
    threads[#threads + 1] = coroutine.create(fn)
end
Wait = coroutine.yield
AddStateBagChangeHandler = function(key, _, fn)
    handlers[key] = fn
end
function AddEventHandler(key, fn)
    events[key] = fn
end
RegisterNetEvent = AddEventHandler
function GetPlayerFromServerId(id)
    return current and id or -1
end
function GetPlayerPed()
    return current
end
function DoesEntityExist(id)
    return id == current or alive[id]
end
function DeleteObject(id)
    assert(alive[id])
    alive[id] = nil
end
function SetPedMaxMoveBlendRatio(_, v)
    speed = v
end
function DisableControlAction(_, key)
    assert(key == 21)
    frames = frames + 1
end
DisablePlayerFiring, StopAnimTask, RemoveAnimDict = noop, noop, noop
IsEntityPlayingAnim, IsEntityAttachedToEntity = yes, yes
lib = { requestAnimDict = noop }
exports = { ox_inventory = {
    Items = function()
        return {}
    end,
} }
package.loaded['data.carry'] = config
package.loaded['modules.utils'] = {
    getEntity = function(payload)
        assert(payload.model == 13)
        nextEntity = nextEntity + 1
        alive[nextEntity] = true
        return nextEntity
    end,
    AttachEntityToPlayer = noop,
}
local visual = dofile('modules/carry.lua')
local function tick()
    for _, thread in ipairs(threads) do
        if coroutine.status(thread) ~= 'dead' then
            assert(coroutine.resume(thread))
        end
    end
end
inventory = { [2] = { name = 'bulky', count = 1 } }
visual.updateCarryState(inventory)
tick()
assert(alive[1] and frames == 1 and speed == 1)
visual.updateCarryState(inventory)
assert(nextEntity == 1)
current, cache.ped = 200, 200
tick()
assert(not alive[1] and alive[2])
current = nil
tick()
assert(not next(alive))
current = 200
visual.restore(1)
assert(alive[3])
visual.updateCarryState({})
tick()
assert(not next(alive) and speed == 3)
handlers.carry_items('player:1', nil, { name = 'unknown', model = 7 })
assert(not next(alive))
handlers.carry_items('player:1', nil, { name = 'bulky', model = 7 })
assert(alive[4])
events.onPlayerDropped(1)
assert(not next(alive))
visual.updateCarryState(inventory)
visual.updateCarryState({})
visual.updateCarryState(inventory)
local old = frames
tick()
assert(frames == old + 1)
events.onResourceStop('carry')
tick()
assert(not next(alive) and speed == 3)
print('PASS bulky priority, unchanged inventory, ped replacement, streaming, stale state, drop, re-pickup and stop')
