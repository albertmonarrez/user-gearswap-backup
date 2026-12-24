---@diagnostic disable: undefined-global
-- Original: Motenten / Modified: Arislan
-- GearSwap Lua for NIN
-- Player: Poquito
-- Generated: 2026-12-05
-- Built from Poquito_Gear pieces NIN can equip. Mostly for NIN/WAR red procs in Abyssea: the proc weapons
-- (lvl 1, every job) are swapped in by positionTracker, which disables main/sub here while it does.

-------------------------------------------------------------------------------------------------------------------
-- Setup functions for this job. Generally should not be modified.
-------------------------------------------------------------------------------------------------------------------

function get_sets()
    mote_include_version = 2
    include('Mote-Include.lua')
end

function job_setup()
    no_swap_gear = S { "Warp Ring", "Dim. Ring (Dem)", "Dim. Ring (Holla)", "Dim. Ring (Mea)",
        "Trizek Ring", "Echad Ring", "Facility Ring", "Capacity Ring" }
end

-------------------------------------------------------------------------------------------------------------------
-- User setup functions for this job. Recommend that these be overridden in a sidecar file.
-------------------------------------------------------------------------------------------------------------------

local function set_lockstyle()
    send_command('wait 4; input /lockstyleset 4')
end

function user_setup()
    state.OffenseMode:options('Normal')
    state.HybridMode:options('Normal', 'DT')
    state.IdleMode:options('Normal', 'DT')

    state.WeaponLock = M(false, 'Weapon Lock')

    set_lockstyle()
end

function init_gear_sets()
    local gear = require('Poquito_Gear')

    -- Regular weapons for trash: dagger main for Aeolian Edge AoE. Red procs swap in the lvl 1 weapons with
    -- main/sub disabled here.
    sets.Weapons = { main = gear.Levante_Dagger, sub = gear.Naegling }

    ------------------------------------------------------------------------------------------------
    ---------------------------------------- Precast Sets ------------------------------------------
    ------------------------------------------------------------------------------------------------

    -- Fast Cast (Utsusemi)
    sets.precast.FC = {
        ear2 = gear.Loquac_Earring,
        hands = gear.Leyline_Gloves,
        ring2 = gear.Kishar_Ring,
    }

    ------------------------------------------------------------------------------------------------
    ---------------------------------------- Midcast Sets ------------------------------------------
    ------------------------------------------------------------------------------------------------

    -- Utsusemi and the rest: stay in DT gear while casting
    sets.midcast.FastRecast = {
        head = gear.Nyame_Helm,
        neck = gear.Loricate_torque,
        body = gear.Nyame_Mail,
        hands = gear.Malignance_Gloves,
        ring1 = gear.Murky_Ring,
        legs = gear.Malignance_Tights,
        feet = gear.Malignance_Boots,
    }
    sets.midcast.Utsusemi = sets.midcast.FastRecast

    ------------------------------------------------------------------------------------------------
    ---------------------------------------- Idle Sets ------------------------------------------
    ------------------------------------------------------------------------------------------------

    sets.idle = set_combine(sets.Weapons, {
        head = gear.Null_Masque,
        neck = gear.Loricate_torque,
        ear1 = gear.Alabaster_Earring,
        ear2 = gear.Eabani_Earring,
        body = gear.Malignance_Tabard,
        hands = gear.Malignance_Gloves,
        ring1 = gear.Murky_Ring,
        ring2 = gear.Shneddick_Ring,
        back = gear.Null_Shawl,
        waist = gear.Null_Belt,
        legs = gear.Malignance_Tights,
        feet = gear.Malignance_Boots,
    })

    sets.idle.DT = set_combine(sets.idle, {})

    ------------------------------------------------------------------------------------------------
    ---------------------------------------- Engaged Sets ------------------------------------------
    ------------------------------------------------------------------------------------------------

    -- Dual wield: Reiki Yotai and Eabani for DW, Malignance for Store TP and DT
    local engaged_gear = {
        ammo = gear.Coiste_Bodhar,
        head = gear.Malignance_Chapeau,
        neck = gear.Loricate_torque,
        ear1 = gear.Brutal_Earring,
        ear2 = gear.Eabani_Earring,
        body = gear.Malignance_Tabard,
        hands = gear.Malignance_Gloves,
        ring1 = gear.Rajas_Ring,
        ring2 = gear.Petrov_Ring,
        back = gear.Null_Shawl,
        waist = gear.Reiki_Yotai,
        legs = gear.Malignance_Tights,
        feet = gear.Malignance_Boots,
    }
    sets.engaged = set_combine(sets.Weapons, engaged_gear)

    sets.engaged.DT = set_combine(sets.engaged, {
        neck = gear.Loricate_torque,
        ring1 = gear.Murky_Ring,
    })

    ------------------------------------------------------------------------------------------------
    ------------------------------------- Weapon Skill Sets ----------------------------------------
    ------------------------------------------------------------------------------------------------

    -- Default WS (physical)
    sets.precast.WS = {
        ammo = gear.Coiste_Bodhar,
        head = gear.Nyame_Helm,
        -- neck = gear.Reti_Pendant,
        ear1 = gear.Ishvara_Earring,
        ear2 = gear.Moonshade_Earring,
        body = gear.Nyame_Mail,
        hands = gear.Nyame_Gauntlets,
        ring1 = gear.Rajas_Ring,
        ring2 = gear.Epaminondass_Ring,
        back = gear.Null_Shawl,
        waist = gear.Sailfi_Belt,
        legs = gear.Hiza_Hizayoroi,
        feet = gear.Nyame_Sollerets,
    }

    sets.precast.WS['Savage Blade'] = sets.precast.WS

    -- Red proc WS: only need to land, not hurt - stay in the engaged gear, without the regular weapons
    for _, ws in ipairs({ 'Cyclone', 'Energy Drain', 'Red Lotus Blade', 'Seraph Blade', 'Freezebite',
        'Shadow of Death', 'Raiden Thrust', 'Blade: Ei', 'Tachi: Jinpu', 'Tachi: Koki', 'Seraph Strike',
        'Earth Crusher', 'Sunburst' }) do
        sets.precast.WS[ws] = engaged_gear
    end
end

-------------------------------------------------------------------------------------------------------------------
-- Job-specific hooks for non-casting events.
-------------------------------------------------------------------------------------------------------------------

function job_state_change(stateField, newValue, oldValue)
    if stateField == 'Weapon Lock' then
        if newValue == true then
            disable('main', 'sub')
        else
            enable('main', 'sub')
        end
    end
end

function job_buff_change(buff, gain)
    if buff == 'Doom' and gain then
        send_command('@input /p Doomed.')
    end
end

-------------------------------------------------------------------------------------------------------------------
-- User code that supplements standard library decisions.
-------------------------------------------------------------------------------------------------------------------

function job_handle_equipping_gear(playerStatus, eventArgs)
    check_rings()
end

function check_rings()
    if no_swap_gear:contains(player.equipment.ring1) then
        disable('ring1')
    else
        enable('ring1')
    end
    if no_swap_gear:contains(player.equipment.ring2) then
        disable('ring2')
    else
        enable('ring2')
    end
end

-- //gs c naegling: Naegling with Levante Dagger offhand - Savage Blade.
-- //gs c magian <weapon name>: that weapon in the main hand, for a Trial of the Magians.
function job_self_command(cmdParams, eventArgs)
    local gear = require('Poquito_Gear')
    if cmdParams[1] == 'naegling' then
        equip({ main = gear.Naegling, sub = gear.Levante_Dagger })
        send_command('wait 0.3; gs c update')
        eventArgs.handled = true
    elseif cmdParams[1] == 'magian' then
        equip({ main = table.concat(cmdParams, ' ', 2), sub = gear.Levante_Dagger })
        add_to_chat(122, 'Magian weapon: ' .. table.concat(cmdParams, ' ', 2))
        send_command('wait 0.3; gs c update')
        eventArgs.handled = true
    end
end
