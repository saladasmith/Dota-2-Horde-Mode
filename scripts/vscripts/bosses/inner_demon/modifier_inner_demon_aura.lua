modifier_inner_demon_aura = class({})

--------------------------------------------------------------------------------
-- Classifications
function modifier_inner_demon_aura:IsHidden()
	return false
end

--------------------------------------------------------------------------------
-- Aura
function modifier_inner_demon_aura:IsAura()
	return true
end

function modifier_inner_demon_aura:GetModifierAura()
	return "modifier_inner_demon_aura_application"
end

function modifier_inner_demon_aura:GetAuraRadius()
	return 800
end

function modifier_inner_demon_aura:GetAuraSearchTeam()
	return DOTA_UNIT_TARGET_TEAM_ENEMY
end

function modifier_inner_demon_aura:GetAuraSearchType()
	local enemies = FindUnitsInRadius( self:GetCaster():GetTeam(), self:GetCaster():GetAbsOrigin(), nil, 800, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NOT_SUMMONED + DOTA_UNIT_TARGET_FLAG_NOT_DOMINATED + DOTA_UNIT_TARGET_FLAG_NOT_CREEP_HERO + DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS, FIND_ANY_ORDER, false )
	if #enemies > 0 then
		return DOTA_UNIT_TARGET_NONE
	else
		return DOTA_UNIT_TARGET_ALL
	end
end

function modifier_inner_demon_aura:GetAuraSearchFlags()
	return DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE
end

function modifier_inner_demon_aura:GetAuraEntityReject(hEntity)
	if string.find(hEntity:GetUnitName(), "npc_dota_brewmaster") then
		return true
	end

	return false
end

function modifier_inner_demon_aura:GetTexture()
	return "anti_sniper"
end
--------------------------------------------------------------------------------
-- Initializations
function modifier_inner_demon_aura:OnCreated( kv )
	-- references

end

function modifier_inner_demon_aura:OnRefresh( kv )
	-- references

end