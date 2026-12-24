---@diagnostic disable: undefined-global
-- GearSwap Lua for THF
-- Player: Poquito
-- Built from Poquito_Gear pieces THF can equip (checked against each item's job list). Weapons aren't managed
-- here - whatever's in hand stays - so positionTracker's Magian trials can put a trial weapon in.

-------------------------------------------------------------------------------------------------------------------
-- Setup functions for this job. Generally should not be modified.
-------------------------------------------------------------------------------------------------------------------

function get_sets()
    mote_include_version = 2
    include('Mote-Include.lua')
end

function job_setup()
    state.Buff['Sneak Attack'] = buffactive['sneak attack'] or false
    state.Buff['Trick Attack'] = buffactive['trick attack'] or false

    include('Mote-TreasureHunter')

    -- For th_action_check(): JA ids that always tag TH (Provoke, Animated Flourish) and unblinkable ones
    -- (Quick/Box/Stutter Step, Desperate/Violent Flourish).
    info.default_ja_ids = S { 35, 204 }
    info.default_u_ja_ids = S { 201, 202, 203, 205, 207 }
end

-------------------------------------------------------------------------------------------------------------------
-- User setup functions for this job.
-------------------------------------------------------------------------------------------------------------------

function user_setup()
    state.OffenseMode:options('Normal')
    state.HybridMode:options('Normal', 'DT')
    state.IdleMode:options('Normal', 'DT')

    send_command('bind ^= gs c cycle treasuremode')
    send_command('wait 4; input /lockstyleset 7')
end

function user_unload()
    send_command('unbind ^=')
end

function init_gear_sets()
    local gear = require('Poquito_Gear')

    sets.TreasureHunter = { waist = gear.Chaac_Belt, ring2 = gear.Hoxne_Ring }
    sets.Kiting = { ring2 = gear.Shneddick_Ring }
    sets.buff['Sneak Attack'] = {}
    sets.buff['Trick Attack'] = {}

    ------------------------------------------------------------------------------------------------
    ---------------------------------------- Weaponskills ------------------------------------------
    ------------------------------------------------------------------------------------------------

    sets.precast.WS = {
        ammo = gear.Aurgelmir_Orb,
        head = gear.Nyame_Helm,
        body = gear.Nyame_Mail,
        hands = gear.Nyame_Gauntlets,
        legs = gear.Nyame_Flanchard,
        feet = gear.Nyame_Sollerets,
        neck = gear.Anu_Torque,
        waist = gear.Sailfi_Belt,
        ear1 = gear.Moonshade_Earring,
        ear2 = gear.Ishvara_Earring,
        ring1 = gear.Epaminondass_Ring,
        ring2 = gear.Apate_Ring,
        back = gear.Alabaster_Mantle,
    }
    -- Multi-hit crits: DEX and hit count over flat weapon skill damage.
    sets.precast.WS['Evisceration'] = set_combine(sets.precast.WS, {
        hands = gear.Malignance_Gloves,
        ear2 = gear.Sherida_Earring,
        ring1 = gear.Hetairoi_Ring,
        back = gear.Null_Shawl,
    })
    sets.precast.WS["Rudra's Storm"] = sets.precast.WS
    sets.precast.WS['Savage Blade'] = sets.precast.WS
    sets.precast.WS['Aeolian Edge'] = set_combine(sets.precast.WS, {
        ammo = gear.Ghastly_Tathlum,
        ring2 = gear.Metamor_Ring,
    })

    ------------------------------------------------------------------------------------------------
    ----------------------------------------- Idle / Melee -----------------------------------------
    ------------------------------------------------------------------------------------------------

    sets.idle = {
        head = gear.Null_Masque,
        body = gear.Malignance_Tabard,
        hands = gear.Malignance_Gloves,
        legs = gear.Malignance_Tights,
        feet = gear.Malignance_Boots,
        neck = gear.Loricate_torque,
        waist = gear.Null_Belt,
        ear1 = gear.Alabaster_Earring,
        ear2 = gear.Eabani_Earring,
        ring1 = gear.Murky_Ring,
        ring2 = gear.Shneddick_Ring,
        back = gear.Solemnity_Cape,
    }
    sets.idle.DT = sets.idle

    sets.engaged = {
        ammo = gear.Aurgelmir_Orb,
        head = gear.Malignance_Chapeau,
        body = gear.Malignance_Tabard,
        hands = gear.Malignance_Gloves,
        legs = gear.Malignance_Tights,
        feet = gear.Malignance_Boots,
        neck = gear.Anu_Torque,
        waist = gear.Sailfi_Belt,
        ear1 = gear.Sherida_Earring,
        ear2 = gear.Brutal_Earring,
        ring1 = gear.Hetairoi_Ring,
        ring2 = gear.Petrov_Ring,
        back = gear.Null_Shawl,
    }
    sets.engaged.DT = set_combine(sets.engaged, {
        neck = gear.Loricate_torque,
        ear2 = gear.Alabaster_Earring,
        ring2 = gear.Murky_Ring,
    })
end

-------------------------------------------------------------------------------------------------------------------
-- Job-specific hooks.
-------------------------------------------------------------------------------------------------------------------

-- Magian trials that count weapon skills used: the mob should live through as many as it can. The rest keep the
-- full hit - 1907 counts weapon skill kills, 2305 weapon skills dealing 400+.
local WEAK_WS_TRIALS = S { 1133, 1134, 1135, 1136 }
local function weak_ws()
    local equipment = windower.ffxi.get_items().equipment
    local ok, data = pcall(gearswap.extdata.decode, windower.ffxi.get_items(equipment.main_bag, equipment.main))
    return ok and WEAK_WS_TRIALS:contains(data.trial_number)
end

function job_post_precast(spell, action, spellMap, eventArgs)
    if spell.english == 'Aeolian Edge' and state.TreasureMode.value ~= 'None' then
        equip(sets.TreasureHunter)
    elseif spell.english == 'Sneak Attack' or spell.english == 'Trick Attack' or spell.type == 'WeaponSkill' then
        if state.TreasureMode.value == 'SATA' or state.TreasureMode.value == 'Fulltime' then
            equip(sets.TreasureHunter)
        end
    end
    if spell.type == 'WeaponSkill' and weak_ws() then
        equip(sets.engaged)
    end
end

-- Weapon skills use up Sneak/Trick Attack.
function job_aftercast(spell, action, spellMap, eventArgs)
    if spell.type == 'WeaponSkill' and not spell.interrupted then
        state.Buff['Sneak Attack'] = false
        state.Buff['Trick Attack'] = false
    end
end

function job_buff_change(buff, gain)
    if state.Buff[buff] ~= nil and not midaction() then
        handle_equipping_gear(player.status)
    end
end

function get_custom_wsmode(spell, spellMap, default_wsmode)
    local wsmode
    if state.Buff['Sneak Attack'] then wsmode = 'SA' end
    if state.Buff['Trick Attack'] then wsmode = (wsmode or '') .. 'TA' end
    return wsmode
end

function job_handle_equipping_gear(playerStatus, eventArgs)
    check_buff('Sneak Attack', eventArgs)
    check_buff('Trick Attack', eventArgs)
end

function customize_melee_set(meleeSet)
    if state.TreasureMode.value == 'Fulltime' then
        meleeSet = set_combine(meleeSet, sets.TreasureHunter)
    end
    return meleeSet
end

function job_update(cmdParams, eventArgs)
    th_update(cmdParams, eventArgs)
end

-- //gs c magian <weapon name>: that weapon in the main hand, for a Trial of the Magians, with the 1-damage
-- Ethereal Dagger off-hand so the trial weapon lands the hits. Equipped together, the off-hand didn't stick.
function job_self_command(cmdParams, eventArgs)
    if cmdParams[1] == 'magian' then
        local weapon = table.concat(cmdParams, ' ', 2)
        equip({ main = weapon })
        send_command('wait 1; input /equip sub "Ethereal Dagger"')
        add_to_chat(122, 'Magian weapon: ' .. weapon)
        eventArgs.handled = true
    end
end

-------------------------------------------------------------------------------------------------------------------
-- Utility functions specific to this job.
-------------------------------------------------------------------------------------------------------------------

-- Sneak/Trick Attack gear on top, with TH too when the mode wants it.
function check_buff(buff_name, eventArgs)
    if state.Buff[buff_name] then
        equip(sets.buff[buff_name] or {})
        if state.TreasureMode.value == 'SATA' or state.TreasureMode.value == 'Fulltime' then
            equip(sets.TreasureHunter)
        end
        eventArgs.handled = true
    end
end

-- Actions that tag TH, besides melee: ranged attacks, Aeolian Edge, and the JAs above.
-- Only called while TreasureMode isn't 'None'.
function th_action_check(category, param)
    return category == 2
        or (category == 3 and param == 30)
        or (category == 6 and info.default_ja_ids:contains(param))
        or (category == 14 and info.default_u_ja_ids:contains(param))
end
