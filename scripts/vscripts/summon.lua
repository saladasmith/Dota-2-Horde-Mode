if Summon == nil then _G.Summon = class({}) end
-- Credits to chc

function Summon:Init()
    ListenToGameEvent("npc_spawned", Dynamic_Wrap(Summon, "DelayedCheck"), self)

    Summon.efficiency = {}
    Summon.efficiency["npc_dota_lone_druid_bear1"] = 0.45
    Summon.efficiency["npc_dota_lone_druid_bear2"] = 0.45
    Summon.efficiency["npc_dota_lone_druid_bear3"] = 0.45
    Summon.efficiency["npc_dota_lone_druid_bear4"] = 0.45
    Summon.efficiency["npc_dota_venomancer_plague_ward_1"] = 0.85
    Summon.efficiency["npc_dota_venomancer_plague_ward_2"] = 0.85
    Summon.efficiency["npc_dota_venomancer_plague_ward_3"] = 0.85
    Summon.efficiency["npc_dota_venomancer_plague_ward_4"] = 0.85
    Summon.efficiency["npc_dota_brewmaster_storm_1"] = 0.7
    Summon.efficiency["npc_dota_brewmaster_storm_2"] = 0.7
    Summon.efficiency["npc_dota_brewmaster_storm_3"] = 0.7
    Summon.efficiency["npc_dota_brewmaster_fire_1"] = 0.7
    Summon.efficiency["npc_dota_brewmaster_fire_2"] = 0.7
    Summon.efficiency["npc_dota_brewmaster_fire_3"] = 0.7
    Summon.efficiency["npc_dota_brewmaster_earth_1"] = 0.7
    Summon.efficiency["npc_dota_brewmaster_earth_2"] = 0.7
    Summon.efficiency["npc_dota_brewmaster_earth_3"] = 0.7
    Summon.efficiency["npc_dota_brewmaster_void_1"] = 0.7
    Summon.efficiency["npc_dota_brewmaster_void_2"] = 0.7
    Summon.efficiency["npc_dota_brewmaster_void_3"] = 0.7
    Summon.efficiency["npc_dota_shadow_shaman_ward_1"] = 0.60
    Summon.efficiency["npc_dota_shadow_shaman_ward_2"] = 0.60
    Summon.efficiency["npc_dota_shadow_shaman_ward_3"] = 0.60
    Summon.efficiency["npc_dota_warlock_golem"] = 0.5
    Summon.efficiency["npc_dota_furion_treant_1"] = 0.9
    Summon.efficiency["npc_dota_furion_treant_2"] = 0.9
    Summon.efficiency["npc_dota_furion_treant_3"] = 0.9
    Summon.efficiency["npc_dota_furion_treant_4"] = 0.9
    Summon.efficiency["npc_dota_furion_treant_large"] = 0.75
    Summon.efficiency["npc_dota_invoker_forged_spirit"] = 0.8
    Summon.efficiency["npc_dota_visage_familiar1"] = 0.6
    Summon.efficiency["npc_dota_visage_familiar2"] = 0.6
    Summon.efficiency["npc_dota_visage_familiar3"] = 0.6
    Summon.efficiency["npc_dota_necronomicon_warrior_1"] = 0.40
    Summon.efficiency["npc_dota_necronomicon_warrior_2"] = 0.40
    Summon.efficiency["npc_dota_necronomicon_warrior_3"] = 0.40
    Summon.efficiency["npc_dota_necronomicon_archer_1"] = 0.40
    Summon.efficiency["npc_dota_necronomicon_archer_2"] = 0.40
    Summon.efficiency["npc_dota_necronomicon_archer_3"] = 0.40
    Summon.efficiency["npc_dota_lesser_eidolon"] = 1.1
    Summon.efficiency["npc_dota_eidolon"] = 1.1
    Summon.efficiency["npc_dota_greater_eidolon"] = 1.1
    Summon.efficiency["npc_dota_dire_eidolon"] = 1.1
    Summon.efficiency["npc_dota_lycan_wolf_lane"] = 0.5
    Summon.efficiency["npc_dota_broodmother_spiderling"] = 0.9
    Summon.efficiency["npc_dota_broodmother_spiderite"] = 0.9

    Summon.HealthEfficiency = {}
    Summon.HealthEfficiency["npc_dota_brewmaster_earth_1"] = 0.25
    Summon.HealthEfficiency["npc_dota_brewmaster_earth_2"] = 0.25
    Summon.HealthEfficiency["npc_dota_brewmaster_earth_3"] = 0.25
    Summon.HealthEfficiency["npc_dota_brewmaster_storm_1"] = 0.25
    Summon.HealthEfficiency["npc_dota_brewmaster_storm_2"] = 0.25
    Summon.HealthEfficiency["npc_dota_brewmaster_storm_3"] = 0.25
    Summon.HealthEfficiency["npc_dota_brewmaster_fire_1"] = 0.25
    Summon.HealthEfficiency["npc_dota_brewmaster_fire_2"] = 0.25
    Summon.HealthEfficiency["npc_dota_brewmaster_fire_3"] = 0.25
    Summon.HealthEfficiency["npc_dota_brewmaster_void_1"] = 0.25
    Summon.HealthEfficiency["npc_dota_brewmaster_void_2"] = 0.25
    Summon.HealthEfficiency["npc_dota_brewmaster_void_3"] = 0.25
    Summon.HealthEfficiency["npc_dota_lone_druid_bear1"] = 0.45
    Summon.HealthEfficiency["npc_dota_lone_druid_bear2"] = 0.45
    Summon.HealthEfficiency["npc_dota_lone_druid_bear3"] = 0.45
    Summon.HealthEfficiency["npc_dota_lone_druid_bear4"] = 0.45
    Summon.HealthEfficiency["npc_dota_necronomicon_warrior_1"] = 0.30
    Summon.HealthEfficiency["npc_dota_necronomicon_warrior_2"] = 0.30
    Summon.HealthEfficiency["npc_dota_necronomicon_warrior_3"] = 0.30
    Summon.HealthEfficiency["npc_dota_necronomicon_archer_1"] = 0.30
    Summon.HealthEfficiency["npc_dota_necronomicon_archer_2"] = 0.30
    Summon.HealthEfficiency["npc_dota_necronomicon_archer_3"] = 0.30

    Summon.bForceHealth = {}
    Summon.bForceHealth["npc_dota_brewmaster_earth_1"] = true
    Summon.bForceHealth["npc_dota_brewmaster_earth_2"] = true
    Summon.bForceHealth["npc_dota_brewmaster_earth_3"] = true
    Summon.bForceHealth["npc_dota_brewmaster_storm_1"] = true
    Summon.bForceHealth["npc_dota_brewmaster_storm_2"] = true
    Summon.bForceHealth["npc_dota_brewmaster_storm_3"] = true
    Summon.bForceHealth["npc_dota_brewmaster_fire_1"] = true
    Summon.bForceHealth["npc_dota_brewmaster_fire_2"] = true
    Summon.bForceHealth["npc_dota_brewmaster_fire_3"] = true
    Summon.bForceHealth["npc_dota_brewmaster_void_1"] = true
    Summon.bForceHealth["npc_dota_brewmaster_void_2"] = true
    Summon.bForceHealth["npc_dota_brewmaster_void_3"] = true
    Summon.bForceHealth["npc_dota_warlock_golem"] = true
end


--调整召唤物属性

function Summon:DelayedCheck(event)
    if GameRules.GameIsFinished == true then return end
    
    Timers:CreateTimer(FrameTime()*2, function()
        Summon:OnNPCSpawned(event)
    end)
end

function Summon:OnNPCSpawned(event)
    local hSpawnedUnit = EntIndexToHScript(event.entindex)
    if not hSpawnedUnit or hSpawnedUnit:IsNull() then return end
    
    if hSpawnedUnit.GetUnitName and hSpawnedUnit:GetUnitName() and not hSpawnedUnit:IsIllusion() and not hSpawnedUnit:IsTempestDouble() then
        if hSpawnedUnit:IsSummoned() or Summon.efficiency[hSpawnedUnit:GetUnitName()] or hSpawnedUnit:HasModifier("modifier_item_summoner_crown_dominated") or hSpawnedUnit:HasModifier("modifier_chen_holy_persuasion") then
            local hOwner = hSpawnedUnit:GetOwner()
            
            if (string.find(hSpawnedUnit:GetUnitName(), "npc_dota_lone_druid_bear")) then
                hOwner = PlayerResource:GetSelectedHeroEntity(hSpawnedUnit:GetPlayerOwnerID())
            end

            if hOwner and hOwner.IsRealHero and hOwner:IsRealHero() and hOwner:HasModifier("modifier_item_summoner_crown") then
                Timers:CreateTimer(FrameTime()*2, function() --detect modifiers
                    local hSourceItem = hOwner:FindItemInInventory("item_summoner_crown_2") or hOwner:FindItemInInventory("item_summoner_crown_1")

                    hSpawnedUnit:AddNewModifier(hOwner, hSourceItem, "modifier_item_summoner_crown_summoned", {})
                end)
            end
        end
    end

end