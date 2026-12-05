--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: GOMIGRAD RU 1 Event | РАННИЙ ДОСТУП (194.34.244.18:24215) <
    > File: addons/core/lua/weapons/gg_base/sh_firing.lua <
    > Callstack: addons/core/lua/weapons/gg_base/cl_init.lua:4 <
]]

if CLIENT then
    SWEP.c_recoil_pitch = 0
    SWEP.c_recoil_yaw = 0
end

function SWEP:GetTracerOrigin(skipUpdate)
    local wm = self:GetWM()
    if not IsValid(wm) then return end 

    if CLIENT and self.UpdateWM and not skipUpdate then
        local owner = self:GetOwner()

        if IsValid(owner) then
            local rag = owner:GetNWEntity("FakeRagdoll")
            self:UpdateWM(IsValid(rag) and rag or owner)
        end
    end

    local attachId = wm:LookupAttachment("muzzle")
    if not attachId or attachId <= 0 then
        attachId = 1
    end

    local attach = wm:GetAttachment(attachId)
    if attach then
        return attach.Pos, attach.Ang
    end
end

function SWEP:BulletShot()
    local owner = self:GetOwner()
    if not IsValid(owner) then return end

    local shootOrigin = owner:GetShootPos()
    local shootDir = owner:GetAimVector()

    local rag = owner:GetNWEntity("FakeRagdoll")
    local target = IsValid(rag) and rag or owner

    local attachId = target:LookupAttachment("eyes")
    if attachId and attachId > 0 then
        local attach = target:GetAttachment(attachId)
        if attach then
            shootOrigin = attach.Pos
        end
    end

    local bulletHitPos = shootOrigin + (shootDir * 10000)

    local bullet = {
        Num = self.Primary.NumShots or self.Primary.Pellet or 1,
        Src = shootOrigin,
        Dir = shootDir,
        Spread = isvector(self.Primary.Spread) and self.Primary.Spread or Vector(self.Primary.Spread or 0.01, self.Primary.Spread or 0.01, 0),
        Tracer = 0,
        Force = 5,
        DamageType = DMG_BULLET,
        Damage = self.Primary.Damage,
        AmmoType = self.Primary.Ammo,
        IgnoreEntity = IsValid(rag) and rag or nil,
        
        Callback = function(atk, tr, dmginfo)
            bulletHitPos = tr.HitPos
        end
    }

    owner:FireBullets(bullet)

    if SERVER then
        local ed = EffectData()
        ed:SetEntity(self)
        ed:SetOrigin(bulletHitPos)
        util.Effect("eff_muzzle_flash", ed)
    end

    self:DoEffects(false, bulletHitPos)
end

function SWEP:PrimaryAttack()
    if self.IsReloading or (CurTime() - self.ReloadTime) < 0.1 then return false end
    if not self:CanPrimaryAttack() then return end

    local owner = self:GetOwner()
    if owner:GetNWBool("gg_Unconscious") then return end
    if not IsValid(owner) then return end

    if gg.IsWeaponZanyat(owner) then return end

    self:SetNextPrimaryFire(CurTime() + self.Primary.Delay)

    self:BulletShot()
    
    if IsValid(owner) and owner:IsPlayer() and IsFirstTimePredicted() then
        if CLIENT then
            self.c_recoil_pitch = (self.c_recoil_pitch or 0) + self.VRecoil
            self.c_recoil_yaw = (self.c_recoil_yaw or 0) + math.Rand(-self.VRecoil * 0.5, self.VRecoil * 0.5)
            
            self.c_shake = math.min((self.c_shake or 0) + 1.5, 4)
        end
    end

    local anim_table = self.Animations["fire"]

    if anim_table and anim_table.sounds and #anim_table.sounds > 0 then

        local sound_play = anim_table.sounds[math.random(1, #anim_table.sounds)]
        
        local randomPitch = math.random(95, 105)
        
        if sound_play.timer > 0 then
            if SERVER then
                timer.Simple(sound_play.timer, function()
                    if IsValid(self) then
                        self:EmitSound(sound_play.snd, 75, randomPitch, 1, CHAN_STATIC)
                    end
                end)
            end
        else
            if IsFirstTimePredicted() then
                self:EmitSound(sound_play.snd, 75, randomPitch, 1, CHAN_STATIC)
            end
        end
    end


    if IsFirstTimePredicted() then
        gg.PlayAnimation(self, "fire")
    end


    self:TakePrimaryAmmo(1)
end

function SWEP:SecondaryAttack()
    return false
end

function SWEP:Reload()
    if self.IsReloading then return false end
    
    local owner = self:GetOwner()
    if not IsValid(owner) then return end

    local maxClip = self.Primary.ClipSize
    local currentClip = self:Clip1()
    local reserveAmmo = owner:GetAmmoCount(self.Primary.Ammo)

    if currentClip >= maxClip or reserveAmmo <= 0 then return false end

    self.IsReloading = true
    self.ReloadID = (self.ReloadID or 0) + 1
    local reloadID = self.ReloadID

    if IsFirstTimePredicted() then
        gg.PlayAnimation(self, "reload")
    end

    local anim_table = self.Animations["reload"]
    if anim_table then
        if anim_table.sounds then
            for _, sound_play in ipairs(anim_table.sounds) do
                local delay = sound_play.timer or 0

                if delay > 0 then
                    if SERVER then
                        timer.Simple(delay, function()
                            if IsValid(self) and IsValid(owner) and owner:Alive() and owner:GetActiveWeapon() == self and self.ReloadID == reloadID then
                                self:EmitSound(sound_play.snd, 75, 100, 1, CHAN_AUTO)

                                if sound_play.vp then
                                    owner:ViewPunch(sound_play.vp)
                                end
                            end
                        end)
                    end
                else
                    if IsFirstTimePredicted() then
                        self:EmitSound(sound_play.snd, 75, 100, 1, CHAN_AUTO)

                        if sound_play.vp then
                            owner:ViewPunch(sound_play.vp)
                        end
                    end
                end
            end
        end

        if anim_table.viewpunch then
            for _, punch in ipairs(anim_table.viewpunch) do
                if punch.vp then
                    local delay = punch.timer or 0

                    if delay > 0 then
                        if SERVER then
                            timer.Simple(delay, function()
                                if IsValid(self) and IsValid(owner) and owner:Alive() and owner:GetActiveWeapon() == self and self.ReloadID == reloadID then
                                    owner:ViewPunch(punch.vp)
                                end
                            end)
                        end
                    else
                        if IsFirstTimePredicted() then
                            owner:ViewPunch(punch.vp)
                        end
                    end
                end
            end
        end
    end
    
    self:SetNextPrimaryFire(CurTime() + self.ReloadTime)

    timer.Create("wpn_reload_" .. self:EntIndex(), self.ReloadTime, 1, function()
        if IsValid(self) and IsValid(owner) and owner:GetActiveWeapon() == self then
            local needed = maxClip - self:Clip1()
            local take = math.min(needed, owner:GetAmmoCount(self.Primary.Ammo))
            
            self:SetClip1(self:Clip1() + take)
            owner:RemoveAmmo(take, self.Primary.Ammo)
            
            self.IsReloading = false
        end
    end)
end

if CLIENT then
    local col_bg = Color(0, 0, 0)
    local col_fg = Color(255, 255, 255)

    local mat_ammo = Material("gomigrad/icons/patron.png", "smooth")
    local HUD_FORWARD = 14
    local HUD_LEFT    = 0
    local HUD_UP      = 0

    local ICON_SIZE   = 64
    local ICON_GAP    = 8

    function SWEP:DrawAmmo3D2D()
        local ply = self:GetOwner()
        if not IsValid(ply) or ply ~= LocalPlayer() or ply ~= GetViewEntity() then return end

        local ct = CurTime()

        if ply:KeyDown(IN_RELOAD) then
            self.HudTime = ct + 3
        end

        local target = (self.HudTime or 0) > ct and 255 or 0
        self.HudAlpha = Lerp(math.min(FrameTime() * 8, 1), self.HudAlpha or 0, target)

        if self.HudAlpha < 1 then return end

        local clip = self:Clip1()
        if clip < 0 then return end

        local wm = self.GetWM and self:GetWM()
        if not IsValid(wm) then return end

        local camPos = view_origin or EyePos()
        local eyeAng = view_angles or EyeAngles()
        local fov = isnumber(gg_view_fov) and gg_view_fov or ply:GetFOV()

        local basePos = wm:LocalToWorld(self.HudOffset or vector_origin)
        local worldPos = basePos
            + eyeAng:Forward() * HUD_FORWARD
            - eyeAng:Right() * HUD_LEFT
            + eyeAng:Up() * HUD_UP

        local dist = (worldPos - camPos):Dot(eyeAng:Forward())
        if dist <= 0.1 then return end

        local vTan = math.tan(math.rad(fov) * 0.5) * 0.75
        local scale = (3 * dist * vTan) / ScrH()

        local drawAng = Angle(eyeAng.p, eyeAng.y, eyeAng.r)
        drawAng:RotateAroundAxis(drawAng:Up(), -90)
        drawAng:RotateAroundAxis(drawAng:Forward(), 90)

        local ammo = ply:GetAmmoCount(self:GetPrimaryAmmoType())
        local text = clip .. " | " .. ammo

        col_bg.a = self.HudAlpha
        col_fg.a = self.HudAlpha

        surface.SetFont("GG.3")
        local tw = surface.GetTextSize(text)

        local iconW = self.AmmoMaterial and (ICON_SIZE * 1.4) or ICON_SIZE
        local iconGap = self.AmmoMaterial and -12 or ICON_GAP
        local iconX = -tw - iconGap - iconW
        local iconY = -ICON_SIZE * 0.5

        cam.IgnoreZ(true)
        cam.Start3D2D(worldPos, drawAng, scale)
            surface.SetMaterial(self.AmmoMaterial or mat_ammo)
            surface.SetDrawColor(0, 0, 0, self.HudAlpha)
            surface.DrawTexturedRect(iconX, iconY + 2, iconW, ICON_SIZE)

            surface.SetMaterial(self.AmmoMaterial or mat_ammo)
            surface.SetDrawColor(255, 255, 255, self.HudAlpha)
            surface.DrawTexturedRect(iconX, iconY, iconW, ICON_SIZE)

            draw.SimpleText(text, "GG.3", 0, 2, col_bg, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            draw.SimpleText(text, "GG.3", 0, 0, col_fg, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        cam.End3D2D()
        cam.IgnoreZ(false)
    end

    hook.Add("PostDrawTranslucentRenderables", "GG_WeaponAmmo3D2D", function(bDepth, bSkybox)
        if bDepth or bSkybox then return end

        local ply = LocalPlayer()
        if not IsValid(ply) then return end

        local wep = ply:GetActiveWeapon()
        if IsValid(wep) and wep.DrawAmmo3D2D then
            wep:DrawAmmo3D2D()
        end
    end)
end
