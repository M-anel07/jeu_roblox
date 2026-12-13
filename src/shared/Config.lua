local Config = {}

Config.WIDTH = 140
Config.ZONE_LENGTH = 120
Config.SAFE_LENGTH = 80
Config.MAX_CARRY = 5
Config.BRAINROTS_PER_ZONE = 6

-- Fosses : longueur, rampes, profondeur (moins de trous dans les zones lointaines)
function Config.pitOffsets(zoneIndex)
	if zoneIndex <= 3 then return { 35, 80 } end
	return { 55 }
end
-- Vitesse minimale pour entrer dans chaque zone
Config.ZoneMinSpeed = { 0, 22, 30, 40, 52, 64, 76, 88, 98, 106 }
Config.PIT_LENGTH = 28
Config.PIT_RAMP = 11
Config.PIT_DEPTH = 8

Config.WAVE_INTERVAL = 14
Config.WAVE_SPEED = { 45, 70 }
Config.WAVE_FAR_BONUS = 1.0 -- multiplicateur de vitesse en plus au fond de la carte (1.0 = x2)

Config.BASE_SPEED = 16
Config.SPEED_PER_LEVEL = 3
Config.MAX_SPEED_LEVEL = 20

function Config.speedCost(level) -- coût pour passer au niveau `level`
	return math.floor(50 * 1.6 ^ (level - 1))
end

Config.Zones = {
	{ id = "Commun", name = "Zone Commune", color = Color3.fromRGB(150, 150, 150), value = 5,
		brainrots = { "Tung Tung Sahur", "Lirili Larila", "Boneca Ambalabu" } },
	{ id = "Rare", name = "Zone Rare", color = Color3.fromRGB(70, 140, 255), value = 15,
		brainrots = { "Trippi Troppi", "Cappuccino Assassino", "Bobrito Bandito" } },
	{ id = "Epique", name = "Zone Épique", color = Color3.fromRGB(170, 80, 255), value = 40,
		brainrots = { "Brr Brr Patapim", "Bombardiro Crocodilo", "Frulli Frulla" } },
	{ id = "Mythique", name = "Zone Mythique", color = Color3.fromRGB(255, 80, 160), value = 100,
		brainrots = { "Tralalero Tralala", "Ballerina Cappuccina", "Chimpanzini Bananini" } },
	{ id = "Legendaire", name = "Zone Légendaire", color = Color3.fromRGB(255, 190, 40), value = 250,
		brainrots = { "Lirili Gold", "La Vaca Saturno", "Trulimero Trulicina" } },
	{ id = "Dieu", name = "Zone Dieu", color = Color3.fromRGB(220, 40, 60), value = 600,
		brainrots = { "Zeus Sahur", "Anubis Patapim", "Poseidon Crocodilo" } },
	{ id = "Secret", name = "Zone Secret", color = Color3.fromRGB(30, 30, 40), value = 1500,
		brainrots = { "Secret Tralala", "Glorbo Fruttodrillo", "???" } },
	{ id = "Celeste", name = "Zone Céleste", color = Color3.fromRGB(150, 230, 255), value = 4000,
		brainrots = { "Celestial Tung", "Nuvola Cappuccina", "Stellaro Bandito" } },
	{ id = "OG", name = "Zone OG", color = Color3.fromRGB(255, 120, 30), value = 10000,
		brainrots = { "OG Sahur", "OG Tralalero", "OG Bombardiro" } },
	{ id = "Divin", name = "Zone Divine", color = Color3.fromRGB(255, 250, 200), value = 30000,
		brainrots = { "Divine Tung Tung", "Dio Cappuccino", "Sahur Supremo" } },
}

Config.Skates = {
	{ id = "Basic", name = "Skate Basique", price = 0, bonus = 0, color = Color3.fromRGB(120, 120, 120) },
	{ id = "Street", name = "Skate Street", price = 200, bonus = 4, color = Color3.fromRGB(80, 160, 255) },
	{ id = "Neon", name = "Skate Néon", price = 1000, bonus = 8, color = Color3.fromRGB(0, 255, 200) },
	{ id = "Flame", name = "Skate Flamme", price = 5000, bonus = 14, color = Color3.fromRGB(255, 90, 20) },
	{ id = "Galaxy", name = "Skate Galaxie", price = 25000, bonus = 22, color = Color3.fromRGB(150, 60, 255) },
	{ id = "Divine", name = "Skate Divin", price = 100000, bonus = 32, color = Color3.fromRGB(255, 240, 150) },
}

function Config.getSkate(id)
	for _, s in ipairs(Config.Skates) do
		if s.id == id then return s end
	end
end

function Config.speedFor(speedLevel, skateId)
	local skate = Config.getSkate(skateId)
	return Config.BASE_SPEED + speedLevel * Config.SPEED_PER_LEVEL + (skate and skate.bonus or 0)
end

return Config
