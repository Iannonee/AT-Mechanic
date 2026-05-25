Config = {}

Config.Framework = 'esx'        -- 'esx' oppure 'qb'
Config.Locale    = 'it'         -- 'it' oppure 'en'
Config.Debug     = false

Config.JobName      = 'mechanic'
Config.SocietyName  = 'mechanic'
Config.DutyCommand  = 'mduty'

Config.Grades = {
    [0] = { label = 'Apprendista', salary = 150 },
    [1] = { label = 'Junior',      salary = 250 },
    [2] = { label = 'Senior',      salary = 400 },
    [3] = { label = 'Capo',        salary = 600 },
}

Config.BossGrade = 3

Config.Markers = {
    duty = {
        coords = vector3(362.0, -2078.0, 21.0),
        size   = vector3(1.5, 1.5, 0.5),
        color  = { r = 57,  g = 255, b = 20  },
    },
    boss = {
        coords = vector3(364.0, -2075.0, 21.0),
        size   = vector3(1.5, 1.5, 0.5),
        color  = { r = 255, g = 165, b = 0   },
    },
    stash = {
        coords = vector3(366.0, -2072.0, 21.0),
        size   = vector3(1.5, 1.5, 0.5),
        color  = { r = 0,   g = 120, b = 255 },
    },
}

Config.Blip = {
    coords  = vector3(362.0, -2078.0, 21.0),
    sprite  = 446,
    color   = 2,
    scale   = 0.8,
    label   = 'Officina Meccanica',
}

Config.StashName    = 'mechanic_stash'
Config.StashSlots   = 50
Config.StashWeight  = 100000

Config.RepairItems = {
    full  = { item = 'toolbox',  count = 1 },
    wheel = { item = 'tyre_kit', count = 1 },
    wash  = { item = nil,        count = 0 },
}

Config.RepairPrices = {
    full  = 500,
    wheel = 150,
    wash  = 50,
}

Config.RepairDuration = {
    full  = 7000,
    wheel = 5000,
    wash  = 4000,
}

Config.TuningPrices = {
    color       = 500,
    color2      = 300,
    wheels      = 1500,
    pearlescent = 800,
    neon        = 600,
    turbo       = 3500,
    xenon       = 800,
    tint        = 300,
    plate_style = 200,
    plate_text  = 100,
    mod_base    = 400,
}
