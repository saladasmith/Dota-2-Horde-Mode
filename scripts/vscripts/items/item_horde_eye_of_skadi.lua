-----------------------------------------------------------------------------------------------------------
--	Item Definition
-----------------------------------------------------------------------------------------------------------
if item_horde_eye_of_skadi == nil then item_horde_eye_of_skadi = class({}) end
LinkLuaModifier( "modifier_item_horde_eye_of_skadi", "items/item_horde_eye_of_skadi.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_item_horde_eye_of_skadi_debuff", "items/item_horde_eye_of_skadi.lua", LUA_MODIFIER_MOTION_NONE )


function item_horde_eye_of_skadi:Precache( context )
	PrecacheResource( "particle", "particles/items2_fx/skadi_projectile.vpcf", context )
	PrecacheResource( "particle", "particles/status_fx/status_effect_frost_lich.vpcf", context )
end

function item_horde_eye_of_skadi:GetIntrinsicModifierName()
	return "modifier_item_horde_eye_of_skadi" 
end



if modifier_item_horde_eye_of_skadi == nil then modifier_item_horde_eye_of_skadi = class({}) end


function modifier_item_horde_eye_of_skadi:IsHidden()		return true end
function modifier_item_horde_eye_of_skadi:IsPurgable()		return false end
function modifier_item_horde_eye_of_skadi:RemoveOnDeath()	return false end
function modifier_item_horde_eye_of_skadi:GetAttributes()	return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_item_horde_eye_of_skadi:OnCreated()
	if not self:GetAbility() then self:Destroy() return end
	self.ability = self:GetAbility()
	self.aoe = self.ability:GetSpecialValueFor("splash_radius")
	self.bonus_stats = self.ability:GetSpecialValueFor("bonus_attributes")
	self.bonus_hp = self.ability:GetSpecialValueFor("bonus_hp")
	self.bonus_mana = self.ability:GetSpecialValueFor("bonus_mana")
	self.duration = self.ability:GetSpecialValueFor("cold_duration")
	self.splash_damage = self.ability:GetSpecialValueFor("splash_damage")

	if IsServer() then
		self.hDamageTable = {
			ability = self:GetAbility(),
			attacker = self:GetParent(),
			damage = self.splash_damage,
			damage_type = DAMAGE_TYPE_MAGICAL,
			victim = nil
		}
	end
end

function modifier_item_horde_eye_of_skadi:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,

		MODIFIER_PROPERTY_HEALTH_BONUS,
		MODIFIER_PROPERTY_MANA_BONUS,

		MODIFIER_PROPERTY_PROJECTILE_NAME,
		MODIFIER_EVENT_ON_ATTACK_LANDED
	}
end

function modifier_item_horde_eye_of_skadi:GetModifierBonusStats_Agility()
	return self.bonus_stats
end

function modifier_item_horde_eye_of_skadi:GetModifierBonusStats_Strength()
	return self.bonus_stats
end

function modifier_item_horde_eye_of_skadi:GetModifierBonusStats_Intellect()
	return self.bonus_stats
end

function modifier_item_horde_eye_of_skadi:GetModifierHealthBonus()
	return self.bonus_hp
end

function modifier_item_horde_eye_of_skadi:GetModifierManaBonus()
	return self.bonus_mana
end


function modifier_item_horde_eye_of_skadi:OnAttackLanded(params)
	if IsServer() then
		local hAttacker = params.attacker
		local hTarget = params.target
		local hAbility = self:GetAbility()

		if hAttacker ~= self:GetParent() or not hTarget or not hAbility then
			return 0
		end

		if hTarget:IsBuilding() or hTarget:IsOther() then
			return 0
		end

		local enemies = FindUnitsInRadius(hAttacker:GetTeamNumber(), hTarget:GetAbsOrigin(), nil, self.aoe, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false )
		for _,enemy in pairs(enemies) do
			if enemy ~= nil then
				enemy:AddNewModifier(hAttacker, hAbility, "modifier_item_horde_eye_of_skadi_debuff", {duration = self.duration * (1 - enemy:GetStatusResistance())})
				self.hDamageTable.victim = enemy
				ApplyDamage(self.hDamageTable)
			end
		end
	end
end

function modifier_item_horde_eye_of_skadi:GetModifierProjectileName()
	if self:CanUseProjectile() then
		return "particles/items2_fx/skadi_projectile.vpcf"
	end
end

function modifier_item_horde_eye_of_skadi:CanUseProjectile()
	local hAttacker = self:GetParent()

	if hAttacker:HasModifier("modifier_item_horde_lance") then
		local lance_mod = hAttacker:FindModifierByName("modifier_item_horde_lance")
		if lance_mod.split_shot_target == true and lance_mod.global_apply_modifiers == false then 
			return false
		end
	end

	return true
end

----------------------------------------------------------------------------------------------------

if modifier_item_horde_eye_of_skadi_debuff == nil then modifier_item_horde_eye_of_skadi_debuff = class({}) end

----------------------------------------------------------------------------------------------------

function modifier_item_horde_eye_of_skadi_debuff:IsDebuff()			return true end
function modifier_item_horde_eye_of_skadi_debuff:IsPurgable()		return true end
function modifier_item_horde_eye_of_skadi_debuff:RemoveOnDeath()	return true end

----------------------------------------------------------------------------------------------------

function modifier_item_horde_eye_of_skadi_debuff:GetTexture()	
	return "item_skadi"
end

----------------------------------------------------------------------------------------------------

function modifier_item_horde_eye_of_skadi_debuff:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
		MODIFIER_PROPERTY_ATTACKSPEED_PERCENTAGE,

		MODIFIER_PROPERTY_HEAL_AMPLIFY_PERCENTAGE_TARGET,
		MODIFIER_PROPERTY_HP_REGEN_AMPLIFY_PERCENTAGE,
		MODIFIER_PROPERTY_LIFESTEAL_AMPLIFY_PERCENTAGE,
		MODIFIER_PROPERTY_SPELL_LIFESTEAL_AMPLIFY_PERCENTAGE,
	}
end

----------------------------------------------------------------------------------------------------

function modifier_item_horde_eye_of_skadi_debuff:OnCreated()
	if not self:GetAbility() then self:Destroy() return end
	local ability = self:GetAbility()
	
	self.degen = -ability:GetSpecialValueFor("cold_degen")

	self.move_slow = ability:GetSpecialValueFor("cold_move_slow")
	self.attack_slow = ability:GetSpecialValueFor("cold_attack_slow")
end

----------------------------------------------------------------------------------------------------

function modifier_item_horde_eye_of_skadi_debuff:OnRefresh()
	self:OnCreated()
end

----------------------------------------------------------------------------------------------------

function modifier_item_horde_eye_of_skadi_debuff:GetModifierMoveSpeedBonus_Percentage()
	return self.move_slow
end

----------------------------------------------------------------------------------------------------

function modifier_item_horde_eye_of_skadi_debuff:GetModifierAttackSpeedPercentage()
	return self.attack_slow
end

----------------------------------------------------------------------------------------------------

function modifier_item_horde_eye_of_skadi_debuff:GetModifierHealAmplify_PercentageTarget( params )
	return self.degen
end

--------------------------------------------------------------------------------

function modifier_item_horde_eye_of_skadi_debuff:GetModifierHPRegenAmplify_Percentage( params )
	return self.degen
end

--------------------------------------------------------------------------------

function modifier_item_horde_eye_of_skadi_debuff:GetModifierLifestealRegenAmplify_Percentage( params )
	return self.degen
end

--------------------------------------------------------------------------------

function modifier_item_horde_eye_of_skadi_debuff:GetModifierSpellLifestealRegenAmplify_Percentage( params )
	return self.degen
end

----------------------------------------------------------------------------------------------------

function modifier_item_horde_eye_of_skadi_debuff:GetStatusEffectName()
	return "particles/status_fx/status_effect_frost_lich.vpcf"
end

----------------------------------------------------------------------------------------------------

function modifier_item_horde_eye_of_skadi_debuff:StatusEffectPriority()
	return 10
end