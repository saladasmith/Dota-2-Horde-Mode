function GameMode:OnGameRulesStateChange(keys)
	local newState = GameRules:State_Get()
	--[[print(newState)
	if newState == 1 then
		SendToServerConsole("pause")
	end]]
	--print(newState)
	------ Calling other parts ------
	GameMode:_OnGameRulesStateChange(newState)
	WebServer:StateChanged(newState)
	Battlepass:StateChanged(newState)
	Donation:StateChanged(newState)
	VectorTarget:StateChanged(newState)
	---------------------------------

	if newState == DOTA_GAMERULES_STATE_HERO_SELECTION then
		GameMode.InPickPhase = true
		GameMode:CheckHeroesPicked()

		if IsInToolsMode() then
			--[[
			SendToServerConsole("dota_create_unit never")
			SendToServerConsole("dota_create_unit void_sp")
			SendToServerConsole("dota_create_unit furi")
			SendToServerConsole("dota_create_unit chaos")
			--]]
		end
	elseif newState == DOTA_GAMERULES_STATE_PRE_GAME then
		GameMode.InPickPhase = false
		GameMode:FixShrines()
		local initial_time = 2
		local line_duration = 5
		Timers:CreateTimer(initial_time, function()
			-- First line
			Notifications:BottomToAll( {text = "#horde_introduction_line_01", duration = line_duration, style = {color = "White"} } )
			Notifications:BottomToAll( {text = "#horde_introduction_line_02", duration = line_duration, style = {color = "DodgerBlue"}, continue = true}	)
			Notifications:BottomToAll( {text = "v" .. GameMode:GetVersion(), duration = line_duration, style = {color = "Orange"}, continue = true}	)

			-- Second line
			Timers:CreateTimer(line_duration, function()
				Notifications:BottomToAll( {text = "#horde_introduction_line_03", duration = line_duration, style = {color = "White"} }	)
				Notifications:BottomToAll( {text = _G.GameMode.difficulty_name, duration = line_duration, style = {color = DiffColor[_G.GameMode.difficulty_name]}, continue = true})
				Notifications:BottomToAll( {text = "!", duration = line_duration, style = {color = "White"}, continue = true})
				-- Third line
				Timers:CreateTimer(line_duration, function()
					Notifications:BottomToAll( {text = "#horde_introduction_line_04", duration = line_duration, style = {color = "White"} }	)
					Notifications:BottomToAll( {text = "#horde_introduction_line_05", duration = line_duration, style = {color = "Red"}, continue = true}	)
				end)
			end)
		end)
	elseif newState == DOTA_GAMERULES_STATE_GAME_IN_PROGRESS then
		GameRules:SetTimeOfDay(0.25)
		GameMode:SetTimedEvents()

		if GameRules:IsCheatMode() and not IsInToolsMode() then
			GameRules:SendCustomMessage("<font class='UnlockHeroBadgeTier GoldTier'>[NOTICE]:</font> <font color='#ff402e'>Cheats are enabled, no stats will be recorded.</font>", 0, 0)
		end
		-- Experimental garbage collection, 1 min cycle
		Timers:CreateTimer(60, function()
			collectgarbage("collect")
			return 60
		end)

	elseif newState == DOTA_GAMERULES_STATE_POST_GAME then
		local ancientState = Entities:FindByName(nil, "dota_defenders_fort")
		endScreenStats(ancientState ~= nil, true)
	end
end

function GameMode:OnPlayerChat(params)
	local sMessage = params.text

	if sMessage == "-neutralgold" and (GameMode.LastNeutralCommand == nil or GameMode.LastNeutralCommand + 10 < GameRules:GetGameTime()) then
		GameMode.LastNeutralCommand = GameRules:GetGameTime()

		local nTime = math.floor(GameRules:GetDOTATime(false, false) / 60)
        local flBaseIncrease = 0.005
        local flMultiplier = 0.15
        local flFinalMultiplier = (((1 + nTime * flMultiplier) * flBaseIncrease) * nTime) * 100
        GameRules:SendCustomMessage("<font class='UnlockHeroBadgeTier GoldTier'>Neutral Creeps gold bounties are currently increased by</font><font color='tomato'> ".. flFinalMultiplier.."%</font>", 0, 0)
    end
end

function GameMode:OnPlayerTeamChanged(event)
	-- event gives a userid, unreliable.
	for nPlayerID = 0, ( DOTA_MAX_TEAM_PLAYERS - 1 ) do
		local hHero = PlayerResource:GetSelectedHeroEntity(nPlayerID)
		if hHero then
			hHero:SetTeam(DOTA_TEAM_GOODGUYS)
		end
	end
end

function GameMode:SetTimedEvents()
	Timers:CreateTimer(600, function()
		local nTime = math.floor(GameRules:GetDOTATime(false, false) / 60)
        local flBaseIncrease = 0.005
        local flMultiplier = 0.15
        local flFinalMultiplier = (((1 + nTime * flMultiplier) * flBaseIncrease) * nTime) * 100
        GameRules:SendCustomMessage("<font class='UnlockHeroBadgeTier GoldTier'>Neutral Creeps gold bounties are currently increased by</font><font color='tomato'> ".. flFinalMultiplier.."%</font>", 0, 0)

        return 600
	end)

	Timers:CreateTimer(420, function() self:CreateWisdomRune() return 210 end)

	--Timers:CreateTimer(60, function() GameRules:SpawnNeutralCreeps() return 60 end)
end

--------------------------------------------------------------------------------

function GameMode:CheckHeroesPicked()
	Timers:CreateTimer(0.2, function()
		for nPlayerID = 0, ( DOTA_MAX_TEAM_PLAYERS - 1 ) do
	        local hPlayer = PlayerResource:GetPlayer( nPlayerID )
	        if hPlayer and PlayerResource:GetSelectedHeroID(nPlayerID) == 124 then
	        	local ID = PlayerResource:GetSteamAccountID(nPlayerID)
	        	if ID ~= 92162772 and ID ~= 169684412 then
	            	hPlayer:MakeRandomHeroSelection()
	            end
	        end
	    end

	    if GameMode.InPickPhase == true then
	    	return 0.5
	    end
	end)
end

--------------------------------------------------------------------------------

function GameMode:FixShrines()
	if not GameMode.hShrines then GameMode.hShrines = {} end
	local hBuildings = FindUnitsInRadius(DOTA_TEAM_GOODGUYS, Entities:FindByName(nil, "dota_defenders_fort"):GetOrigin(), nil, 5000, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_BUILDING, DOTA_UNIT_TARGET_FLAG_INVULNERABLE, 0, false)
	for _, hBuilding in pairs(hBuildings) do
		if hBuilding:HasAbility("filler_ability") then
			local vPosition = hBuilding:GetAbsOrigin()
			UTIL_Remove(hBuilding)
			local hNewShrine = CreateUnitByName("npc_dota_goodguys_healers", vPosition, false, nil, nil, DOTA_TEAM_GOODGUYS)
			if hNewShrine:HasAbility("backdoor_protection_in_base") then hNewShrine:RemoveAbility("backdoor_protection_in_base") end
			local hSanctuary = hNewShrine:FindAbilityByName("filler_ability")
			if hSanctuary then hNewShrine:RemoveAbilityByHandle(hSanctuary) end
			hSanctuary = hNewShrine:AddAbility("filler_ability")
			hSanctuary:SetLevel(1)
			hSanctuary:StartCooldown(hSanctuary:GetCooldown(1)+PRE_GAME_TIME)
			hNewShrine:SetInvulnCount(1)
			table.insert(GameMode.hShrines, hNewShrine:entindex())
		end
	end
	GameMode.VulnerableShrines = false
end

--------------------------------------------------------------------------------

function GameMode:MakeShrinesVulnerable()
	for _, nShrineIndex in pairs(GameMode.hShrines) do
		EntIndexToHScript(nShrineIndex):SetInvulnCount(0)
	end
end

--------------------------------------------------------------------------------

function GameMode:OnNPCSpawned(keys)
	local npc = EntIndexToHScript(keys.entindex)
	local name = npc:GetUnitName()

	if GameRules.GameIsFinished == true and not npc:IsHero() then
		npc:RemoveSelf()
		return
	end

	-- This internal handling is used to set up main barebones functions
	GameMode:_OnNPCSpawned(keys)

	-----------------------------------------------------------------

	if npc:IsIllusion() or npc:IsTempestDouble() then
		GameMode:CopyStatsFromOwner(npc)
	elseif name == "npc_dota_hero_meepo" then
		Timers:CreateTimer(FrameTime(), function()
			if npc:IsClone() then
				local hAbility = npc:GetCloneSource():FindAbilityByName("meepo_boots_handler")
				if hAbility then hAbility:OnInventoryContentsChanged() end
			end
		end)
	end
end

--------------------------------------------------------------------------------

function GameMode:CopyStatsFromOwner(hUnit)
	local hOwner = PlayerResource:GetSelectedHeroEntity(hUnit:GetPlayerOwnerID())

	if not hOwner then return end

	if hOwner:HasModifier("modifier_agi_tome") then
		hUnit:AddNewModifier(hOwner, nil, "modifier_agi_tome", {duration = -1})
	end
	if hOwner:HasModifier("modifier_int_tome") then
		hUnit:AddNewModifier(hOwner, nil, "modifier_int_tome", {duration = -1})
	end
	if hOwner:HasModifier("modifier_str_tome") then
		hUnit:AddNewModifier(hOwner, nil, "modifier_str_tome", {duration = -1})
	end
	if hOwner:HasModifier("modifier_item_tome_of_speed") then
		hUnit:AddNewModifier(hOwner, nil, "modifier_item_tome_of_speed", {duration = -1})
	end
	if hOwner:HasModifier("modifier_item_horde_moon_shard_permanent") then
		hUnit:AddNewModifier(hOwner, nil, "modifier_item_horde_moon_shard_permanent", {duration = -1})
	end
end

--------------------------------------------------------------------------------

function GameMode:OnItemPickedUp(keys)
	--PrintTable(keys)
	local heroEntity = PlayerResource:GetSelectedHeroEntity(keys.PlayerID)
	local itemEntity = EntIndexToHScript(keys.ItemEntityIndex)
	local player = PlayerResource:GetPlayer(keys.PlayerID)
	local itemname = keys.itemname

	if itemname == "item_upgrade_orb" or itemname == "item_arcane_matter" then 
		itemEntity:SetStacksWithOtherOwners(true)
		itemEntity:SetPurchaser(heroEntity)
		-----------------------------------------
		AntiGrief:CheckItemHogging(itemEntity, keys.PlayerID)
		AntiGrief:SetAntiItemHogging(itemEntity)
	elseif itemname == "item_aegis" then
		heroEntity:RemoveItem(itemEntity)
		heroEntity:AddItemByName("item_horde_aegis")
	end

	if itemEntity:IsActiveNeutral() then
		itemEntity:SetPurchaser(heroEntity)
	end
end

--------------------------------------------------------------------------------

function GameMode:OnPlayerLearnedAbility( keys)
	--DebugPrint('[BAREBONES] OnPlayerLearnedAbility')
	--DebugPrintTable(keys)

	local player = EntIndexToHScript(keys.player)
	local hHero = PlayerResource:GetSelectedHeroEntity(keys.PlayerID)
	local heroname = hHero:GetName()
	local abilityname = keys.abilityname

	if string.find(abilityname, "special_bonus") then
		CustomNetTables:SetTableValue("talents", heroname.."_"..abilityname, {value = hHero:FindAbilityByName(abilityname):GetSpecialValueFor("value")})
	end
end

--------------------------------------------------------------------------------

function GameMode:OnEntityKilled( keys )
	local hDeadUnit = nil
	local hKiller = nil

	if keys.entindex_killed ~= nil then
		hDeadUnit = EntIndexToHScript( keys.entindex_killed )
	end

	if keys.entindex_attacker ~= nil then
		hKiller = EntIndexToHScript( keys.entindex_attacker )
	end

	if GameMode.VulnerableShrines ~= true and hDeadUnit and not hDeadUnit:IsNull() and hDeadUnit.IsTower and hDeadUnit:IsTower() and hDeadUnit.GetUnitName and string.find(hDeadUnit:GetUnitName(), "dota_goodguys_tower3") and hDeadUnit:GetTeamNumber() == DOTA_TEAM_GOODGUYS then
		GameMode.VulnerableShrines = true
		GameMode:MakeShrinesVulnerable()
		return
	end

	if hDeadUnit and not hDeadUnit:IsNull() and hDeadUnit.GetTeamNumber and hDeadUnit:GetTeamNumber() ~= DOTA_TEAM_GOODGUYS then
		GameMode:GrantSharedKillReward(hDeadUnit, hKiller)

		if hDeadUnit.IsNeutralUnitType and hDeadUnit:IsNeutralUnitType() then
			GameMode:GrantIncreasedNeutralReward(hDeadUnit, hKiller)
		end
	else
		--GameMode:FixDeathScrolls(hDeadUnit)
		GameMode:FixRespawnTime(hDeadUnit)
	end

	if hDeadUnit:IsHordeBoss() and not GameRules.EndlessHasStarted and not hDeadUnit:HasModifier("modifier_darkseer_wallofreplica_illusion") and not hDeadUnit:IsIllusion() then
		if RollPercentage(TOME_OF_SPEED_DROP_CHANCES[GetGameDifficulty()]) then
			local vLocation = hDeadUnit:GetAbsOrigin()
			local hSpeedTome = CreateItem("item_tome_of_speed", nil, nil)
			hSpeedTome:SetPurchaseTime(0)
			hSpeedTome:SetStacksWithOtherOwners(true)
			hSpeedTome:SetSellable(false)

			local hDroppedItem = CreateItemOnPositionForLaunch(vLocation, hSpeedTome)
			hSpeedTome:LaunchLoot(false, 350, 1, GameMode:GetRewardSpawnPos(vLocation), nil)

			EmitSoundOn("Horde.TreasureItemDrop", hDeadUnit)
		end
	end

	if hDeadUnit.bHordeUnit then
		Timers:CreateTimer(15, function()
			if hDeadUnit and not hDeadUnit:IsNull() and not hDeadUnit:IsAlive() then
				UTIL_Remove(hDeadUnit)
			end
		end)
	end
end

function GameMode:GetRewardSpawnPos(vLocation)
	local vPos = vLocation + RandomVector(200)

	local nAttempts = 0
	while ( ( not GridNav:CanFindPath( vLocation, vPos ) ) and ( nAttempts < 5 ) ) do
		vPos = vLocation + RandomVector( 200 )
		nAttempts = nAttempts + 1

		if nAttempts >= 5 then
			vPos = vLocation
		end
	end

	return vPos
end

--------------------------------------------------------------------------------

function GameMode:GrantIncreasedNeutralReward(hDeadUnit, hKiller)
	if not hKiller or hKiller:IsNull() or not hKiller.GetPlayerOwner then
		return 0
	end

	if hKiller:IsRealHero() then
		local nTime = math.floor(GameRules:GetDOTATime(false, false) / 60)
		local flBaseIncrease = 0.005
		local flMultiplier = 0.15
		local flFinalMultiplier = (((1 + nTime * flMultiplier) * flBaseIncrease) * nTime)
		local nGold = math.floor(hDeadUnit:GetGoldBounty() * flFinalMultiplier)
		local nDigits = #tostring(nGold) + 1

		if nGold < 2 then
			return 0
		end

		hKiller:ModifyGold(nGold, true, DOTA_ModifyGold_CreepKill)

		local nGoldFX = ParticleManager:CreateParticleForPlayer("particles/msg_fx/msg_goldbounty.vpcf", PATTACH_OVERHEAD_FOLLOW, hDeadUnit, hKiller:GetPlayerOwner())
		ParticleManager:SetParticleControl(nGoldFX, 0, hDeadUnit:GetAbsOrigin())
		ParticleManager:SetParticleControl(nGoldFX, 1, Vector(0, nGold, 0))
		ParticleManager:SetParticleControl(nGoldFX, 2, Vector(2.0, nDigits, 0))
		ParticleManager:SetParticleControl(nGoldFX, 3, Vector(255, 200, 33))
		ParticleManager:ReleaseParticleIndex(nGoldFX)
	end
end

--------------------------------------------------------------------------------

function GameMode:GrantSharedKillReward(hDeadUnit, hKiller)
	if not hDeadUnit or not hKiller or hDeadUnit:IsNull() or hKiller:IsNull() or not hDeadUnit.GetTeamNumber or not hKiller.GetPlayerOwnerID then
		return 0
	end

	local nCount = 0
	local vReduction = {
		[1] = 1.00, --0%
		[2] = 1.00, --0%
		[3] = 0.70, --30%
		[4] = 0.40, --60%
		[5] = 0.10, --90%
	}
	-- Search area is 1300
	local hNearbyHeroes = FindUnitsInRadius( hDeadUnit:GetTeamNumber(), hDeadUnit:GetAbsOrigin(), hDeadUnit, 1300, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_OUT_OF_WORLD + DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES + DOTA_UNIT_TARGET_FLAG_INVULNERABLE, 0, false )
	for _, hHero in pairs(hNearbyHeroes) do
		if hHero:IsRealHero() and not hHero:IsTempestDouble() and not hHero:IsMonkeyClone() and not hHero:IsClone() and not hHero:HasModifier("modifier_donator_pet") then
			nCount = nCount + 1
		end
	end

	if nCount > 0 then
		local nMultiplier = 1.0

		if math.floor(GameRules:GetDOTATime(false, false)/60) < 20 then
			nMultiplier = vReduction[nCount] or 0.6
		end

		local nXpBounty = hDeadUnit:GetDeathXP()
		local nPlayerMult = (nCount - 1) / nCount
		local nExperience = math.floor((nXpBounty * nMultiplier) - ((1 - nPlayerMult) * nXpBounty)) 
		local nGold = math.floor((hDeadUnit:GetGoldBounty() * 0.5) * nMultiplier)

		-- Bonus neutrais: XP x1.4 e gold x1.2 (somado ao global via filtros)
		if hDeadUnit.IsNeutralUnitType and hDeadUnit:IsNeutralUnitType() then
			if nExperience > 0 then nExperience = math.floor(nExperience * 1.4) end
			if nGold > 0 then nGold = math.floor(nGold * 1.2) end
		end


		-- Bonus extra de gold do killer em neutrais (20% do bounty)
		if hDeadUnit.IsNeutralUnitType and hDeadUnit:IsNeutralUnitType() and hKiller:IsRealHero() then
			local nKillerBonus = math.floor(hDeadUnit:GetGoldBounty() * 0.2)
			if nKillerBonus > 0 then hKiller:ModifyGold(nKillerBonus, true, DOTA_ModifyGold_CreepKill) end
		end

		local nDigits = #tostring(nGold) + 1
		local vHeroesGranted = {}

		for _, hHero in pairs (hNearbyHeroes) do
			if hHero:IsRealHero() and not hHero:IsTempestDouble() and not hHero:IsMonkeyClone() and not hHero:HasModifier("modifier_donator_pet") and vHeroesGranted[hHero:GetPlayerOwnerID()] == nil then
				vHeroesGranted[hHero:GetPlayerOwnerID()] = 1

				if nExperience > 0 then
					hHero:AddExperience(nExperience, DOTA_ModifyXP_CreepKill, false, true)
				end

				if nGold > 0 and hHero ~= hKiller and hHero:GetPlayerOwnerID() ~= hKiller:GetPlayerOwnerID() and not hHero:IsClone() then
					local particle = ParticleManager:CreateParticleForPlayer("particles/msg_fx/msg_goldbounty.vpcf", PATTACH_OVERHEAD_FOLLOW, hDeadUnit, hHero:GetPlayerOwner())
					ParticleManager:SetParticleControl(particle, 0, hDeadUnit:GetAbsOrigin())
					ParticleManager:SetParticleControl(particle, 1, Vector(0, nGold, 0))
					ParticleManager:SetParticleControl(particle, 2, Vector(2.0, nDigits, 0))
					ParticleManager:SetParticleControl(particle, 3, Vector(255, 200, 33))
					ParticleManager:ReleaseParticleIndex(particle)
					hHero:ModifyGold(nGold, true, DOTA_ModifyGold_CreepKill)
				end
			end
		end
	end
end

--------------------------------------------------------------------------------

function GameMode:FixDeathScrolls(hHero)
	if not hHero or hHero:IsNull() or not hHero.IsRealHero then
		return 0
	end

	if hHero:IsRealHero() and not hHero:IsClone() and not hHero:IsTempestDouble() and not hHero:IsMonkeyClone() then
		local hVanillaScroll = hHero:FindItemInInventory("item_tpscroll")
		if hVanillaScroll then
			hVanillaScroll:Destroy()
			hHero:AddItem(CreateItem("item_horde_tpscroll", hHero, hHero))
		end
	end
end

--------------------------------------------------------------------------------

function GameMode:FixRespawnTime(hHero)
	if not hHero or hHero:IsNull() or not hHero.IsRealHero then
		return 0
	end

	if (hHero:IsRealHero() or hHero:IsClone()) and not hHero:IsReincarnating() then
		if hHero:IsClone() then
			if not hHero:GetCloneSource():IsReincarnating() then
				local hHeroes = FindUnitsInRadius(hHero:GetTeamNumber(), hHero:GetAbsOrigin(), nil, -1, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NOT_ILLUSIONS + DOTA_UNIT_TARGET_FLAG_INVULNERABLE + DOTA_UNIT_TARGET_FLAG_DEAD + DOTA_UNIT_TARGET_FLAG_OUT_OF_WORLD, 0, false)
				for _, hHero in pairs(hHeroes) do
					if hHero:GetName() == "npc_dota_hero_meepo" then
						local nRespawnTime = math.min(30, math.max(5, hHero:GetLevel()))
						hHero:SetTimeUntilRespawn(nRespawnTime)
					end
				end
			end
		else
			local nRespawnTime = math.min(30, math.max(5, hHero:GetLevel()))

			if hHero:HasAbility("undead_bandit_profaned_flame") then
				hHero:SetTimeUntilRespawn(nRespawnTime * hHero:FindAbilityByName("undead_bandit_profaned_flame"):GetFlameRespawnTimePercent())
			else
				hHero:SetTimeUntilRespawn(nRespawnTime)
			end
		end
	end
end

--------------------------------------------------------------------------------

-- This function is called once when the player fully connects and becomes "Ready" during Loading
function GameMode:OnConnectFull(keys)
	GameMode:_OnConnectFull(keys)
	
	local nID = keys.PlayerID
	VoteKick.vPlayersServerID[nID] = keys.userid

	if VoteKick:ShouldKick(nID) then
		DisconnectClient(nID, true)
		GameRules:SendCustomMessage("#dota_player_kicked", nID, 0)
	end
end

--------------------------------------------------------------------------------

-- This function is called whenever a setting vote is made
function GameMode:OnSettingVote(keys)
	local pid 	= keys.PlayerID
	local mode 	= GameMode

	if not mode.VoteTable[keys.category] then mode.VoteTable[keys.category] = {} end
	mode.VoteTable[keys.category][pid] = keys.vote

	GameMode:ProcessVotes()
end