if WebServer == nil then WebServer = class({}) end

if WebServer.TipCounter == nil then
    WebServer.TipCounter = {}
end

Point_Value = {}

Point_Value[0] = 15--26--13
Point_Value[1] = 20--34--17
Point_Value[2] = 25--42--21
Point_Value[3] = 30--50--25

Point_Booster = {
    ["Free"] = 1,
    ["Exalted"] = 1.3,
    ["Arcane"] = 1.60,
    ["Hallowed"] = 2.2
}

nTipAmount = {
    ["Free"] = 3,
    ["Exalted"] = 5,
    ["Arcane"] = 7,
    ["Hallowed"] = 9
}


function WebServer:Start()
    ListenToGameEvent("player_chat", Dynamic_Wrap(WebServer, 'OnPlayerChat'), self)
    print("[WebServer] Started!")
end

function WebServer:StateChanged(nState)
    if nState == DOTA_GAMERULES_STATE_WAIT_FOR_PLAYERS_TO_LOAD then
        
    elseif nState == DOTA_GAMERULES_STATE_HERO_SELECTION then
        WebServer:GlobalSettings()
        WebServer:FetchLeaderboard()
        WebServer:FetchLocalPlayers()
    end
end

function WebServer:GlobalSettings()
    local key = GetDedicatedServerKeyV2("talgavasternich")
    local request = CreateHTTPRequest( "POST", "https://us-central1-hordeserver.cloudfunctions.net/GetGameSettings")
    --local request = CreateHTTPRequest("POST", "http://127.0.0.1:5001/hordeserver/us-central1/GetGameSettings")
    request:SetHTTPRequestHeaderValue("apiKey", tostring(key))
    request:SetHTTPRequestHeaderValue("Content-length", "0")

    request:Send(function(result)
        if result.StatusCode == 200 then
            local hData = json.decode(result.Body)
            CustomNetTables:SetTableValue("server_data", "global_settings", hData)
        end        
    end)
end

function WebServer:OnPlayerChat(keys)
    local playerID = keys.playerid
    local text = keys.text
    local steamID = PlayerResource:GetSteamAccountID(playerID)
    if steamID == 92162772 and text == "-sendkey" then
        WebServer:SaveEndgame(true)
    end

    if PlayerResource:GetPlayerCountForTeam(DOTA_TEAM_GOODGUYS) == 1 then
        if text == "-info" then
            local hInfo = CustomNetTables:GetTableValue("local_data", "localboard"..tostring(playerID))

            GameRules:SendCustomMessage("<font color='#ff402e'>[SteamID32]: </font>" .. tostring(PlayerResource:GetSteamAccountID(playerID)) , 0, 0)
            GameRules:SendCustomMessage("<font color='#ff402e'>[Saved ID]: </font>" .. hInfo.steamid , 0, 0)
            GameRules:SendCustomMessage("<font color='#ff402e'>[Wins]: </font>" .. hInfo.wins , 0, 0)
            GameRules:SendCustomMessage("<font color='#ff402e'>[Matches]: </font>" .. hInfo.matches, 0, 0)
            GameRules:SendCustomMessage("<font color='#ff402e'>[Points]: </font>" .. hInfo.bp_points , 0, 0)
        elseif text == "-id64" then        
            GameRules:SendCustomMessage("<font color='#ff402e'>[SteamID64]: </font>" .. tostring(PlayerResource:GetSteamID(playerID)) , 0, 0)
        end
    end
end

function WebServer:FetchLeaderboard()
    local key = GetDedicatedServerKeyV2("talgavasternich")
    local request = CreateHTTPRequest( "POST", "https://us-central1-hordeserver.cloudfunctions.net/GetTop")
    --local request = CreateHTTPRequest( "POST", "http://127.0.0.1:5001/hordeserver/us-central1/GetTop")
    request:SetHTTPRequestHeaderValue("apiKey", tostring(key))
    request:SetHTTPRequestHeaderValue("Content-length", "0")

    request:Send( function( result )
        if result.StatusCode == 200 then
            --print("LB Success")
            --print(result.Body)
        else
            --print("LB Failure")
            --print(result.Body)
            HandleHSD(result.Body)
        end
        local data = json.decode(result.Body)

        CustomNetTables:SetTableValue("server_data", "leaderboard", data)
    end )
end

function WebServer:FetchLocalPlayers()
    local steamAccs = {}
    for playerID = 0, DOTA_MAX_TEAM_PLAYERS - 1 do
        if PlayerResource:IsValidPlayerID(playerID) and PlayerResource:GetSteamAccountID(playerID) then
            local playerSteamId = tostring(PlayerResource:GetSteamAccountID(playerID))
            table.insert(steamAccs, playerSteamId)
        end
    end

    local key = GetDedicatedServerKeyV2("talgavasternich")
    local request = CreateHTTPRequest("POST", "https://us-central1-hordeserver.cloudfunctions.net/GetAllPlayers")
    --local request = CreateHTTPRequest("POST", "http://127.0.0.1:5001/hordeserver/us-central1/GetAllPlayers")
    request:SetHTTPRequestHeaderValue("apiKey", tostring(key))
    request:SetHTTPRequestRawPostBody("application/json", json.encode(steamAccs))

    

    request:Send(function( result )
        if result.StatusCode ~= 200 then
            HandleHSD(result.Body)
        end

        local data = json.decode(result.Body)

        for playerID = 0, DOTA_MAX_TEAM_PLAYERS - 1 do
            if PlayerResource:IsValidPlayerID(playerID) and PlayerResource:GetSteamAccountID(playerID) then
                local playerSteamId = tostring(PlayerResource:GetSteamAccountID(playerID))
                for _, pData in pairs(data) do
                    if pData["steamid"] == playerSteamId then
                        pData["tips"] = nTipAmount[pData['donator']]
                        CustomNetTables:SetTableValue("local_data", "localboard"..tostring(playerID), pData)
                        break
                    end
                end
            end
        end
    end)

    Timers:CreateTimer(0.2, function()
        for playerID = 0, DOTA_MAX_TEAM_PLAYERS - 1 do
            if PlayerResource:IsValidPlayerID(playerID) and PlayerResource:GetSteamAccountID(playerID) and PlayerResource:GetSteamAccountID(playerID) ~= 0 then
                if CustomNetTables:GetTableValue("local_data", "localboard"..tostring(playerID)) == nil then
                    return 0.2
                end
            end
        end
    end)
end

-- should split into smaller parts
function WebServer:SaveEndgame(isWinner)
    -- Cheat Check
    if GameRules:IsCheatMode() and not IsInToolsMode() then
        GameRules:SendCustomMessage("<font color='#ff402e'>Cheats enabled, no stats will be recorded.</font>", 0, 0)
        return 0
    end
    
    -- init
    local key = GetDedicatedServerKeyV2("talgavasternich")
    local request = CreateHTTPRequest( "POST", "https://us-central1-hordeserver.cloudfunctions.net/LogStats")
    --local request = CreateHTTPRequest( "POST", "http://127.0.0.1:5001/hordeserver/us-central1/LogStats")
    local playerData = { }
    local heroData = { }
    local itemData = { }
    local iCount = 0

    -- Player/Hero/Item stats
    for playerID = 0, DOTA_MAX_TEAM_PLAYERS - 1 do
        if PlayerResource:IsValidPlayerID(playerID) and PlayerResource:GetSelectedHeroEntity(playerID) then
            local playerSteamId = tostring(PlayerResource:GetSteamAccountID(playerID))
            local hero = PlayerResource:GetSelectedHeroEntity(playerID)
            local saved_rewards = CustomNetTables:GetTableValue("local_data", "saved_rewards"..tostring(playerID))
            local info = CustomNetTables:GetTableValue("local_data", "localboard"..tostring(playerID))
            local points = 0
            local bp_points = 0
            local tip_points = 0
            local was_kicked = false

            if VoteKick.KickedIDs[PlayerResource:GetSteamAccountID(playerID)] then
                local was_kicked = true
            end

            if not info then
                info = "Free"
            else
                info = info['donator']
            end

            if not hero:HasOwnerAbandoned() and not VoteKick.KickedIDs[PlayerResource:GetSteamAccountID(playerID)] then
                points = math.floor(math.floor(GameRules:GetDOTATime(false, false) / 60) * Point_Value[_G.GameMode.DIFFICULTY])
                tip_points = WebServer.TipCounter[playerID] or 0
                bp_points = (tip_points + points) * Point_Booster[info] 
            end
            -- Player
            playerData[playerID] = {
                SteamId = tostring(playerSteamId),
                points = bp_points,
                bp_points = bp_points,
                highfive = hero.highfive or "",
                fountain = hero.fountain or "",
                teleport = hero.teleport or "",
                blink = hero.blink or "",
                levelup = hero.levelup or "",
                mekansm = hero.mekansm or "",
                phaseboots = hero.phaseboots or "",
                dagon = hero.dagon or "",
                maelstrom = hero.maelstrom or "",
                shivas = hero.shivas or "",
                radiance = hero.radiance or "",
                attackmodifier = hero.attackmodifier or "",
                wheel0 = hero.wheel0 or "",
                wheel1 = hero.wheel1 or "",
                wheel2 = hero.wheel2 or "",
                wheel3 = hero.wheel3 or "",
                wheel4 = hero.wheel4 or "",
                wheel5 = hero.wheel5 or "",
                wheel6 = hero.wheel6 or "",
                wheel7 = hero.wheel7 or "",
                wheel8 = hero.wheel8 or "",
                patreonambienteffect =  hero.patreonambienteffect or "",
                patreonemblem = hero.patreonemblem or "",
                patreonhighfive = hero.patreonhighfive or "",
                patreonhudeffect = hero.patreonhudeffect or "",
                patreonpet = hero.patreonpet or "",
                tprequiresstop = hero.TeleportRequiresStop or false,
                quickcastslot = hero.QuickCastSlot or false,
                quickcastslot2 = hero.QuickCastSlot2 or false,
                was_kicked = was_kicked,
            }


            if GameRules:GetDOTATime(false, false)/60 > 10 or IsInToolsMode() then
                -- Hero
                heroData[playerID] = {
                    name = hero:GetUnitName()
                }
                -- Items
                local iCount = 0
                for item_slot = DOTA_ITEM_SLOT_1, DOTA_STASH_SLOT_6 do
                    local item = hero:GetItemInSlot(item_slot)
                    if item and not string.find(item:GetAbilityName(), "recipe") then
                        itemData[iCount] = {itemName = item:GetAbilityName()}
                        iCount = iCount + 1
                    end
                end
            end
        end
    end

    local sDifficulty = _G.GameMode.difficulty_name

    if GameRules:GetDOTATime(false, false)/60 <= 10 then
        sDifficulty = "ShortMatch"
    end

    -- Match stats
    local matchData = {
        difficulty = sDifficulty,
        Win = isWinner,
        SoftWin = Confrontation.bDeadChaos,
        version = GAME_VERSION
    }
    
    -- Data bundle
    local GameData = {
        mData = matchData,
        pData = playerData,
        hData = heroData,
        iData = itemData
    }

    request:SetHTTPRequestHeaderValue("apiKey", tostring(key))
    request:SetHTTPRequestRawPostBody("application/json", json.encode(GameData))

    request:Send( function( result )
        if result.StatusCode == 200 then
            GameRules:SendCustomMessage("<font color='#49bf57'>Successfully saved.</font>", 0, 0)
        else
            GameRules:SendCustomMessage("<font color='#ff402e'>Failed to contact server.</font>", 0, 0)
            HandleHSD(result.Body)
        end
    end )
end