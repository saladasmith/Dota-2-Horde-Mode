LinkLuaModifier( "modifier_item_horde_ethereal_blade", 			"items/item_horde_ethereal_blade.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_item_horde_ethereal_blade_slow", 	"items/item_horde_ethereal_blade.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_item_horde_ethereal_blade_ethereal", "items/item_horde_ethereal_blade.lua", LUA_MODIFIER_MOTION_NONE )
--------------------------------------------------------------------------------------------------------

if item_horde_ethereal_blade == nil then item_horde_ethereal_blade = class({}) end

------------------------------------------------------------------------------------------

function item_horde_ethereal_blade:Precache(context)
	PrecacheResource("particle", "particles/items_fx/ethereal_blade.vpcf", context)
end

------------------------------------------------------------------------------------------

function item_horde_ethereal_blade:GetIntrinsicModifierName()
	return "modifier_item_horde_ethereal_blade" 
end

------------------------------------------------------------------------------------------

function item_horde_ethereal_blade:GetAOERadius()
	return self:GetSpecialValueFor("radius") 
end

------------------------------------------------------------------------------------------

function item_horde_ethereal_blade:OnSpellStart()
	local hCaster = self:GetCaster()
	local hTarget = self:GetCursorTarget()
	local iSpeed = self:GetSpecialValueFor("projectile_speed")

	local hProjectile = {
		EffectName = "particles/items_fx/ethereal_blade.vpcf",
		Ability = self,
		Source = hCaster,
		bProvidesVision = false,
		Target = hTarget,
		iMoveSpeed = iSpeed,
		bDodgeable = true,
		bReplaceExisting = false,
		iSourceAttachment = DOTA_PROJECTILE_ATTACHMENT_ATTACK_1
	}

	ProjectileManager:CreateTrackingProjectile(hProjectile)

	EmitSoundOn("DOTA_Item.EtherealBlade.Activate", hCaster)
end

------------------------------------------------------------------------------------------

function item_horde_ethereal_blade:OnProjectileHit(hTarget, vLocation)
	if not hTarget then
		return 0
	end
	
	local hCaster = self:GetCaster()
	local iRadius = self:GetSpecialValueFor("radius")
	local flDuration = self:GetSpecialValueFor("duration")
	local flBaseDamage = self:GetSpecialValueFor("blast_damage_base")
	local flAttributeMultiplier = self:GetSpecialValueFor("blast_attribute_multiplier")
	local flAttributeValue = hCaster:GetPrimaryStatValue()

	if hTarget:GetTeamNumber() == hCaster:GetTeamNumber() then
		EmitSoundOn("DOTA_Item.EtherealBlade.Target", hTarget)
		hTarget:AddNewModifier(hCaster, self, "modifier_item_horde_ethereal_blade_ethereal", {duration = flDuration})
	else
		if hTarget:TriggerSpellAbsorb(self) then return nil end

		local hDamageTable = {
			victim = nil,
			attacker = hCaster,
			damage = flBaseDamage + flAttributeValue * flAttributeMultiplier,
			damage_type = DAMAGE_TYPE_MAGICAL,
			ability = self
		}

		local hEnemies = FindUnitsInRadius(hCaster:GetTeamNumber(), hTarget:GetAbsOrigin(), nil, iRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)

		for _, hEnemy in pairs(hEnemies) do
			hEnemy:AddNewModifier(hCaster, self, "modifier_item_horde_ethereal_blade_ethereal", {duration = flDuration * (1 - hEnemy:GetStatusResistance())})
			hEnemy:AddNewModifier(hCaster, self, "modifier_item_horde_ethereal_blade_slow", {duration = flDuration * (1 - hEnemy:GetStatusResistance())})
			hDamageTable.victim = hEnemy

			EmitSoundOn("DOTA_Item.EtherealBlade.Target", hEnemy)
			ApplyDamage(hDamageTable)
		end
	end
end

--------------------------------------------------------------------------------------------------------

if modifier_item_horde_ethereal_blade == nil then modifier_item_horde_ethereal_blade = class({}) end

------------------------------------------------------------------------------------------

function modifier_item_horde_ethereal_blade:IsHidden()		return true end
function modifier_item_horde_ethereal_blade:IsPurgable()	return false end
function modifier_item_horde_ethereal_blade:RemoveOnDeath()	return false end
function modifier_item_horde_ethereal_blade:GetAttributes()	return MODIFIER_ATTRIBUTE_MULTIPLE end

------------------------------------------------------------------------------------------

function modifier_item_horde_ethereal_blade:OnCreated()
	local hAbility = self:GetAbility()

	self.nAgility = hAbility:GetSpecialValueFor("bonus_agility")
	self.nStrength = hAbility:GetSpecialValueFor("bonus_strength")
	self.nIntellect = hAbility:GetSpecialValueFor("bonus_intellect")
	self.nCastRange = hAbility:GetSpecialValueFor("bonus_cast_range")
	self.nDebuffDuration = -hAbility:GetSpecialValueFor("debuff_duration")
end

------------------------------------------------------------------------------------------

function modifier_item_horde_ethereal_blade:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
		MODIFIER_PROPERTY_STATUS_RESISTANCE_CASTER,
		MODIFIER_PROPERTY_CAST_RANGE_BONUS_STACKING
	}
end

------------------------------------------------------------------------------------------

function modifier_item_horde_ethereal_blade:GetModifierBonusStats_Agility()
	return self.nAgility
end

------------------------------------------------------------------------------------------

function modifier_item_horde_ethereal_blade:GetModifierBonusStats_Strength()
	return self.nStrength
end

------------------------------------------------------------------------------------------

function modifier_item_horde_ethereal_blade:GetModifierBonusStats_Intellect()
	return self.nIntellect
end

--------------------------------------------------------------------------------------------------------

function modifier_item_horde_ethereal_blade:GetModifierStatusResistanceCaster()
	return self.nDebuffDuration
end

--------------------------------------------------------------------------------------------------------

function modifier_item_horde_ethereal_blade:GetModifierCastRangeBonusStacking()
	return self.nCastRange
end

--------------------------------------------------------------------------------------------------------

if modifier_item_horde_ethereal_blade_ethereal == nil then modifier_item_horde_ethereal_blade_ethereal = class({}) end

------------------------------------------------------------------------------------------

function modifier_item_horde_ethereal_blade_ethereal:IsHidden()			return false end
function modifier_item_horde_ethereal_blade_ethereal:IsPurgable()		return true end
function modifier_item_horde_ethereal_blade_ethereal:RemoveOnDeath()	return true end
function modifier_item_horde_ethereal_blade_ethereal:GetAttributes()	return MODIFIER_ATTRIBUTE_NONE end

------------------------------------------------------------------------------------------

function modifier_item_horde_ethereal_blade_ethereal:OnCreated(kv)
	self.flMagicResistanceReduction = self:GetAbility():GetSpecialValueFor("ethereal_damage_bonus")
end

------------------------------------------------------------------------------------------

function modifier_item_horde_ethereal_blade_ethereal:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MAGICAL_RESISTANCE_DECREPIFY_UNIQUE,
		MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_PHYSICAL
	}
end

------------------------------------------------------------------------------------------

function modifier_item_horde_ethereal_blade_ethereal:CheckState()
	return {
		[MODIFIER_STATE_DISARMED] = true,
		[MODIFIER_STATE_ATTACK_IMMUNE] = true
	}
end

------------------------------------------------------------------------------------------

function modifier_item_horde_ethereal_blade_ethereal:GetModifierMagicalResistanceDecrepifyUnique()
	return self.flMagicResistanceReduction
end

------------------------------------------------------------------------------------------

function modifier_item_horde_ethereal_blade_ethereal:GetAbsoluteNoDamagePhysical()
	return 1
end

------------------------------------------------------------------------------------------

function modifier_item_horde_ethereal_blade_ethereal:GetStatusEffectName()
	return "particles/status_fx/status_effect_ghost.vpcf"
end

--------------------------------------------------------------------------------------------------------

if modifier_item_horde_ethereal_blade_slow == nil then modifier_item_horde_ethereal_blade_slow = class({}) end

------------------------------------------------------------------------------------------

function modifier_item_horde_ethereal_blade_slow:IsHidden()			return false end
function modifier_item_horde_ethereal_blade_slow:IsPurgable()		return true end
function modifier_item_horde_ethereal_blade_slow:RemoveOnDeath()	return true end
function modifier_item_horde_ethereal_blade_slow:GetAttributes()	return MODIFIER_ATTRIBUTE_NONE end

------------------------------------------------------------------------------------------

function modifier_item_horde_ethereal_blade_slow:OnCreated(kv)
	self.flMoveSpeed = self:GetAbility():GetSpecialValueFor("blast_movement_slow")
end

------------------------------------------------------------------------------------------

function modifier_item_horde_ethereal_blade_slow:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
	}
end

------------------------------------------------------------------------------------------

function modifier_item_horde_ethereal_blade_slow:GetModifierMoveSpeedBonus_Percentage()
	return self.flMoveSpeed
end
