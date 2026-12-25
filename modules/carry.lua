local Config = require('data.carry')
local Utils = require('modules.utils')
local playerState = LocalPlayer.state

local bulky = require('modules.bulky')
bulky.add(Config, exports.ox_inventory:Items())
local Players, generation, localProfile = {}, 0, nil
local stopped = false

local function removePlayer(serverId)
    local current = Players[serverId]
    Players[serverId] = nil
    if current and current.entity and DoesEntityExist(current.entity) then
        DeleteObject(current.entity)
    end
end

RegisterNetEvent('onPlayerDropped', removePlayer)

local disableAttacks = {
    24, -- disable attack
    25, -- disable aim
    47, -- disable weapon
    58, -- disable weapon
    263, -- disable melee
    264, -- disable melee
    257, -- disable melee
    140, -- disable melee
    141, -- disable melee
    142, -- disable melee
    143, -- disable melee
}

local disableDriving = {
    63, -- A
    64, -- D
    71, -- W
    72, -- S
}

local function getDisabledKeys(disabledKeys)
    local keys = {}
    local amount = 0

    if disabledKeys then
        if disabledKeys.disableAttack then
            for i = 1, #disableAttacks do
                amount = amount + 1
                keys[amount] = disableAttacks[i]
            end
        end

        if disabledKeys.disableJump then
            amount = amount + 1
            keys[amount] = 22
        end

        if disabledKeys.disableSprint then
            amount = amount + 1
            keys[amount] = 21
        end

        if disabledKeys.disableVehicleEnter then
            amount = amount + 1
            keys[amount] = 23
        end

        if disabledKeys.disableDriving then
            for i = 1, #disableDriving do
                amount = amount + 1
                keys[amount] = disableDriving[i]
            end
        end
    end

    return keys, amount
end

local DisableControlAction = DisableControlAction
local IsEntityPlayingAnim = IsEntityPlayingAnim

local overideanim = playerState.carry_override_anim
local function carryLoop(itemConfig, epoch)
    local dict, anim, flag = itemConfig.dict, itemConfig.anim, itemConfig.flag or 49

    local slowerWalk = itemConfig.slowMovement and 1.0 - (itemConfig.slowMovement / 100)

    if dict then
        lib.requestAnimDict(dict)
    end

    local disableKeys, amount = getDisabledKeys(itemConfig.disableKeys)

    while epoch == generation and not stopped do
        if itemConfig.bulky or itemConfig.walkOnly then
            SetPedMaxMoveBlendRatio(cache.ped, 1.0)
            DisablePlayerFiring(PlayerId(), true)
        end
        if dict and not overideanim and not IsEntityPlayingAnim(cache.ped, dict, anim, 3) then
            TaskPlayAnim(cache.ped, dict, anim, 8.0, -8, -1, flag, 0, false, false, false)
        end

        if amount > 0 then
            for i = 1, amount do
                DisableControlAction(0, disableKeys[i], true)
            end
        end

        if slowerWalk then
            SetPedMoveRateOverride(cache.ped, slowerWalk)
        end

        Wait(0)
    end

    if localProfile ~= itemConfig and dict and (not localProfile or localProfile.dict ~= dict) then
        if IsEntityPlayingAnim(cache.ped, dict, anim, 3) then
            StopAnimTask(cache.ped, dict, anim, 3.0)
        end
        RemoveAnimDict(dict)
    end
end

local function setProfile(profile)
    if localProfile == profile then
        return
    end
    if localProfile and (localProfile.bulky or localProfile.walkOnly) and cache.ped then
        SetPedMaxMoveBlendRatio(cache.ped, 3.0)
    end
    localProfile = profile
    generation = generation + 1
    local epoch = generation
    if profile then
        CreateThread(function()
            carryLoop(profile, epoch)
        end)
    end
end

local function refresh(serverId, name)
    local profile = name and Config[name]
    if stopped or not profile then
        return removePlayer(serverId)
    end
    local player = GetPlayerFromServerId(serverId)
    if player == -1 then
        return removePlayer(serverId)
    end
    local ped = GetPlayerPed(player)
    local old = Players[serverId]
    if
        old
        and old.name == name
        and old.ped == ped
        and (old.loading or (old.entity and DoesEntityExist(old.entity) and IsEntityAttachedToEntity(old.entity, ped)))
    then
        return
    end
    removePlayer(serverId)
    local state = { name = name, ped = ped, loading = true }
    Players[serverId] = state
    if ped <= 0 or not DoesEntityExist(ped) then
        state.loading = false
        return
    end
    local data = { model = profile.model, bone = profile.bone, pos = profile.pos, rot = profile.rot }
    local ok, entity = pcall(Utils.getEntity, data)
    state.loading = false
    if not ok or not entity or entity == 0 then
        return
    end
    local live = GetPlayerFromServerId(serverId)
    if Players[serverId] ~= state or live == -1 or GetPlayerPed(live) ~= ped or not DoesEntityExist(ped) then
        DeleteObject(entity)
        return
    end
    state.entity = entity
    Utils.AttachEntityToPlayer(data, entity, ped)
end

local function nameOf(value)
    return type(value) == 'table' and type(value.name) == 'string' and value.name:lower() or nil
end

AddStateBagChangeHandler('carry_items', nil, function(bagName, _, value)
    local id = tonumber(bagName:match('^player:(%d+)$'))
    if id then
        refresh(id, nameOf(value))
    end
end)

-- Rebind only active visuals after a remote ped or streaming scope changes.
CreateThread(function()
    while not stopped do
        Wait(1000)
        for id in pairs(Players) do
            local index = GetPlayerFromServerId(id)
            refresh(id, index ~= -1 and nameOf(Player(id).state.carry_items))
        end
    end
end)

AddStateBagChangeHandler('carry_override_anim', ('player:%s'):format(cache.serverId), function(_, _, value)
    overideanim = value
end)

local function updateState(inventory)
    if stopped then
        return
    end
    local name, profile = bulky.selectItem(Config, inventory or {})
    setProfile(profile)
    if playerState.hide_props then
        name = nil
    end
    if nameOf(playerState.carry_items) ~= name then
        playerState:set('carry_items', name and { name = name } or false, true)
    end
    refresh(cache.serverId, name)
end

AddEventHandler('onResourceStop', function(resource)
    if resource == cache.resource or resource == 'ox_inventory' then
        stopped = resource == cache.resource
        local previous = localProfile
        setProfile(nil)
        if previous and previous.dict and cache.ped then
            StopAnimTask(cache.ped, previous.dict, previous.anim, 3.0)
        end
        playerState:set('carry_items', false, true)
        for id in pairs(Players) do
            removePlayer(id)
        end
    end
end)

return {
    updateCarryState = updateState,
    restore = function(id)
        refresh(id, nameOf(Player(id).state.carry_items))
    end,
}
