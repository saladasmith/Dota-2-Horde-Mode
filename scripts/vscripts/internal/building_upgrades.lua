if BuildingUpgrades == nil then BuildingUpgrades = class({}) end

function BuildingUpgrades:Start()
    CustomGameEventManager:RegisterListener("upgrade_building", Dynamic_Wrap(BuildingUpgrades, 'UpgradeBuilding'))

    print("[BuildingUpgrades] Started")
end

function BuildingUpgrades:UpgradeBuilding(params)
    local nCallerID = params.id
    local sAbilityName = params.ability_name
    local hUnit = EntIndexToHScript(params.ent_idx)

    if not hUnit:HasAbility(sAbilityName) then
        return 0
    end

    local hAbility = hUnit:FindAbilityByName(sAbilityName)

    if hAbility:GetLevel() >= hAbility:GetMaxLevel() then
        CustomGameEventManager:Send_ServerToPlayer(PlayerResource:GetPlayer(nCallerID), "building_upgrade_fail", {})
        return 0
    end


    if sAbilityName == "tower_radiant_multi_shot" then
        if GameRules:GetItemStockCount(hUnit:GetTeamNumber(), "item_upgrade_multishot", nCallerID) == 0 then
            CustomGameEventManager:Send_ServerToPlayer(PlayerResource:GetPlayer(nCallerID), "send_ability_error", {error = "dota_hud_error_item_out_of_stock"})
            EmitSoundOnEntityForPlayer("General.CastFail_AbilityNotLearned", hUnit, nCallerID)
            CustomGameEventManager:Send_ServerToPlayer(PlayerResource:GetPlayer(nCallerID), "building_upgrade_fail", {})
            return 0
        else
            GameRules:IncreaseItemStock(hUnit:GetTeamNumber(), "item_upgrade_multishot", -1, nCallerID)
        end
    end

    hAbility:UpgradeAbility(true)
    EmitSoundOn("ui.crafting_mech", hUnit)

    if sAbilityName == "barracks_creep_number" then
        BuildingUpgrades:UpgradeMeleeBarracks(BuildingUpgrades:GetBarracksLane(hUnit:GetName()), hAbility:GetLevel())
    elseif sAbilityName == "barracks_creep_attributes" then
        BuildingUpgrades:UpgradeRangedBarracks(BuildingUpgrades:GetBarracksLane(hUnit:GetName()), hAbility:GetLevel())
    end

    PlayerResource:SpendGold(nCallerID, nHUDUpgradesCost[sAbilityName], DOTA_ModifyGold_PurchaseConsumable)
    GameRules.BuildingsUpgradeCounter[nCallerID] = (GameRules.BuildingsUpgradeCounter[nCallerID] or 0) + nHUDUpgradesCost[sAbilityName]

    CustomGameEventManager:Send_ServerToPlayer(PlayerResource:GetPlayer(nCallerID), "building_upgraded", {})
    CustomGameEventManager:Send_ServerToTeam(DOTA_TEAM_GOODGUYS, "building_upgrade_refresh",  {})
end


function BuildingUpgrades:GetBarracksLane(sName)
    if string.find(sName, "mid") ~= nil then
        return "mid"
    elseif string.find(sName, "top") ~= nil then
        return "top"
    elseif string.find(sName, "bot") ~= nil then
        return "bot"
    end
    return nil
end

function BuildingUpgrades:UpgradeRangedBarracks(sLane, nLevel)
    if sLane == "top" then
        _G.GameMode.BarracksTopRangedLvl = nLevel
    elseif sLane == "mid" then
        _G.GameMode.BarracksMidRangedLvl = nLevel
    elseif sLane == "bot" then
        _G.GameMode.BarracksBotRangedLvl = nLevel
    end
end

function BuildingUpgrades:UpgradeMeleeBarracks(sLane, nLevel)
    if sLane == "top" then
        _G.GameMode.BarracksTopMeleeLvl = nLevel
    elseif sLane == "mid" then
        _G.GameMode.BarracksMidMeleeLvl = nLevel
    elseif sLane == "bot" then
        _G.GameMode.BarracksBotMeleeLvl = nLevel
    end
end