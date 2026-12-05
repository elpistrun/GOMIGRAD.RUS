--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: GOMIGRAD RU 1 Event | РАННИЙ ДОСТУП (194.34.244.18:24215) <
    > File: addons/core/gamemodes/homigrad_com/gamemode/files/1/cl_interact.lua <
    > Callstack: addons/core/gamemodes/homigrad_com/gamemode/include.lua:17
addons/core/gamemodes/homigrad_com/gamemode/include.lua:29
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/shared.lua:27
[C]:-1
addons/core/gamemodes/homigrad_com/gamemode/cl_init.lua:1 <
]]

local t_alpha = 0
local t_ent = NULL

hook.Add("HUDPaint", "kto_ti_venom", function()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() then return end

    local fakeRag = ply:GetNWEntity("FakeRagdoll")

    local trace = util.TraceLine({
        start = ply:EyePos(),
        endpos = ply:EyePos() + ply:GetAimVector() * 75,
        filter = IsValid(fakeRag) and { ply, fakeRag } or ply
    })

    local ent = trace.Entity
    local isLookingAtValid = false

    if IsValid(ent) and ent ~= fakeRag then
        local isPlayer = ent:IsPlayer()
        local isRagdoll = not isPlayer and ent:GetClass() == "prop_ragdoll" and ent:GetNWString("PlayerName", "") ~= ""

        if isPlayer or isRagdoll then
            isLookingAtValid = true
            t_ent = ent
        end
    end

    if IsValid(fakeRag) and t_ent == fakeRag then
        t_ent = NULL
        t_alpha = 0
    end

    t_alpha = Lerp(FrameTime() * 10, t_alpha, isLookingAtValid and 255 or 0)

    if t_alpha < 1 or not IsValid(t_ent) then return end

    local bonePos = t_ent:GetBonePosition(3)
    if not bonePos then bonePos = t_ent:GetPos() + Vector(0, 0, 50) end

    local screenPos = bonePos:ToScreen()

    if screenPos.visible then
        local isPlayer = t_ent:IsPlayer()
        local nick = isPlayer and t_ent:Nick() or t_ent:GetNWString("PlayerName")

        local pColor = isPlayer and t_ent:GetPlayerColor() or t_ent:GetNWVector("PlayerColor", Vector(1, 1, 1))

        local textColor = Color(pColor.x * 255, pColor.y * 255, pColor.z * 255, t_alpha)
        local shadowColor = Color(0, 0, 0, t_alpha)

        draw.SimpleText(nick, "GG.2", screenPos.x, screenPos.y + 2, shadowColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(nick, "GG.2", screenPos.x, screenPos.y, textColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end)

local interact_name_ent = {
    ["prop_door_rotating"] = "Открыть",
    ["func_door"] = "Открыть",
    ["func_door_rotating"] = "Открыть",
    ["func_button"] = "Нажать",
}

local i_dist = 75
local i_alpha = 0
local i_ent = NULL
local i_text = ""
local halo_ent = NULL

hook.Add("HUDPaint", "kto_ti_venom_items", function()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() then
        halo_ent = NULL
        i_alpha = 0
        return
    end

    local trace = ply:GetEyeTrace()
    local ent = trace.Entity
    local isLookingAtItem = false

    if IsValid(ent) and not ent:IsPlayer() and not ent:IsWorld() and trace.StartPos:Distance(trace.HitPos) <= i_dist then
        local class = ent:GetClass()
        local displayName = interact_name_ent[class]

        if not displayName and ent.PrintName and ent.PrintName ~= "" then
            displayName = ent.PrintName
        end

        if displayName then
            isLookingAtItem = true
            i_ent = ent
            i_text = displayName
        end
    end

    halo_ent = isLookingAtItem and i_ent or NULL
    i_alpha = Lerp(FrameTime() * 10, i_alpha, isLookingAtItem and 255 or 0)

    if i_alpha < 1 or not IsValid(i_ent) then return end

    local centerPos = i_ent:LocalToWorld(i_ent:OBBCenter())
    local screenPos = centerPos:ToScreen()

    if screenPos.visible then
        local textColor = Color(255, 255, 255, i_alpha)
        local shadowColor = Color(0, 0, 0, i_alpha)

        draw.SimpleText(i_text, "GG.5", screenPos.x, screenPos.y + 2, shadowColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(i_text, "GG.5", screenPos.x, screenPos.y, textColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end)

hook.Add("PreDrawHalos", "kto_ti_venom_items_halo", function()
    if IsValid(halo_ent) then
        halo.Add({ halo_ent }, color_white, 1.5, 1.5, 2, true, false)
    end
end)
