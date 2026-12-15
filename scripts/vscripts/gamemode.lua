BAREBONES_DEBUG_SPEW = FALSE

------------------------------------------------------------------------------------------

if GameMode == nil then
    DebugPrint( '[BAREBONES] creating barebones game mode' )
    _G.GameMode = class({})
end

------------------------------------------------------------------------------------------

require('load_modules')

------------------------------------------------------------------------------------------

function GameMode:InitGameMode()
    GameMode = self
    ListenToGameEvent('game_rules_state_change', Dynamic_Wrap(GameMode, 'OnGameRulesStateChange'), self)
    GameRules:SetStrategyTime(10)
    GameRules:SetSafeToLeave(true)
    GameRules:SetGoldPerTick(GOLD_PER_TICK)
    GameRules:SetPreGameTime(PRE_GAME_TIME)
    GameRules:SetUseUniversalShopMode(true)
    GameRules:SetCustomGameSetupTimeout(15.0)
    GameRules:SetGoldTickTime(GOLD_TICK_TIME)
    GameRules:SetPostGameTime(POST_GAME_TIME)
    GameRules:SetRuneSpawnTime(RUNE_SPAWN_TIME)
    GameRules:SetTreeRegrowTime(TREE_REGROW_TIME)
    GameRules:SetCustomGameSetupRemainingTime(15)
    GameRules:EnableCustomGameSetupAutoLaunch(true)
    GameRules:SetCustomGameSetupAutoLaunchDelay(15)
    GameRules:SetFirstBloodActive(ENABLE_FIRST_BLOOD)
    GameRules:SetHeroSelectionTime(HERO_SELECTION_TIME)
    GameRules:SetHeroMinimapIconScale(MINIMAP_ICON_SIZE)
    GameRules:SetHeroRespawnEnabled(ENABLE_HERO_RESPAWN)
    GameRules:SetHideKillMessageHeaders(HIDE_KILL_BANNERS)
    GameRules:SetUseCustomHeroXPValues(USE_CUSTOM_XP_VALUES)
    GameRules:GetGameModeEntity():SetGiveFreeTPOnDeath(false)
    GameRules:SetRuneMinimapIconScale(MINIMAP_RUNE_ICON_SIZE)
    GameRules:SetCreepMinimapIconScale(MINIMAP_CREEP_ICON_SIZE)
    GameRules:GetGameModeEntity():SetFreeCourierModeEnabled(true)
    GameRules:SetSameHeroSelectionEnabled(ALLOW_SAME_HERO_SELECTION)
    GameRules:GetGameModeEntity():DisableClumpingBehaviorByDefault(true)
    GameRules:SetUseBaseGoldBountyOnHeroes(USE_STANDARD_HERO_GOLD_BOUNTY)    
    GameRules:GetGameModeEntity():SetDefaultStickyItem("item_horde_tpscroll")
    GameRules:GetGameModeEntity():SetTPScrollSlotItemOverride("item_horde_tpscroll")
    GameRules:GetGameModeEntity():SetModifyGoldFilter(Dynamic_Wrap(GameMode, "GoldFilter"), self)
    GameRules:GetGameModeEntity():SetExecuteOrderFilter(Dynamic_Wrap(GameMode, "OrderFilter"), self)
    GameRules:GetGameModeEntity():SetRuneSpawnFilter(Dynamic_Wrap(GameMode, "RuneSpawnFilter"), self)
    --GameRules:GetGameModeEntity():SetDamageFilter(Dynamic_Wrap(DPSTracker, 'DamageFilter'), self)
    GameRules:GetGameModeEntity():SetModifyExperienceFilter(Dynamic_Wrap(GameMode, "ExperienceFilter"), self)
    --GameRules:GetGameModeEntity():SetModifierGainedFilter(Dynamic_Wrap(AntiGrief, "OnModifierGained"), self) 
    GameRules:GetGameModeEntity():SetCustomScanCooldown(GameRules:GetGameModeEntity():GetCustomScanCooldown() / 2)
    -- Neat, right?

    Convars:SetInt('dota_max_physical_items_purchase_limit', 128)
    SendToServerConsole("dota_taunt_base_cooldown 8")
	SendToServerConsole("dota_taunt_second_cooldown 8")
    SendToServerConsole("dota_combine_models 0") --doesnt work on dedicated servers peeposad
    SendToConsole("dota_combine_models 0")
    LimitPathingSearchDepth(0.6)   

    -- This is multiteam configuration stuff
    if USE_AUTOMATIC_PLAYERS_PER_TEAM then
        local num = math.floor(10 / MAX_NUMBER_OF_TEAMS)
        local count = 0
        for team,number in pairs(TEAM_COLORS) do
            if count >= MAX_NUMBER_OF_TEAMS then
                GameRules:SetCustomGameTeamMaxPlayers(team, 0)
            else
                GameRules:SetCustomGameTeamMaxPlayers(team, num)
            end
            count = count + 1
        end
    else
        local count = 0
        for team,number in pairs(CUSTOM_TEAM_PLAYER_COUNT) do
            if count >= MAX_NUMBER_OF_TEAMS then
                GameRules:SetCustomGameTeamMaxPlayers(team, 0)
            else
            GameRules:SetCustomGameTeamMaxPlayers(team, number)
            end
            count = count + 1
        end
    end

    ListenToGameEvent('dota_player_learned_ability', Dynamic_Wrap(GameMode, 'OnPlayerLearnedAbility'), self)
    ListenToGameEvent('entity_killed', Dynamic_Wrap(GameMode, 'OnEntityKilled'), self)
    ListenToGameEvent('player_connect_full', Dynamic_Wrap(GameMode, 'OnConnectFull'), self)
    ListenToGameEvent('dota_item_picked_up', Dynamic_Wrap(GameMode, 'OnItemPickedUp'), self)
    ListenToGameEvent('npc_spawned', Dynamic_Wrap(GameMode, 'OnNPCSpawned'), self)
    ListenToGameEvent("player_chat", Dynamic_Wrap(GameMode, 'OnPlayerChat'), self)
    ListenToGameEvent("player_team", Dynamic_Wrap(GameMode, 'OnPlayerTeamChanged'), self)
    CustomGameEventManager:RegisterListener( "setting_vote",  Dynamic_Wrap(GameMode, "OnSettingVote"))

    local spew = 0
    if BAREBONES_DEBUG_SPEW then
        spew = 1
    end

    -- Change random seed
    local timeTxt = string.gsub(string.gsub(GetSystemTime(), ':', ''), '0','')
    math.randomseed(tonumber(timeTxt))

    -- Initialized tables for tracking state
    self.bSeenWaitForPlayers = false
    self.vUserIds = {}
    self.VoteTable            = {}
end

------------------------------------------------------------------------------------------

function GameMode:OnHeroInGame(hero)
    --DebugPrint("[BAREBONES] Hero spawned in game for first time -- " .. hero:GetUnitName())

    if not hero or hero:IsNull() then
        return 0
    end

    if not hero:HasAbility("horde_high_five") then
        hero:AddAbility("horde_high_five")
    end

    if not hero:HasAbility("horde_spray") then
        hero:AddAbility("horde_spray")
    end

    if not hero:HasAbility("aoe_bonus") then
        hero:AddAbility("aoe_bonus")
    end

    if not hero:HasItemInInventory("item_horde_tpscroll") then
        hero:AddItemByName("item_horde_tpscroll")
        hero:FindItemInInventory("item_horde_tpscroll"):SetCurrentCharges(1)
        hero:FindItemInInventory("item_horde_tpscroll"):SetPurchaseTime(GameRules:GetGameTime()-10)
    end

    if vCustomHeroes[hero:GetUnitName()] then
        Timers:CreateTimer(1, function()
            GameMode:SetupCustomHero(hero)
        end)
    end

    if _G.GameMode.difficulty_name == "Ultra" and not hero:IsTempestDouble() and not hero:IsClone() and not hero:IsMonkeyClone() and not string.find(hero:GetUnitName(), "death_ward") and not string.find(hero:GetUnitName(), "npc_dota_lone_druid_bear") then
        Timers:CreateTimer(0.5, function() hero:AddItemByName("item_horde_aegis") end)
    end
    
    if not hero:HasModifier("modifier_donator_pet") and not string.find(hero:GetUnitName(), "death_ward") and not string.find(hero:GetUnitName(), "npc_dota_lone_druid_bear") then
        hero:AddNewModifier(hero, nil, "modifier_proximity_detection", {duration = -1})
    end
end

------------------------------------------------------------------------------------------

function GameMode:SetupCustomHero(hHero)
    if not hHero or hHero:IsNull() or not hHero.GetPlayerOwnerID then
        return 0
    end

    local nID = hHero:GetPlayerOwnerID()
    local sName = hHero:GetUnitName()
    local vSlots = vCustomHeroes[sName]["slots"]

    CustomGameEventManager:Send_ServerToPlayer(hHero:GetPlayerOwner(), "load_custom_portrait", {econ = vCustomHeroes[sName]["fullset"]})
    
    Timers:CreateTimer(FrameTime(), function()
        CustomGameEventManager:Send_ServerToAllClients("update_cosmetic_hero_image", {playerid = nID, icon = vCustomHeroes[sName]["icon"]})
        return 30
    end)

    if sName == "npc_dota_hero_ceres" then return end

    Battlepass:EquipArmoryItem({id = vCustomHeroes[sName]["fullset"], playerid = nID, rewardname = vCustomHeroes[sName]["fullname"], slots = vSlots, abilityname = "", style = 0, slot = "bundle"})

    if vCustomHeroes[sName]["weapon"] then
        Battlepass:EquipArmoryItem({id = vCustomHeroes[sName]["weapon"], playerid = nID, rewardname = "", slots = vSlots, abilityname = "", style = 0, slot = "weapon"})
    end
end

------------------------------------------------------------------------------------------

function GameMode:CreateWisdomRune()
    local hSpawner = Entities:FindByName(nil, "dota_item_rune_spawner_xp")

    if not hSpawner then return end

    local fDistance = 200.0
	local fMinSeparation = 50.0
	local fRingOffset = fMinSeparation + 20.0
    local vInitialTarget = GetGroundPosition(hSpawner:GetAbsOrigin(), nil) + Vector(0, 0, 64)
	local vTarget = vInitialTarget
	local nRemainingAttempts = 100
	local fAngle = 2 * math.pi
	local fOffset = 0.0
	local bDone = false

	local vecRunes = Entities:FindAllByClassname( "dota_item_rune" )
	while ( not bDone and nRemainingAttempts > 0 ) do
		bDone = true
		-- Too close to other runes?
		for i=1, #vecRunes do
			if ( vecRunes[i]:GetAbsOrigin() - vTarget ):Length() < fMinSeparation then
				bDone = false
				break
			end
		end

		if not bDone then
			fAngle = fAngle + 2 * math.pi / 8
			if fAngle >= 2 * math.pi then
				fOffset = fOffset + fRingOffset
				fAngle = 0
			end
			vTarget = vInitialTarget + fOffset * Vector( math.cos( fAngle ), math.sin( fAngle), 0.0 )
			vTarget.z = GetGroundHeight( vTarget, nil ) + 64
		end
		nRemainingAttempts = nRemainingAttempts - 1
	end

	CreateRune(vTarget, DOTA_RUNE_XP)
end

------------------------------------------------------------------------------------------

function GameMode:RuneSpawnFilter(kv)
    local hSpawner = EntIndexToHScript(kv.spawner_entindex_const)
    if hSpawner and hSpawner:GetName() == "dota_item_rune_spawner_bounty" then
        return false
    end

    local nTries = 0

    if kv.rune_type ~= self.nPreviousRune then
        self.nPreviousRune = kv.rune_type
        return true
    else
        repeat
            kv.rune_type = ALLOWED_RUNES[RandomInt(0, #ALLOWED_RUNES)]
            nTries = nTries + 1
        until kv.rune_type ~= _G.previous_rune or nTries > 20
    end

    self.nPreviousRune = kv.rune_type

    return true
end

------------------------------------------------------------------------------------------

function GameMode:GoldFilter(params)
    if params["reliable"] == 1 or params["reason_const"] == DOTA_ModifyGold_AbilityGold or params["reason_const"] == DOTA_ModifyGold_BountyRune then
        return true
    end

    local flMultiplier = 0.98 * vDifficultyRewardModifier[_G.GameMode.difficulty_name]
    params["gold"] = params["gold"] * flMultiplier

    return true
end

------------------------------------------------------------------------------------------

function GameMode:ExperienceFilter(params)
    local flMultiplier = 0.91 * vDifficultyRewardModifier[_G.GameMode.difficulty_name]
    params["experience"] = params["experience"] * flMultiplier
    
    return true
end

------------------------------------------------------------------------------------------

GameMode.PickupItemOrders = {
    [DOTA_UNIT_ORDER_DROP_ITEM] = true,
    [DOTA_UNIT_ORDER_GIVE_ITEM] = true,
    [DOTA_UNIT_ORDER_PICKUP_ITEM] = true,
    [DOTA_UNIT_ORDER_DISASSEMBLE_ITEM] = true,
    [DOTA_UNIT_ORDER_MOVE_ITEM] = true,
    [DOTA_UNIT_ORDER_PURCHASE_ITEM] = true,
    [DOTA_UNIT_ORDER_SELL_ITEM] = true,
    [DOTA_UNIT_ORDER_EJECT_ITEM_FROM_STASH] = true,
    [DOTA_UNIT_ORDER_SET_ITEM_COMBINE_LOCK] = true,
    [DOTA_UNIT_ORDER_DROP_ITEM_AT_FOUNTAIN] = true,
    [DOTA_UNIT_ORDER_TAKE_ITEM_FROM_NEUTRAL_ITEM_STASH] = true,
}

function GameMode:OrderFilter( filterTable )
    if GameRules.GameIsFinished then return false end
    local units = filterTable["units"]
    local orderType = filterTable["order_type"]
    local ability = filterTable["entindex_ability"]
    local hMainUnit = units["0"] and EntIndexToHScript(units["0"])
    local bIsTeleporting = hMainUnit and hMainUnit:HasModifier("modifier_item_horde_tpscroll_active") or false

    if filterTable.issuer_player_id_const == -1 then
        return true
    end

    VectorTarget:OrderFilter(filterTable)

    ----------------------------------
    if not AntiGrief:OrderFilter(filterTable) then
        return false
    end
    ----------------------------------

    if orderType == DOTA_UNIT_ORDER_GLYPH then
        local ancient = Entities:FindByName(nil, "dota_defenders_fort")
        local friendly_creeps = FindUnitsInRadius(DOTA_TEAM_GOODGUYS, ancient:GetAbsOrigin(), nil, -1, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_CREEP, DOTA_UNIT_TARGET_FLAG_INVULNERABLE + DOTA_UNIT_TARGET_FLAG_OUT_OF_WORLD, 0, false)
        for _, green in pairs(friendly_creeps) do
            if green:GetUnitName() == "npc_dota_creature_friend" then
                green:AddNewModifier(nil, nil, "modifier_fountain_glyph", {duration = 4})
            end
        end
    elseif orderType == DOTA_UNIT_ORDER_PING_ABILITY then
        local hAbility = EntIndexToHScript(ability)
        if hAbility:GetAbilityName() == "item_upgrade_orb" or hAbility:GetAbilityName() == "item_arcane_matter" then
            GameMode:HandleArtifactPing(filterTable)
            return false
        end
    elseif GameMode.PickupItemOrders[orderType] and not bIsTeleporting then
        local target = EntIndexToHScript(filterTable.entindex_target)
        if target and target.HasModifier and (target:HasModifier("modifier_item_summoner_crown_dominated") or target:HasModifier("modifier_death_ward_lua") or target:IsDominated()) then
            return false
        end

        for _, unitIndex in pairs(units) do
            local unit = EntIndexToHScript(unitIndex)
            if unit:HasModifier("modifier_item_summoner_crown_dominated") or unit:HasModifier("modifier_death_ward_lua") or unit:IsDominated() then
                return false
            end
        end
    else
        for _,unitIndex in pairs(units) do
            local unit = EntIndexToHScript(unitIndex)

            ------------------------------------------------------------------------------------
            -- Rubick pepeg players handler
            ------------------------------------------------------------------------------------
            local hAbility = EntIndexToHScript(ability)
            local hTarget = EntIndexToHScript(filterTable["entindex_target"])

            if hAbility and hTarget and hAbility:GetName() == "rubick_spell_steal" and hTarget == hAbility:GetCaster() then
                CustomGameEventManager:Send_ServerToPlayer(PlayerResource:GetPlayer(hTarget:GetPlayerOwnerID()), "send_ability_error", { error = "dota_hud_error_cant_cast_on_self" })
                return false
            end

            ------------------------------------------------------------------------------------
            -- Witch Doctor Death Ward handler
            ------------------------------------------------------------------------------------
            if unit:HasModifier("modifier_death_ward_lua") then 
                if filterTable.order_type ==  DOTA_UNIT_ORDER_ATTACK_TARGET then
                    local death_ward_mod = unit:FindModifierByName("modifier_death_ward_lua")
                    death_ward_mod.attack_target = EntIndexToHScript(filterTable.entindex_target)
                    return true
                else
                    return nil
                end
            end

            if unit:HasModifier("modifier_death_ward_lua_caster") then
                if filterTable.order_type ==  DOTA_UNIT_ORDER_ATTACK_TARGET then
                    local modifier = unit:FindModifierByName("modifier_death_ward_lua_caster")
                    modifier.death_ward_mod.attack_target = EntIndexToHScript(filterTable.entindex_target)
                    return nil
                end
            end

            if unit:HasModifier("modifier_undead_bandit_assault_hunt") then
                if unit:FindModifierByName("modifier_undead_bandit_assault_hunt"):UpdateDirection(filterTable) then
                    return false
                end
            end

            if unit:HasModifier("modifier_item_horde_tpscroll_active") and (unit.TeleportRequiresStop or PlayerResource:GetSelectedHeroEntity(unit:GetPlayerOwnerID()).TeleportRequiresStop)  then
                if not allowed_TP_orders[orderType] then
                    if hAbility and bit.band(hAbility:GetBehaviorInt(), DOTA_ABILITY_BEHAVIOR_IGNORE_CHANNEL) == DOTA_ABILITY_BEHAVIOR_IGNORE_CHANNEL or filterTable.queue == 1 then
                        return true
                    else
                        local newOrder = {
                            UnitIndex = unit:entindex(),
                            OrderType = orderType,
                            TargetIndex = filterTable.entindex_target,
                            AbilityIndex = filterTable.entindex_ability,
                            Position = Vector(filterTable.position_x, filterTable.position_y, filterTable.position_z),
                            Queue = filterTable.queue
                        }
                        unit.lastOrderWhileTP = newOrder

                        if units['1'] then
                            for _, nID in pairs(units) do
                                if nID == unitIndex then
                                    table.remove(units, _)
                                    break
                                end
                            end
                        else
                            return false
                        end
                    end
                else
                    unit.lastOrderWhileTP = nil
                end
            end
        end
    end
    return true
end

------------------------------------------------------------------------------------------

if not GameMode.tPingerLimiter then GameMode.tPingerLimiter = {} end

function GameMode:HandleArtifactPing(params)
    local item = EntIndexToHScript(params.entindex_ability)

    local itemName = "Mysterious Orb"
    if item:GetAbilityName() ~= "item_upgrade_orb" then
        itemName = "Arcane Matter"
    end
    local cItemName = " <font color='" .. itemColor[itemName] .. "'>" .. itemName .. "</font>"

    local pingerID = params.issuer_player_id_const

    if GameMode.tPingerLimiter[pingerID] == nil then
        GameMode.tPingerLimiter[pingerID] = {
            [1] = -1,
            [2] = -1
        }
    elseif GameMode.tPingerLimiter[pingerID][1] + 1 > GameRules:GetGameTime() and GameMode.tPingerLimiter[pingerID][2] + 1 > GameRules:GetGameTime() then
        return
    end

    if GameMode.tPingerLimiter[pingerID][1] == -1  or GameMode.tPingerLimiter[pingerID][1] < GameMode.tPingerLimiter[pingerID][2] then
        GameMode.tPingerLimiter[pingerID][1] = GameRules:GetGameTime() + 1

    else
        GameMode.tPingerLimiter[pingerID][2] = GameRules:GetGameTime() + 1
    end

    local pingerHero = PlayerResource:GetPlayer(pingerID):GetAssignedHero():GetName()

    local ownerID = item:GetOwner():GetPlayerID()
    local ownerHero = npcToHeroName[PlayerResource:GetPlayer(ownerID):GetAssignedHero():GetName()]

    local chat_wheel_icon = "<img class=\"InlineImage ChatWheelIcon\" src=\"file://{images}/control_icons/chat_wheel_icon.png\" />"
    local hero_icon = "<img class=\"InlineImage HeroIcon\" src=\"file://{images}/heroes/" .. pingerHero .. ".png\" />"

    local pingerColor = HeroSlotColor[pingerID]
    local ownerColor = HeroSlotColor[ownerID]
    if GameRules.CurrentPlayerColors and GameRules.CurrentPlayerColors[pingerID] then
        pingerColor = GameRules.CurrentPlayerColors[pingerID] or pingerColor
        ownerColor = GameRules.CurrentPlayerColors[ownerID] or ownerColor
    end

    local cPingerName = "<font color='" .. pingerColor .. "'>" .. hPlayerNames[pingerID] .. "</font> : "
    local cOwnerName = "<font color='" .. ownerColor .. "'>" .. ownerHero .. "</font> "

    if pingerID == ownerID then
        cItemName = cItemName .. "?"
        GameRules:SendCustomMessage(hero_icon .. "[Allies] " .. cPingerName .. "Does anyone want " .. chat_wheel_icon .. cItemName, 0, 13)
    else
        GameRules:SendCustomMessage(hero_icon .. "[Allies] " .. cPingerName .. "I would like Ally " .. cOwnerName .. chat_wheel_icon .. "to give me" .. chat_wheel_icon .. cItemName, 0, 0)
    end

    return false
end