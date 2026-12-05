--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: GOMIGRAD RU 1 Event | РАННИЙ ДОСТУП (194.34.244.18:24215) <
    > File: addons/core/gamemodes/homigrad_com/gamemode/files/1/tpik/cl_tpik.lua <
    > Callstack: addons/core/gamemodes/homigrad_com/gamemode/include.lua:17
addons/core/gamemodes/homigrad_com/gamemode/include.lua:29
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/shared.lua:27
[C]:-1
addons/core/gamemodes/homigrad_com/gamemode/cl_init.lua:1 <
]]

/*


  ▄████  ▒█████   ███▄ ▄███▓ ██▓  ▄████  ██▀███   ▄▄▄      ▓█████▄ 
 ██▒ ▀█▒▒██▒  ██▒▓██▒▀█▀ ██▒▓██▒ ██▒ ▀█▒▓██ ▒ ██▒▒████▄    ▒██▀ ██▌
▒██░▄▄▄░▒██░  ██▒▓██    ▓██░▒██▒▒██░▄▄▄░▓██ ░▄█ ▒▒██  ▀█▄  ░██   █▌
░▓█  ██▓▒██   ██░▒██    ▒██ ░██░░▓█  ██▓▒██▀▀█▄  ░██▄▄▄▄██ ░▓█▄   ▌
░▒▓███▀▒░ ████▓▒░▒██▒   ░██▒░██░░▒▓███▀▒░██▓ ▒██▒ ▓█   ▓██▒░▒████▓ 
 ░▒   ▒ ░ ▒░▒░▒░ ░ ▒░   ░  ░░▓   ░▒   ▒ ░ ▒▓ ░▒▓░ ▒▒   ▓▒█░ ▒▒▓  ▒ 
  ░   ░   ░ ▒ ▒░ ░  ░      ░ ▒ ░  ░   ░   ░▒ ░ ▒░  ▒   ▒▒ ░ ░ ▒  ▒ 
░ ░   ░ ░ ░ ░ ▒  ░      ░    ▒ ░░ ░   ░   ░░   ░   ░   ▒    ░ ░  ░ 
      ░     ░ ░         ░    ░        ░    ░           ░  ░   ░    
                                                            ░      
*/

gg = gg or {}

local FrameNumber = FrameNumber

local boneCache = {}
local function GetCachedBoneIndex(ent, boneName)
    if not IsValid(ent) or not boneName then return nil end
    local mdl = ent:GetModel() or ""
    
    boneCache[ent] = boneCache[ent] or {}
    if boneCache[ent].mdl != mdl then
        boneCache[ent] = { mdl = mdl, bones = {} }
    end
    
    if boneCache[ent].bones[boneName] != nil then
        return boneCache[ent].bones[boneName] or nil
    end
    
    local idx = ent:LookupBone(boneName)
    boneCache[ent].bones[boneName] = idx or false
    return idx
end

local function recursive_get_children(ent, bone, out, endbone)
    local children = ent:GetChildBones(bone)
    if not children then return end
    for i = 1, #children do
        local id = children[i]
        if id == endbone then continue end
        table.insert(out, id)
        recursive_get_children(ent, id, out, endbone)
    end
end

local function bone_apply_matrix(ent, bone, new_matrix, endbone)
    local bone_idx = isstring(bone) and GetCachedBoneIndex(ent, bone) or bone
    if not bone_idx or bone_idx == -1 then return end

    local old_matrix = ent:GetBoneMatrix(bone_idx)
    if not old_matrix then return end
    
    local inv_matrix = old_matrix:GetInverse()
    if not inv_matrix then return end

    local children = {}
    recursive_get_children(ent, bone_idx, children, endbone)

    local translate = new_matrix * inv_matrix
    for i = 1, #children do
        local child_idx = children[i]
        local child_mat = ent:GetBoneMatrix(child_idx)
        if child_mat then
            local moved = translate * child_mat
            ent:SetBoneMatrix(child_idx, moved)
            ent:SetBonePosition(child_idx, moved:GetTranslation(), moved:GetAngles())
        end
    end

    ent:SetBoneMatrix(bone_idx, new_matrix)
    ent:SetBonePosition(bone_idx, new_matrix:GetTranslation(), new_matrix:GetAngles())
end

function gg.DoTPIK(ply, target_ent, wpn, isdepth)
    target_ent = target_ent or ply
    local wm = gg.GetWM(wpn)
    if not IsValid(wm) then return end

    target_ent:SetupBones()

    if type(wpn.UpdateWM) == "function" then
        wpn:UpdateWM(target_ent)
    end

    wm:SetupBones()

    local nolefthand = target_ent:GetNWBool("GrabL", false) or ply:IsTyping() or wpn.NoLHand 

    local bones = gg.TPIKBones
    local ply_spine_index = GetCachedBoneIndex(target_ent, "ValveBiped.Bip01_Spine4")
    if not ply_spine_index then return end
    
    local ply_spine_matrix = target_ent:GetBoneMatrix(ply_spine_index)
    if not ply_spine_matrix then return end
    local wmpos = ply_spine_matrix:GetTranslation()

    for _, bone in ipairs(bones) do
        if nolefthand and string.find(bone, "_L_") then continue end

        local wm_boneindex = GetCachedBoneIndex(wm, bone)
        local ply_boneindex = GetCachedBoneIndex(target_ent, bone)
        if not wm_boneindex or not ply_boneindex then continue end

        local wm_bonematrix = wm:GetBoneMatrix(wm_boneindex)
        local ply_bonematrix = target_ent:GetBoneMatrix(ply_boneindex)
        if not wm_bonematrix or not ply_bonematrix then continue end

        local bonepos = wm_bonematrix:GetTranslation()
        local boneang = wm_bonematrix:GetAngles()

        bonepos.x = math.Clamp(bonepos.x, wmpos.x - 38, wmpos.x + 38)
        bonepos.y = math.Clamp(bonepos.y, wmpos.y - 38, wmpos.y + 38)
        bonepos.z = math.Clamp(bonepos.z, wmpos.z - 38, wmpos.z + 38)

        ply_bonematrix:SetTranslation(bonepos)
        ply_bonematrix:SetAngles(boneang)

        target_ent:SetBoneMatrix(ply_boneindex, ply_bonematrix)
        target_ent:SetBonePosition(ply_boneindex, bonepos, boneang)
    end

    local eyeang = ply:EyeAngles()
    
    local function ProcessArm(side, sign)
        local idx_upper = GetCachedBoneIndex(target_ent, "ValveBiped.Bip01_" .. side .. "_UpperArm")
        local idx_fore  = GetCachedBoneIndex(target_ent, "ValveBiped.Bip01_" .. side .. "_Forearm")
        local idx_hand  = GetCachedBoneIndex(target_ent, "ValveBiped.Bip01_" .. side .. "_Hand")

        if not (idx_upper and idx_fore and idx_hand) then return end

        local mat_upper = target_ent:GetBoneMatrix(idx_upper)
        local mat_fore  = target_ent:GetBoneMatrix(idx_fore)
        local mat_hand  = target_ent:GetBoneMatrix(idx_hand)

        if not (mat_upper and mat_fore and mat_hand) then return end

        local limblength = target_ent:BoneLength(idx_fore)
        if not limblength or limblength == 0 then limblength = 12 end

        local pos_upper, pos_fore, ang_upper, ang_fore = gg.Solve2PartIK(
            mat_upper:GetTranslation(),
            mat_hand:GetTranslation(),
            limblength, limblength,
            sign, eyeang
        )

        mat_upper:SetAngles(ang_upper)
        mat_fore:SetTranslation(pos_upper)
        mat_fore:SetAngles(ang_fore)
        mat_hand:SetTranslation(pos_fore)

        bone_apply_matrix(target_ent, idx_upper, mat_upper, idx_fore)
        bone_apply_matrix(target_ent, idx_fore, mat_fore, idx_hand)
        bone_apply_matrix(target_ent, idx_hand, mat_hand)
    end

    -- sign-1.3
    ProcessArm("R", -1.3)
    -- sign1
    ProcessArm("L", 1)
end

hook.Add("PrePlayerDraw", "TPIK_Render", function(ply, flags)
    if ply:InVehicle() then return end

    if ply then
        local tick = FrameNumber()
        if ply.GGTPIKLastTick != tick or flags != 0 then
            ply.GGTPIKLastTick = tick

            local wpn = ply:GetActiveWeapon()
            if IsValid(wpn) and wpn.SupportTPIK and gg.GetWM(wpn) then
                ply:InvalidateBoneCache()
                
                gg.DoTPIK(ply, ply, wpn, flags == 134217729)
            end
        end
    end
end)

hook.Add("PreDrawOpaqueRenderables", "TPIK_Render_Fake", function(isdepth, isSkybox)
    --if isSkybox then return end

    for _, ply in player.Iterator() do
        if ply:GetNWBool("gg_Unconscious") then continue end

        local rag = ply:GetNWEntity("FakeRagdoll")
        if IsValid(rag) then
            local wpn = ply:GetActiveWeapon()
            local wm = IsValid(wpn) and wpn.SupportTPIK and gg.GetWM(wpn)
            if IsValid(wm) then
                rag:InvalidateBoneCache()
                gg.DoTPIK(ply, rag, wpn, isdepth)
                wm:DrawModel()
            end
        end
    end
end)
