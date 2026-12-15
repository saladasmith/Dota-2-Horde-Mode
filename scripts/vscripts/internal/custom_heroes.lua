if CustomHeroes == nil then CustomHeroes = class({}) end

function CustomHeroes:Start()
    CustomGameEventManager:RegisterListener("select_custom_hero", Dynamic_Wrap(CustomHeroes, 'SelectCustomHero'))

    CustomHeroes.PickedList = {
        ["npc_dota_hero_ceres"] = false,
        ["npc_dota_hero_accursed_demon"] = false,
        ["npc_dota_hero_merlin"] = false,
        ["npc_dota_hero_undead_bandit"] = false,
    }
end

function CustomHeroes:SelectCustomHero(params)
    local nPlayerID = params.playerid
    local sHeroName = params.hero
    local nHeroID = params.heroid
    local hPlayer = PlayerResource:GetPlayer(nPlayerID)

    if PlayerResource:HasSelectedHero(nPlayerID) then
        return
    end

    if CustomHeroes.PickedList[sHeroName] then
        CustomGameEventManager:Send_ServerToPlayer(hPlayer, "custom_hero_unavailable", {id = nHeroID})
        return
    else
        CustomGameEventManager:Send_ServerToPlayer(hPlayer, "custom_hero_available", {id = nHeroID})
    end

    CustomHeroes.PickedList[sHeroName] = true

    PrecacheUnitByNameAsync(sHeroName, function(...) end)
    hPlayer:SetSelectedHero(sHeroName)

    GameRules:SetShowcaseTime(0.0)

    Timers:CreateTimer(0.5, function() CustomGameEventManager:Send_ServerToAllClients("custom_hero_picked", {player = nPlayerID, name = sHeroName}) end)
end