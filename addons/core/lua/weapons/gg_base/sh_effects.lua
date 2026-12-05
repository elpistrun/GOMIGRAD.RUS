--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: GOMIGRAD RU 1 Event | РАННИЙ ДОСТУП (194.34.244.18:24215) <
    > File: addons/core/lua/weapons/gg_base/sh_effects.lua <
    > Callstack: addons/core/lua/weapons/gg_base/cl_init.lua:5 <
]]

local game, PrecacheParticleSystem = game, PrecacheParticleSystem
local AddParticles = game.AddParticles

-- PewPaws!!!
AddParticles("particles/muzzleflashes_test.pcf")
AddParticles("particles/muzzleflashes_test_b.pcf")
AddParticles("particles/pcfs_jack_muzzleflashes.pcf")
AddParticles("particles/ar2_muzzle.pcf")
AddParticles( "particles/nmrih_extinguisher.pcf" )

local toPrecache = {
    "muzzleflash_SR25",
    "pcf_jack_mf_tpistol",
    "pcf_jack_mf_mshotgun",
    "pcf_jack_mf_msmg",
    "pcf_jack_mf_spistol",
    "pcf_jack_mf_mrifle2",
    "pcf_jack_mf_mrifle1",
    "pcf_jack_mf_mpistol",
    "pcf_jack_mf_suppressed",
    "muzzleflash_pistol_rbull",
    "muzzleflash_m24",
    "muzzleflash_m79",
    "muzzleflash_M3",
    "muzzleflash_m14",
    "muzzleflash_g3",
    "muzzleflash_FAMAS",
    "pcf_jack_mf_mrifle1",
    "muzzleflash_ak47",
    "muzzleflash_mp5",
    "muzzleflash_suppressed",
    "muzzleflash_MINIMI",
    "muzzleflash_svd",
    "new_ar2_muzzle",
    "NMRIH_EXTINGUISHER"
}

for k, v in ipairs(toPrecache) do
    PrecacheParticleSystem(v)
end

-- CAAABOOOOMS!
AddParticles("particles/pcfs_jack_explosions_large.pcf")
AddParticles("particles/pcfs_jack_explosions_medium.pcf")
AddParticles("particles/pcfs_jack_explosions_small.pcf")
AddParticles("particles/pcfs_jack_nuclear_explosions.pcf")
AddParticles("particles/pcfs_jack_moab.pcf")
AddParticles("particles/gb5_large_explosion.pcf")
AddParticles("particles/gb5_500lb.pcf")
AddParticles("particles/gb5_100lb.pcf")
AddParticles("particles/gb5_50lb.pcf")
AddParticles("particles/pcfs_jack_muzzleflashes.pcf")
AddParticles("particles/pcfs_jack_explosions_incendiary2.pcf")
AddParticles("particles/lighter.pcf")
AddParticles("particles/pfx_redux.pcf")

PrecacheParticleSystem("[2]sparkle1")
PrecacheParticleSystem("Lighter_flame")
PrecacheParticleSystem("pcf_jack_nuke_ground")
PrecacheParticleSystem("pcf_jack_nuke_air")
PrecacheParticleSystem("pcf_jack_moab")
PrecacheParticleSystem("pcf_jack_moab_air")
PrecacheParticleSystem("cloudmaker_air")
PrecacheParticleSystem("cloudmaker_ground")
PrecacheParticleSystem("500lb_air")
PrecacheParticleSystem("500lb_ground")
PrecacheParticleSystem("100lb_air")
PrecacheParticleSystem("100lb_ground")
PrecacheParticleSystem("50lb_air")
PrecacheParticleSystem("pcf_jack_incendiary_ground_sm2")
PrecacheParticleSystem("pcf_jack_groundsplode_small3")
PrecacheParticleSystem("pcf_jack_smokebomb3")
PrecacheParticleSystem("pcf_jack_groundsplode_medium")
PrecacheParticleSystem("pcf_jack_groundsplode_large")
PrecacheParticleSystem("pcf_jack_airsplode_medium")
PrecacheParticleSystem("pcf_jack_airsplode_large")

-- Impacts
AddParticles("particles/zcw_impact_fx.pcf")
AddParticles("particles/water_impact.pcf")

PrecacheParticleSystem("impact_concrete")
PrecacheParticleSystem("impact_metal")
PrecacheParticleSystem("impact_computer")
PrecacheParticleSystem("impact_grass")
PrecacheParticleSystem("impact_dirt")
PrecacheParticleSystem("impact_wood")
PrecacheParticleSystem("impact_glass")

if CLIENT then
    function SWEP:FireAnimationEvent()
        return true
    end
end

local SpawnAttachedMuzzleFX
local SpawnAttachedMuzzleLight

if CLIENT then
    local activeMuzzleFX = {}
    local activeMuzzleLights = {}
    local MUZZLE_FX_LIFE = 0.25
    local MUZZLE_LIGHT_LIFE = 0.01

    local function UpdateWeaponWM(wep, ent)
        if not (wep.UpdateWM and wep.GetWM and ent == wep:GetWM()) then return end

        local owner = wep:GetOwner()
        if IsValid(owner) then
            local rag = owner:GetNWEntity("FakeRagdoll")
            wep:UpdateWM(IsValid(rag) and rag or owner)
        end
    end

    local function IsWeaponInactive(wep)
        if not IsValid(wep) then return true end
        local owner = wep:GetOwner()
        return IsValid(owner) and owner:GetActiveWeapon() ~= wep
    end

    SpawnAttachedMuzzleFX = function(wep, target_ent, attachId, effectName)
        local attach = target_ent:GetAttachment(attachId)
        if not attach then return end

        local p = CreateParticleSystemNoEntity(effectName, attach.Pos, attach.Ang)
        if not IsValid(p) then return end

        p:SetShouldDraw(false)

        activeMuzzleFX[#activeMuzzleFX + 1] = {
            particle = p,
            wep = wep,
            ent = target_ent,
            attachId = attachId,
            spawnPos = attach.Pos,
            spawnAng = attach.Ang,
            dieTime = CurTime() + MUZZLE_FX_LIFE
        }
    end

    SpawnAttachedMuzzleLight = function(wep, target_ent, attachId)
        local attach = target_ent:GetAttachment(attachId)
        if not attach then return end

        local idx = wep:EntIndex()
        local dlight = DynamicLight(idx)
        if not dlight then return end

        local dieTime = CurTime() + MUZZLE_LIGHT_LIFE

        dlight.pos = attach.Pos
        dlight.r = 255
        dlight.g = 180
        dlight.b = 50
        dlight.brightness = 3
        dlight.Decay = 1000
        dlight.Size = 256
        dlight.DieTime = dieTime

        activeMuzzleLights[idx] = {
            dlight = dlight,
            wep = wep,
            ent = target_ent,
            attachId = attachId,
            dieTime = dieTime
        }
    end

    hook.Add("PreDrawOpaqueRenderables", "GG_WeaponMuzzleLight", function(bDepth, bSkybox)
        if bDepth or bSkybox then return end
        if next(activeMuzzleLights) == nil then return end

        local ct = CurTime()

        for idx, light in pairs(activeMuzzleLights) do
            local expired = ct >= light.dieTime
            if expired or IsWeaponInactive(light.wep) or not IsValid(light.ent) then
                if not expired and light.dlight then
                    light.dlight.DieTime = 0
                end
                activeMuzzleLights[idx] = nil
                continue
            end

            UpdateWeaponWM(light.wep, light.ent)

            local attach = light.ent:GetAttachment(light.attachId)
            if attach then
                light.dlight.pos = attach.Pos
            end
        end
    end)

    hook.Add("PostDrawTranslucentRenderables", "GG_WeaponMuzzleFX", function(bDepth, bSkybox)
        if bDepth or bSkybox then return end
        if #activeMuzzleFX == 0 then return end

        local ct = CurTime()
        local camPos = EyePos()
        local camAng = EyeAngles()

        for i = #activeMuzzleFX, 1, -1 do
            local fx = activeMuzzleFX[i]
            local p = fx.particle

            if ct >= fx.dieTime or IsWeaponInactive(fx.wep) or not IsValid(p) or not IsValid(fx.ent) then
                if IsValid(p) then
                    p:StopEmissionAndDestroyImmediately()
                end
                table.remove(activeMuzzleFX, i)
                continue
            end

            local attach = fx.ent:GetAttachment(fx.attachId)
            if not attach then continue end

            local localCamPos, localCamAng = WorldToLocal(camPos, camAng, attach.Pos, attach.Ang)
            local virtCamPos, virtCamAng = LocalToWorld(localCamPos, localCamAng, fx.spawnPos, fx.spawnAng)

            cam.Start3D(virtCamPos, virtCamAng)
                p:Render()
            cam.End3D()
        end
    end)
end

function SWEP:DoEffects(from_effect, hitPos)
    if not CLIENT then return end
    if not (IsFirstTimePredicted() or from_effect) then return end

    local wm = self:GetWM()
    local target_ent = IsValid(wm) and wm or self
    if not IsValid(target_ent) then return end

    if self.UpdateWM and target_ent == wm then
        local owner = self:GetOwner()
        if IsValid(owner) then
            local rag = owner:GetNWEntity("FakeRagdoll")
            self:UpdateWM(IsValid(rag) and rag or owner)
        end
    end

    local attachId = target_ent:LookupAttachment("muzzle")
    if not attachId or attachId <= 0 then
        attachId = 1
    end

    local effectName = self.MuzzleEffects or "pcf_jack_mf_mrifle2"
    SpawnAttachedMuzzleFX(self, target_ent, attachId, effectName)
    SpawnAttachedMuzzleLight(self, target_ent, attachId)

    local attach = target_ent:GetAttachment(attachId)
    local lightPos = attach and attach.Pos

    if lightPos and hitPos then
        local ed = EffectData()
        ed:SetStart(lightPos)
        ed:SetOrigin(hitPos)
        ed:SetEntity(target_ent)
        ed:SetAttachment(attachId)
        ed:SetScale(4000)
        util.Effect("Tracer", ed)
    end
end
