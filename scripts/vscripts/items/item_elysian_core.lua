LinkLuaModifier("modifier_item_elysian_core", 			"items/item_elysian_core", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_elysian_core_buff", 		"items/item_elysian_core.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_elysian_core_slow", 		"items/item_elysian_core.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_elysian_core_debuff", 	"items/item_elysian_core.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_elysian_core_ethereal", 	"items/item_elysian_core.lua", LUA_MODIFIER_MOTION_NONE)

------------------------------------------------------------------------------------------------------

if item_elysian_core == nil then item_elysian_core = class({}) end

------------------------------------------------------------------------------------------

function item_elysian_core:Precache(context)
	PrecacheResource("particle", "particles/items_fx/ethereal_blade.vpcf", context)
end

------------------------------------------------------------------------------------------------------

function item_elysian_core:GetIntrinsicModifierName()
	return "modifier_item_elysian_core" 
end

------------------------------------------------------------------------------------------

function item_elysian_core:GetAOERadius()
	return self:GetSpecialValueFor("radius") 
end

------------------------------------------------------------------------------------------

function item_elysian_core:OnSpellStart()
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

	EmitSoundOn("DOTA_Item.ElysianCore.Cast", hCaster)
end

------------------------------------------------------------------------------------------

function item_elysian_core:OnProjectileHit(hTarget, vLocation)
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
		hTarget:AddNewModifier(hCaster, self, "modifier_item_elysian_core_ethereal", {duration = flDuration})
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
			hEnemy:AddNewModifier(hCaster, self, "modifier_item_elysian_core_ethereal", {duration = flDuration * (1 - hEnemy:GetStatusResistance())})
			hEnemy:AddNewModifier(hCaster, self, "modifier_item_elysian_core_slow", {duration = flDuration * (1 - hEnemy:GetStatusResistance())})
			hDamageTable.victim = hEnemy

			EmitSoundOn("DOTA_Item.EtherealBlade.Target", hEnemy)
			ApplyDamage(hDamageTable)
		end
	end
end

------------------------------------------------------------------------------------------------------

if modifier_item_elysian_core == nil then modifier_item_elysian_core = class({}) end

------------------------------------------------------------------------------------------------------

function modifier_item_elysian_core:IsHidden()			return true end
function modifier_item_elysian_core:IsPurgable()		return false end
function modifier_item_elysian_core:RemoveOnDeath()		return false end
function modifier_item_elysian_core:GetAttributes()		return MODIFIER_ATTRIBUTE_MULTIPLE end

------------------------------------------------------------------------------------------------------

function modifier_item_elysian_core:OnCreated()
	local hAbility = self:GetAbility()

	self.nAllAttributes = hAbility:GetSpecialValueFor("all_attributes")

	self.nCooldownReduction = hAbility:GetSpecialValueFor("bonus_cooldown")
	self.nHealth = hAbility:GetSpecialValueFor("bonus_health")
	self.nMana = hAbility:GetSpecialValueFor("bonus_mana")
	self.flManaRegen = hAbility:GetSpecialValueFor("bonus_mana_regen")
	self.nCastRange = hAbility:GetSpecialValueFor("bonus_cast_range")
	self.nDebuffDuration = -hAbility:GetSpecialValueFor("debuff_duration")

	self.nThreshold = hAbility:GetSpecialValueFor("elysian_threshold")
	self.nProcChance = hAbility:GetSpecialValueFor("elysian_chance")
	self.flElysianMult = hAbility:GetSpecialValueFor("elysian_damage_mult")
	
	
	if IsServer() then
		for _, hModifier in pairs(self:GetParent():FindAllModifiersByName(self:GetName())) do
			hModifier:GetAbility():SetSecondaryCharges(_)
		end
	end
end

------------------------------------------------------------------------------------------------------

function modifier_item_elysian_core:OnDestroy()
	if IsServer() then
		for _, mod in pairs(self:GetParent():FindAllModifiersByName(self:GetName())) do
			mod:GetAbility():SetSecondaryCharges(_)
		end
	end
end

------------------------------------------------------------------------------------------------------

function modifier_item_elysian_core:DeclareFunctions()
	return {
		-- Oct
		MODIFIER_PROPERTY_COOLDOWN_PERCENTAGE,
		MODIFIER_PROPERTY_HEALTH_BONUS,
		MODIFIER_PROPERTY_MANA_BONUS,
		MODIFIER_PROPERTY_MANA_REGEN_CONSTANT,

		--Eblade
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
		MODIFIER_PROPERTY_STATUS_RESISTANCE_CASTER,
		MODIFIER_PROPERTY_CAST_RANGE_BONUS_STACKING,

		--Elysian
		MODIFIER_EVENT_ON_TAKEDAMAGE
	}
end

------------------------------------------------------------------------------------------------------

function modifier_item_elysian_core:OnTakeDamage(params)
	if not IsServer() then return end

	local hAbility = self:GetAbility()
	local hAttacker = params.attacker
	local hTarget = params.unit
	local flDamage = params.damage
	local nCategory = params.damage_category
	local nFlags = params.damage_flags
	
	if hAttacker ~= self:GetParent() or not hAbility or not hTarget or hAttacker:GetTeamNumber() == hTarget:GetTeamNumber() or hAttacker:IsIllusion() then
		return 0
	end

	if hTarget:IsBuilding() or hTarget:IsOther() or flDamage < self.nThreshold then
		return 0
	end

	if hAbility:GetSecondaryCharges() ~= 1 then
		return 0
	end

	if bit.band(nFlags, DOTA_DAMAGE_FLAG_REFLECTION ) == DOTA_DAMAGE_FLAG_REFLECTION then
		return 0
	end

	if nCategory ~= DOTA_DAMAGE_CATEGORY_SPELL or not RollPseudoRandom(self.nProcChance, hAttacker) then
		return 0
	end

	local nDamage = math.floor(hAttacker:GetPrimaryStatValue() * self.flElysianMult)

	ApplyDamage{
		victim = hTarget,
		attacker = hAttacker,
		damage = nDamage,
		damage_type = DAMAGE_TYPE_MAGICAL,
		ability = hAbility
	}

	EmitSoundOn("DOTA_Item.ElysianCore.Proc", hTarget)
	local nImpactFX = ParticleManager:CreateParticle("particles/items/elysian_grace.vpcf", PATTACH_ABSORIGIN_FOLLOW, hAttacker)
	ParticleManager:SetParticleControl(nImpactFX, 1, hTarget:GetAbsOrigin())
	ParticleManager:ReleaseParticleIndex(nImpactFX)
end

------------------------------------------------------------------------------------------------------

function modifier_item_elysian_core:GetModifierPercentageCooldown()
	if self:GetAbility() and self:GetAbility():GetSecondaryCharges() == 1 then
		return self.nCooldownReduction
	end
end

------------------------------------------------------------------------------------------------------

function modifier_item_elysian_core:GetModifierHealthBonus()
	return self.nHealth
end

------------------------------------------------------------------------------------------------------

function modifier_item_elysian_core:GetModifierManaBonus()
	return self.nMana
end

------------------------------------------------------------------------------------------------------

function modifier_item_elysian_core:GetModifierConstantManaRegen()
	return self.flManaRegen
end

------------------------------------------------------------------------------------------

function modifier_item_elysian_core:GetModifierBonusStats_Agility()
	return self.nAllAttributes
end

------------------------------------------------------------------------------------------

function modifier_item_elysian_core:GetModifierBonusStats_Strength()
	return self.nAllAttributes
end

------------------------------------------------------------------------------------------

function modifier_item_elysian_core:GetModifierBonusStats_Intellect()
	return self.nAllAttributes
end

--------------------------------------------------------------------------------------------------------

function modifier_item_elysian_core:GetModifierStatusResistanceCaster()
	return self.nDebuffDuration
end

--------------------------------------------------------------------------------------------------------

function modifier_item_elysian_core:GetModifierCastRangeBonusStacking()
	return self.nCastRange
end

--------------------------------------------------------------------------------------------------------

if modifier_item_elysian_core_ethereal == nil then modifier_item_elysian_core_ethereal = class({}) end

------------------------------------------------------------------------------------------

function modifier_item_elysian_core_ethereal:IsHidden()			return false end
function modifier_item_elysian_core_ethereal:IsPurgable()		return true end
function modifier_item_elysian_core_ethereal:RemoveOnDeath()	return true end
function modifier_item_elysian_core_ethereal:GetAttributes()	return MODIFIER_ATTRIBUTE_NONE end

------------------------------------------------------------------------------------------

function modifier_item_elysian_core_ethereal:OnCreated(kv)
	self.flMagicResistanceReduction = self:GetAbility():GetSpecialValueFor("ethereal_damage_bonus")
end

------------------------------------------------------------------------------------------

function modifier_item_elysian_core_ethereal:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MAGICAL_RESISTANCE_DECREPIFY_UNIQUE,
		MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_PHYSICAL
	}
end

------------------------------------------------------------------------------------------

function modifier_item_elysian_core_ethereal:CheckState()
	return {
		[MODIFIER_STATE_DISARMED] = true,
		[MODIFIER_STATE_ATTACK_IMMUNE] = true
	}
end

------------------------------------------------------------------------------------------

function modifier_item_elysian_core_ethereal:GetModifierMagicalResistanceDecrepifyUnique()
	return self.flMagicResistanceReduction
end

------------------------------------------------------------------------------------------

function modifier_item_elysian_core_ethereal:GetAbsoluteNoDamagePhysical()
	return 1
end

------------------------------------------------------------------------------------------

function modifier_item_elysian_core_ethereal:GetStatusEffectName()
	return "particles/status_fx/status_effect_ghost.vpcf"
end

--------------------------------------------------------------------------------------------------------

if modifier_item_elysian_core_slow == nil then modifier_item_elysian_core_slow = class({}) end

------------------------------------------------------------------------------------------

function modifier_item_elysian_core_slow:IsHidden()			return false end
function modifier_item_elysian_core_slow:IsPurgable()		return true end
function modifier_item_elysian_core_slow:RemoveOnDeath()	return true end
function modifier_item_elysian_core_slow:GetAttributes()	return MODIFIER_ATTRIBUTE_NONE end

------------------------------------------------------------------------------------------

function modifier_item_elysian_core_slow:OnCreated(kv)
	self.flMoveSpeed = self:GetAbility():GetSpecialValueFor("blast_movement_slow")
end

------------------------------------------------------------------------------------------

function modifier_item_elysian_core_slow:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
	}
end

------------------------------------------------------------------------------------------

function modifier_item_elysian_core_slow:GetModifierMoveSpeedBonus_Percentage()
	return self.flMoveSpeed
end