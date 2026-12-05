--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: GOMIGRAD RU 1 Event | РАННИЙ ДОСТУП (194.34.244.18:24215) <
    > File: addons/core/lua/wos/dynabase/registers/mighty_kick.lua <
    > Callstack: lua/wos/dynabase/loader/loader.lua:40
lua/wos/dynabase/loader/loader.lua:76
lua/wos/dynabase/loader/loader.lua:81
[C]:-1
lua/autorun/wiltos_dynabase_loader.lua:29 <
]]

wOS.DynaBase:RegisterSource({
    Name = "Mighty Kicking animation",
    Type = WOS_DYNABASE.EXTENSION,

    -- model paths per gender:
    Shared = "models/akick/kick_anim_m.mdl",      -- default or neutral model
    Female = "models/akick/kick_anim_f.mdl",    -- female-specific model (optional)
    Male   = "models/akick/kick_anim_m.mdl"     -- optional if you have a male version
})

hook.Add("PreLoadAnimations", "wOS.DynaBase.MountMightyKick_anim", function(gender)
    if gender == WOS_DYNABASE.SHARED then
        IncludeModel("models/akick/kick_anim_m.mdl")
    elseif gender == WOS_DYNABASE.FEMALE then
        IncludeModel("models/akick/kick_anim_f.mdl")
    elseif gender == WOS_DYNABASE.MALE then
        IncludeModel("models/akick/kick_anim_m.mdl")
    end
end)

