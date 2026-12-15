ancient_global_ending_state = class({})
modifier_ancient_global_ending_state_winner = class({})
modifier_ancient_global_ending_state_loser = class({})

-----------------------------------------------------------------------------------------------------------------------------

function modifier_ancient_global_ending_state_winner:IsDebuff()				return false end
function modifier_ancient_global_ending_state_winner:IsPurgable()			return false end
function modifier_ancient_global_ending_state_winner:IsPurgeException()		return false end
function modifier_ancient_global_ending_state_winner:IsHidden()				return true end
function modifier_ancient_global_ending_state_winner:RemoveOnDeath()		return false end
function modifier_ancient_global_ending_state_winner:IsPermanent()		    return true end
function modifier_ancient_global_ending_state_winner:GetAttributes()        return MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE + MODIFIER_ATTRIBUTE_PERMANENT end

-----------------------------------------------------------------------------------------------------------------------------

function modifier_ancient_global_ending_state_winner:OnCreated(kv)
    local hParent = self:GetParent()
    if hParent.Stop then
        hParent:Stop()
    end

    if hParent.StartGesture then
        hParent:StartGesture(ACT_DOTA_VICTORY)
    end

    if IsServer() then
        self:StartIntervalThink(2)
    end
end

-----------------------------------------------------------------------------------------------------------------------------

function modifier_ancient_global_ending_state_winner:OnIntervalThink()
    self:GetParent():StartGesture(ACT_DOTA_VICTORY)
end

-----------------------------------------------------------------------------------------------------------------------------

function modifier_ancient_global_ending_state_winner:CheckState()
    return {
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_ROOTED] = true,
        --[MODIFIER_STATE_SILENCED] = true,
        [MODIFIER_STATE_DISARMED] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true
    }
end

-----------------------------------------------------------------------------------------------------------------------------

function modifier_ancient_global_ending_state_winner:DeclareFunctions()
    return {MODIFIER_PROPERTY_DISABLE_TURNING}
end

-----------------------------------------------------------------------------------------------------------------------------

function modifier_ancient_global_ending_state_winner:GetModifierDisableTurning()
    return 1
end

-----------------------------------------------------------------------------------------------------------------------------

function modifier_ancient_global_ending_state_winner:GetPriority()
    return MODIFIER_PRIORITY_SUPER_ULTRA + 10001
end

-----------------------------------------------------------------------------------------------------------------------------

function modifier_ancient_global_ending_state_loser:IsDebuff()          return false end
function modifier_ancient_global_ending_state_loser:IsPurgable()        return false end
function modifier_ancient_global_ending_state_loser:IsPurgeException()  return false end
function modifier_ancient_global_ending_state_loser:IsHidden() 			return true end
function modifier_ancient_global_ending_state_loser:RemoveOnDeath()		return false end
function modifier_ancient_global_ending_state_loser:IsPermanent()       return true end
function modifier_ancient_global_ending_state_loser:GetAttributes()     return MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE + MODIFIER_ATTRIBUTE_PERMANENT end

-----------------------------------------------------------------------------------------------------------------------------

function modifier_ancient_global_ending_state_loser:OnCreated(kv)
    local hParent = self:GetParent()
    if hParent.Stop then
        hParent:Stop()
    end
    if hParent.StartGesture then
        hParent:StartGesture(ACT_DOTA_DEFEAT)
    end

    if IsServer() then
        self:StartIntervalThink(2)
    end
end

-----------------------------------------------------------------------------------------------------------------------------

function modifier_ancient_global_ending_state_loser:OnIntervalThink()
    self:GetParent():StartGesture(ACT_DOTA_DEFEAT)
end

-----------------------------------------------------------------------------------------------------------------------------

function modifier_ancient_global_ending_state_loser:CheckState()
    return {
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_ROOTED] = true,
        --[MODIFIER_STATE_SILENCED] = true,
        [MODIFIER_STATE_DISARMED] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true
    }
end


function modifier_ancient_global_ending_state_loser:DeclareFunctions()
    return {MODIFIER_PROPERTY_DISABLE_TURNING}
end

-----------------------------------------------------------------------------------------------------------------------------

function modifier_ancient_global_ending_state_loser:GetModifierDisableTurning()
    return 1
end

-----------------------------------------------------------------------------------------------------------------------------

function modifier_ancient_global_ending_state_loser:GetPriority()
    return MODIFIER_PRIORITY_SUPER_ULTRA + 10001
end