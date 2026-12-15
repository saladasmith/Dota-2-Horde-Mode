require("internal/battlepass/rewards_list")

------------------------------------------------------------------------------------------------

if Battlepass == nil then Battlepass = class({}) end

------------------------------------------------------------------------------------------------

function Battlepass:Start()
	CustomGameEventManager:RegisterListener("highfive_request", Dynamic_Wrap(Battlepass, 'CastHighFive'))
	CustomGameEventManager:RegisterListener("spray_request", Dynamic_Wrap(Battlepass, 'CastSpray'))
	--
	CustomGameEventManager:RegisterListener("player_tipped", Dynamic_Wrap(Battlepass, 'TipPlayer'))
	--
	CustomGameEventManager:RegisterListener("save_player_color", Dynamic_Wrap(Battlepass, 'SetPlayerColor'))
	CustomGameEventManager:RegisterListener("Help:SetPlayerName", Dynamic_Wrap(Battlepass, 'SetPlayerName'))
	CustomGameEventManager:RegisterListener("Help:SetPlayerTeleportSettings", Dynamic_Wrap(Battlepass, 'SetPlayerTeleportSettings'))
	--
	CustomGameEventManager:RegisterListener("equip_reward", Dynamic_Wrap(Battlepass, 'EquipReward'))
	CustomGameEventManager:RegisterListener("unequip_reward", Dynamic_Wrap(Battlepass, 'UnequipReward'))
	--
	CustomGameEventManager:RegisterListener("equip_armory_item", Dynamic_Wrap(Battlepass, 'EquipArmoryItem'))
	CustomGameEventManager:RegisterListener("unequip_armory_item", Dynamic_Wrap(Battlepass, 'UnequipArmoryItem'))
	--
	CustomGameEventManager:RegisterListener("enable_quickcast_slot", Dynamic_Wrap(Battlepass, 'EnableQuickCastSlot'))
	CustomGameEventManager:RegisterListener("disable_quickcast_slot", Dynamic_Wrap(Battlepass, 'DisableQuickCastSlot'))
	CustomGameEventManager:RegisterListener("enable_quickcast_slot2", Dynamic_Wrap(Battlepass, 'EnableQuickCastSlot2'))
	CustomGameEventManager:RegisterListener("disable_quickcast_slot2", Dynamic_Wrap(Battlepass, 'DisableQuickCastSlot2'))
	--
	CustomGameEventManager:RegisterListener("cast_item", Dynamic_Wrap(Battlepass, 'CastItem'))
	print("[Battlepass] Started!")
end

------------------------------------------------------------------------------------------------

function Battlepass:CastItem(event)
	local nID = event.playerid
	local hItem = event.item_eid and EntIndexToHScript(event.item_eid) or nil
	local hUnit = event.unit_eid and EntIndexToHScript(event.unit_eid) or nil
	local vPos = Vector(event.location['0'], event.location['1'], event.location['2'])
	local hTarget = nil
	local hEntities = event.entities
	local nLength = 0
	local nTargetType = hItem:GetAbilityTargetType()
	
	if not hItem or not hUnit then return end
	local nBehaviour = event.behavior

	for _ in pairs(hEntities) do nLength = nLength + 1 end

	for i = 0, nLength - 1, 1 do
		local sKey = tostring(i)
		if hEntities[sKey].accurateCollision == 1 then
			hTarget = EntIndexToHScript(hEntities[sKey].entityIndex) 
			break
		end
	end

	if not hTarget and nLength > 0 then
		hTarget = EntIndexToHScript(hEntities["0"].entityIndex)
	end
	
	if bit.band(nBehaviour, DOTA_ABILITY_BEHAVIOR_POINT) == DOTA_ABILITY_BEHAVIOR_POINT then
		ExecuteOrderFromTable({
			UnitIndex = hUnit:entindex(),
			OrderType = DOTA_UNIT_ORDER_CAST_POSITION ,
			AbilityIndex = event.item_eid,
			Position = vPos,
		})
	elseif bit.band(nBehaviour, DOTA_ABILITY_BEHAVIOR_UNIT_TARGET) == DOTA_ABILITY_BEHAVIOR_UNIT_TARGET then
		if hTarget then
			ExecuteOrderFromTable({
				UnitIndex = hUnit:entindex(),
				OrderType = DOTA_UNIT_ORDER_CAST_TARGET,
				TargetIndex = hTarget:entindex(),
				AbilityIndex = event.item_eid,
			})
		elseif bit.band(nTargetType, DOTA_UNIT_TARGET_TREE) == DOTA_UNIT_TARGET_TREE then
			local hTrees = GridNav:GetAllTreesAroundPoint(vPos, 100, true)
			if #hTrees > 0 then
				ExecuteOrderFromTable({
					UnitIndex = hUnit:entindex(),
					OrderType = DOTA_UNIT_ORDER_CAST_TARGET_TREE,
					TargetIndex = GetTreeIdForEntityIndex(hTrees[1]:entindex()),
					AbilityIndex = event.item_eid,
				})
			end
		else
			CustomGameEventManager:Send_ServerToPlayer(hUnit:GetPlayerOwner(), "send_ability_error", {error = "dota_hud_error_no_target"})
		end
	elseif bit.band(nBehaviour, DOTA_ABILITY_BEHAVIOR_NO_TARGET) == DOTA_ABILITY_BEHAVIOR_NO_TARGET then
		ExecuteOrderFromTable({
			UnitIndex = hUnit:entindex(),
			OrderType = DOTA_UNIT_ORDER_CAST_NO_TARGET ,
			AbilityIndex = event.item_eid,
		})
	end
end

------------------------------------------------------------------------------------------------

function Battlepass:TipPlayer(params)
	local nTipperID = params.tipper
	local nTargetID = params.target

	local info = CustomNetTables:GetTableValue("local_data", "localboard"..tostring(nTipperID))
	local nTipsRemaining = info["tips"]

	if nTipsRemaining == 0 then return end

	info["tips"] = nTipsRemaining - 1
	CustomNetTables:SetTableValue("local_data", "localboard"..tostring(nTipperID), info)

	if not WebServer.TipCounter[nTargetID] then
		WebServer.TipCounter[nTargetID] = 50
	else
		WebServer.TipCounter[nTargetID] = WebServer.TipCounter[nTargetID] + 50
	end

	Battlepass:TipMessage(nTipperID, nTargetID)

	CustomGameEventManager:Send_ServerToAllClients("display_tip", {tipper = nTipperID, target = nTargetID})
end

------------------------------------------------------------------------------------------------

function Battlepass:TipMessage(nTipperID, nTargetID)
	local hTippedHero = PlayerResource:GetSelectedHeroEntity(nTargetID)
	local sMsg = "p1 tipped p2. Well Played!"

	local p1Color = HeroSlotColor[nTipperID]
    local p2Color = HeroSlotColor[nTargetID]

    if GameRules.CurrentPlayerColors and GameRules.CurrentPlayerColors[p1] then
        pingerColor = GameRules.CurrentPlayerColors[p1]
    end

    local hTippingPlayer = PlayerResource:GetPlayer(nTipperID)
	local sTipperHeroName = hTippingPlayer:GetAssignedHero():GetName()
    local sTipperIcon = "<img class=\"InlineImage HeroIcon\" src=\"file://{images}/heroes/" .. sTipperHeroName .. ".png\" />"

    local sTipperName = hPlayerNames[nTipperID]
	local sTargetName = hPlayerNames[nTargetID]

	local sTipperString = "<font color='p1Color'>" .. sTipperName .. "</font>"
	local sTargetString = "<font color='p2Color'>" .. sTargetName .. "</font>"

	local sFormattedMsg = sTipperIcon .. string.gsub(string.gsub(sMsg, "p1", sTipperString), "p2", sTargetString)
	sFormattedMsg = string.gsub(sFormattedMsg, "p1Color", p1Color)
	sFormattedMsg = string.gsub(sFormattedMsg, "p2Color", p2Color)

	
	ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/econ/events/ti9/tip_player_ti9_lvl2.vpcf", PATTACH_ABSORIGIN_FOLLOW, hTippedHero))
	GameRules:SendCustomMessage(sFormattedMsg, 0, 0)
end

------------------------------------------------------------------------------------------------

function Battlepass:StateChanged(state)
    if state == DOTA_GAMERULES_STATE_PRE_GAME then
    	local DefendersFountain = Entities:FindByName(nil, "ent_dota_fountain_good")
		
    	if DefendersFountain:HasModifier("modifier_fountain_aura") then
			DefendersFountain:RemoveModifierByName("modifier_fountain_aura")
			DefendersFountain:AddNewModifier(DefendersFountain, nil, "modifier_horde_fountain_aura", {duration = -1})
		end

		Battlepass:GetPlayerColors()
		Battlepass:GetPlayerNames()
		Battlepass:GetPlayerTeleportSettings()
    end
end

------------------------------------------------------------------------------------------------

function Battlepass:GetPlayerColors()
	if not GameRules.CurrentPlayerColors then GameRules.CurrentPlayerColors = {} end
	for playerID = 0, DOTA_MAX_TEAM_PLAYERS - 1 do
        if PlayerResource:IsValidPlayerID(playerID) then
        	Timers:CreateTimer(0.5, function()
        		local hero = PlayerResource:GetSelectedHeroEntity(playerID)
        		if not hero and PlayerResource:GetConnectionState(playerID) == DOTA_CONNECTION_STATE_CONNECTED then return 0.25 end
        		if hero and not hero:IsNull() then
					CustomGameEventManager:Send_ServerToPlayer(hero:GetPlayerOwner(), "getplayercolor", {})
				end
			end)
		end
	end
end

------------------------------------------------------------------------------------------------

function Battlepass:GetPlayerNames()
	Timers:CreateTimer(0.5, function()
		CustomGameEventManager:Send_ServerToAllClients("Help:GetPlayerName", {})
	end)
end

------------------------------------------------------------------------------------------------

function Battlepass:GetPlayerTeleportSettings()
	Timers:CreateTimer(0.5, function()
		CustomGameEventManager:Send_ServerToAllClients("Help:GetPlayerTeleportSettings", {})
	end)
end

------------------------------------------------------------------------------------------------

function Battlepass:SetPlayerColor(params)
	GameRules.CurrentPlayerColors[params.playerid] = color_table[params.color]
end

------------------------------------------------------------------------------------------------

function Battlepass:SetPlayerName(params)
	hPlayerNames[params.playerid] = params.name
end

------------------------------------------------------------------------------------------------

function Battlepass:SetPlayerTeleportSettings(params)
	local hHero = PlayerResource:GetSelectedHeroEntity(params.playerid)
	if not hHero then return end

	hHero.TeleportRequiresStop = ParseBool(params.value)
end

------------------------------------------------------------------------------------------------

function Battlepass:LevelUp(params)
	if not params.player then return end

	local player = EntIndexToHScript(params.player)
	local hero = player:GetAssignedHero()
	if hero == nil then
		return
	end
	local effect = hero.levelupeffect

	if effect ~= nil then
		ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle(effect , PATTACH_ABSORIGIN_FOLLOW, hero))
	end
end

------------------------------------------------------------------------------------------------

function Battlepass:CastHighFive(params)
	local hero = PlayerResource:GetSelectedHeroEntity(params.playerid)
	local high_five = hero:FindAbilityByName("horde_high_five")
	if high_five and high_five:IsFullyCastable() then
		hero:CastAbilityNoTarget(high_five, params.playerid)
	end
end

------------------------------------------------------------------------------------------------

function Battlepass:CastSpray(params)
	local hero = PlayerResource:GetSelectedHeroEntity(params.playerid)
	local spray = hero:FindAbilityByName("horde_spray")
	if spray and spray:IsFullyCastable() then
		spray:CastAbility()
	end
end

------------------------------------------------------------------------------------------------

function Battlepass:EquipReward(params)
	local hero = PlayerResource:GetSelectedHeroEntity(params.playerid)
	local reward = params.rewardname
	params.equipping = true
	for _, func in pairs(RewardToFunctionName) do
		if string.find(reward, _) then
			RewardFuncsWrap[func](params)
			break
		end
	end
end

------------------------------------------------------------------------------------------------

function Battlepass:UnequipReward(params)
	local hero = PlayerResource:GetSelectedHeroEntity(params.playerid)
	local reward = params.rewardname
	for _, func in pairs(RewardToFunctionName) do
		if string.find(reward, _) then
			RewardFuncsWrap[func](params)
		end
	end
end

------------------------------------------------------------------------------------------------

function Battlepass:EquipArmoryItem(params)
	local hero = PlayerResource:GetSelectedHeroEntity(params.playerid)
	local name = params.rewardname
	local ID = params.id
	local slot = params.slot
	local slots = params.slots
	local sStyle = params.style
	local sAbilityToCheck = params.abilityname
	local bCeres = ParseBool(params.bCeres)

	hero:AddNewModifier(hero, nil, "modifier_armory_fix", {duration = 0.1})
	
	if slot == "bundle" then
		for _, sCurrentSlot in pairs(slots) do
			Wearable:RegisterPrevious(hero, sCurrentSlot)
			Wearable:TakeOffSlot(hero, sCurrentSlot)
		end
		Wearable:Wear(hero, ID, sStyle)
	else
		Wearable:RegisterPrevious(hero, slot)
		Wearable:TakeOffSlot(hero, slot)
		Wearable:_WearProp(hero, ID, slot, sStyle, bCeres)
	end

	if type(sAbilityToCheck) == "table" then
		for _, sAbilityName in pairs(sAbilityToCheck) do
			Battlepass:CheckAbilityIcon(hero, sAbilityName, name, true)
		end
	else
		Battlepass:CheckAbilityIcon(hero, sAbilityToCheck, name, true)
	end

	Timers:CreateTimer(0.3, function() CustomGameEventManager:Send_ServerToPlayer(hero:GetPlayerOwner(), "armory_item_equipped", {name = name}) end)
end

------------------------------------------------------------------------------------------------

function Battlepass:UnequipArmoryItem(params)
	local hero = PlayerResource:GetSelectedHeroEntity(params.playerid)
	local name = params.rewardname
	local slot = params.slot
	local slots = params.slots
	local sAbilityToCheck = params.abilityname

	if slot == "bundle" then
		for _, sCurrentSlot in pairs(slots) do
			Wearable:WearPrevious(hero, sCurrentSlot)
		end
	else
		Wearable:WearPrevious(hero, slot)
	end

	if type(sAbilityToCheck) == "table" then
		for _, sAbilityName in pairs(sAbilityToCheck) do
			Battlepass:CheckAbilityIcon(hero, sAbilityName, name, false)
		end
	else
		Battlepass:CheckAbilityIcon(hero, sAbilityToCheck, name, false)
	end

	Timers:CreateTimer(0.3, function() CustomGameEventManager:Send_ServerToPlayer(hero:GetPlayerOwner(), "armory_item_unequipped", {name = name}) end)
end

------------------------------------------------------------------------------------------------

function Battlepass:CheckAbilityIcon(hHero, sAbilityName, sWearableName, bNew)
	if not sAbilityName or sAbilityName == "" then
		return
	end

	if bNew then
		if sAbilityNameToIcon[hHero:GetName()][sAbilityName] and sAbilityNameToIcon[hHero:GetName()][sAbilityName][sWearableName] then
			CustomNetTables:SetTableValue("player_table", sAbilityName, {texture = sAbilityNameToIcon[hHero:GetName()][sAbilityName][sWearableName]})
			CustomGameEventManager:Send_ServerToPlayer(hHero:GetPlayerOwner(), "update_cosmetic_icon", {hero_id = hHero:entindex(), ability = sAbilityName})
		end
	else
		if sAbilityNameToIcon[hHero:GetName()][sAbilityName] and sAbilityNameToIcon[hHero:GetName()][sAbilityName]["default"] then
			CustomNetTables:SetTableValue("player_table", sAbilityName, {texture = sAbilityNameToIcon[hHero:GetName()][sAbilityName]["default"]})
		end
	end

	local hAbility = hHero:FindAbilityByName(sAbilityName)
	if hAbility and hAbility.CosmeticChanged then
		hAbility:CosmeticChanged()
	end
end

------------------------------------------------------------------------------------------------

function Battlepass:EquipHighFiveEffect(params)
	local hero = PlayerResource:GetSelectedHeroEntity(params.playerid)
	local name = params.rewardname

	if not params.equipping then name = "" end
	hero.patreonhighFiveOverheadFx = nil
	hero.patreonhighFiveTravelFx = nil
	hero.patreonhighfive = ""


	hero.highFiveOverheadFx = GetHighfiveOverheadEffect(name)
	hero.highFiveTravelFx = GetHighfiveTravelEffect(name)
	hero.highfive = name

	if not params.silent then Battlepass:NotifyClient(params.playerid, params.equipping, params.rewardname) end
end

------------------------------------------------------------------------------------------------

function Battlepass:EquipSpecialHighFiveEffect(hero, name, equip, bSilent)
	if not equip then name = "" end
	hero.highFiveOverheadFx = nil
	hero.highFiveTravelFx = nil
	hero.highfive = ""

	hero.patreonhighFiveOverheadFx = GetSpecialHighfiveOverheadEffect(name)
	hero.patreonhighFiveTravelFx = GetSpecialHighfiveTravelEffect(name)
	hero.patreonhighfive = name

	if not bSilent then
		CustomGameEventManager:Send_ServerToPlayer(hero:GetPlayerOwner(), "effect_equipped", {name = name})
	end
end

------------------------------------------------------------------------------------------------

function Battlepass:EquipFountainHealEffect(params)
	local hero = PlayerResource:GetSelectedHeroEntity(params.playerid)
	local name = params.rewardname
	if not params.equipping then name = "" end
	hero.fountainRegenFx = GetFountainEffect(name)
	if hero:HasModifier("modifier_horde_fountain_aura_heal") then
		hero:RemoveModifierByName("modifier_horde_fountain_aura_heal")
	end
	hero.fountain = name
	if not params.silent then Battlepass:NotifyClient(params.playerid, params.equipping, params.rewardname) end
end

------------------------------------------------------------------------------------------------

function Battlepass:EquipTeleportEffect(params)
	local hero = PlayerResource:GetSelectedHeroEntity(params.playerid)
	local name = params.rewardname
	if not params.equipping then name = "" end
	hero.tpStartFx = GetTeleportStartEffect(name)
	hero.tpEndFx = GetTeleportEndEffect(name)
	hero.teleport = name
	if not params.silent then Battlepass:NotifyClient(params.playerid, params.equipping, params.rewardname) end
end

------------------------------------------------------------------------------------------------

function Battlepass:EquipBlinkEffect(params)
	local hero = PlayerResource:GetSelectedHeroEntity(params.playerid)
	local name = params.rewardname
	if not params.equipping then name = "" end
	hero.blinkStartFx = GetBlinkStartEffect(name)
	hero.blinkEndFx = GetBlinkEndEffect(name)
	hero.blink = name
	if not params.silent then Battlepass:NotifyClient(params.playerid, params.equipping, params.rewardname) end
end

------------------------------------------------------------------------------------------------

function Battlepass:EquipLevelUpEffect(params)
	local hero = PlayerResource:GetSelectedHeroEntity(params.playerid)
	local name = params.rewardname
	if not params.equipping then name = "" end
	hero.levelupeffect = GetLevelUpEffect(name)
	hero.levelup = name
	if not params.silent then Battlepass:NotifyClient(params.playerid, params.equipping, params.rewardname) end
end

------------------------------------------------------------------------------------------------

function Battlepass:EquipMekansmEffect(params)
	local hero = PlayerResource:GetSelectedHeroEntity(params.playerid)
	local name = params.rewardname
	if not params.equipping then name = "" end
	hero.mekansmFx = GetMekansmOwnerEffect(name)
	hero.mekansmRecipientFx = GetMekansmRecipientEffect(name)
	hero.mekansm = name
	if not params.silent then Battlepass:NotifyClient(params.playerid, params.equipping, params.rewardname) end
end

------------------------------------------------------------------------------------------------

function Battlepass:EquipPhaseBootsEffect(params)
	local hero = PlayerResource:GetSelectedHeroEntity(params.playerid)
	local name = params.rewardname
	if not params.equipping then name = "" end
	hero.phaseBootsFx = GetPhaseBootsEffect(name)
	hero.phaseboots = name
	if not params.silent then Battlepass:NotifyClient(params.playerid, params.equipping, params.rewardname) end
end

------------------------------------------------------------------------------------------------

function Battlepass:EquipDagonEffect(params)
	local hero = PlayerResource:GetSelectedHeroEntity(params.playerid)
	local name = params.rewardname
	if not params.equipping then name = "" end
	hero.dagonFx = GetDagonEffect(name)
	hero.dagon = name
	if not params.silent then Battlepass:NotifyClient(params.playerid, params.equipping, params.rewardname) end
end

------------------------------------------------------------------------------------------------

function Battlepass:EquipMaelstromEffect(params)
	local hero = PlayerResource:GetSelectedHeroEntity(params.playerid)
	local name = params.rewardname
	if not params.equipping then name = "" end
	hero.maelstromFx = GetMaelstromEffect(name)
	hero.shieldFx = GetMjollnirShieldEffect(name)
	hero.maelstrom = name
	if not params.silent then Battlepass:NotifyClient(params.playerid, params.equipping, params.rewardname) end
end

------------------------------------------------------------------------------------------------

function Battlepass:EquipShivasEffect(params)
	local hero = PlayerResource:GetSelectedHeroEntity(params.playerid)
	local name = params.rewardname
	if not params.equipping then name = "" end
	hero.shivasFx = GetShivasEffect(name)
	hero.shivasImpactFx = GetShivasImpactEffect(name)
	hero.shivas = name
	if not params.silent then Battlepass:NotifyClient(params.playerid, params.equipping, params.rewardname) end
end

------------------------------------------------------------------------------------------------

function Battlepass:EquipRadianceEffect(params)
	local hero = PlayerResource:GetSelectedHeroEntity(params.playerid)
	local name = params.rewardname
	if not params.equipping then name = "" end
	hero.radianceFx = GetRadianceOwnerEffect(name)
	hero.radianceBurnFx = GetRadianceBurnEffect(name)
	hero.radiance = name
	if not params.silent then Battlepass:NotifyClient(params.playerid, params.equipping, params.rewardname) end
end

------------------------------------------------------------------------------------------------

function Battlepass:EquipAttackModifierEffect(params)
	local hero = PlayerResource:GetSelectedHeroEntity(params.playerid)
	local name = params.rewardname
	local mod = "modifier_horde_autoattack_effect"
	if params.equipping then
		if hero:HasModifier(mod) then hero:RemoveModifierByName(mod) end
		hero:AddNewModifier(hero, nil, mod, {duration = -1})
		hero.attackmodifier = name
	else
		if hero:HasModifier(mod) then hero:RemoveModifierByName(mod) end
		hero.attackmodifier = ""
	end
	if not params.silent then Battlepass:NotifyClient(params.playerid, params.equipping, params.rewardname) end
end

------------------------------------------------------------------------------------------------

function Battlepass:NotifyClient(id, equip, reward)
	local hero = PlayerResource:GetSelectedHeroEntity(id)
	if equip then
		Timers:CreateTimer(0.3, function() CustomGameEventManager:Send_ServerToPlayer(hero:GetPlayerOwner(), "reward_equipped", {name = reward}) end)
	else
		Timers:CreateTimer(0.3, function() CustomGameEventManager:Send_ServerToPlayer(hero:GetPlayerOwner(), "reward_unequipped", {name = reward}) end)
	end
end

------------------------------------------------------------------------------------------------

function Battlepass:LoadTpRequiresStop(id)
	local hero = PlayerResource:GetSelectedHeroEntity(id)
	local info = CustomNetTables:GetTableValue("local_data", "localboard"..tostring(id))
	if info["tprequiresstop"] and info["tprequiresstop"] == 1 then
		CustomGameEventManager:Send_ServerToPlayer(hero:GetPlayerOwner(), "activate_teleport_req_stop", {})
	end
end

------------------------------------------------------------------------------------------------

--[[function Battlepass:EnableTpRequiresStop(params)
	local hero = PlayerResource:GetSelectedHeroEntity(params.playerid)
	hero.TeleportRequiresStop = true
	Timers:CreateTimer(0.2, function() 
		CustomGameEventManager:Send_ServerToPlayer(hero:GetPlayerOwner(), "teleport_req_stop_switched", {})
	end)
end

------------------------------------------------------------------------------------------------

function Battlepass:DisableTpRequiresStop(params)
	local hero = PlayerResource:GetSelectedHeroEntity(params.playerid)
	hero.TeleportRequiresStop = false
	Timers:CreateTimer(0.2, function() 
		CustomGameEventManager:Send_ServerToPlayer(hero:GetPlayerOwner(), "teleport_req_stop_switched", {})
	end)
end]]

------------------------------------------------------------------------------------------------

function Battlepass:LoadQuickCastSlot(id)
	local hero = PlayerResource:GetSelectedHeroEntity(id)
	local info = CustomNetTables:GetTableValue("local_data", "localboard"..tostring(id))
	if info["quickcastslot"] and info["quickcastslot"] == 1 then
		CustomGameEventManager:Send_ServerToPlayer(hero:GetPlayerOwner(), "activate_quickcast_slot", {})
	end
end

------------------------------------------------------------------------------------------------

function Battlepass:LoadQuickCastSlot2(id)
	local hero = PlayerResource:GetSelectedHeroEntity(id)
	local info = CustomNetTables:GetTableValue("local_data", "localboard"..tostring(id))
	if info["quickcastslot2"] and info["quickcastslot2"] == 1 then
		CustomGameEventManager:Send_ServerToPlayer(hero:GetPlayerOwner(), "activate_quickcast_slot2", {})
	end
end

------------------------------------------------------------------------------------------------

function Battlepass:EnableQuickCastSlot(params)
	local hero = PlayerResource:GetSelectedHeroEntity(params.playerid)
	hero.QuickCastSlot = true
	Timers:CreateTimer(0.2, function() 
		CustomGameEventManager:Send_ServerToPlayer(hero:GetPlayerOwner(), "quickcast_slot_switched", {})
	end)
end

------------------------------------------------------------------------------------------------

function Battlepass:DisableQuickCastSlot(params)
	local hero = PlayerResource:GetSelectedHeroEntity(params.playerid)
	hero.QuickCastSlot = false
	Timers:CreateTimer(0.2, function() 
		CustomGameEventManager:Send_ServerToPlayer(hero:GetPlayerOwner(), "quickcast_slot_switched", {})
	end)
end

------------------------------------------------------------------------------------------------

function Battlepass:EnableQuickCastSlot2(params)
	local hero = PlayerResource:GetSelectedHeroEntity(params.playerid)
	hero.QuickCastSlot2 = true
	Timers:CreateTimer(0.2, function() 
		CustomGameEventManager:Send_ServerToPlayer(hero:GetPlayerOwner(), "quickcast_slot2_switched", {})
	end)
end

------------------------------------------------------------------------------------------------

function Battlepass:DisableQuickCastSlot2(params)
	local hero = PlayerResource:GetSelectedHeroEntity(params.playerid)
	hero.QuickCastSlot2 = false
	Timers:CreateTimer(0.2, function() 
		CustomGameEventManager:Send_ServerToPlayer(hero:GetPlayerOwner(), "quickcast_slot2_switched", {})
	end)
end

------------------------------------------------------------------------------------------------

function Battlepass:LoadSavedRewards()
	-- make sure everyone is spawned
	for pid = 0, DOTA_MAX_TEAM_PLAYERS - 1 do
        if PlayerResource:IsValidPlayerID(pid) and PlayerResource:GetConnectionState(pid) == DOTA_CONNECTION_STATE_CONNECTED then
        	if not PlayerResource:GetSelectedHeroEntity(pid) then Timers:CreateTimer(0.1, function() Battlepass:LoadSavedRewards() end) return end
        end
    end
	for playerID = 0, DOTA_MAX_TEAM_PLAYERS - 1 do
        if PlayerResource:IsValidPlayerID(playerID) and PlayerResource:GetConnectionState(playerID) == DOTA_CONNECTION_STATE_CONNECTED and PlayerResource:GetSelectedHeroEntity(playerID) and IsValidEntity(PlayerResource:GetSelectedHeroEntity(playerID)) then
        	local info = CustomNetTables:GetTableValue("local_data", "localboard"..tostring(playerID))
    		for _,key in pairs(savedRewards) do
    			if info[key] then
		    		local params = {
		    			playerid = playerID,
		    			rewardname = info[key],
		    			equipping = true,
		    			silent = true
		    		}
					for _, func in pairs(RewardToFunctionName) do
						if string.find(info[key], _) then
							RewardFuncsWrap[func](params)
							break
						end
					end
				end
			end
			--Battlepass:LoadTpRequiresStop(playerID)
			Battlepass:LoadQuickCastSlot(playerID)
			Battlepass:LoadQuickCastSlot2(playerID)
			
			if info["donator"] ~= "Free" then 
				Donation:LoadPatreonRewards(playerID, info) 
			end
        end
    end
end