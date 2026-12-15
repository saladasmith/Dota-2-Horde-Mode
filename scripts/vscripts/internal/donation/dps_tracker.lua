if DPSTracker == nil then DPSTracker = class({}) end

------------------------------------------------------------------------------------------

local VALID_DAMAGE_TYPES = {
    [DAMAGE_TYPE_PHYSICAL] = true,
    [DAMAGE_TYPE_MAGICAL] = true,
    [DAMAGE_TYPE_PURE] = true
}

------------------------------------------------------------------------------------------

function DPSTracker:Start()
    local hGameEntity = GameRules:GetGameModeEntity()
    DPSTracker.hPlayers = {}

	for nID = 0, DOTA_MAX_TEAM_PLAYERS - 1 do
		DPSTracker.hPlayers[nID] = {}
        DPSTracker.hPlayers[nID].RawTypes = {
            [DAMAGE_TYPE_PHYSICAL] = 0,
            [DAMAGE_TYPE_MAGICAL] = 0,
            [DAMAGE_TYPE_PURE] = 0
        }

        DPSTracker.hPlayers[nID].Sources = {}
	end
    
    Timers:CreateTimer(1, function() return DPSTracker:Update() end)
end

------------------------------------------------------------------------------------------

function DPSTracker:Update()
	for nID = 0, 4 do
		if DPSTracker:ShouldUpdate(nID) then
			CustomGameEventManager:Send_ServerToPlayer(PlayerResource:GetPlayer(nID), "DPSTracker:UpdateDamage", DPSTracker.hPlayers[nID])
		end
	end

	return 1
end

------------------------------------------------------------------------------------------

function DPSTracker:ShouldUpdate(nID)
    return PlayerResource:IsValidPlayerID(nID) and PlayerResource:IsValidPlayer(nID) and PlayerResource:GetConnectionState(nID) == DOTA_CONNECTION_STATE_CONNECTED
end

------------------------------------------------------------------------------------------

function DPSTracker:OnEntityHurt(params)
    local hUnit = EntIndexToHScript(params.entindex_killed)
	local hAttacker = EntIndexToHScript(params.entindex_attacker)

	if not IsValidEntity(victim) or not IsValidEntity(attacker) then return end

	local nID = hAttacker:GetPlayerOwnerID()

	if nID == -1 then return end

	--DPSTracker:TrackTrueDPS(hAttacker, flDamage, nDamageType, hInflictor)
    --DPSTracker:AddTrueDamage(nID, flDamage)
end

------------------------------------------------------------------------------------------

function DPSTracker:DamageFilter(event)
    local hAttacker = event.attacker
    local hVictim = event.unit
    local hInflictor = event.inflictor
    local flDamage = event.damage
    local nDamageType = event.damage_type
    

    if hAttacker and hAttacker:IsOwnedByAnyPlayer() then
        DPSTracker:TrackRawDPS(hAttacker:GetPlayerOwnerID(), flDamage, nDamageType, hInflictor, hAttacker)
        DPSTracker:AddRawDamage(hAttacker:GetPlayerOwnerID(), flDamage, nDamageType)
    end


    if hVictim and (hVictim:IsHero() or hVictim:IsConsideredHero()) and not hVictim:IsIllusion() and hVictim:IsOwnedByAnyPlayer() then
        if not hAttacker or hAttacker:IsBuilding() or hAttacker:IsTower() then
            return
        end

        DPSTracker:AddDamageTaken(hVictim:GetPlayerOwnerID(), flDamage)
    end
end

------------------------------------------------------------------------------------------

function DPSTracker:GetSourceType(hInflictor, hOwner, hAttacker)
	if hInflictor and hInflictor.GetAbilityName then
		return hInflictor:GetAbilityName()
	else
		if hOwner ~= hAttacker then 
			if hAttacker:IsIllusion() then return "illusion" end
			return "summon" 
		else
			return "attack"
		end
	end
end

------------------------------------------------------------------------------------------

function DPSTracker:AddDamageTaken(nID, flDamage)
    if nID == -1 then return end
    DPSTracker.hPlayers[nID].RawDamageTaken = (DPSTracker.hPlayers[nID].RawDamageTaken or 0) + flDamage
    
end

------------------------------------------------------------------------------------------

function DPSTracker:AddRawDamage(nID, flDamage, nDamageType)
    if nID == -1 then return end
    DPSTracker.hPlayers[nID].RawDamage = (DPSTracker.hPlayers[nID].RawDamage or 0) + flDamage
    
    if nDamageType and VALID_DAMAGE_TYPES[nDamageType] then
        DPSTracker.hPlayers[nID].RawTypes[nDamageType] = (DPSTracker.hPlayers[nID].RawTypes[nDamageType] or 0) + flDamage
    end    
end

------------------------------------------------------------------------------------------

function DPSTracker:AddReducedDamage(nID, flDamage)
    if nID == -1 then return end
    DPSTracker.hPlayers[nID].Damage = (DPSTracker.hPlayers[nID].Damage or 0) + flDamage
end

------------------------------------------------------------------------------------------

function DPSTracker:TrackRawDPS(nID, flDamage, nDamageType, hInflictor, hAttacker)
    if nID == -1 then return end
    if not nDamageType or nDamageType < 1 or nDamageType > 4 then return end

    local hOwner = PlayerResource:GetSelectedHeroEntity(nID)
    local sSource = DPSTracker:GetSourceType(hInflictor, hOwner, hAttacker)

    DPSTracker.hPlayers[nID].Sources[sSource] = (DPSTracker.hPlayers[nID].Sources[sSource] or 0) + flDamage
end

------------------------------------------------------------------------------------------

function DPSTracker:GetRawDamage(nID)
    if nID == -1 then return 0 end
    if DPSTracker.hPlayers[nID] and DPSTracker.hPlayers[nID].RawDamage then
        return DPSTracker.hPlayers[nID].RawDamage
    end

    return 0
end

------------------------------------------------------------------------------------------

function DPSTracker:GetRawDamageTaken(nID)
    if nID == -1 then return 0 end
    if DPSTracker.hPlayers[nID] and DPSTracker.hPlayers[nID].RawDamageTaken then
        return DPSTracker.hPlayers[nID].RawDamageTaken
    end

    return 0
end

------------------------------------------------------------------------------------------

function DPSTracker:LoadTracker()
    CustomGameEventManager:Send_ServerToAllClients("DPSTracker:LoadTracker", {})
end