inner_demon_aura = class({})
LinkLuaModifier( "modifier_inner_demon_aura", "bosses/inner_demon/modifier_inner_demon_aura", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_inner_demon_aura_application", "bosses/inner_demon/modifier_inner_demon_aura_application", LUA_MODIFIER_MOTION_NONE )

--------------------------------------------------------------------------------
-- Passive Modifier
function inner_demon_aura:GetIntrinsicModifierName()
	return "modifier_inner_demon_aura"
end