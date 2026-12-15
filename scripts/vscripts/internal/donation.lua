require("internal/donation/pet_list")
require("internal/donation/effect_list")

if Donation == nil then Donation = class({}) end
require("internal/donation/demiheroes")

function Donation:Start()
	ListenToGameEvent("dota_player_gained_level", Dynamic_Wrap(Donation, "LevelUp"), self)
	ListenToGameEvent("dota_player_reconnected", Dynamic_Wrap(Donation, 'PlayerReconnected'), self )	
	--
	CustomGameEventManager:RegisterListener("equip_pet", Dynamic_Wrap(Donation, 'EquipPet'))
	CustomGameEventManager:RegisterListener("unequip_pet", Dynamic_Wrap(Donation, 'UnequipPet'))
	--
	CustomGameEventManager:RegisterListener("equip_effect", Dynamic_Wrap(Donation, 'EquipEffect'))
	CustomGameEventManager:RegisterListener("unequip_effect", Dynamic_Wrap(Donation, 'UnequipEffect'))
	CustomGameEventManager:RegisterListener("unit_switched_check", Dynamic_Wrap(Donation, "UnitSelected"))
	--
	CustomGameEventManager:RegisterListener("enable_pet_effects", Dynamic_Wrap(Donation, 'EnablePetEffects'))
	CustomGameEventManager:RegisterListener("disable_pet_effects", Dynamic_Wrap(Donation, 'DisablePetEffects'))
	--
	CustomGameEventManager:RegisterListener("enable_pet_fly", Dynamic_Wrap(Donation, 'EnablePetFly'))
	CustomGameEventManager:RegisterListener("disable_pet_fly", Dynamic_Wrap(Donation, 'DisablePetFly'))
	--
	CustomGameEventManager:RegisterListener("patreon_update_chat_wheel_favorites", Dynamic_Wrap(Donation, 'SavePatreonChatWheel'))
	--
	print("[Donation] Started!")
end

function Donation:StateChanged(state)
    if state == DOTA_GAMERULES_STATE_PRE_GAME then
    	Donation:DonationInit()
    end
end

function Donation:PlayerReconnected(params)
	local id = params.player_id
	local hero = PlayerResource:GetSelectedHeroEntity(id)
	if not hero then return end
	local owner = hero:GetPlayerOwner()
	
	Timers:CreateTimer(3, function()
		if owner and not owner:IsNull() then
			CustomGameEventManager:Send_ServerToPlayer(owner, "local_data_loaded", {})
			CustomGameEventManager:Send_ServerToPlayer(owner, "ReloadLeaderboards", {})
			CustomGameEventManager:Send_ServerToPlayer(owner, "load_chatwheel", {})
			CustomGameEventManager:Send_ServerToPlayer(owner, "DPSTracker:LoadTracker", {})
		end
	end)
end


function Donation:DonationInit()
	Timers:CreateTimer(0.5, function()
        for playerID = 0, DOTA_MAX_TEAM_PLAYERS - 1 do
            if PlayerResource:IsValidPlayerID(playerID) and PlayerResource:IsValidPlayer(playerID) and PlayerResource:GetConnectionState(playerID) == DOTA_CONNECTION_STATE_CONNECTED then
            	if PlayerResource:GetSelectedHeroEntity(playerID) and IsValidEntity(PlayerResource:GetSelectedHeroEntity(playerID)) then
	                if CustomNetTables:GetTableValue("local_data", "localboard"..tostring(playerID)) == nil then
	                    return 0.5
	                end
	            else
	            	return 0.5
	            end
            end
        end
	    --CustomGameEventManager:Send_ServerToAllClients("local_data_loaded", {})
	    CustomGameEventManager:Send_ServerToAllClients("load_chatwheel", {})
		DPSTracker:LoadTracker()
	    Timers:CreateTimer(0.5, function() Battlepass:LoadSavedRewards() end)
	end)
end

function Donation:EquipPet(params)
	local id = params.playerid
	local pet = params.petname
	local hero = PlayerResource:GetSelectedHeroEntity(id)
	local wasFlying = false

	if hero.pet ~= nil and not hero.pet:IsNull() then
		wasFlying = hero.pet.isFlying
		hero.pet:ForceKill(false)
	else
		hero.pet = nil
	end
	if hero:GetLevel() >= 6 and hero.petFly then wasFlying = true end
	local npc = GetNPCName(pet)
	
	if npc == nil then return end
	Timers:CreateTimer(0.5, function() Donation:AddPet(hero, npc, pet, wasFlying) end)
end

function Donation:UnequipPet(params)
	local id = params.playerid
	local pet = params.petname
	local hero = PlayerResource:GetSelectedHeroEntity(id)
	if hero.pet ~= nil and not hero.pet:IsNull() then
		hero.pet:ForceKill(false)
	end
	hero.pet = nil
	hero.patreonpet = ""
	CustomGameEventManager:Send_ServerToPlayer(hero:GetPlayerOwner(), "pet_unequipped", {name = pet})
end

function Donation:AddArcanaPet(hHero, sUnitName, sName, bSilent)
	local hPet = nil

	for _, func in pairs(DemiheroToFunctionName) do
		if string.find(sUnitName, _) then
			hPet = DemiheroFuncsWrap[func](hHero)
			break
		end
	end

    if hHero.pet ~= nil and not hHero.pet:IsNull() then
		hHero.pet:ForceKill(false)
	end

    hHero.petName = sName
    hPet.Name = sName
	hHero.pet = hPet

	if not bSilent then
		CustomGameEventManager:Send_ServerToPlayer(hHero:GetPlayerOwner(), "pet_equipped", {name = GetPetName(sUnitName)})
	end
end


function Donation:AddPet(hero, name, petName, wasFlying, bSilent)
	hero.patreonpet = petName

	if string.find(name, "hero") then
		Donation:AddArcanaPet(hero, name, petName, bSilent)
		return
	end

	local effect = GetPetEffect(petName)
	local effectAttach = GetPetEffectAttach(petName)
	local model
	local flScale = 0.85


	if string.find(name, "golem") then
		flScale = 0.5
	end
	
	for key, value in pairs(LoadKeyValues("scripts/npc/donator/donator_pets.txt")) do
		if key == name then
			model = value["Model"]
			break
		end
	end
	hero.petName = petName	

	if wasFlying and wasFlying == true and not string.find(name, "golem") then
		model = string.gsub(model, ".vmdl", "_flying.vmdl")
	end

	local pet = CreateUnitByName("npc_donator_pet", hero:GetAbsOrigin() + RandomVector(200), true, hero, hero, hero:GetTeamNumber())
	pet:SetModel(model)
	pet:SetModelScale(flScale)
	pet:SetOriginalModel(model)
	pet:SetOwner(hero)
	pet:SetBaseMoveSpeed(hero:GetBaseMoveSpeed()+70)
	pet:AddNewModifier(pet, nil, "modifier_donator_pet", {})

	if wasFlying and wasFlying == true and not string.find(name, "golem") then
		print("WTFF")
		pet:AddNewModifier(hero.pet, nil, "modifier_generic_fly", {})
		pet.isFlying = true
	end

	if hero.petEffects == nil or hero.petEffects == true then
		ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/econ/items/pets/pet_generic/pet_spawn.vpcf", PATTACH_ABSORIGIN, pet))
	end

	if string.find(model, "roshan") and not string.find(model, "ti9") then 
		pet:SetMaterialGroup(GetBabyRoshanMaterial(petName)) 
	end

	if string.find(name, "golden") and not string.find(name, "roshan") then 
		pet:SetMaterialGroup("1") 
	end

	if hero.petEffects == nil or hero.petEffects == true then
		pet:AddNewModifier(pet, nil, "modifier_donator_pet_effect", {petname = petName, fly = wasFlying})
	end


	if hero.pet ~= nil and not hero.pet:IsNull() then
		hero.pet:ForceKill(false)
	end
	pet.Name = petName
	hero.pet = pet

	if not bSilent then
		CustomGameEventManager:Send_ServerToPlayer(hero:GetPlayerOwner(), "pet_equipped", {name = GetPetName(name)})
	end
end

function Donation:SetFlying(pet)
	if string.find(pet:GetUnitName(), "hero") or string.find(pet:GetModelName(), "golem") then
		pet.isFlying = true
		return
	end

	pet:AddNewModifier(pet, nil, "modifier_generic_fly", {})
	local model = string.gsub(pet:GetModelName(), ".vmdl", "_flying.vmdl")
	pet:SetOriginalModel(model)
	pet:SetModel(model)
	pet.isFlying = true

	if string.find(model, "roshan") and not string.find(model, "ti9") then 
		pet:SetMaterialGroup(GetBabyRoshanMaterial(pet.Name))
	end
	if pet:HasModifier("modifier_donator_pet_effect") then
		pet:RemoveModifierByName("modifier_donator_pet_effect")
		pet:AddNewModifier(pet, nil, "modifier_donator_pet_effect", {petname = pet.Name, fly = pet.isFlying}) 
	end
end

function Donation:UnsetFlying(pet)
	if string.find(pet:GetUnitName(), "hero") or string.find(pet:GetModelName(), "golem") then
		pet.isFlying = false
		return
	end

	if pet:HasModifier("modifier_generic_fly") then
		pet:RemoveModifierByName("modifier_generic_fly")
	end
	local model = string.gsub(pet:GetModelName(), "_flying.vmdl", ".vmdl")
	pet:SetOriginalModel(model)
	pet:SetModel(model)
	pet.isFlying = false

	if string.find(model, "roshan") and not string.find(model, "ti9") then 
		pet:SetMaterialGroup(GetBabyRoshanMaterial(pet.Name))
	end
	if pet:HasModifier("modifier_donator_pet_effect") then
		pet:RemoveModifierByName("modifier_donator_pet_effect")
		pet:AddNewModifier(pet, nil, "modifier_donator_pet_effect", {petname = pet.Name, fly = pet.isFlying}) 
	end
end

function Donation:LevelUp(params)
	Battlepass:LevelUp(params)
	if not params.player then return end

	local player = EntIndexToHScript(params.player)
	local hero = player:GetAssignedHero()
	if hero == nil then
		return
	end

	if hero.pet ~= nil and hero:GetLevel() == 6 and hero.petFly ~= false and not string.find(hero.pet:GetUnitName(), "hero") and not string.find(hero.pet:GetModelName(), "golem") then
		Donation:SetFlying(hero.pet)
	end
end


function Donation:EquipEffect(params)
	local id = params.playerid
	local effect = params.effectname
	local hero = PlayerResource:GetSelectedHeroEntity(id)
	if string.find(effect, "Emblem") then
		if hero:HasModifier("modifier_donator_emblem") ~= nil then
			hero:RemoveModifierByName("modifier_donator_emblem")
		end
		Timers:CreateTimer(0.5, function() Donation:AddEffect(hero, effect) end)
	elseif string.find(effect, "High Five") then
		Timers:CreateTimer(0.5, function() Battlepass:EquipSpecialHighFiveEffect(hero, effect, true) end)
	elseif string.find(effect, "HUD Effect") then
		if hero:HasModifier("modifier_donator_hpbar_effect") ~= nil then
			hero:RemoveModifierByName("modifier_donator_hpbar_effect")
		end
		Timers:CreateTimer(0.5, function() 
			Donation:AddEffect(hero, effect) 
			CustomGameEventManager:Send_ServerToAllClients("apply_global_hud_effect", {name = effect, playerid = id, hero = hero:GetUnitName()})
		end)
	else
		if hero:HasModifier("modifier_donator_ambient") then
			hero:RemoveModifierByName("modifier_donator_ambient")
		end
		Timers:CreateTimer(0.5, function()
			Donation:AddAmbientEffect(hero, effect)
		end)
	end
end


function Donation:AddEffect(hero, name, bSilent)
	local effect = GetHeroEffect(name)
	local effectAttach = GetHeroEffectAttach(name)
	local mod = "modifier_donator_hpbar_effect"

	if string.find(name, "Emblem") then 
		mod = "modifier_donator_emblem"
		hero.patreonemblem = name
	else
		hero.patreonhudeffect = name
	end

	local mod = hero:AddNewModifier(hero, nil, mod, {effectpath = effect[1]})

	if not bSilent then
		CustomGameEventManager:Send_ServerToPlayer(hero:GetPlayerOwner(), "effect_equipped", {name = name})
	end
end

function Donation:UnequipEffect(params)
	local id = params.playerid
	local effect = params.effectname
	local hero = PlayerResource:GetSelectedHeroEntity(id)

	if string.find(effect, "Emblem") then
		if hero:HasModifier("modifier_donator_emblem") then
			hero:RemoveModifierByName("modifier_donator_emblem")
		end
		hero.patreonemblem = ""
	elseif string.find(effect, "High Five") then -- manual until more added or smth
		hero.patreonhighFiveOverheadFx = "particles/battlepass/high_five/high_five_1_overhead.vpcf"
		hero.patreonhighFiveTravelFx = "particles/battlepass/high_five/high_five_1_travel.vpcf"
		hero.patreonhighfive = ""
	elseif string.find(effect, "HUD Effect") then
		if hero:HasModifier("modifier_donator_hpbar_effect") then
			hero:RemoveModifierByName("modifier_donator_hpbar_effect")
			CustomGameEventManager:Send_ServerToAllClients("remove_global_hud_effect", {name = effect, playerid = id}) 
		end
		hero.patreonhudeffect = ""
	else
		if hero:HasModifier("modifier_donator_ambient") then
			hero:RemoveModifierByName("modifier_donator_ambient")
		end
		hero.patreonambienteffect = ""
	end

	CustomGameEventManager:Send_ServerToPlayer(hero:GetPlayerOwner(), "effect_unequipped", {name = effect})
end

function Donation:AddAmbientEffect(hero, name, bSilent)
	local effect = GetHeroEffect(name)
	local effectAttach = GetHeroEffectAttach(name)
	local mod = "modifier_donator_ambient"
	if not effect or not effect[1] then return end
	local mod = hero:AddNewModifier(hero, nil, mod, {effectpath = effect[1]})
	hero.patreonambienteffect = name

	if not bSilent then
		CustomGameEventManager:Send_ServerToPlayer(hero:GetPlayerOwner(), "effect_equipped", {name = name})
	end
end

function Donation:UnitSelected(params)
	local hero = PlayerResource:GetSelectedHeroEntity(params.playerid)
	Timers:CreateTimer(0.05, function() CustomGameEventManager:Send_ServerToPlayer(hero:GetPlayerOwner(), "unit_switched_callback", {}) end)
end

function Donation:EnablePetEffects(params)
	local hero = PlayerResource:GetSelectedHeroEntity(params.playerid)
	if not hero then 
		Timers:CreateTimer(0.1, function() Donation:EnablePetEffects(params) end)
		return
	end

	hero.petEffects = true

	if hero.pet ~= nil and not hero.pet:IsNull() and not string.find(hero.pet:GetUnitName(), "hero") then
		if hero.pet:HasModifier("modifier_donator_pet_effect") then
			hero.pet:RemoveModifierByName("modifier_donator_pet_effect")
		end
		hero.pet:AddNewModifier(hero.pet, nil, "modifier_donator_pet_effect", {petname = hero.petName, fly = hero.pet.isFlying})
	end

	Timers:CreateTimer(0.2, function() 
		CustomGameEventManager:Send_ServerToPlayer(hero:GetPlayerOwner(), "pet_effects_switched", {})
	end)
end

function Donation:DisablePetEffects(params)
	local hero = PlayerResource:GetSelectedHeroEntity(params.playerid)
	
	hero.petEffects = false

	if hero.pet ~= nil and not hero.pet:IsNull() and not string.find(hero.pet:GetUnitName(), "hero") then
		if hero.pet:HasModifier("modifier_donator_pet_effect") then
			hero.pet:RemoveModifierByName("modifier_donator_pet_effect")
		end
	end

	Timers:CreateTimer(0.2, function() 
		CustomGameEventManager:Send_ServerToPlayer(hero:GetPlayerOwner(), "pet_effects_switched", {})
	end)
end



function Donation:EnablePetFly(params)
	local hero = PlayerResource:GetSelectedHeroEntity(params.playerid)
	if not hero then 
		Timers:CreateTimer(0.1, function() Donation:EnablePetEffects(params) end)
		return
	end
	hero.petFly = true
	if hero.pet ~= nil and not hero.pet:IsNull() then
		if not hero.pet.isFlying and hero:GetLevel() > 5 then
			Donation:SetFlying(hero.pet)
		end
	end
	Timers:CreateTimer(0.2, function() 
		CustomGameEventManager:Send_ServerToPlayer(hero:GetPlayerOwner(), "pet_fly_switched", {})
	end)
end

function Donation:DisablePetFly(params)
	local hero = PlayerResource:GetSelectedHeroEntity(params.playerid)
	hero.petFly = false
	if hero.pet ~= nil and not hero.pet:IsNull() then
		if hero.pet.isFlying then
			Donation:UnsetFlying(hero.pet)
		end
	end
	Timers:CreateTimer(0.2, function() 
		CustomGameEventManager:Send_ServerToPlayer(hero:GetPlayerOwner(), "pet_fly_switched", {})
	end)
end

function Donation:SavePatreonChatWheel(params)
	local hero = PlayerResource:GetSelectedHeroEntity(params.playerid)
	local favorites = params.favorites
	for i=0,8 do
		hero["wheel"..i] = favorites[tostring(i)] or ""
	end
end

function Donation:LoadPatreonRewards(nPlayerID, info)
	-- should wrap this sometime in the future
	local hHero = PlayerResource:GetSelectedHeroEntity(nPlayerID)
	--PrintTable(info)
	if info["patreonambienteffect"] and info["patreonambienteffect"] ~= "" then
		Donation:AddAmbientEffect(hHero, info["patreonambienteffect"])
	end

	if info["patreonemblem"] and info["patreonemblem"] ~= "" then
		Donation:AddEffect(hHero, info["patreonemblem"], true)
	end

	if info["patreonhighfive"] and info["patreonhighfive"] ~= "" then
		Battlepass:EquipSpecialHighFiveEffect(hHero, info["patreonhighfive"], true, true)
	end

	if info["patreonhudeffect"] and info["patreonhudeffect"] ~= "" then
		Donation:AddEffect(hHero, info["patreonhudeffect"], true) 
		CustomGameEventManager:Send_ServerToAllClients("apply_global_hud_effect", {name = info["patreonhudeffect"], playerid = nPlayerID, hero = hHero:GetUnitName()})
	end

	if info["patreonpet"] and info["patreonpet"] ~= "" then
		Donation:AddPet(hHero, GetNPCName(info["patreonpet"]), info["patreonpet"], false)
	end
end