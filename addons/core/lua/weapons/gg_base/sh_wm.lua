--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: GOMIGRAD RU 1 Event | РАННИЙ ДОСТУП (194.34.244.18:24215) <
    > File: addons/core/lua/weapons/gg_base/sh_wm.lua <
    > Callstack: addons/core/lua/weapons/gg_base/cl_init.lua:3 <
]]

function SWEP:GetWM()
    if CLIENT then
        if not self.WModel then self.WModel = {} end
        
        if not IsValid(self.WModel[1]) then
            self.WModel[1] = ClientsideModel(self.WorldModelReal or self.WorldModel)
            self.WModel[1]:SetNoDraw(true)
            self.WModel[1]:SetupBones()

            if self.GGBodyGroups then
                self.WModel[1]:SetBodyGroups(self.GGBodyGroups)
            end
        end
        
        return self.WModel[1]
    end
    return self
end

SWEP.ReloadHideBones = {
    "vm_mag2",
    "tag_mag2",

    "357_speed_loader",
    "357_speed_loader_leads",

    "glock_magb",

    "2mag",
    "2bullets",
}
if CLIENT then

    local VEC_ZERO = Vector(0, 0, 0)
    local VEC_ONE  = Vector(1, 1, 1)

    function SWEP:UpdateHiddenBones(wm)
        if not self.ReloadHideBones then return end

        local seqName = string.lower(wm:GetSequenceName(wm:GetSequence()) or "")
        local isReloading = string.find(seqName, "reload", 1, true) ~= nil and wm:GetCycle() < 0.98

        if wm.GG_MagVisible == isReloading then return end
        wm.GG_MagVisible = isReloading

        local scale = isReloading and VEC_ONE or VEC_ZERO

        for _, boneName in ipairs(self.ReloadHideBones) do
            local boneID = wm:LookupBone(boneName)
            if boneID then
                wm:ManipulateBoneScale(boneID, scale)
            end
        end
    end

    function SWEP:UpdateWM(target)
        local owner = self:GetOwner()
        local wm = self:GetWM()

        if not IsValid(wm) then return end

        self:UpdateHiddenBones(wm)

        local net_animtime = self:GetNW2Float("gg_AnimTime", 0)
        if net_animtime > 0 and self.LastNetAnimTime != net_animtime then
            local isLocal = (IsValid(owner) and owner == LocalPlayer())
            local missedPrediction = isLocal and ((self.LastLocalAnimTime or 0) < CurTime() - 0.2)

            if not isLocal or missedPrediction then
                local netAnim = self:GetNW2String("gg_Anim", "")

                if gg.PlayAnimation(self, netAnim, missedPrediction) then
                    self.LastNetAnimTime = net_animtime
                end
            else
                self.LastNetAnimTime = net_animtime
            end
        end

        if IsValid(owner) then
            target = target or owner
            
            local is_fake = owner:IsPlayer() and IsValid(owner:GetNWEntity("FakeRagdoll"))

            if is_fake then
                target = owner:GetNWEntity("FakeRagdoll")
            end
            
			-- cl
            if owner == LocalPlayer() and owner == GetViewEntity() then
                local pos = view_origin or EyePos()
                local ang = view_angles or EyeAngles()

                local now_pos, now_ang = gg.pricelwep_gay(self, pos, ang, self.LWorldOffset.Pos, self.LWorldOffset.Ang)
                now_pos, now_ang = gg.wep_animation_run(self, now_pos, now_ang)
                local n_pos, n_ang = gg.rotateweapon_gay(self, pos, ang, now_pos, now_ang)

                if self.LastWallCheckFrame != FrameNumber() then
                    wm:SetPos(n_pos)
                    wm:SetAngles(n_ang)
                    wm:SetupBones()
                end

                n_pos, n_ang = gg.wep_wallcheck(self, n_pos, n_ang, ang)

                wm:SetPos(n_pos)
                wm:SetAngles(n_ang)
            -- all
            else
                local boneIndex = target:LookupBone("ValveBiped.Bip01_Spine4")
                
                if boneIndex then
                    local matrix = target:GetBoneMatrix(boneIndex)
                    
                    if matrix then
                        local spinePos = matrix:GetTranslation()

                        if not owner.larp_eyes then owner.larp_eyes = owner:EyeAngles() end
                        owner.larp_eyes = LerpAngle(FrameTime() * 15, owner.larp_eyes, owner:EyeAngles())

                        local eyeAng = owner.larp_eyes

                        eyeAng.r = 0
                        eyeAng.p = math.Clamp(eyeAng.p, -60, 89)

                        local pos, ang = gg.rotateweapon_gay(self, spinePos, eyeAng, self.WorldOffset.Pos, self.WorldOffset.Ang)

                        if self.LastWallCheckFrame != FrameNumber() then
                            wm:SetPos(pos)
                            wm:SetAngles(ang)
                            wm:SetupBones()
                        end

                        pos, ang = gg.wep_wallcheck(self, pos, ang, eyeAng)

                        wm:SetPos(pos)
                        wm:SetAngles(ang)
                    end
                end
            end
        else
            wm:SetPos(self:GetPos())
            wm:SetAngles(self:GetAngles())
        end
        
        wm:SetupBones()
    end

    function SWEP:DrawWorldModel()
        if not IsValid(self:GetOwner()) then

            if self.GGBodyGroups then
                self:SetBodyGroups(self.GGBodyGroups)
            end

            self:DrawModel()
            return
        end

        if self:GetOwner():GetNWBool("gg_Unconscious") then return end

        local wm = self:GetWM()
        if not IsValid(wm) then return end

        self:UpdateWM()
        wm:DrawModel()
    end
end
-- anim
if CLIENT then
    hook.Add("Think", "GG_WM_FrameAdvance", function()
        for _, ply in player.Iterator() do
            local wpn = ply:GetActiveWeapon()
            
            if IsValid(wpn) and wpn.GetWM then
                local wm = wpn:GetWM()
                if IsValid(wm) then
                    wm:FrameAdvance(FrameTime())
                end
            end
        end
    end)
end

custom_wep_selection = custom_wep_selection or {}

function NDrawWeaponSelection(wep, x, y, wide, tall, alpha)
    local mdlPath = (wep.WorldModelReal or wep.WorldModel)
    if not mdlPath or mdlPath == "" then return end

    local mdl = custom_wep_selection[mdlPath]

    if not IsValid(mdl) then
        mdl = ClientsideModel(mdlPath, RENDERGROUP_OTHER)
        if not IsValid(mdl) then return end

        mdl:SetNoDraw(true)
        custom_wep_selection[mdlPath] = mdl
    end

    if wep.GGBodyGroups then
        mdl:SetBodyGroups(wep.GGBodyGroups)
    end

    local iconData = wep.IconPos or {}
    local mPos = iconData.Pos or Vector(0, 0, 0)
    local mAng = iconData.Ang or Angle(0, 0, 0)
    local fov = iconData.FOV or 50

    local camPos = Vector(0, 0, 0)
    local camAng = Angle(0, 0, 0)

    render.SetScissorRect(x, y, x + wide, y + tall, true)

    cam.Start3D(camPos, camAng, fov, x, y, wide, tall, 1, 500)
        render.ClearDepth(false)

        render.SuppressEngineLighting(true)
        render.SetLightingOrigin(Vector(0, 0, 0))
        render.ResetModelLighting(1, 1, 1)

        render.SetModelLighting(BOX_TOP, 1, 1, 1)
        render.SetModelLighting(BOX_FRONT, 1, 1, 1)

        render.SetColorModulation(1, 1, 1)

        mdl:SetPos(mPos)
        mdl:SetAngles(mAng)

        if wep.ReloadHideBones then
            for _, boneName in ipairs(wep.ReloadHideBones) do
                local boneID = mdl:LookupBone(boneName)
                if boneID then
                    mdl:ManipulateBoneScale(boneID, Vector(0, 0, 0))
                end
            end
        end
        mdl:DrawModel()

        render.SuppressEngineLighting(false)
    cam.End3D()

    render.SetScissorRect(0, 0, 0, 0, false)
end

function SWEP:DrawWeaponSelection(x, y, wide, tall, alpha)
    NDrawWeaponSelection(self, x, y, wide, tall, alpha)
end

if CLIENT then
    concommand.Add("get_wmatt", function()
        local ply = LocalPlayer()
        if not IsValid(ply) then return end

        local wep = ply:GetActiveWeapon()
        if not IsValid(wep) or not wep.GetWM then
            return
        end

        local wm = wep:GetWM()
        if not IsValid(wm) then
            return
        end

        print("Model: " .. tostring(wm:GetModel()))
        print("Current Seq: " .. tostring(wm:GetSequenceName(wm:GetSequence())))

        print("\n--- BONES (" .. wm:GetBoneCount() .. ") ---")
        for i = 0, wm:GetBoneCount() - 1 do
            print(string.format("[%d] %s", i, wm:GetBoneName(i)))
        end

        local atts = wm:GetAttachments()
        if atts and #atts > 0 then
            print("\n--- ATTACHMENTS (" .. #atts .. ") ---")
            for _, att in ipairs(atts) do
                print(string.format("[%d] %s", att.id, att.name))
            end
        end

        local bgs = wm:GetBodyGroups()
        if bgs and #bgs > 0 then
            print("\n--- BODYGROUPS (" .. #bgs .. ") ---")
            for _, bg in ipairs(bgs) do
                print(string.format("[%d] %s (count: %d)", bg.id, bg.name, bg.num))
            end
        end
        print("=========================================")
    end)
end
