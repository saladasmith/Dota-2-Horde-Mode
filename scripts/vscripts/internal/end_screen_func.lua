if GameRules.BuildingsUpgradeCounter == nil then
    GameRules.BuildingsUpgradeCounter = {}
end

if GameRules.GameIsFinished == nil then
    GameRules.GameIsFinished = false
end

Point_Value = {}

Point_Value[0] = 13--15--10
Point_Value[1] = 17--20--13
Point_Value[2] = 21--25--16
Point_Value[3] = 25--30--19


Point_Booster = {
    ["Free"] = 1,
    ["Exalted"] = 1.3,
    ["Arcane"] = 1.6,
    ["Hallowed"] = 2.2
}

function endScreenStats(isWinner, bTrueEnd)
    local time = GameRules:GetDOTATime(false, true)
    --local matchID = tostring(GameRules:GetMatchID())
    
    local data = {
        version = "2.1.2",
        --matchID = matchID,
        mapName = GetMapName(),
        players = {},
        isWinner = isWinner,
        duration = math.floor(time),
        flags = {}
    }

    for playerID = 0, DOTA_MAX_TEAM_PLAYERS - 1 do
        if PlayerResource:IsValidPlayerID(playerID) and PlayerResource:IsValidPlayer(playerID) and PlayerResource:GetSelectedHeroEntity(playerID) then
            local hero = PlayerResource:GetSelectedHeroEntity(playerID)
            if hero and IsValidEntity(hero) and not hero:IsNull() then
                local tip_points = WebServer.TipCounter[playerID] or 0
                local pointsEarned = 0
                local goldSpentOnBuildings = GameRules.BuildingsUpgradeCounter[playerID] or 0
                local info = CustomNetTables:GetTableValue("local_data", "localboard"..tostring(playerID))
                if info then
                    info = info['donator']
                end

                if (not hero:HasOwnerAbandoned() and not GameRules:IsCheatMode() and not VoteKick.KickedIDs[PlayerResource:GetSteamAccountID(playerID)]) or IsInToolsMode() then
                    pointsEarned = math.floor(math.floor(GameRules:GetDOTATime(false, false) / 60) * Point_Value[_G.GameMode.DIFFICULTY])
                    --print(playerID .. " : " .. tip_points)
                    pointsEarned = pointsEarned + tip_points
                    if info then
                        pointsEarned = pointsEarned * Point_Booster[info]
                    end
                end

                local playerInfo = {
                    steamid = tostring(PlayerResource:GetSteamID(playerID)),
                    deaths = PlayerResource:GetDeaths(playerID) or 0,
                    damage = DPSTracker:GetRawDamage(playerID),
                    damagereceived = DPSTracker:GetRawDamageTaken(playerID),
                    heroName = hero:GetUnitName() or "Haachama",
                    lasthits = PlayerResource:GetLastHits(playerID) or 0,
                    heroHealing = PlayerResource:GetHealing(playerID) or 0,
                    str = hero:GetStrength() or 0,
                    agi = hero:GetAgility() or 0,
                    int = hero:GetIntellect(true) or 0,
                    items = {},
                    points = pointsEarned,
                    buildingsGold = goldSpentOnBuildings
                }

                for item_slot = DOTA_ITEM_SLOT_1, DOTA_STASH_SLOT_6 do
                    local item = hero:GetItemInSlot(item_slot)
                    if item then
                        playerInfo.items[item_slot] = item:GetAbilityName()
                    end
                end

                local hNeutralItem = hero:GetItemInSlot(DOTA_ITEM_NEUTRAL_ACTIVE_SLOT)
                if hNeutralItem then
                    playerInfo.items[DOTA_ITEM_NEUTRAL_ACTIVE_SLOT] = hNeutralItem:GetAbilityName()
                end

                data.players[playerID] = playerInfo
            end
        end
    end

    local sTable = "ending_stats"

    if bTrueEnd then
        sTable = "ending_stats_2"
    end

    CustomNetTables:SetTableValue(sTable, "player_data", data)
end




function OnAncientDestroyed(trigger)
    local hCaller = trigger.caller
    if not hCaller or GameRules.GameIsFinished then return end

    GameRules.GameIsFinished = true

    local nCloseDelay = 60
    local sName = hCaller:GetName()
    local nWinnerTeam = DOTA_TEAM_BADGUYS
    local nLoserTeam = DOTA_TEAM_GOODGUYS

    if sName ~= "dota_defenders_fort" then
        nWinnerTeam = DOTA_TEAM_GOODGUYS
        nLoserTeam = DOTA_TEAM_BADGUYS
    end

    GameRules:GetGameModeEntity():SetCameraSmoothCountOverride( 2 )
    GameRules:GetGameModeEntity():SetPauseEnabled(false)
    GameRules:SetSafeToLeave(true)

    for nPlayerID=0, 4 do
        PlayerResource:SetCameraTarget( nPlayerID, hCaller )
    end

    local hUnits = FindUnitsInRadius(nWinnerTeam, hCaller:GetOrigin(), nil, -1, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_ALL - DOTA_UNIT_TARGET_TREE, DOTA_UNIT_TARGET_FLAG_INVULNERABLE + DOTA_UNIT_TARGET_FLAG_DEAD + DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES + DOTA_UNIT_TARGET_FLAG_OUT_OF_WORLD, 0, false)
    for _, hUnit in pairs(hUnits) do
        hUnit:AddNewModifier(hUnit, nil, "modifier_ancient_global_ending_state_winner", {duration = -1})
    end

    hUnits = FindUnitsInRadius(nLoserTeam, hCaller:GetOrigin(), nil, -1, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_ALL - DOTA_UNIT_TARGET_TREE, DOTA_UNIT_TARGET_FLAG_INVULNERABLE + DOTA_UNIT_TARGET_FLAG_DEAD + DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES + DOTA_UNIT_TARGET_FLAG_OUT_OF_WORLD, 0, false)
    for _, hUnit in pairs(hUnits) do
        hUnit:AddNewModifier(hUnit, nil, "modifier_ancient_global_ending_state_loser", {duration = -1})
    end

    endScreenStats(nWinnerTeam == DOTA_TEAM_GOODGUYS, false)
    GameRules:SendCustomMessage("<font class='UnlockHeroBadgeTier GoldTier'>Saving game result...</font>", 0, 0)
    WebServer:SaveEndgame(nWinnerTeam == DOTA_TEAM_GOODGUYS)

    if nWinnerTeam == DOTA_TEAM_GOODGUYS and math.floor(GameRules:GetDOTATime(false, false)/60) >= 60 then
        local nChoice = RandomInt(0, 1)

        SendToConsole("stopsound")
        Timers:CreateTimer(0.15, function()
            EmitGlobalSound("DefendersWin_Dest")
            EmitGlobalSound(vEndingMusic[nChoice][1])
        end) 
        nCloseDelay = vEndingMusic[nChoice][2]
    end

    Timers:CreateTimer(nCloseDelay-5, function()
        GameRules:SendCustomMessage("<font class='UnlockHeroBadgeTier GoldTier'>Closing server in 5 seconds...</font>", 0, 0)
    end)

    Timers:CreateTimer(nCloseDelay, function()
        GameRules:SetGameWinner(nWinnerTeam)
    end)
end
