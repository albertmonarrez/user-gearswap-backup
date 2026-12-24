local inv = require('inventory')

-------------------------------------------------------------------------------------------------------------------
-- Setup functions for this job.  Generally should not be modified.
-------------------------------------------------------------------------------------------------------------------

--[[
    Custom commands:

    gs c cycle treasuremode (set on ctrl-= by default): Cycles through the available - hunter modes.

    Treasure hunter modes:
        None - Will never equip TH gear
        Tag - Will equip TH gear sufficient for initial contact with a mob (either melee, ranged hit, or Aeolian Edge AOE)
        SATA - Will equip TH gear sufficient for initial contact with a mob, and when using SATA
        Fulltime - Will keep TH gear equipped fulltime

--]]

-- Initialization function for this job file.
function get_sets()
    mote_include_version = 2

    -- Load and initialize the include file.
    include('Mote-Include.lua')
end

-- Setup vars that are user-independent.  state.Buff vars initialized here will automatically be tracked.
function job_setup()
    state.Buff['Sneak Attack'] = buffactive['sneak attack'] or false
    state.Buff['Trick Attack'] = buffactive['trick attack'] or false
    state.Buff['Feint'] = buffactive['feint'] or false

    include('Mote-TreasureHunter')

    -- For th_action_check():
    -- JA IDs for actions that always have TH: Provoke, Animated Flourish
    info.default_ja_ids = S { 35, 204 }
    -- Unblinkable JA IDs for actions that always have TH: Quick/Box/Stutter Step, Desperate/Violent Flourish
    info.default_u_ja_ids = S { 201, 202, 203, 205, 207 }
end

-------------------------------------------------------------------------------------------------------------------
-- User setup functions for this job.  Recommend that these be overridden in a sidecar file.
-------------------------------------------------------------------------------------------------------------------

-- Setup vars that are user-dependent.  Can override this function in a sidecar file.
function user_setup()
    state.OffenseMode:options('Normal')
    state.HybridMode:options('Normal', 'PDT')
    state.RangedMode:options('Normal', 'Acc')
    state.WeaponskillMode:options('Normal', 'Acc', 'Mod')
    state.PhysicalDefenseMode:options('Evasion', 'PDT')


    gear.default.weaponskill_neck = "Asperity Necklace"
    gear.default.weaponskill_waist = "Caudata Belt"
    gear.AugQuiahuiz = { name = "Quiahuiz Trousers", augments = { 'Haste+2', '"Snapshot"+2', 'STR+8' } }

    -- Additional local binds
    send_command('bind ^` input /ja "Flee" <me>')
    send_command('bind ^= gs c cycle treasuremode')
    send_command('bind !- gs c cycle targetmode')

    select_default_macro_book()
    send_command('wait 6; input /lockstyleset 10')
end

-- Called when this job file is unloaded (eg: job change)
function user_unload()
    send_command('unbind ^`')
    send_command('unbind !-')
end

-- Define sets and vars used by this job file.
function init_gear_sets()
    --------------------------------------
    -- Special sets (required by rules)
    --------------------------------------
    local tp_set = {
        ammo = inv.aurgelmir_orb,
        -- range = "Tokko Bow",
        -- ammo = "Antlion Arrow",
        head = inv.malignance_chapeau,
        body = inv.pillagers_vest,
        hands = inv.Adhemar_A_hands,
        legs = inv.Herc_TA_legs,
        feet = inv.malignance_boots,
        neck = inv.iskur_gorget,
        waist = inv.reiki_yotai,
        left_ear = inv.sherida_earring,
        right_ear = inv.skulkers_earring,
        left_ring = inv.gere_ring,
        right_ring = inv.eponas_ring,
        back = inv.null_shawl,
    }
    local idle_set = set_combine(tp_set,
        {
            head = inv.null_mask,
            body = inv.gletis_body,
            hands = inv.gletis_hands,
            legs = inv.gletis_legs,
            feet = inv.pillagers_feet,
            ring_1 = inv.murky_ring,
        })

    sets.TreasureHunter = {
        -- head = "Wh. Rarab Cap +1",
        hands = { name = "Plun. Armlets +1", augments = { 'Enhances "Perfect Dodge" effect', } },
        ammo = inv.perfect_lucky_egg,
        feet = "Skulk. Poulaines +1",
        waist = "Chaac Belt",
        right_ring = inv.hoxne_ring,
    }
    sets.ExtraRegen = { head = "Ocelomeh Headpiece +1" }
    sets.Kiting = { feet = "Skadi's Jambeaux +1" }

    sets.buff['Sneak Attack'] = {
        hands = { name = "Plun. Armlets +1", augments = { 'Enhances "Perfect Dodge" effect', } },
        -- ammo = "Per. Lucky Egg",
        -- feet = "Skulk. Poulaines +1",
    }

    sets.buff['Trick Attack'] = {
        -- ammo = "Qirmiz Tathlum",
        -- head = "Pillager's Bonnet +1",
        -- ear1 = "Dudgeon Earring",
        -- ear2 = "Heartseeker Earring",
        body = inv.pillagers_vest,
        -- hands = "Pillager's Armlets",
        -- ring1 = "Stormsoul Ring",
        -- ring2 = "Epona's Ring",
        -- back = "Atheling Mantle",
        -- waist = "Patentia Sash",
        -- legs = "Pillager's Culottes +1",
        -- feet = "Plunderer's Poulaines +1"
    }

    -- Actions we want to use to tag TH.
    sets.precast.Step = sets.TreasureHunter
    sets.precast.Flourish1 = sets.TreasureHunter
    sets.precast.JA.Provoke = sets.TreasureHunter


    --------------------------------------
    -- Precast sets
    --------------------------------------

    -- Precast sets to enhance JAs
    sets.precast.JA['Collaborator'] = { head = "Raider's Bonnet +2" }
    sets.precast.JA['Accomplice'] = { head = "Raider's Bonnet +2" }
    sets.precast.JA['Flee'] = { feet = inv.pillagers_feet }
    sets.precast.JA['Hide'] = { body = inv.pillagers_vest }
    sets.precast.JA['Conspirator'] = {} -- {body="Raider's Vest +2"}
    sets.precast.JA['Steal'] = {
        head = "Plunderer's Bonnet",
        hands = "Pillager's Armlets +1",
        legs =
        "Pillager's Culottes +1",
        feet = inv.pillagers_feet,

    }
    sets.precast.JA['Despoil'] = { legs = "Raider's Culottes +2", feet = "Raider's Poulaines +2" }
    sets.precast.JA['Perfect Dodge'] = { hands = "Plunderer's Armlets +1" }
    sets.precast.JA['Feint'] = {} -- {legs="Assassin's Culottes +2"}

    sets.precast.JA['Sneak Attack'] = sets.buff['Sneak Attack']
    sets.precast.JA['Trick Attack'] = sets.buff['Trick Attack']


    -- Waltz set (chr and vit)
    sets.precast.Waltz = {
        -- ammo = "Sonia's Plectrum",
        -- head = "Whirlpool Mask",
        body = inv.pillagers_vest,
        -- hands = "Pillager's Armlets +1",
        -- ring1 = "Asklepian Ring",
        -- back = "Iximulew Cape",
        -- waist = "Caudata Belt",
        -- legs = "Pillager's Culottes +1",
        -- feet = "Plunderer's Poulaines +1"
    }

    -- Don't need any special gear for Healing Waltz.
    sets.precast.Waltz['Healing Waltz'] = {}


    -- Fast cast sets for spells
    sets.precast.FC = {
        ammo = "Staunch Tathlum",
        head = { name = "Herculean Helm", augments = { '"Triple Atk."+4', 'STR+2', 'Accuracy+15', 'Attack+12', } },
        body = "Dread Jupon",
        hands = { name = "Leyline Gloves", augments = { 'Accuracy+15', 'Mag. Acc.+15', '"Mag.Atk.Bns."+15', '"Fast Cast"+3', } },
        feet = { name = "Taeon Boots", augments = { '"Fast Cast"+1', '"Regen" potency+2', } },
        right_ear = "Loquac. Earring",
    }

    sets.precast.FC.Utsusemi = set_combine(sets.precast.FC, { neck = "Magoraga Beads" })


    -- Ranged snapshot gear
    sets.precast.RA = {
        head = "Aurore Beret",
        hands = "Iuitl Wristbands",
        legs = "Nahtirah Trousers",
        feet =
        "Wurrukatte Boots"
    }


    -- Weaponskill sets

    -- Default set for any weaponskill that isn't any more specifically defined
    sets.precast.WS = {
        ammo = "Yetshila",
        head = { name = "Adhemar Bonnet", augments = { 'DEX+10', 'AGI+10', 'Accuracy+15', } },
        hands = inv.mummu_hands,
        legs = inv.megahan_legs,
        feet = inv.mummu_feet,
        neck = inv.fotia_gorget,
        waist = inv.fotia_belt,
        left_ear = "Odr Earring",
        right_ear = { name = "Moonshade Earring", augments = { 'Accuracy+4', 'TP Bonus +250', } },
        left_ring = "Mummu Ring",
        right_ring = "Begrudging Ring",
        back = inv.THF_WS_crit_cape,
    }
    local evisceration = {
        ammo = inv.yetshila,
        head = inv.blistering_sallet,
        hands = inv.gletis_hands,
        body = inv.gletis_body,
        legs = inv.gletis_legs,
        feet = inv.gletis_feet,
        neck = inv.fotia_gorget,
        waist = inv.fotia_belt,
        left_ear = inv.sherida_earring,
        right_ear = inv.odr_earring,
        left_ring = inv.ilabrat_ring,
        right_ring = inv.begrudging_ring,
        back = inv.THF_WS_crit_cape,
    }
    local rudras_storm = {
        ammo = inv.oshashs_treastise,
        head = inv.nyame_helm,
        body = inv.nyame_mail,
        hands = inv.nyame_hands,
        legs = inv.nyame_legs,
        feet = inv.nyame_feet,
        neck = "Caro Necklace",
        waist = inv.grunfeld_rope,
        left_ear = inv.moonshade_earring,
        right_ear = inv.odr_earring,
        left_ring = inv.epaminondas_ring,
        right_ring = inv.corneilias_ring,
        back = inv.alabaster_mantle,
    }

    sets.precast.WS['Savage Blade'] = {
        ammo = inv.oshashs_treastise,
        head = inv.nyame_helm,
        body = inv.nyame_mail,
        hands = inv.nyame_hands,
        legs = inv.nyame_legs,
        feet = inv.nyame_feet,
        neck = inv.republican_medal,
        waist = inv.sailfi_belt,
        left_ear = inv.ishvara,
        right_ear = inv.moonshade_earring,
        left_ring = inv.corneilias_ring,
        right_ring = inv.epaminondas_ring,
        back = inv.alabaster_mantle,
    }


    -- Specific weaponskill sets.  Uses the base set if an appropriate WSMod version isn't found.
    sets.precast.WS['Exenterator'] = set_combine(sets.precast.WS,
        { ring1 = "Stormsoul Ring", legs = "Nahtirah Trousers" })
    sets.precast.WS['Exenterator'].Acc = set_combine(sets.precast.WS['Exenterator'],
        { ammo = "Honed Tathlum", back = "Letalis Mantle" })
    sets.precast.WS['Exenterator'].Mod = set_combine(sets.precast.WS['Exenterator'],
        { head = "Felistris Mask", waist = gear.ElementalBelt })
    sets.precast.WS['Exenterator'].SA = set_combine(sets.precast.WS['Exenterator'].Mod, { ammo = "Qirmiz Tathlum" })
    sets.precast.WS['Exenterator'].TA = set_combine(sets.precast.WS['Exenterator'].Mod, { ammo = "Qirmiz Tathlum" })
    sets.precast.WS['Exenterator'].SATA = set_combine(sets.precast.WS['Exenterator'].Mod, { ammo = "Qirmiz Tathlum" })

    sets.precast.WS['Dancing Edge'] = set_combine(sets.precast.WS, {})
    sets.precast.WS['Dancing Edge'].Acc = set_combine(sets.precast.WS['Dancing Edge'],
        { ammo = "Honed Tathlum", back = "Letalis Mantle" })
    sets.precast.WS['Dancing Edge'].Mod = set_combine(sets.precast.WS['Dancing Edge'], { waist = gear.ElementalBelt })
    sets.precast.WS['Dancing Edge'].SA = set_combine(sets.precast.WS['Dancing Edge'].Mod, { ammo = "Qirmiz Tathlum" })
    sets.precast.WS['Dancing Edge'].TA = set_combine(sets.precast.WS['Dancing Edge'].Mod, { ammo = "Qirmiz Tathlum" })
    sets.precast.WS['Dancing Edge'].SATA = set_combine(sets.precast.WS['Dancing Edge'].Mod, { ammo = "Qirmiz Tathlum" })

    sets.precast.WS['Evisceration'] = evisceration
    sets.precast.WS['Evisceration'].Acc = set_combine(sets.precast.WS['Evisceration'],
        { ammo = "Honed Tathlum", back = "Letalis Mantle" })
    sets.precast.WS['Evisceration'].Mod = set_combine(sets.precast.WS['Evisceration'],
        { back = "Kayapa Cape", waist = gear.ElementalBelt })
    sets.precast.WS['Evisceration'].SA = set_combine(sets.precast.WS['Evisceration'].Mod, {})
    sets.precast.WS['Evisceration'].TA = set_combine(sets.precast.WS['Evisceration'].Mod, {})
    sets.precast.WS['Evisceration'].SATA = set_combine(sets.precast.WS['Evisceration'].Mod, {})

    sets.precast.WS["Rudra's Storm"] = rudras_storm
    sets.precast.WS["Rudra's Storm"].Acc = set_combine(rudras_storm,
        { ammo = "Honed Tathlum", back = "Letalis Mantle" })
    sets.precast.WS["Rudra's Storm"].Mod = set_combine(rudras_storm,
        { back = "Kayapa Cape", waist = gear.ElementalBelt })
    sets.precast.WS["Rudra's Storm"].SA = set_combine(rudras_storm, {
        -- ammo = "Qirmiz Tathlum",
        body = inv.pillagers_vest,
        -- legs = "Pillager's Culottes +1"
    })
    sets.precast.WS["Rudra's Storm"].TA = set_combine(rudras_storm, {
        -- ammo = "Qirmiz Tathlum",
        body = inv.pillagers_vest,
        -- legs = "Pillager's Culottes +1"
    })
    sets.precast.WS["Rudra's Storm"].SATA = set_combine(rudras_storm, {
        -- ammo = "Qirmiz Tathlum",
        body = inv.pillagers_vest,
        -- legs = "Pillager's Culottes +1"
    })

    sets.precast.WS["Shark Bite"] = set_combine(sets.precast.WS,
        { head = "Pillager's Bonnet +1", ear1 = "Brutal Earring", ear2 = "Moonshade Earring" })
    sets.precast.WS['Shark Bite'].Acc = set_combine(sets.precast.WS['Shark Bite'],
        { ammo = "Honed Tathlum", back = "Letalis Mantle" })
    sets.precast.WS['Shark Bite'].Mod = set_combine(sets.precast.WS['Shark Bite'],
        { back = "Kayapa Cape", waist = gear.ElementalBelt })
    sets.precast.WS['Shark Bite'].SA = set_combine(sets.precast.WS['Shark Bite'].Mod, {
        ammo = "Qirmiz Tathlum",
        body = inv.pillagers_vest,
        -- legs = "Pillager's Culottes +1"
    })
    sets.precast.WS['Shark Bite'].TA = set_combine(sets.precast.WS['Shark Bite'].Mod, {
        ammo = "Qirmiz Tathlum",
        body = inv.pillagers_vest,
        -- legs = "Pillager's Culottes +1"
    })
    sets.precast.WS['Shark Bite'].SATA = set_combine(sets.precast.WS['Shark Bite'].Mod, {
        ammo = "Qirmiz Tathlum",
        body = inv.pillagers_vest,
        -- legs = "Pillager's Culottes +1"
    })

    sets.precast.WS['Mandalic Stab'] = set_combine(sets.precast.WS,
        { head = "Pillager's Bonnet +1", ear1 = "Brutal Earring", ear2 = "Moonshade Earring" })
    sets.precast.WS['Mandalic Stab'].Acc = set_combine(sets.precast.WS['Mandalic Stab'],
        { ammo = "Honed Tathlum", back = "Letalis Mantle" })
    sets.precast.WS['Mandalic Stab'].Mod = set_combine(sets.precast.WS['Mandalic Stab'],
        { back = "Kayapa Cape", waist = gear.ElementalBelt })
    sets.precast.WS['Mandalic Stab'].SA = set_combine(sets.precast.WS['Mandalic Stab'].Mod, {
        ammo = "Qirmiz Tathlum",
        body = inv.pillagers_vest,
        -- legs = "Pillager's Culottes +1"
    })
    sets.precast.WS['Mandalic Stab'].TA = set_combine(sets.precast.WS['Mandalic Stab'].Mod, {
        ammo = "Qirmiz Tathlum",
        body = "Pillager's Vest +1",
        legs = "Pillager's Culottes +1"
    })
    sets.precast.WS['Mandalic Stab'].SATA = set_combine(sets.precast.WS['Mandalic Stab'].Mod, {
        ammo = "Qirmiz Tathlum",
        body = inv.pillagers_vest,
        -- legs = "Pillager's Culottes +1"
    })

    sets.precast.WS['Aeolian Edge'] = {
        ammo = "Ghastly Tathlum +1",
        head = inv.nyame_helm,
        body = inv.nyame_mail,
        hands = inv.nyame_hands,
        legs = inv.nyame_legs,
        feet = inv.nyame_feet,
        neck = inv.sibyl_scarf,
        waist = inv.orpheus_sash,
        left_ear = "Friomisi Earring",
        right_ear = { name = "Moonshade Earring", augments = { 'Accuracy+4', 'TP Bonus +250', } },
        left_ring = inv.dingir_ring,
        right_ring = inv.corneilias_ring,
        back = inv.alabaster_mantle,
    }

    sets.precast.WS['Aeolian Edge'].TH = sets.precast.WS['Aeolian Edge']


    --------------------------------------
    -- Midcast sets
    --------------------------------------

    sets.midcast.FastRecast = {
        head = "Whirlpool Mask",
        ear2 = "Loquacious Earring",
    }

    -- Specific spells
    sets.midcast.Utsusemi = {
        head = "Whirlpool Mask",
        neck = "Ej Necklace",
        ear2 = "Loquacious Earring",
        body = inv.dread_jupon,
        hands = "Pillager's Armlets +1",
        ring1 = "Beeline Ring",
        legs = "Kaabnax Trousers",
        feet = "Iuitl Gaiters +1"
    }

    -- Ranged gear
    sets.midcast.RA = {
        head = "Whirlpool Mask",
        neck = "Ej Necklace",
        ear1 = "Clearview Earring",
        ear2 = "Volley Earring",
        body = "Iuitl Vest",
        hands = "Iuitl Wristbands",
        ring1 = "Beeline Ring",
        ring2 = "Hajduk Ring",
        back = "Libeccio Mantle",
        waist = "Aquiline Belt",
        legs = "Nahtirah Trousers",
        feet = "Iuitl Gaiters +1"
    }

    sets.midcast.RA.Acc = {
        head = "Pillager's Bonnet +1",
        neck = "Ej Necklace",
        ear1 = "Clearview Earring",
        ear2 = "Volley Earring",
        body = "Iuitl Vest",
        hands = "Buremte Gloves",
        ring1 = "Beeline Ring",
        ring2 = "Hajduk Ring",
        back = "Libeccio Mantle",
        waist = "Aquiline Belt",
        legs = "Thurandaut Tights +1",
        feet = "Pill. Poulaines +1",
    }


    --------------------------------------
    -- Idle/resting/defense sets
    --------------------------------------

    -- Resting sets
    sets.resting = {
        head = "Ocelomeh Headpiece +1",
        neck = "Wiglen Gorget",
        ring1 = "Sheltered Ring",
        ring2 = "Paguroidea Ring"
    }


    -- Idle sets (default idle set not needed since the other three are defined, but leaving for testing purposes)

    sets.idle = idle_set

    sets.idle.Town = idle_set

    sets.idle.Weak = idle_set

    -- Defense sets

    sets.defense.Evasion = {
        head = inv.malignance_chapeau,
        neck = inv.iskur_gorget,
        body = inv.malignance_tabard,
        hands = inv.malignance_gloves,
        ring1 = inv.gelat_ring_pdt,
        ring2 = inv.epaminondas_ring,
        waist = inv.platinum_moogle_belt,
        legs = inv.malignance_tights,
        feet = inv.malignance_boots
    }

    sets.defense.PDT = set_combine(tp_set, {
        body = inv.malignance_tabard,
        hands = inv.malignance_gloves,
        legs = inv.malignance_tights,
        feet = inv.malignance_boots,
        left_ear = inv.alabaster_earring
    })

    sets.defense.MDT = idle_set

    --------------------------------------
    -- Melee sets
    --------------------------------------


    -- Normal melee group
    sets.engaged = tp_set
    sets.engaged.Acc = tp_set

    -- Mod set for trivial mobs (Skadi+1)
    sets.engaged.Mod = {
        ammo = "Thew Bomblet",
        head = "Felistris Mask",
        neck = "Asperity Necklace",
        ear1 = "Dudgeon Earring",
        ear2 = "Heartseeker Earring",
        body = "Skadi's Cuirie +1",
        hands = "Pillager's Armlets +1",
        ring1 = "Rajas Ring",
        ring2 = "Epona's Ring",
        back = "Atheling Mantle",
        waist = "Patentia Sash",
        legs = gear.AugQuiahuiz,
        feet = "Plunderer's Poulaines +1"
    }

    -- Mod set for trivial mobs (Thaumas)
    sets.engaged.Mod2 = {
        ammo = "Thew Bomblet",
        head = "Felistris Mask",
        neck = "Asperity Necklace",
        ear1 = "Dudgeon Earring",
        ear2 = "Heartseeker Earring",
        body = "Thaumas Coat",
        hands = "Pillager's Armlets +1",
        ring1 = "Rajas Ring",
        ring2 = "Epona's Ring",
        back = "Atheling Mantle",
        waist = "Patentia Sash",
        legs = "Pillager's Culottes +1",
        feet = "Plunderer's Poulaines +1"
    }

    sets.engaged.Evasion = {
        ammo = "Thew Bomblet",
        head = "Felistris Mask",
        neck = "Ej Necklace",
        ear1 = "Dudgeon Earring",
        ear2 = "Heartseeker Earring",
        body = "Qaaxo Harness",
        hands = "Pillager's Armlets +1",
        ring1 = "Beeline Ring",
        ring2 = "Epona's Ring",
        waist = "Patentia Sash",
        legs = "Kaabnax Trousers",
        feet = "Qaaxo Leggings"
    }
    sets.engaged.Acc.Evasion = {
        ammo = "Honed Tathlum",
        head = "Whirlpool Mask",
        neck = "Ej Necklace",
        ear1 = "Dudgeon Earring",
        ear2 = "Heartseeker Earring",
        body = "Pillager's Vest +1",
        hands = "Pillager's Armlets +1",
        ring1 = "Beeline Ring",
        ring2 = "Epona's Ring",
        waist = "Hurch'lan Sash",
        legs = "Kaabnax Trousers",
        feet = "Qaaxo Leggings"
    }

    sets.engaged.PDT = set_combine(tp_set, {
        body = inv.malignance_tabard,
        hands = inv.malignance_gloves,
        legs = inv.malignance_tights,
        feet = inv.malignance_boots,
        left_ear = inv.alabaster_earring
    })
    sets.engaged.Acc.PDT = set_combine(tp_set, {
        body = inv.malignance_tabard,
        hands = inv.malignance_gloves,
        legs = inv.malignance_tights,
        feet = inv.malignance_boots,
        left_ear = inv.alabaster_earring
    })
end

-------------------------------------------------------------------------------------------------------------------
-- Job-specific hooks for standard casting events.
-------------------------------------------------------------------------------------------------------------------

-- Magian trials that count weapon skills used: the mob should live through as many as it can. The rest keep the
-- full hit - 1907 counts weapon skill kills, 2305 weapon skills dealing 400+.
local WEAK_WS_TRIALS = S { 1133, 1134, 1135, 1136 }
local function weak_ws()
    local equipment = windower.ffxi.get_items().equipment
    local ok, data = pcall(gearswap.extdata.decode, windower.ffxi.get_items(equipment.main_bag, equipment.main))
    return ok and WEAK_WS_TRIALS:contains(data.trial_number)
end

-- Run after the general precast() is done.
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

-- Run after the general midcast() set is constructed.
function job_post_midcast(spell, action, spellMap, eventArgs)
    if state.TreasureMode.value ~= 'None' and spell.action_type == 'Ranged Attack' then
        equip(sets.TreasureHunter)
    end
end

-- Set eventArgs.handled to true if we don't want any automatic gear equipping to be done.
function job_aftercast(spell, action, spellMap, eventArgs)
    -- Weaponskills wipe SATA/Feint.  Turn those state vars off before default gearing is attempted.
    if spell.type == 'WeaponSkill' and not spell.interrupted then
        state.Buff['Sneak Attack'] = false
        state.Buff['Trick Attack'] = false
        state.Buff['Feint'] = false
    end
end

-- Called after the default aftercast handling is complete.
function job_post_aftercast(spell, action, spellMap, eventArgs)
    -- If Feint is active, put that gear set on on top of regular gear.
    -- This includes overlaying SATA gear.
    check_buff('Feint', eventArgs)
end

-------------------------------------------------------------------------------------------------------------------
-- Job-specific hooks for non-casting events.
-------------------------------------------------------------------------------------------------------------------

-- Called when a player gains or loses a buff.
-- buff == buff gained or lost
-- gain == true if the buff was gained, false if it was lost.
function job_buff_change(buff, gain)
    if state.Buff[buff] ~= nil then
        if not midaction() then
            handle_equipping_gear(player.status)
        end
    end
end

-------------------------------------------------------------------------------------------------------------------
-- User code that supplements standard library decisions.
-------------------------------------------------------------------------------------------------------------------

function get_custom_wsmode(spell, spellMap, defaut_wsmode)
    local wsmode

    if state.Buff['Sneak Attack'] then
        wsmode = 'SA'
    end
    if state.Buff['Trick Attack'] then
        wsmode = (wsmode or '') .. 'TA'
    end

    return wsmode
end

-- Called any time we attempt to handle automatic gear equips (ie: engaged or idle gear).
function job_handle_equipping_gear(playerStatus, eventArgs)
    -- Check that ranged slot is locked, if necessary
    check_range_lock()

    -- Check for SATA when equipping gear.  If either is active, equip
    -- that gear specifically, and block equipping default gear.
    check_buff('Sneak Attack', eventArgs)
    check_buff('Trick Attack', eventArgs)
end

function customize_idle_set(idleSet)
    if player.hpp < 80 then
        idleSet = set_combine(idleSet, sets.ExtraRegen)
    end

    return idleSet
end

function customize_melee_set(meleeSet)
    if state.TreasureMode.value == 'Fulltime' then
        meleeSet = set_combine(meleeSet, sets.TreasureHunter)
    end

    return meleeSet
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

-- Called by the 'update' self-command.
function job_update(cmdParams, eventArgs)
    th_update(cmdParams, eventArgs)
end

-- Function to display the current relevant user state when doing an update.
-- Return true if display was handled, and you don't want the default info shown.
function display_current_job_state(eventArgs)
    local msg = 'Melee'

    if state.CombatForm.has_value then
        msg = msg .. ' (' .. state.CombatForm.value .. ')'
    end

    msg = msg .. ': '

    msg = msg .. state.OffenseMode.value
    if state.HybridMode.value ~= 'Normal' then
        msg = msg .. '/' .. state.HybridMode.value
    end
    msg = msg .. ', WS: ' .. state.WeaponskillMode.value

    if state.DefenseMode.value ~= 'None' then
        msg = msg ..
            ', ' ..
            'Defense: ' ..
            state.DefenseMode.value .. ' (' .. state[state.DefenseMode.value .. 'DefenseMode'].value .. ')'
    end

    if state.Kiting.value == true then
        msg = msg .. ', Kiting'
    end

    if state.PCTargetMode.value ~= 'default' then
        msg = msg .. ', Target PC: ' .. state.PCTargetMode.value
    end

    if state.SelectNPCTargets.value == true then
        msg = msg .. ', Target NPCs'
    end

    msg = msg .. ', TH: ' .. state.TreasureMode.value

    add_to_chat(122, msg)

    eventArgs.handled = true
end

-------------------------------------------------------------------------------------------------------------------
-- Utility functions specific to this job.
-------------------------------------------------------------------------------------------------------------------

-- State buff checks that will equip buff gear and mark the event as handled.
function check_buff(buff_name, eventArgs)
    if state.Buff[buff_name] then
        equip(sets.buff[buff_name] or {})
        if state.TreasureMode.value == 'SATA' or state.TreasureMode.value == 'Fulltime' then
            equip(sets.TreasureHunter)
        end
        eventArgs.handled = true
    end
end

-- Check for various actions that we've specified in user code as being used with TH gear.
-- This will only ever be called if TreasureMode is not 'None'.
-- Category and Param are as specified in the action event packet.
function th_action_check(category, param)
    if category == 2 or                                            -- any ranged attack
        --category == 4 or -- any magic action
        (category == 3 and param == 30) or                         -- Aeolian Edge
        (category == 6 and info.default_ja_ids:contains(param)) or -- Provoke, Animated Flourish
        (category == 14 and info.default_u_ja_ids:contains(param)) -- Quick/Box/Stutter Step, Desperate/Violent Flourish
    then
        return true
    end
end

-- Function to lock the ranged slot if we have a ranged weapon equipped.
function check_range_lock()
    if player.equipment.range ~= 'empty' then
        disable('range', 'ammo')
    else
        enable('range', 'ammo')
    end
end

-- Select default macro book on initial load or subjob change.
function select_default_macro_book()
    -- Default macro set/book
    if player.sub_job == 'DNC' then
        set_macro_page(1, 8)
    elseif player.sub_job == 'WAR' then
        set_macro_page(1, 8)
    elseif player.sub_job == 'NIN' then
        set_macro_page(1, 8)
    else
        set_macro_page(1, 8)
    end
end
