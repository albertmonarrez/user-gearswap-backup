-- Tracks skillchains per mob so elemental nukes can switch to magic burst gear on their own.
-- local auto_burst = require('AutoBurst'), then check auto_burst.window_open(spell) in midcast.

local socket = require('socket')

local LIGHT = { Fire = true, Wind = true, Lightning = true, Light = true }
local DARK  = { Earth = true, Ice = true, Water = true, Dark = true }

local SKILLCHAIN_ELEMENTS = {
    Light = LIGHT, Darkness = DARK, Radiance = LIGHT, Umbra = DARK,
    Gravitation = { Earth = true, Dark = true },
    Fragmentation = { Wind = true, Lightning = true },
    Distortion = { Ice = true, Water = true },
    Fusion = { Fire = true, Light = true },
    Compression = { Dark = true },
    Liquefaction = { Fire = true },
    Induration = { Ice = true },
    Reverberation = { Water = true },
    Transfixion = { Light = true },
    Scission = { Earth = true },
    Detonation = { Wind = true },
    Impaction = { Lightning = true },
}

-- Same message order twice: 288-301 and 385-398.
local SKILLCHAIN_ORDER = { 'Light', 'Darkness', 'Gravitation', 'Fragmentation', 'Distortion', 'Fusion', 'Compression',
    'Liquefaction', 'Induration', 'Reverberation', 'Transfixion', 'Scission', 'Detonation', 'Impaction' }
local SKILLCHAIN_BY_MESSAGE = { [767] = 'Radiance', [769] = 'Radiance', [768] = 'Umbra', [770] = 'Umbra' }
for i, name in ipairs(SKILLCHAIN_ORDER) do
    SKILLCHAIN_BY_MESSAGE[287 + i] = name
    SKILLCHAIN_BY_MESSAGE[384 + i] = name
end

-- A magic burst also carries the skillchain message; only these action messages actually make the chain.
local SKILLCHAIN_SOURCE = { [2] = true, [110] = true, [185] = true, [187] = true, [317] = true, [802] = true }

-- The window shrinks by a second per chain step; a two-step chain leaves about 9s.
local BURST_WINDOW = 9

local skillchains = {}

local AutoBurst = {}

windower.raw_register_event('action', function(act)
    for _, target in ipairs(act.targets) do
        for _, action in ipairs(target.actions) do
            local name = SKILLCHAIN_BY_MESSAGE[action.add_effect_message]
            if name and SKILLCHAIN_SOURCE[action.message] then
                skillchains[target.id] = { name = name, time = socket.gettime() }
            end
        end
    end
end)

---True when the spell's target has an open skillchain this spell's element can burst.
function AutoBurst.window_open(spell)
    local chain = spell.target and skillchains[spell.target.id]
    if not chain or socket.gettime() - chain.time > BURST_WINDOW then return false end
    return SKILLCHAIN_ELEMENTS[chain.name][spell.element] == true
end

return AutoBurst
