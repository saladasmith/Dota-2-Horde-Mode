-- The overall game state has changed
function GameMode:_OnGameRulesStateChange(newState)
    if newState == DOTA_GAMERULES_STATE_WAIT_FOR_PLAYERS_TO_LOAD then
        self.bSeenWaitForPlayers = true
    elseif newState == DOTA_GAMERULES_STATE_HERO_SELECTION then
        --In case noone pressed vote buttons, prepare data

        _G.GameMode.difficulty_name = "Medium"

        if _G.GameMode.DIFFICULTY==nil then
            _G.GameMode.DIFFICULTY = 1  
        end

        if _G.GameMode.DIFFICULTY == 3 then
            _G.GameMode.difficulty_name = "Ultra"
        elseif _G.GameMode.DIFFICULTY == 2 then
            _G.GameMode.difficulty_name = "Hard"
        elseif _G.GameMode.DIFFICULTY == 0 then
            _G.GameMode.difficulty_name = "Easy"
        end

        CustomNetTables:SetTableValue("horde_game", "difficulty", {value = _G.GameMode.DIFFICULTY, name = _G.GameMode.difficulty_name})
        CustomGameEventManager:Send_ServerToAllClients("Diff_Init", {name = _G.GameMode.difficulty_name})
        
    elseif newState == DOTA_GAMERULES_STATE_STRATEGY_TIME then
        GameMode:ForceAssignHeroes()
    end
end

function GameMode:ForceAssignHeroes()
    for nPlayerID = 0, ( DOTA_MAX_TEAM_PLAYERS - 1 ) do
        local hPlayer = PlayerResource:GetPlayer( nPlayerID )
        if hPlayer and not PlayerResource:HasSelectedHero( nPlayerID ) then
            hPlayer:MakeRandomHeroSelection()
        end
    end
end

function GameMode:ProcessVotes()
    local mode 	= GameMode
    local votes = mode.VoteTable
    --PrintTable(votes)

    mode.game_length = 0
    mode.combat_system = ""

    for category, pidVoteTable in pairs(votes) do
        -- Tally the votes into a new table
        local voteCounts = {}
        local totalValue = 0
        for pid, vote in pairs(pidVoteTable) do
            if not voteCounts[vote] then voteCounts[vote] = 0 end
            totalValue = totalValue + vote
            voteCounts[vote] = voteCounts[vote] + 1
        end
        -----------
        local flWeightedSum = 0
        local nVotes = 0
        local flCurrentValue = 1
        for k, v in pairs(voteCounts) do
            nVotes = nVotes + v
            flWeightedSum = flWeightedSum + (k+1) * v
        end
        flCurrentValue = (flWeightedSum / nVotes) - 1
        flCurrentValue = math.floor(flCurrentValue+0.5)
        --print("Final vote value: " .. flCurrentValue)
        -----------

        --[[
        -- Find the key that has the highest value (key=vote value, value=number of votes)
        local highest_vote = 0
        local highest_key = ""
        for k, v in pairs(voteCounts) do
            if v > highest_vote then
                highest_key = k
                highest_vote = v
            end
        end
        -- Check for a tie by counting how many values have the highest number of votes
        local tieTable = {}
        for k, v in pairs(voteCounts) do
            if v == highest_vote then
                table.insert(tieTable, k)
            end
        end
        -- Resolve a tie by selecting a random value from those with the highest votes
        if table.getn(tieTable) > 1 then
            --print("TIE!")
            highest_key = tieTable[math.random(table.getn(tieTable))]
        end]]
        -- previously used highest_key

        -- Act on the winning vote
        if category == "difficulty" then
            mode.DIFFICULTY = flCurrentValue
        end
        --print(category .. ": " .. highest_key)

        local event_data =
        {
            difficulty = tostring(flCurrentValue),
        }
        CustomGameEventManager:Send_ServerToAllClients( "info_difficulty", event_data )
    end
end

-- An NPC has spawned somewhere in game.  This includes heroes
function GameMode:_OnNPCSpawned(keys)
    local hUnit = EntIndexToHScript(keys.entindex)

    Timers:CreateTimer(0.1, function()
        if hUnit and not hUnit:IsNull() and hUnit.GetUnitName then
            if hUnit:GetTeamNumber() == DOTA_TEAM_BADGUYS and hUnit:GetClassname() == "npc_dota_creature" then
                hUnit:SetUnitCanRespawn(true)
                hUnit.bHordeUnit = true
            end

            if hUnit:IsRealHero() and not hUnit:IsCommandRestricted() and not hUnit:IsTempestDouble() and not hUnit:IsMonkeyClone() and hUnit.bFirstSpawned == nil then
                hUnit.bFirstSpawned = true
                GameMode:OnHeroInGame(hUnit)
            elseif hUnit:GetUnitName() == "npc_dota_hero_accursed_demon" and hUnit:IsIllusion() then
                local hModifier = hUnit:FindModifierByName("modifier_illusion")

                if hModifier and not hModifier:IsNull() then
                    local flDuration = hModifier:GetRemainingTime()

                    if flDuration > 0.2 then
                        hUnit:AddNewModifier(hUnit, nil, "modifier_accursed_demon_cosmetic", {duration = flDuration - 0.1})
                    end
                end
            end
        end
    end)
end

-- This function is called once when the player fully connects and becomes "Ready" during Loading
function GameMode:_OnConnectFull(keys)
    GameMode:CaptureGameMode()
    --[[
    local entIndex = keys.index+1
    -- The Player entity of the joining user
    local ply = EntIndexToHScript(entIndex)

    local userID = keys.userid

    self.vUserIds = self.vUserIds or {}
    self.vUserIds[userID] = ply]]
end