local function part(model, pos, rot)
    return {
        model = model, pos = pos, rot = rot, bone = 28422,
        dict = 'anim@heists@box_carry@', anim = 'idle', flag = 49,
        walkOnly = true,
        disableKeys = {
            disableSprint = true, disableJump = true, disableAttack = true,
            disableDriving = true, disableVehicleEnter = true
        }
    }
end

return {
    chopshop_wheel = part(`imp_prop_impexp_wheel_01a`, vec3(0.0, -0.22, 0.25), vec3(90.0, 0.0, 0.0)),
    chopshop_door = part(`imp_prop_impexp_car_door_01a`, vec3(0.0, -0.35, 0.28), vec3(0.0, 0.0, 90.0)),
    chopshop_hood = part(`imp_prop_impexp_bonnet_01a`, vec3(0.0, -0.42, 0.24), vec3(75.0, 0.0, 0.0)),
    chopshop_trunk = part(`imp_prop_impexp_trunk_01a`, vec3(0.0, -0.34, 0.24), vec3(80.0, 0.0, 0.0)),
    chopshop_radiator = part(`imp_prop_impexp_radiator_01`, vec3(0.0, -0.19, 0.22), vec3(0.0, 0.0, 0.0)),
    chopshop_engine = part(`prop_car_engine_01`, vec3(0.0, -0.32, 0.22), vec3(0.0, 0.0, 90.0)),

    -- Used in Renewed-Fuel
    oilbarrel = {
        slowMovement = 10, -- Slow playermovement by percentage, 100 = cant walk, 0 = normal speed. (recommend 10-20)
        model = `prop_barrel_exp_01a`,
        pos = vec3(0.01, -0.27, 0.27),
        rot = vec3(3.0, 0.0, 0.0),
        bone = 28422,
        dict = 'anim@heists@box_carry@',
        anim = 'idle',
        disableKeys = {
            disableSprint = true,
            disableJump = true,
            disableAttack = true,
            disableDriving = true,
            disableVehicleEnter = true
        }
    },


    -- Used in Renewed-Garbagejob
    trashbag = {
        model = `prop_cs_rub_binbag_01`,
        pos = vec3(0.0, 0.0, 0.0),
        rot = vec3(180.0, 200.0, 80.0),
        bone = 28422,
        dict = 'anim@heists@narcotics@trash',
        anim = 'walk',
        disableKeys = {
            disableSprint = false,
            disableJump = true,
            disableAttack = true,
            disableVehicle = true
        }
    },
}
