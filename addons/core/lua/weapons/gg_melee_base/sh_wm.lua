--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: GOMIGRAD RU 1 Event | РАННИЙ ДОСТУП (194.34.244.18:24215) <
    > File: addons/core/lua/weapons/gg_melee_base/sh_wm.lua <
    > Callstack: addons/core/lua/weapons/gg_melee_base/cl_init.lua:2 <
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

if CLIENT then
    function SWEP:UpdateWM(target)
        local owner = self:GetOwner()
        local wm = self:GetWM()

        if not IsValid(wm) then return end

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

				local n_pos, n_ang = gg.rotateweapon_gay(self, pos, ang, self.LWorldOffset.Pos, self.LWorldOffset.Ang)
                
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
--[[if CLIENT then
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
end--]]
