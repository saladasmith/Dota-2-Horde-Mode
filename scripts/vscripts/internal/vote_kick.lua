if VoteKick == nil then VoteKick = class({}) end

local VOTEKICK_COOLDOWN = 180
local VOTEKICK_MIN_GAME_TIME = 300
local VOTEKICK_DURATION = 20
local VOTEKICK_MIN_PLAYERS = 3
local VOTEKICK_PARTY_THRESHOLD = 0.6
local VOTEKICK_NEW_PLAYER_MATCHES = 8
local VOTEKICK_NEW_PLAYER_GRACE_TIME = 1200

function VoteKick:Start()
    CustomGameEventManager:RegisterListener("attempt_kick", Dynamic_Wrap(VoteKick, 'AttemptKick'))
    CustomGameEventManager:RegisterListener("count_vote", Dynamic_Wrap(VoteKick, 'UpdateVote'))
    VoteKick.nCurrentVoteID = 0
    VoteKick.vPlayerHistory = {}
    VoteKick.vPlayersServerID = VoteKick.vPlayersServerID or {}
    VoteKick.KickedIDs = {}

    print("[VoteKick] Started")
end

function VoteKick:AttemptKick(params)
    local nStartingPlayerID = params.caller
    local nTargetID = params.target
    local nPlayerCount = 0
    local vPlayerStats = CustomNetTables:GetTableValue("local_data", "localboard"..tostring(nTargetID))

    if not nStartingPlayerID or not PlayerResource:IsValidPlayerID(nStartingPlayerID) then return end

    -- Clock is < 5 minutes
    if GameRules:GetDOTATime(false, false) < VOTEKICK_MIN_GAME_TIME then
        CustomGameEventManager:Send_ServerToPlayer(PlayerResource:GetPlayer(nStartingPlayerID), "votekick_start_error", {message = "votekick_not_time_yet"})
        return
    end

    -- Player's votekick is in cooldown
    if VoteKick.vPlayerHistory[nStartingPlayerID] and VoteKick.vPlayerHistory[nStartingPlayerID] + VOTEKICK_COOLDOWN > GameRules:GetDOTATime(true, false) then
        CustomGameEventManager:Send_ServerToPlayer(PlayerResource:GetPlayer(nStartingPlayerID), "votekick_start_error", {message = "votekick_cooldown"})
        return
    end

    -- Another vote is in progress
    if VoteKick.bActiveVote then
        CustomGameEventManager:Send_ServerToPlayer(PlayerResource:GetPlayer(nStartingPlayerID), "votekick_start_error", {message = "votekick_in_progress"})
        return
    end

    -- Target is not connected
    if PlayerResource:GetConnectionState(nTargetID) ~= DOTA_CONNECTION_STATE_CONNECTED then
        CustomGameEventManager:Send_ServerToPlayer(PlayerResource:GetPlayer(nStartingPlayerID), "votekick_start_error", {message = "votekick_player_not_ingame"})
        return
    end

    if (vPlayerStats and vPlayerStats["matches"] < VOTEKICK_NEW_PLAYER_MATCHES) and GameRules:GetDOTATime(false, false) < VOTEKICK_NEW_PLAYER_GRACE_TIME then
        CustomGameEventManager:Send_ServerToPlayer(PlayerResource:GetPlayer(nStartingPlayerID), "votekick_start_error", {message = "votekick_player_is_new"})
        return
    end

    for nID = 0, 5 do
        if PlayerResource:IsValidPlayerID(nID) and PlayerResource:GetConnectionState(nID) == DOTA_CONNECTION_STATE_CONNECTED then
            nPlayerCount = nPlayerCount + 1
        end
    end

    -- Min players check (3+ required)
    if nPlayerCount >= VOTEKICK_MIN_PLAYERS then
        VoteKick:StartVote(nStartingPlayerID, nTargetID, nPlayerCount)
    else
        CustomGameEventManager:Send_ServerToPlayer(PlayerResource:GetPlayer(nStartingPlayerID), "votekick_start_error", {message = "votekick_not_enough_players"})
        return
    end
end

function VoteKick:StartVote(nStartingPlayerID, nTargetID, nPlayerCount)
    VoteKick.vPlayerHistory[nStartingPlayerID] = GameRules:GetDOTATime(true, false)
    VoteKick.nCurrentVoteID = VoteKick.nCurrentVoteID + 1
    VoteKick.bActiveVote = true

    VoteKick.hCurrentVote = {
        ["nCallerID"] = nStartingPlayerID,
        ["nTargetID"] = nTargetID,
        ["nPositives"] = 1,
        ["nNegatives"] = 1,
        ["nStartTime"] = GameRules:GetDOTATime(true, false),
        ["nDuration"] = VOTEKICK_DURATION,
        ["nPlayerCount"] = nPlayerCount,
        ["nVoteID"] = VoteKick.nCurrentVoteID,
        ["bHasBeenDecided"] = false
    }

    Timers:CreateTimer(VoteKick.hCurrentVote["nDuration"], function()
        if VoteKick.bActiveVote and VoteKick.hCurrentVote then
            VoteKick:CheckResult(VoteKick.hCurrentVote["nVoteID"])
        end
    end)

    CustomGameEventManager:Send_ServerToAllClients("votekick_player", {caller = nStartingPlayerID, target = nTargetID})
end

function VoteKick:UpdateVote(params)
    local bAgreed = ParseBool(params.vote)

    if not VoteKick.bActiveVote then
        return
    end

    if bAgreed then
        VoteKick.hCurrentVote["nPositives"] = VoteKick.hCurrentVote["nPositives"] + 1
    else
        VoteKick.hCurrentVote["nNegatives"] = VoteKick.hCurrentVote["nNegatives"] + 1
    end

    CustomGameEventManager:Send_ServerToAllClients("update_votekick", {positives = VoteKick.hCurrentVote["nPositives"], negatives = VoteKick.hCurrentVote["nNegatives"]})

    VoteKick:CheckStatus()
end

function VoteKick:CheckStatus()
    if not VoteKick.bActiveVote then
        return
    end

    local nTotalVotes = VoteKick.hCurrentVote["nPositives"] + VoteKick.hCurrentVote["nNegatives"]
    local nPlayerCount = VoteKick.hCurrentVote["nPlayerCount"]

    if nTotalVotes < nPlayerCount then
        return
    end

    VoteKick:CheckResult(VoteKick.nCurrentVoteID)
end

function VoteKick:AreAllVotersInSameParty()
    local nCompareID = PlayerResource:GetPartyID(VoteKick.hCurrentVote["nCallerID"])
    for nID = 0, VoteKick.hCurrentVote["nPlayerCount"] - 1 do
        if PlayerResource:IsValidPlayerID(nID) and PlayerResource:GetPartyID(nID) ~= nCompareID then
            return false
        end
    end
    return true
end

function VoteKick:CheckResult(nID)
    local nCallerID = VoteKick.hCurrentVote["nCallerID"]
    local nTargetID = VoteKick.hCurrentVote["nTargetID"]
    local nPositives = VoteKick.hCurrentVote["nPositives"]
    local nNegatives = VoteKick.hCurrentVote["nNegatives"]
    local nPlayerCount = VoteKick.hCurrentVote["nPlayerCount"]
    local nVoteID = VoteKick.hCurrentVote["nVoteID"]

    local nCompareID = PlayerResource:GetPartyID(nCallerID)
    local bSameParty = true

    if nCompareID == 0 then
        bSameParty = false
    else
        for nID = 0, nPlayerCount - 1 do
            if nID ~= nTargetID and PlayerResource:IsValidPlayerID(nID) and PlayerResource:GetPartyID(nID) ~= nCompareID then
                bSameParty = false
                break
            end
        end
    end

    -- Vote already ended/decided
    if VoteKick.nCurrentVoteID ~= nID or VoteKick.hCurrentVote["bHasBeenDecided"] then
        return
    end

    -- Missing votes
    if nPlayerCount > nPositives + nNegatives then
        VoteKick.hCurrentVote["bHasBeenDecided"] = true
        CustomGameEventManager:Send_ServerToAllClients("votekick_failed", {})
        Timers:CreateTimer(3, function() VoteKick:CancelKick(VOTEKICK_FAILED_NOT_ENOUGH_VOTES) end)
        return
    end

    -- Players are in disagreement
    if nNegatives > 1 then
        VoteKick.hCurrentVote["bHasBeenDecided"] = true
        CustomGameEventManager:Send_ServerToAllClients("votekick_failed", {})
        Timers:CreateTimer(3, function() VoteKick:CancelKick(VOTEKICK_FAILED_DISAGREEMENT) end)
        return
    end

    -- All votes were from the same party
    if bSameParty then
        local nRequiredVotes = math.ceil(nPlayerCount * VOTEKICK_PARTY_THRESHOLD)
        if nPositives < nRequiredVotes then
            VoteKick.hCurrentVote["bHasBeenDecided"] = true
            CustomGameEventManager:Send_ServerToAllClients("votekick_failed", {})
            Timers:CreateTimer(3, function() VoteKick:CancelKick(VOTEKICK_FAILED_SAME_PARTY) end)
            return
        end
    end

    -- Player will be kicked
    VoteKick.hCurrentVote["bHasBeenDecided"] = true
    CustomGameEventManager:Send_ServerToAllClients("votekick_success", {})
    Timers:CreateTimer(3, function() VoteKick:ExecuteKick() end)
end

function VoteKick:CancelKick(nReason)
    CustomGameEventManager:Send_ServerToAllClients("votekick_stop", {})
    GameRules:SendCustomMessage(VoteKickFailedMessage[nReason], 0, 0)

    VoteKick:ClearVote()
end


function VoteKick:ExecuteKick()
    local nTargetID = VoteKick.hCurrentVote["nTargetID"]
    local nUserID = VoteKick.vPlayersServerID[nTargetID]

    CustomGameEventManager:Send_ServerToAllClients("votekick_stop", {})
    VoteKick.KickedIDs[nTargetID] = true
    
    DisconnectClient(nTargetID, true)
    GameRules:SendCustomMessage("#dota_player_kicked", nTargetID, 0)

    VoteKick:ClearVote()
end

function VoteKick:ClearVote()
    VoteKick.hCurrentVote = nil
    VoteKick.bActiveVote = false
end


function VoteKick:ShouldKick(nID)
    return VoteKick.KickedIDs and VoteKick.KickedIDs[nID]
end