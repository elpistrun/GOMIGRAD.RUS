--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: GOMIGRAD RU 1 Event | РАННИЙ ДОСТУП (194.34.244.18:24215) <
    > File: addons/core/lua/entities/ent_lootbox_base/shared.lua <
    > Callstack: addons/core/lua/entities/ent_lootbox_base/cl_init.lua:1 <
]]

ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Обычный контейнер"
ENT.Spawnable = true

ENT.Info_Lootbox = {
    model = "",
    slots = {x = 3, y = 2},

    budget = {min = 4, max = 9},

    fillWeights = {
        [1] = 20, --20%, 1 предмет
        [2] = 40, --40%, 1 предмет
        [3] = 25,
        [4] = 10,
        [5] = 4,
        [6] = 1,
    },

    duplicatePenalty = 0.25,

    items = {
        ["gg_melee_kitknife"]      = {weight = 50, cost = 1},
        ["gg_melee_shovel"]        = {weight = 40, cost = 2},
        ["gg_melee_crowbar"]       = {weight = 30, cost = 2},
        ["gg_melee_kiba_axe"]      = {weight = 30, cost = 2},
        ["gg_melee_hammer"]        = {weight = 15, cost = 2},
        ["gg_melee_bayonet"]       = {weight = 10, cost = 3},


        ["ent_jack_gmod_ezarmor_deathknight"] = {weight = 50, cost = 2},
        ["ent_jack_gmod_ezarmor_weldingkill"] = {weight = 50, cost = 2},
        ["ent_jack_gmod_ezarmor_faceless"] = {weight = 50, cost = 2},
        ["ent_jack_gmod_ezarmor_hockeybrawler"] = {weight = 50, cost = 2},
        ["ent_jack_gmod_ezarmor_spookyskull"] = {weight = 50, cost = 2},


        ["ent_jack_gmod_ezarmor_eaimbss"] = {weight = 50, cost = 2},
        ["ent_jack_gmod_ezarmor_rbavaf"] = {weight = 40, cost = 2},
        ["ent_jack_gmod_ezarmor_bagariy"] = {weight = 40, cost = 2},
        ["ent_jack_gmod_ezarmor_thorcrv"] = {weight = 40, cost = 2},
        

        ["gg_weapon_pist_glock17"]      = {weight = 10, cost = 4},
        ["gg_weapon_pist_berettapx4"] = {weight = 10, cost = 4},
        ["gg_weapon_pist_colt"]         = {weight = 10, cost = 4},
        ["gg_weapon_pist_revolver357"]  = {weight = 10, cost = 5},

        ["gg_weapon_rifle_ak47"]  = {weight = 5, cost = 7},
        ["gg_weapon_rifle_ar12"]  = {weight = 5, cost = 7},
        ["gg_weapon_rifle_asval"] = {weight = 5, cost = 8},
    }
}
