LinkLuaModifier( "modifier_viper_poison_attack_talent", "heroes/hero_viper/viper_poison_attack_talent.lua", LUA_MODIFIER_MOTION_NONE )
--Abilities
if viper_poison_attack_talent == nil then
	viper_poison_attack_talent = class({})
end
function viper_poison_attack_talent:GetIntrinsicModifierName()
	return "modifier_viper_poison_attack_talent"
end
---------------------------------------------------------------------
--Modifiers
if modifier_viper_poison_attack_talent == nil then
	modifier_viper_poison_attack_talent = class({})
end
function modifier_viper_poison_attack_talent:OnCreated(params)
	if IsServer() then
	end
end
function modifier_viper_poison_attack_talent:OnRefresh(params)
	if IsServer() then
	end
end
function modifier_viper_poison_attack_talent:OnDestroy()
	if IsServer() then
	end
end
function modifier_viper_poison_attack_talent:DeclareFunctions()
	return {
	}
end