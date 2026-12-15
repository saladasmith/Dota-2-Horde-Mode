modifier_inner_demon_aura_application = class({})

--------------------------------------------------------------------------------
-- Classifications
function modifier_inner_demon_aura_application:IsHidden()
	return false
end

function modifier_inner_demon_aura_application:IsDebuff()
	return true
end

--------------------------------------------------------------------------------
-- Initializations
function modifier_inner_demon_aura_application:OnCreated( kv )
	-- references
end

function modifier_inner_demon_aura_application:OnRefresh( kv )
	-- references
end

--------------------------------------------------------------------------------
-- Modifier Effects
function modifier_inner_demon_aura_application:CheckState()
	local state = {
		[MODIFIER_STATE_DISARMED] = true,
	}

	return state
end

function modifier_inner_demon_aura_application:GetTexture()
	return "anti_sniper"
end