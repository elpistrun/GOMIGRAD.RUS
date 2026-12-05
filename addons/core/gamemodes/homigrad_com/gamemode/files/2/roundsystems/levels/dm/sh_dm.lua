--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: GOMIGRAD RU 1 Event | РАННИЙ ДОСТУП (194.34.244.18:24215) <
    > File: addons/core/gamemodes/homigrad_com/gamemode/files/2/roundsystems/levels/dm/sh_dm.lua <
    > Callstack: addons/core/gamemodes/homigrad_com/gamemode/include.lua:12
addons/core/gamemodes/homigrad_com/gamemode/include.lua:29
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/shared.lua:27
[C]:-1
addons/core/gamemodes/homigrad_com/gamemode/cl_init.lua:1 <
]]

CreateLevel("dm")

dm = dm or {}

dm.Name = "Death Match"
dm.NameColor = Color(255,255,255)

dm.Teams = {
    [1] = {
        Name = "Оперативник",
        Color = Color(109,109,109),
        Desc = "Убей всех",
    },
}

if CLIENT then
    local lastSec = 0
    local TICK_SOUND = "gomigrad/vgui/counter_beep.wav"
    local START_SOUND = "gomigrad/vgui/mm_success_lets_roll.wav"

    -- Настройки анимации
    local START_SCALE = 1.0   -- Обычный размер при появлении цифры
    local END_SCALE = 0.25    -- Маленький размер перед сменой на следующую цифру
    local SHRINK_DELAY = 0.35 -- Задержка (0..1): сколько от секунды цифра держится в обычном размере

    local mat = Matrix()
    local vecPos = Vector(0, 0, 0)
    local vecScale = Vector(1, 1, 1)

    hook.Add("HUDPaint", "DM_PrepTimerHUD", function()
        local ply = LocalPlayer()
        if not IsValid(ply) then return end

        local prepEnd = ply:GetNWFloat("dm_prep_end", 0)
        if prepEnd <= 0 then
            lastSec = 0
            return
        end

        local timeLeft = prepEnd - CurTime()
        if timeLeft <= 0 then
            if lastSec > 0 then
                lastSec = 0
                surface.PlaySound(START_SOUND)
            end
            return
        end

        local sec = math.ceil(timeLeft)
        if sec ~= lastSec then
            lastSec = sec
            surface.PlaySound(TICK_SOUND)
        end

        local progress = math.Clamp(sec - timeLeft, 0, 1)
        local shrinkFrac = math.Clamp((progress - SHRINK_DELAY) / (1 - SHRINK_DELAY), 0, 1)
        local ease = shrinkFrac * shrinkFrac
        local scale = Lerp(ease, START_SCALE, END_SCALE)

        local text = sec
        local x, y = ScrW() / 2, ScrH() / 5

        mat:Identity()
        vecPos.x, vecPos.y = x, y
        mat:Translate(vecPos)

        vecScale.x, vecScale.y = scale, scale
        mat:Scale(vecScale)

        local oldClip = DisableClipping(true)
        render.PushFilterMag(TEXFILTER.ANISOTROPIC)
        render.PushFilterMin(TEXFILTER.ANISOTROPIC)
        cam.PushModelMatrix(mat)
            draw.SimpleText(
                text,
                "GG.7",
                0,
                2,
                color_black,
                TEXT_ALIGN_CENTER,
                TEXT_ALIGN_CENTER
            )

            draw.SimpleText(
                text,
                "GG.7",
                0,
                0,
                color_white,
                TEXT_ALIGN_CENTER,
                TEXT_ALIGN_CENTER
            )
        cam.PopModelMatrix()
        render.PopFilterMin()
        render.PopFilterMag()
        DisableClipping(oldClip)
    end)
end
