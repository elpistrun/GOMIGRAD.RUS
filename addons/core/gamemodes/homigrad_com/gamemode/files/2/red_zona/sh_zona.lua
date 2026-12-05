--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: GOMIGRAD RU 1 Event | РАННИЙ ДОСТУП (194.34.244.18:24215) <
    > File: addons/core/gamemodes/homigrad_com/gamemode/files/2/red_zona/sh_zona.lua <
    > Callstack: addons/core/gamemodes/homigrad_com/gamemode/include.lua:12
addons/core/gamemodes/homigrad_com/gamemode/include.lua:29
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/shared.lua:27
[C]:-1
addons/core/gamemodes/homigrad_com/gamemode/cl_init.lua:1 <
]]

// Когда зона будет включена, то когда таймер раунда закончится, то раунд не закончится, т.к зона активна (на будущее)

gg = gg or {}
gg.RedZone = gg.RedZone or {}

function gg.IsRedZoneActive()
    return GetGlobalBool("gg_RedZone_Active", false)
end

function gg.IsRedZoneFrozen()
    return GetGlobalBool("gg_RedZone_Frozen", false)
end

function gg.GetRedZonePos()
    return GetGlobalVector("gg_RedZone_Pos", vector_origin)
end

function gg.GetRedZoneRadius()
    if gg.IsRedZoneFrozen() then
        return GetGlobalFloat("gg_RedZone_FrozenRadius", 0)
    end

    if not gg.IsRedZoneActive() then return 0 end

    local startRadius = GetGlobalFloat("gg_RedZone_StartRadius", 0)
    local startTime = GetGlobalFloat("gg_RedZone_StartTime", 0)
    local shrinkSpeed = GetGlobalFloat("gg_RedZone_ShrinkSpeed", 30)

    local elapsed = math.max(0, CurTime() - startTime)
    return math.max(0, startRadius - elapsed * shrinkSpeed)
end

if CLIENT then
    local segments = 30
    local red = Color(255, 0, 0, 50)

    hook.Add("PostDrawTranslucentRenderables", "DualColorSphereCullMode", function(bDepth, bSkybox)
        if bDepth or bSkybox then return end
        if not gg.IsRedZoneActive() and not gg.IsRedZoneFrozen() then return end

        local pos = gg.GetRedZonePos()
        local radius = gg.GetRedZoneRadius()
        if radius <= 0 then return end

        render.SetColorMaterial()

        render.CullMode(MATERIAL_CULLMODE_CW)
        render.DrawSphere(pos, radius, segments, segments, red)

        render.CullMode(MATERIAL_CULLMODE_CCW)
        render.DrawSphere(pos, radius, segments, segments, red)
    end)

    hook.Add("HUDPaint", "gg_RedZoneOutsideWarning", function()
        if not gg.IsRedZoneActive() then return end

        local ply = LocalPlayer()
        if not IsValid(ply) or not ply:Alive() then return end

        local outsideStart = ply:GetNWFloat("gg_RedZone_OutsideStart", 0)
        if outsideStart <= 0 then return end

        local timeLeft = math.max(0, 3 - (CurTime() - outsideStart))

        surface.SetDrawColor(255, 0, 0, 45)
        surface.DrawRect(0, 0, ScrW(), ScrH())

        draw.SimpleText(
            string.format("ВЫ ЗА ПРЕДЕЛАМИ КРАСНОЙ ЗОНЫ! Смерть через: %.1f сек.", timeLeft),
            "GG.2",
            ScrW() * 0.5,
            ScrH() * 0.18 + 2,
            Color(255,0,0),
            TEXT_ALIGN_CENTER,
            TEXT_ALIGN_CENTER
        )

        draw.SimpleText(
            string.format("ВЫ ЗА ПРЕДЕЛАМИ КРАСНОЙ ЗОНЫ! Смерть через: %.1f сек.", timeLeft),
            "GG.2",
            ScrW() * 0.5,
            ScrH() * 0.18,
            color_white,
            TEXT_ALIGN_CENTER,
            TEXT_ALIGN_CENTER
        )
    end)

    local ZONE_SOUND_PATH = "ambient/energy/force_field_loop1.wav"
    local ZONE_SOUND_MAX_DIST = 1000
    local ZONE_SOUND_MAX_VOL = 0.85
    local ZONE_SOUND_MIN_PITCH = 35
    local ZONE_SOUND_MAX_PITCH = 165

    local zoneSound = nil
    local soundFactor = 0

    local function StopZoneSound()
        if zoneSound then
            zoneSound:Stop()
        end
        soundFactor = 0
    end

    hook.Add("Think", "gg_RedZoneLaserSound", function()
        local ply = LocalPlayer()
        if not IsValid(ply) then return end

        local active = gg.IsRedZoneActive() and not gg.IsRedZoneFrozen()
        local radius = active and gg.GetRedZoneRadius() or 0
        local targetFactor = 0

        if active and radius > 0 then
            local pos = gg.GetRedZonePos()
            local distToWall = math.abs(ply:EyePos():Distance(pos) - radius)

            if distToWall < ZONE_SOUND_MAX_DIST then
                targetFactor = 1 - (distToWall / ZONE_SOUND_MAX_DIST)
            end
        end

        soundFactor = Lerp(math.min(1, FrameTime() * 6), soundFactor, targetFactor)

        if targetFactor <= 0 and soundFactor < 0.005 then
            if zoneSound and zoneSound:IsPlaying() then
                StopZoneSound()
            end
            return
        end

        if not zoneSound then
            zoneSound = CreateSound(ply, ZONE_SOUND_PATH)
            zoneSound:SetSoundLevel(0)
        end

        local vol = math.Clamp(ZONE_SOUND_MAX_VOL * (soundFactor ^ 1.4), 0.001, 1)
        local pitch = math.Clamp(Lerp(soundFactor, ZONE_SOUND_MIN_PITCH, ZONE_SOUND_MAX_PITCH), 1, 255)

        if not zoneSound:IsPlaying() then
            zoneSound:PlayEx(vol, pitch)
        else
            zoneSound:ChangeVolume(vol, 0)
            zoneSound:ChangePitch(pitch, 0)
        end
    end)

    hook.Add("PostCleanupMap", "gg_RedZoneLaserSoundCleanup", function()
        StopZoneSound()
        zoneSound = nil
    end)
end
