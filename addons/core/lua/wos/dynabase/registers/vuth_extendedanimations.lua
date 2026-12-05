--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: GOMIGRAD RU 1 Event | РАННИЙ ДОСТУП (194.34.244.18:24215) <
    > File: addons/core/lua/wos/dynabase/registers/vuth_extendedanimations.lua <
    > Callstack: lua/wos/dynabase/loader/loader.lua:40
lua/wos/dynabase/loader/loader.lua:76
lua/wos/dynabase/loader/loader.lua:81
[C]:-1
lua/autorun/wiltos_dynabase_loader.lua:29 <
]]

wOS.DynaBase:RegisterSource({
	Name = "Vuthakral's Extended Player Animations",
	Type =  WOS_DYNABASE.EXTENSION,
	Male = "models/xdreanims/m_anm_slot_042.mdl",
	Female = "models/xdreanims/f_anm_slot_042.mdl",
	Zombie = "models/xdreanims/m_anm_slot_042.mdl",
})

hook.Add( "PreLoadAnimations", "DynaBaseRegisterVuthExtensions", function( gender )
	if gender == WOS_DYNABASE.MALE then
		IncludeModel( "models/xdreanims/m_anm_slot_042.mdl" )
	elseif gender == WOS_DYNABASE.FEMALE then
		IncludeModel( "models/xdreanims/f_anm_slot_042.mdl" )
	elseif gender == WOS_DYNABASE.ZOMBIE then
		IncludeModel( "models/xdreanims/m_anm_slot_042.mdl" )
	end
end )

hook.Add( "InitLoadAnimations", "DynaBaseLoadVuthExtensions", function()
	wOS.DynaBase:RegisterSource({
		Name = "Vuthakral's Extended Player Animations",
		Type =  WOS_DYNABASE.EXTENSION,
		Male = "models/xdreanims/m_anm_slot_042.mdl",
		Female = "models/xdreanims/f_anm_slot_042.mdl",
		Zombie = "models/xdreanims/m_anm_slot_042.mdl",
	})
end )
