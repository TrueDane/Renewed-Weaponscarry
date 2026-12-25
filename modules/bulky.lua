-- Trusted catalogue data only. Neither player metadata nor statebags choose a
-- model, bone or transform. Keep the existing box-carry skeleton and controls.
local function add(config, items)
    for name, item in pairs(items) do
        if item.bulky == true and item.stack == false and not config[name] then
            local carry = item.carry
            if
                type(carry) == 'table'
                and type(item.modelp) == 'string'
                and type(carry.pos) == 'vector3'
                and type(carry.rot) == 'vector3'
            then
                local model = joaat(item.modelp)
                if IsModelInCdimage(model) and IsModelValid(model) then
                    config[name] = {
                        bulky = true,
                        model = model,
                        pos = carry.pos,
                        rot = carry.rot,
                        bone = 28422,
                        dict = 'anim@heists@box_carry@',
                        anim = 'idle',
                        disableKeys = {
                            disableSprint = true,
                            disableJump = true,
                            disableAttack = true,
                            disableDriving = true,
                            disableVehicleEnter = true,
                        },
                    }
                end
            end
        end
    end
end

local function selectItem(config, inventory)
    local chosen, profile, slot
    for index, item in pairs(inventory) do
        local name = item and type(item.name) == 'string' and item.name:lower()
        local candidate = config[name]
        local current = tonumber(index)
        if current and candidate and (not item.count or item.count > 0) then
            local priority = candidate.bulky == true
            if
                not chosen
                or (priority and not profile.bulky)
                or (priority == (profile.bulky == true) and current < slot)
            then
                chosen, profile, slot = name, candidate, current
            end
        end
    end
    return chosen, profile
end
return { add = add, selectItem = selectItem }
