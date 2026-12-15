sBossList = {
    ["npc_dota_creature_beast"] = true,
    ["npc_dota_creature_king_golem"] = true,
    ["npc_dota_creature_king_zombie"] = true,
    ["npc_dota_creature_king_spider"] = true,
    ["npc_dota_creature_roshan_boss"] = true,
    ["npc_dota_creature_big_nyx"] = true,
    ["npc_dota_creature_big_bear"] = true,
    ["npc_dota_creature_big_satyr"] = true,
    ["npc_dota_creature_ogre_boss"] = true,
    ["npc_dota_creature_stump"] = true,
    ["npc_dota_creature_king_treant"] = true,
    ["npc_dota_creature_great_hound"] = true,
    ["npc_dota_creature_disco_pony"] = true,
    ["npc_dota_creature_tiny_boss"] = true,
    ["npc_dota_creature_big_ghost"] = true,
    ["npc_dota_centaur_boss"] = true,
    ["npc_dota_creature_troll_warlord_boss"] = true,
    ["npc_dota_creature_fuck_you"] = true,
    ["npc_dota_creature_primordial_lifeform"] = true,
    ["npc_dota_creature_map_boss"] = true,
    ["npc_dota_creature_map_boss_2"] = true,
    ["npc_dota_creature_map_boss_legion"] = true
}

sModifierList = {
    "creature_darkness_datadriven",
    "creature_blight_datadriven",
    "creature_frenzy_datadriven",
    "creature_apathy_datadriven",
    "creature_stupor_datadriven",
    "creature_corruption_datadriven",
    "creature_cold_heart",
    "creature_mortal_strike",
    "creature_bete_noire_datadriven"
}

if Spawner == nil then
    print ( '[Spawner] creating Spawner' )
    Spawner = {}
    Spawner.__index = Spawner

    bottomFriends = {}
    for i=1, 30 do
        bottomFriends[i] = nil
    end

    topFriends = {}
    for i=1, 30 do
        topFriends[i] = nil
    end

    midFriends = {}
    for i=1, 30 do
        midFriends[i] = nil
    end
end

function Spawner:new( o )
    o = o or {}
    setmetatable( o, Spawner )

    return o
end

function Spawner:UnitParams(hUnit, keys, playerCount, difficulty, waypoint)    
    hUnit:AddNewModifier(hUnit, nil, "modifier_give_vision", {duration = 0.5})

    if hUnit:GetUnitName() == "npc_dota_creature_gnoll_assassin" then
        
        local hWearable = Entities:CreateByClassname( "wearable_item" )
        if hWearable ~= nil then
            hWearable:SetModel( "models/creeps/neutral_creeps/n_creep_gnoll/n_creep_gnoll_spear.vmdl" )
            hWearable:SetTeam( hUnit:GetTeamNumber() )
            hWearable:SetOwner( hUnit )
            hWearable:FollowEntity( hUnit, true )
        end

    elseif hUnit:GetUnitName() == "npc_dota_fire_dragon" then
        hUnit:SetMaterialGroup("1")

    elseif hUnit:GetUnitName() == "npc_dota_ice_dragon" then
        hUnit:SetMaterialGroup("2")

    elseif hUnit:GetUnitName() == "npc_dota_creature_ancient_apparition" then
        hUnit:AddNewModifier(hUnit, nil, "modifier_kill", {duration = 300})
    end

    hUnit.Target = keys.waypoint
    -- Both health and damage is scaled down when there are less than 3 players!
    if playerCount < 3 and (hUnit:GetUnitName() ~= "npc_dota_creature_map_boss_2" and hUnit:GetUnitName() ~= "npc_dota_creature_map_boss_legion") then
        -- Creep health can be set at 70%/85%/100%    (previously 60%/80%/100%)
        -- Creep damage can be set at 80%/90%/100%  
        hUnit:SetBaseMaxHealth(hUnit:GetBaseMaxHealth() * (0.70 + 0.15 * (playerCount - 1)))
        hUnit:SetBaseDamageMin(hUnit:GetBaseDamageMin() * (0.6 + 0.2 * (playerCount - 1)))
        hUnit:SetBaseDamageMax(hUnit:GetBaseDamageMax() * (0.6 + 0.2 * (playerCount - 1)))
    -- More than 3 players are in-game! Scaling health up.
    elseif playerCount > 3  and (hUnit:GetUnitName() ~= "npc_dota_creature_map_boss_2" and hUnit:GetUnitName() ~= "npc_dota_creature_map_boss_legion") then
        -- Creep health can be set at 112.5%/125%     (previously 110%/120%)
        hUnit:SetBaseMaxHealth(hUnit:GetBaseMaxHealth() * (1 + 0.125 * (playerCount - 3)))
    end

    -- Creep Hero spawning rules (So mostly bosses/mini bosses -- 
    if hUnit:IsConsideredHero() then
        -- Creep Heros health will change depending on difficulty, can be set at 100%/120%/140%/160%
        hUnit:SetBaseMaxHealth(hUnit:GetBaseMaxHealth() * (1 + 0.2 * difficulty))
        -- Adding modifiers for Hard/Ultra
        -- Hard, one modifier
        if difficulty > 1 then
            if GameRules.EndlessHasStarted then
                local scaling_chance = 9 + 3 * (difficulty - 1)
                local result = RollPseudoRandom(scaling_chance, self)
                if result then
                    local chance = RandomInt(1,9)
                    hUnit:AddAbility(sModifierList[chance])
                    local uAbility = hUnit:FindAbilityByName(sModifierList[chance])
                    if uAbility ~= nil then
                        uAbility:SetLevel(1)
                    end
                end
            else
                if sBossList[hUnit:GetUnitName()] then
                    local aIndex = math.random(9)
                    hUnit:AddAbility(sModifierList[aIndex])
                    local bAbility = hUnit:FindAbilityByName(sModifierList[aIndex])
                    if bAbility ~= nil then
                        bAbility:SetLevel(1)
                    end
                    -- Ultra, extra second modifier
                    if difficulty > 2 and hUnit:GetUnitName() ~= "npc_dota_creature_map_boss_legion" and hUnit:GetUnitName() ~= "npc_dota_creature_map_boss_2" then
                        local bIndex = math.random(9)
                        while bIndex == aIndex do
                            bIndex = math.random(9)
                        end
                        hUnit:AddAbility(sModifierList[bIndex])
                        local bAbility2 = hUnit:FindAbilityByName(sModifierList[bIndex])
                        if bAbility2 ~= nil then
                            bAbility2:SetLevel(1)
                        end
                    end
                end
            end
        -- Reducing Damage to 80% if on Easy
        elseif difficulty == 0 then
            hUnit:SetBaseDamageMin(hUnit:GetBaseDamageMin() * 0.8)
            hUnit:SetBaseDamageMax(hUnit:GetBaseDamageMax() * 0.8)
        end
        -- Regular Creep spawning rules --
        -- On Medium/Hard/Ultra creeps get special modifiers ----- easy too now
    elseif difficulty >= 0 then
        -- Higher difficulty == Higher chance to get a modifier. Can be 9%/12%/15%
        local scaling_chance = 9 + 3 * (difficulty - 1)
        --print("got chance of " .. scaling_chance)
        local result = RollPseudoRandom(scaling_chance, self)
        --print("got result: ")
        if result then
            --print("true")
            -- Units with said modifiers are worth more gold & experience
            hUnit:SetMaximumGoldBounty(hUnit:GetMaximumGoldBounty() * 2)
            hUnit:SetMinimumGoldBounty(hUnit:GetMinimumGoldBounty() * 2)
            hUnit:SetDeathXP(hUnit:GetDeathXP() * 2)
            -- Randoming a modifier
            local chance = RandomInt(1,9)
            --print("rolled chance "..chance)
            hUnit:AddAbility(sModifierList[chance])
            --print("added ability " .. sModifierList[chance])
            local uAbility = hUnit:FindAbilityByName(sModifierList[chance])
            if uAbility ~= nil then
                uAbility:SetLevel(1)
            end
        end
    end
    -- in case AI fails 
    hUnit:SetInitialGoalEntity(waypoint)
    if hUnit:HasModifier("modifier_give_vision") then hUnit:RemoveModifierByName("modifier_give_vision") end
end

function Spawner:Spawn(keys)
    if GameRules.GameIsFinished == true then 
        return
    end

    local point = Entities:FindByName(nil, keys.source)
    if point == nil then
        print("Spawner could not find source: " .. keys.source)
        return
    end
    point = point:GetAbsOrigin()

    local waypoint = Entities:FindByName(nil, keys.waypoint)
    if waypoint == nil then
        print("Spawner could not find target: " .. keys.waypoint)
        return
    end
    --waypoint = waypoint:GetAbsOrigin()

    if keys.unit == nil then
        print("Spawner missing unit")
        return
    end

    local order = keys.order
    if order == nil then
        order = DOTA_UNIT_ORDER_ATTACK_MOVE
    end
    local max = keys.max
    local min = keys.min
    local difficulty = 0
    if keys.max == nil then
        max = 1
    end
    local units_to_spawn
    if min == nil then
        units_to_spawn = max
    else
        units_to_spawn = RandomInt(min, max)
    end
    if keys.difficulty ~= nil then
        difficulty = keys.difficulty
    end

    local playerCount = 2
    if keys.players ~= nil then
        playerCount = keys.players
    end

    for i=1,units_to_spawn do
        CreateUnitByNameAsync(keys.unit, point, true, nil, nil, DOTA_TEAM_BADGUYS, function(hUnit) Spawner:UnitParams(hUnit, keys, playerCount, difficulty, waypoint) end)
    end
end

function Spawner:SpawnTimer(keys)
    local start = keys.start

    if start == nil then
        start = 0
    end

    local finish = keys.finish
    local interval = keys.interval

    local spawn = keys.spawn

    Timers:CreateTimer(start, function()
        if type(spawn) == "function" then
            spawn()
        else
            Spawner:Spawn(spawn)
        end

        local nCurrentTime = GameRules:GetDOTATime(false, false)
        local nNextSpawnTime = nCurrentTime + interval + 45

        if finish ~= nil and (nCurrentTime >= finish or nNextSpawnTime > finish) then
            return nil
        end
        
        return interval
    end)
end

function Spawner:SpawnFriend(keys)
    local pointEntity = keys.point
    local waypointEntity = keys.waypoint
    local lane = keys.lane
    local unit = keys.unit
    local max_spawn = keys.max_spawn

    local meleeLevel = _G.GameMode.BarracksMidMeleeLvl
    local rangedLevel = _G.GameMode.BarracksMidRangedLvl
    local unitArray = midFriends

    if lane == "top" then
        meleeLevel = _G.GameMode.BarracksTopMeleeLvl
        rangedLevel = _G.GameMode.BarracksTopRangedLvl
        unitArray = topFriends
    elseif lane == "bot" then
        meleeLevel = _G.GameMode.BarracksBotMeleeLvl
        rangedLevel = _G.GameMode.BarracksBotRangedLvl
        unitArray = bottomFriends
    end

    local point = Entities:FindByName(nil, pointEntity):GetAbsOrigin()
    local waypoint = Entities:FindByName(nil, waypointEntity):GetAbsOrigin() 
    local spawned_units = 0
    local extra_spawn = 0

    local unit_level = rangedLevel
    max_spawn = max_spawn + meleeLevel    
    local spawn_per_wave = 4 + meleeLevel
    for i=1, max_spawn do
        if spawned_units >= spawn_per_wave then break end
        if unitArray[i] ~= nil then
            if unitArray[i]:IsNull() == true then
                unitArray[i] = nil
            end
        end
        if unitArray[i] == nil then
            unitArray[i] = CreateUnitByName(unit, point, true, nil, nil, DOTA_TEAM_GOODGUYS)
            if unit_level > 0 then
                unitArray[i]:AddAbility("creep_enhancer")
                local stat = unitArray[i]:FindAbilityByName("creep_enhancer")
                stat:SetLevel(unit_level)
            end
            unitArray[i].targetWaypoint = waypointEntity
            ExecuteOrderFromTable({ 
                UnitIndex = unitArray[i]:GetEntityIndex(),
                OrderType = DOTA_UNIT_ORDER_ATTACK_MOVE,
                Position = waypoint, 
                Queue = true
            })
            spawned_units = spawned_units + 1
        end
    end
    -- [barracas v1] creep especial (20%)
    if meleeLevel > 0 and RandomInt(1,100) <= 20 then
        local hChief = CreateUnitByName(unit, point, true, nil, nil, DOTA_TEAM_GOODGUYS)
        if hChief then
            pcall(function()
                hChief:SetModelScale(hChief:GetModelScale() * 1.3, 0)
                local nm = math.floor(hChief:GetMaxHealth() * 3)
                hChief:SetBaseMaxHealth(nm); hChief:SetMaxHealth(nm); hChief:SetHealth(nm)
                hChief:SetBaseDamageMin(math.floor(hChief:GetBaseDamageMin()*2))
                hChief:SetBaseDamageMax(math.floor(hChief:GetBaseDamageMax()*2))
            end)
            hChief:AddAbility("aura_chief_warrior")
            local a = hChief:FindAbilityByName("aura_chief_warrior"); if a then a:SetLevel(1) end
            hChief.targetWaypoint = waypointEntity
            ExecuteOrderFromTable({UnitIndex=hChief:GetEntityIndex(), OrderType=DOTA_UNIT_ORDER_ATTACK_MOVE, Position=waypoint, Queue=true})
        end
    end
    if rangedLevel > 0 and GameRules:GetDOTATime(false,false) > 420 and RandomInt(1,100) <= 20 then
        local hMage = CreateUnitByName(unit, point, true, nil, nil, DOTA_TEAM_GOODGUYS)
        if hMage then
            pcall(function()
                local nm = math.floor(hMage:GetMaxHealth() * 2)
                hMage:SetBaseMaxHealth(nm); hMage:SetMaxHealth(nm); hMage:SetHealth(nm)
            end)
            hMage:AddAbility("aura_mage_creep")
            local a = hMage:FindAbilityByName("aura_mage_creep"); if a then a:SetLevel(1) end
            hMage.targetWaypoint = waypointEntity
            ExecuteOrderFromTable({UnitIndex=hMage:GetEntityIndex(), OrderType=DOTA_UNIT_ORDER_ATTACK_MOVE, Position=waypoint, Queue=true})
        end
    end
    Spawner:CheckLycanFriends(keys)
end

if not lycanFriends then lycanFriends = {} end
function Spawner:CheckLycanFriends(keys)
     for playerID = 0, DOTA_MAX_TEAM_PLAYERS - 1 do
        if PlayerResource:IsValidPlayerID(playerID) then
            local hero = PlayerResource:GetSelectedHeroEntity(playerID)
            if hero and IsValidEntity(hero) and hero:GetName() == "npc_dota_hero_lycan" and hero:HasShard() then
                Spawner:SpawnLycanFriends(keys, hero)
                --break
            end
        end
    end
end

function Spawner:SpawnLycanFriends(keys, hLycan)
    local hAbility = hLycan:FindAbilityByName("lycan_summon_wolves")

    if not hAbility or hAbility:GetLevel() < 1 then
        return 0
    end

    local pointEntity = keys.point
    local waypointEntity = keys.waypoint
    local lane = keys.lane
    local unit = "npc_dota_lycan_wolf_lane" .. math.max(3, (hAbility:GetLevel() + 1))

    local rangedLevel = _G.GameMode.BarracksMidRangedLvl

    if lane == "top" then
        rangedLevel = _G.GameMode.BarracksTopRangedLvl
    elseif lane == "bot" then
        rangedLevel = _G.GameMode.BarracksBotRangedLvl
    end

    if lycanFriends[lane] ~= nil and lycanFriends[lane]:IsNull() then
        lycanFriends[lane] = nil
    end

    local unit_level = rangedLevel
    local point = Entities:FindByName(nil, pointEntity):GetAbsOrigin()
    local waypoint = Entities:FindByName(nil, waypointEntity):GetAbsOrigin() 

    if lycanFriends[lane] == nil then
        lycanFriends[lane] = CreateUnitByName(unit, point, true, hLycan, hLycan, DOTA_TEAM_GOODGUYS)
        if unit_level > 0 then
            lycanFriends[lane]:AddAbility("creep_enhancer")
            local stat = lycanFriends[lane]:FindAbilityByName("creep_enhancer")
            stat:SetLevel(unit_level)
        end

        lycanFriends[lane].targetWaypoint = waypointEntity
        ExecuteOrderFromTable({ 
            UnitIndex = lycanFriends[lane]:GetEntityIndex(),
            OrderType = DOTA_UNIT_ORDER_ATTACK_MOVE,
            Position = waypoint, 
            Queue = true
        })
    end
end