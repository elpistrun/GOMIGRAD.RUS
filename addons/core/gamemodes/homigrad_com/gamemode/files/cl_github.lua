--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: GOMIGRAD RU 1 Event | РАННИЙ ДОСТУП (194.34.244.18:24215) <
    > File: addons/core/gamemodes/homigrad_com/gamemode/files/cl_github.lua <
    > Callstack: addons/core/gamemodes/homigrad_com/gamemode/include.lua:17
addons/core/gamemodes/homigrad_com/gamemode/include.lua:29
addons/core/gamemodes/homigrad_com/gamemode/shared.lua:27
[C]:-1
addons/core/gamemodes/homigrad_com/gamemode/cl_init.lua:1 <
]]

gg = gg or {}

gg.GGVersion = "0.01b"

gg.CurrentTheme = "new_year"

gg.EventThemes = {
    ["default"] = {
        logo = "gomigrad/logo512_default.png",
        can_click = false,
        sound = nil,
        effect_frame = nil,

        esc_sound = nil,
        close_sound = nil,
    },
    ["new_year"] = {
        logo = "gomigrad/logos512/logo512_new_year.png",
        can_click = true,
        sound = "gomigrad/vgui/events/new_year.wav",
        effect_frame = "snow",

        esc_sound = "",
        close_sound = "",
    },
}

function gg.ApplyThemeEffect(panel, effect_name)
    if not IsValid(panel) then return end
    
    if effect_name == "snow" then
        local w, h = ScrW(), ScrH()
        panel.snowflakes = {}
        for i = 1, 150 do
            table.insert(panel.snowflakes, {
                x = math.random(0, w),
                y = math.random(-h, h),
                size = math.random(2, 5),
                speed = math.random(30, 100),
                drift = math.random(-30, 30),
                offset = math.random(0, 100)
            })
        end

        local old_PaintOver = panel.PaintOver
        
        panel.PaintOver = function(self, wide, tall)
            if old_PaintOver then old_PaintOver(self, wide, tall) end

            local ft = FrameTime()
            local ct = CurTime()
            
            for i = 1, #self.snowflakes do
                local flake = self.snowflakes[i]
                
                flake.y = flake.y + flake.speed * ft
                flake.x = flake.x + math.sin(ct + flake.offset) * flake.drift * ft
                
                if flake.y > tall then
                    flake.y = -10
                    flake.x = math.random(0, wide)
                end
                
                draw.RoundedBox(flake.size / 2, flake.x, flake.y, flake.size, flake.size, color_white)
            end
        end
    end
end


local color_white1 = Color(255,255,255,20)
hook.Add("HUDPaint","Test123",function()
    local w , h = ScrW() , ScrH()

    local text = "РАННИЙ ДОСТУП.\nНЕ ОТРАЖАЕТ ФИНАЛЬНОЕ КАЧЕСТВО ГЕЙМПЛЕЯ."
    
    draw.DrawText(text,"GG.1", w / 2 , h / 1.1 , color_white1, TEXT_ALIGN_CENTER)
end)
