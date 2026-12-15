upgrader = {}

o1 = "ogre_dmg"
o2 = "ogre_hp"
o3 = "ogre_armor"

d1 = "demon_dmg"
d2 = "demon_hp"
d3 = "demon_armor"

upgrader[o1] = 1.7
upgrader[o2] = 1.6
upgrader[o3] = 1.5

upgrader[d1] = 1.7
upgrader[d2] = 1.6
upgrader[d3] = 1.5

function revive_boss (keys)
	local boss = keys.caster
	local boss_name = boss:GetUnitName()
	local team = boss:GetTeam()
	local respawn_time = math.random(300, 420)
	local target = nil
	local position = nil
	local damage = nil
	local hp = nil
	local armor = nil
	local baseHP = nil

	--Vector(-1330.433960, 5105.312012, 128.000000)
	
	if boss_name == "npc_dota_creature_map_boss_legion" then
		DropRewards("item_upgrade_orb", boss:GetAbsOrigin())
		--boss_name = "npc_dota_creature_map_boss_legion"
		target = Entities:FindByName(nil, "spawner10")
		position = Vector(4259.421387, -1815.631836, 159.998047)
		damage = "ogre_dmg"
		hp = "ogre_hp"
		armor = "ogre_armor"
		baseHP = "ogre_base"

	elseif boss_name == "npc_dota_creature_map_boss_2" then
		DropRewards("item_arcane_matter", boss:GetAbsOrigin())
		--boss_name = "npc_dota_creature_map_boss_2"
		target = Entities:FindByName(nil, "spawnerMagicBoss")
		position = Vector(-1197.825562, 5128.588867, 128.000000)
		damage = "demon_dmg"
		hp = "demon_hp"
		armor = "demon_armor"
		baseHP = "demon_base"
	end

	Timers:CreateTimer(respawn_time,function()	
		local unit = CreateUnitByName(boss_name, position + RandomVector( RandomFloat( 0, 50)), true, nil, nil, team)
		unit:SetInitialGoalEntity(target)
		unit:SetBaseDamageMin(unit:GetBaseDamageMin() * upgrader[damage])
		unit:SetBaseDamageMax(unit:GetBaseDamageMax() * upgrader[damage])
		new_health = unit:GetMaxHealth() * upgrader[hp]
		unit:SetBaseMaxHealth(new_health)
		unit:SetMaxHealth(new_health)
		unit:SetHealth(new_health)
		unit:SetPhysicalArmorBaseValue(unit:GetPhysicalArmorBaseValue() * upgrader[armor])

		upgrader[damage] = upgrader[damage] * 1.8
		upgrader[hp] = upgrader[hp] * 1.35
		upgrader[armor] = upgrader[armor] + 0.4

	end)
end

function DropRewards(params)
	if not params.caster then return end
	local vPosition = params.caster:GetAbsOrigin()
	local vFountainPosition = Vector(-6830.737305, -6615.844727, 549.840820)
	local flDuration = 0.6
	local flHeight = 300
	local flDistance = RandomInt(70, 150)
	local nChance = params.additional_chance
	local sName = params.item_name
	local sDropSound = params.drop_sound
	local nDrops = params.count

	if RollPseudoRandom(nChance, Entities:FindByName(nil, "dota_defenders_fort")) then
		nDrops = nDrops + 1
	end

	for i=1, nDrops, 1 do
		local vOrigin = vPosition+RandomVector(flDistance)
		local hItem = CreateItem(sName, nil, nil)
		CreateItemOnPositionForLaunch(vPosition, hItem)
		hItem:LaunchLoot(false, flHeight, flDuration, vOrigin, nil)

		Timers:CreateTimer(25, function()
			if hItem:GetOwner() then return end

			local vFinalPosition = vFountainPosition+RandomVector(flDistance)

			local nTeleportFX = ParticleManager:CreateParticle("particles/items2_fx/neutralitem_teleport.vpcf", PATTACH_WORLDORIGIN, nil)
			ParticleManager:SetParticleControl(nTeleportFX, 0, vOrigin)
			ParticleManager:ReleaseParticleIndex(nTeleportFX)
			EmitGlobalSound("NeutralItem.TeleportToStash")
			hItem:LaunchLoot(false, 0, 1/144, vFinalPosition, nil)

			Timers:CreateTimer(0.05, function()
				local nArrivalFX = ParticleManager:CreateParticle("particles/econ/items/arc_warden/arc_warden_ti9_immortal/arc_warden_ti9_wraith_spawn_portal.vpcf", PATTACH_WORLDORIGIN, nil)
				ParticleManager:SetParticleControl(nArrivalFX, 0, vFinalPosition)
				ParticleManager:ReleaseParticleIndex(nArrivalFX)
			end)
		end)
	end

	EmitGlobalSound(sDropSound)
end