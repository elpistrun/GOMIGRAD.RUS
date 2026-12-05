--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: GOMIGRAD RU 1 Event | РАННИЙ ДОСТУП (194.34.244.18:24215) <
    > File: addons/core/gamemodes/homigrad_com/gamemode/files/1/orgasm/sh_damage.lua <
    > Callstack: addons/core/gamemodes/homigrad_com/gamemode/include.lua:12
addons/core/gamemodes/homigrad_com/gamemode/include.lua:29
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/shared.lua:27
[C]:-1
addons/core/gamemodes/homigrad_com/gamemode/cl_init.lua:1 <
]]

if SERVER then return end

net.Receive("headshot_effect", function()
    local pos = net.ReadVector()

    local sounds = {
        "gomigrad/player/orgasm/headshot_01.wav",
        "gomigrad/player/orgasm/headshot1.wav",
        "gomigrad/player/orgasm/headshot2.wav",
    }
    
    sound.Play(table.Random(sounds), pos, 75, math.random(90, 110), 1)

    local emitter = ParticleEmitter(pos)
    if not IsValid(emitter) then return end
    
    local effectdata = EffectData()
    effectdata:SetOrigin(pos)
    effectdata:SetScale(1)
    effectdata:SetColor(0)
    util.Effect("BloodImpact", effectdata)
    
    for i = 1, 20 do
        local particle = emitter:Add("decals/blood" .. math.random(1,6), pos)
        
        if particle then
            local velocity = VectorRand() * math.random(150, 400)
            velocity.z = math.Rand(100, 300) 
            
            particle:SetVelocity(velocity)
            particle:SetDieTime(math.Rand(1.5, 1.9))
            particle:SetStartAlpha(255)
            particle:SetEndAlpha(0)
            particle:SetStartSize(math.Rand(1, 2))
            particle:SetEndSize(math.Rand(10, 20))
            particle:SetRoll(math.Rand(0, 360)) 
            particle:SetRollDelta(math.Rand(-5, 5))
            particle:SetColor(130, 0, 0)
            
            particle:SetGravity(Vector(0, 0, -900))
            particle:SetCollide(true)
            particle:SetBounce(0)

            particle:SetCollideCallback(function(prt, hitpos, hitnormal)
                util.Decal("Blood", hitpos + hitnormal, hitpos - hitnormal * 10)
                sound.Play("gomigrad/player/orgasm/bloodsplashing/blooddrip" .. math.random(1,4) .. ".wav", hitpos, 65, math.random(90, 110))
                
                prt:SetDieTime(0) 
            end)
        end
    end

    for i = 1, 8 do
        local smoke = emitter:Add("particle/particle_smokegrenade", pos)
        
        if smoke then
            local velocity = VectorRand() * math.random(30, 80)
            velocity.z = math.Rand(20, 60)
            
            smoke:SetVelocity(velocity)
            smoke:SetDieTime(math.Rand(5, 10))
            smoke:SetStartAlpha(math.random(100, 150))
            smoke:SetEndAlpha(0)
            smoke:SetStartSize(math.Rand(30, 60))
            smoke:SetEndSize(math.Rand(20, 30))
            smoke:SetRoll(math.Rand(0, 360))
            smoke:SetRollDelta(math.Rand(-1, 1))
            smoke:SetColor(130, 10, 10)
            
            smoke:SetGravity(Vector(0, 0, 20))
            smoke:SetAirResistance(50)
        end
    end

    emitter:Finish()
end)

net.Receive("body_effect", function()
    local pos = net.ReadVector()

    local sounds = {
        "gomigrad/player/orgasm/headshot_01.wav",
        "gomigrad/player/orgasm/headshot1.wav",
        "gomigrad/player/orgasm/headshot2.wav",
    }

    sound.Play(table.Random(sounds), pos, 75, math.random(90, 110), 1)

    local emitter = ParticleEmitter(pos)
    if not IsValid(emitter) then return end

    local effectdata = EffectData()
    effectdata:SetOrigin(pos)
    effectdata:SetScale(1)
    effectdata:SetColor(0)
    util.Effect("BloodImpact", effectdata)

    for i = 1, 90 do
        local dir = VectorRand():GetNormalized()
        local spawnPos = pos + dir * math.Rand(0, 18)

        local part = emitter:Add("decals/blood" .. math.random(1, 6), spawnPos)
        if not part then continue end

        local speed = math.Rand(220, 650)

        part:SetDieTime(math.Rand(1.5, 2.5))
        part:SetStartAlpha(255)
        part:SetEndAlpha(0)
        part:SetStartSize(math.Rand(3, 6))
        part:SetEndSize(math.Rand(18, 35))

        part:SetRoll(math.Rand(-300, 300))
        part:SetColor(130, 0, 0)

        part:SetVelocity(dir * speed + Vector(0, 0, math.Rand(40, 120)))
        part:SetGravity(Vector(0, 0, -900))
        part:SetAirResistance(25)

        part:SetCollide(true)
        part:SetBounce(0)

        part:SetCollideCallback(function(prt, hitpos, hitnormal)
            util.Decal("Blood", hitpos + hitnormal * 5, hitpos - hitnormal * 10)

            --if math.random(1, 3) == 1 then
                sound.Play("gomigrad/player/orgasm/bloodsplashing/blooddrip" .. math.random(1, 4) .. ".wav", hitpos, 65, math.random(90, 110))
            --end

            prt:SetDieTime(0)
        end)
    end

    for i = 1, 15 do
        local smoke = emitter:Add("particle/particle_smokegrenade", pos)

        if smoke then
            local velocity = VectorRand():GetNormalized() * math.Rand(60, 150)

            smoke:SetVelocity(velocity)
            smoke:SetDieTime(math.Rand(4, 8))
            smoke:SetStartAlpha(math.random(130, 190))
            smoke:SetEndAlpha(0)
            smoke:SetStartSize(math.Rand(45, 75))
            smoke:SetEndSize(math.Rand(35, 55))
            smoke:SetRoll(math.Rand(0, 360))
            smoke:SetRollDelta(math.Rand(-1, 1))
            smoke:SetColor(130, 10, 10)

            smoke:SetGravity(Vector(0, 0, 20))
            smoke:SetAirResistance(60)
        end
    end

    emitter:Finish()

    local gib_models = {
        "models/Gibs/HGIBS.mdl",
        "models/Gibs/HGIBS_rib.mdl",
        "models/Gibs/HGIBS_rib.mdl",
        "models/Gibs/HGIBS_scapula.mdl",
        "models/Gibs/HGIBS_spine.mdl"
    }

    for _, mdl in ipairs(gib_models) do
        local gib = ents.CreateClientProp(mdl)
        if IsValid(gib) then
            gib:SetPos(pos + VectorRand() * 12)
            gib:SetAngles(AngleRand())
            gib:Spawn()

            gib:PhysicsInit(SOLID_VPHYSICS)

            local phys = gib:GetPhysicsObject()
            if IsValid(phys) then
                phys:SetMaterial("bloodyflesh")
                phys:SetMass(15)
                phys:SetDamping(1.2, 3.5)

                phys:Wake()
                phys:SetVelocity(VectorRand():GetNormalized() * math.random(120, 260) + Vector(0, 0, math.random(60, 140)))
                phys:AddAngleVelocity(VectorRand() * math.random(40, 120))
            end

            timer.Simple(10, function()
                if IsValid(gib) then gib:Remove() end
            end)
        end
    end
end)
