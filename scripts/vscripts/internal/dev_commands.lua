    if DevCommands == nil then DevCommands = class({}) end

function DevCommands:Start()
    ListenToGameEvent("player_chat", Dynamic_Wrap(DevCommands, 'OnPlayerChat'), self)
end

function DevCommands:OnPlayerChat(keys)
    local playerID = keys.playerid
    local text = keys.text
    local steamID = PlayerResource:GetSteamAccountID(playerID)
    --if steamID == 92162772 then
        local hero = PlayerResource:GetPlayer(playerID):GetAssignedHero()
        --------------------------------------------------------------------------------------
        if text == "-position" then
            local position = hero:GetOrigin()
            local text = "position: " .. tostring(position)
            print(tostring(text))
            GameRules:SendCustomMessage(text,0,0)
        --------------------------------------------------------------------------------------
        elseif text == "-time" then
            print("Pure In-Game Time: " .. tostring(math.floor(GameRules:GetGameTime())) .. " seconds.")
            print("Clock Time: " .. tostring(math.floor(GameRules:GetDOTATime(false, false))) .. " seconds.")
            GameRules:SendCustomMessage("Pure In-Game Time: " .. tostring(math.floor(GameRules:GetGameTime())) .. " seconds.", 0, 0)
            GameRules:SendCustomMessage("Clock Time: " .. tostring(math.floor(GameRules:GetDOTATime(false, false))) .. " seconds.", 0, 0)
            --------------------------------------------------------------------------------------
        elseif text == "-ranged" then
            for i = 0, 33 do
                hero:HeroLevelUp(false)
            end
            hero:ModifyGold(99999, true, DOTA_ModifyGold_Unspecified)
            hero:AddItemByName("item_boots_of_travel_3")
            hero:AddItemByName("item_hallowed_durandal")
            hero:AddItemByName("item_horde_lance_6")
            hero:AddItemByName("item_hallowed_durandal")
            hero:AddItemByName("item_exalted_mjollnir")
            hero:AddItemByName("item_vladmir_cuirass")
            hero:ModifyAgility(10000)
            hero:ModifyStrength(2000)
            GameRules:SendCustomMessage("lawn mower 9000", 0, 0)
            --------------------------------------------------------------------------------------
        elseif text == "-tank" then
            for i = 0, 33 do
                hero:HeroLevelUp(false)
            end
            hero:ModifyGold(99999, true, DOTA_ModifyGold_Unspecified)
            hero:AddItemByName("item_boots_of_travel_3")
            hero:AddItemByName("item_horde_heart")
            hero:AddItemByName("item_horde_heart")
            hero:AddItemByName("item_horde_heart")
            hero:AddItemByName("item_horde_heart")
            hero:AddItemByName("item_horde_heart")
            hero:ModifyAgility(10000)
            hero:ModifyStrength(2000)
            GameRules:SendCustomMessage("big chungus", 0, 0)
            --------------------------------------------------------------------------------------
        elseif text == "-creep" then
            if hero.unit then
                UTIL_Remove(hero.unit)
                hero.unit = nil
            end

            local unit = CreateUnitByName("npc_dota_creature_troll_warlord_boss", hero:GetOrigin()+Vector(300,300,0), true, nil, nil, DOTA_TEAM_BADGUYS)
            unit:SetControllableByPlayer(hero:GetPlayerID(), false)
            --unit:AddAbility("lone_druid_entangling_claws")
            --unit:FindAbilityByName("lone_druid_entangling_claws"):SetLevel(1)
            hero.unit = unit
            unit:Stop()

            --unit:RemoveAbility("troll_warlord_fervor")
            --unit:RemoveAbility("spirit_breaker_greater_bash")
            --unit:RemoveAbility("lone_druid_spirit_bear_entangle")
            --print(unit:FindAbilityByName("troll_warlord_fervor"):GetLevel())
            --print(unit:FindAbilityByName("spirit_breaker_greater_bash"):GetLevel())
            --print(unit:FindAbilityByName("creature_entangle"):GetLevel())

            --------------------------------------------------------------------------------------
        elseif text == "-ab" then
            if hero:HasAbility("aoe_bonus") then hero:RemoveAbility("aoe_bonus") end
            hero:AddAbility("aoe_bonus")
            --------------------------------------------------------------------------------------
        elseif text == "-wear" then
            local abz = hero:FindAbilityByName("ringmaster_strongman_tonic")
            print(abz:GetCurrentAbilityCharges())
                
            --------------------------------------------------------------------------------------
        elseif text == "-test" then
            --[[local skillSet = LoadKeyValues('scripts/vscripts/HoardBRS/abilityList.kv')

            local unit = CreateUnitByName("npc_dota_creature_roshan_boss", hero:GetOrigin()+Vector(300,300,0), true, nil, nil, DOTA_TEAM_BADGUYS)
            unit:SetControllableByPlayer(hero:GetPlayerID(), false)
            unit:RemoveAbilityByHandle(unit:GetAbilityByIndex(0))
            
            --applyAbilityPack(unit, 20, 4, "heroSkills", "nhuSkills", "UltraSkills")
            applyAbilityPack(unit, 20, 4, "heroSkills")
            applyAbilityPack(unit, 20, 4, "UltraSkills")

            applyAbilityPack(unit, 20, 4, "nhuSkills")
            --unit:AddAbility("lone_druid_entangling_claws")
            --unit:FindAbilityByName("lone_druid_entangling_claws"):SetLevel(1)
            unit:Stop()
            unit:Hold()]]
            print("??")
            if hero.units then
                for _, unit in pairs(hero.units) do
                    UTIL_Remove(unit)
                end
            end

            Timers:CreateTimer(2, function()
                hero.units = {}
                for i = 1, 250, 1 do
                    local unit = CreateUnitByName("npc_dota_creature_gnoll_assassin", hero:GetOrigin()+Vector(300,300,0), true, nil, nil, DOTA_TEAM_BADGUYS)
                    unit:SetControllableByPlayer(hero:GetPlayerID(), false)
                    unit:Stop()
                    unit:Hold()
                    applyAbilityPack(unit, 20, 4, "nhuSkills")

                    table.insert(hero.units, unit)
                end
            end)

            print(#Entities:FindAllInSphere(Vector(0, 0, 0), 30000))

            
            
            --[[local m = collectgarbage('count')
            print(string.format("[Lua Memory]  %.3f KB  %.3f MB", m, m / 1024))
            collectgarbage("collect")
            m = collectgarbage('count')
            print(string.format("[Lua Memory]  %.3f KB  %.3f MB", m, m / 1024))]]

        elseif text == "-a" then
            --[[for i = 0, 50 do
                CreateUnitByName("npc_dota_creature_gnoll_assassin", hero:GetOrigin()+Vector(300,300,0), true, hero, hero, DOTA_TEAM_GOODGUYS)
            end]]

            hero:AddAbility("legion_commander_overwhelming_odds"):SetLevel(1):OnSpellStart()
        elseif text == "dump" then
            local holder = CreateUnitByName("npc_dota_creature_gnoll_assassin", hero:GetOrigin()+Vector(300,300,0), true, nil, nil, DOTA_TEAM_BADGUYS)
            local mod = holder:AddNewModifier(hero, nil, "modifier_item_bloodstone_aura", {duration = 0.5})
            local state = {}

            print("Functions:")
            for i = 0, MODIFIER_FUNCTION_LAST do
                if mod:HasFunction(i) then print(i) end
            end
            print("State:")
            mod:CheckStateToTable(state)
            DeepPrint(state)


            Timers:CreateTimer(0.6, function() 
                if holder and not holder:IsNull() then
                    UTIL_Remove(holder)
                end
            end)
        end
    --end
end