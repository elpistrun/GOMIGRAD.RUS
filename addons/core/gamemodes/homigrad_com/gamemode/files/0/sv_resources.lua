local function add_dir_resources(dir)
	local files, dirs = file.Find(dir .. "/*", "GAME")
	for _, f in ipairs(files) do
		resource.AddFile(dir .. "/" .. f)
	end
	for _, d in ipairs(dirs) do
		add_dir_resources(dir .. "/" .. d)
	end
end

add_dir_resources("models/khrcw2")
add_dir_resources("materials/models/khrcw2")
add_dir_resources("sound/weapons/ins2rpg7")
add_dir_resources("sound/weapons/arccw_ur")

resource.AddFile("materials/vgui/hud/shotgun_ammo.png")
