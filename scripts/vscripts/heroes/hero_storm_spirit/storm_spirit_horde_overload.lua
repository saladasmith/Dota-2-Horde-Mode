LinkLuaModifier("modifier_storm_spirit_horde_overload_passive", 	"heroes/hero_storm_spirit/storm_spirit_horde_overload.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_storm_spirit_horde_overload", 			"heroes/hero_storm_spirit/storm_spirit_horde_overload.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_storm_spirit_horde_electric_rave", 		"heroes/hero_storm_spirit/storm_spirit_horde_overload.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_storm_spirit_horde_overload_debuff", 		"heroes/hero_storm_spirit/storm_spirit_horde_overload.lua", LUA_MODIFIER_MOTION_NONE)
--------------------------------------------------------------------------------

storm_spirit_horde_overload = class({})
--------------------------------------------------------------------------------

function storm_spirit_horde_overload:Precache( context )
    PrecacheResource("particle", "particles/units/heroes/hero_stormspirit/stormspirit_overload_discharge.vpcf", context)
end

--------------------------------------------------------------------------------

function storm_spirit_horde_overload:GetIntrinsicModifierName()
    return "modifier_storm_spirit_horde_overload_passive"
end

--------------------------------------------------------------------------------

function storm_spirit_horde_overload:GetBehavior()
	if self:GetCaster():HasShard() then
		return DOTA_ABILITY_BEHAVIOR_NO_TARGET + DOTA_ABILITY_BEHAVIOR_IMMEDIATE
	else
		return self.BaseClass.GetBehavior(self)
	end
end

--------------------------------------------------------------------------------

function storm_spirit_horde_overload:GetManaCost(iLevel)
	if self:GetCaster():HasShard() then
		return self:GetSpecialValueFor("shard_manacost")
	else
		return self.BaseClass.GetManaCost(self, iLevel)
	end
end

--------------------------------------------------------------------------------

function storm_spirit_horde_overload:GetCooldown(iLevel)
	if self:GetCaster():HasShard() then
		return self:GetSpecialValueFor("shard_cooldown")
	else
		return self.BaseClass.GetCooldown(self, iLevel)
	end
end

--------------------------------------------------------------------------------

function storm_spirit_horde_overload:OnSpellStart()
	local hCaster = self:GetCaster()
	local nRadius = self:GetSpecialValueFor("shard_activation_radius")
	local nDuration = self:GetSpecialValueFor("shard_activation_duration")

	local hAllies = FindUnitsInRadius(hCaster:GetTeamNumber(), hCaster:GetAbsOrigin(), nil, nRadius, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NOT_ILLUSIONS, 0, false)
	for _, hAlly in pairs (hAllies) do
		hAlly:AddNewModifier(hCaster, self, "modifier_storm_spirit_horde_electric_rave", {duration = nDuration})
	end

	EmitSoundOn("Hero_StormSpirit.ElectricRave", hCaster)
end

--------------------------------------------------------------------------------

function storm_spirit_horde_overload:OnProjectileHit_ExtraData(hTarget, vLocation, hExtra)
	if not hTarget then return end
	local hAttacker = self:GetCaster()
	local nBouncesLeft = hExtra.nBouncesLeft - 1

	local hDamageTable = {
		attacker = hAttacker,
		victim = nil,
		damage = self:GetSpecialValueFor("overload_damage") + hAttacker:GetTalentValue("special_bonus_unique_storm_spirit_6") + hExtra.nDamage,
		damage_type = self:GetAbilityDamageType(),
		damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION + DOTA_DAMAGE_FLAG_NO_SPELL_LIFESTEAL + DOTA_DAMAGE_FLAG_SECONDARY_PROJECTILE_ATTACK + DOTA_DAMAGE_FLAG_MAGIC_AUTO_ATTACK,
		ability = self
	}

	local hEnemies = FindUnitsInRadius(hAttacker:GetTeamNumber(), hTarget:GetAbsOrigin(), nil, self:GetSpecialValueFor("overload_aoe"), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)
	for _, hEnemy in pairs(hEnemies) do
		hDamageTable.victim = hEnemy
		ApplyDamage(hDamageTable)
	end

	EmitSoundOn("Hero_StormSpirit.Overload", hTarget)
	ParticleManager:ReleaseParticleIndex(
		ParticleManager:CreateParticle("particles/units/heroes/hero_stormspirit/stormspirit_overload_discharge.vpcf", PATTACH_ABSORIGIN, hTarget)
	)

	if nBouncesLeft > 0 then
		hEnemies = FindUnitsInRadius(hAttacker:GetTeamNumber(), hTarget:GetAbsOrigin(), nil, 700, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS, FIND_CLOSEST, false)
		if #hEnemies > 1 then
			ProjectileManager:CreateTrackingProjectile({
				EffectName = "particles/units/heroes/hero_stormspirit/stormspirit_base_attack.vpcf",
				Ability = self,
				Source = hTarget,
				bProvidesVision = false,
				Target = hEnemies[2],
				iMoveSpeed = hAttacker:GetProjectileSpeed(),
				bDodgeable = true,
				bReplaceExisting = false,
				iSourceAttachment = DOTA_PROJECTILE_ATTACHMENT_HITLOCATION,
				bIsAttack = true,
				ExtraData = {
					nBouncesLeft = nBouncesLeft,
					nDamage = hExtra.nDamage
				}
			})
		end
	end
end

--------------------------------------------------------------------------------

modifier_storm_spirit_horde_overload_passive = class({})

--------------------------------------------------------------------------------

function modifier_storm_spirit_horde_overload_passive:IsPurgable()	return false end
function modifier_storm_spirit_horde_overload_passive:IsHidden()	return true end

--------------------------------------------------------------------------------

function modifier_storm_spirit_horde_overload_passive:OnCreated(kv)
	if self:GetParent():IsIllusion() then
		self:Destroy()
		return
	end
end

--------------------------------------------------------------------------------

function modifier_storm_spirit_horde_overload_passive:DeclareFunctions()
	return {MODIFIER_EVENT_ON_ABILITY_EXECUTED}
end

--------------------------------------------------------------------------------

function modifier_storm_spirit_horde_overload_passive:OnAbilityExecuted(params)
	if IsServer() then
		local hCaster = params.unit
		local hAbility = params.ability

		if hCaster ~= self:GetParent() or hAbility:IsItem() or hAbility:IsCosmetic(hCaster) then return end

		hCaster:AddNewModifier(hCaster, self:GetAbility(), "modifier_storm_spirit_horde_overload", {duration = -1})
	end
end

--------------------------------------------------------------------------------

modifier_storm_spirit_horde_overload = class({})

--------------------------------------------------------------------------------

function modifier_storm_spirit_horde_overload:OnCreated(kv)
	if not IsServer() then return end
	local nOverloadFX = ParticleManager:CreateParticle("particles/units/heroes/hero_stormspirit/stormspirit_overload_ambient.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
	ParticleManager:SetParticleControlEnt(nOverloadFX, 0, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_attack1", Vector(0, 0, 0), true)
	self:AddParticle(nOverloadFX, false, false, -1, false, false)
end

--------------------------------------------------------------------------------

function modifier_storm_spirit_horde_overload:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_ATTACK_LANDED,
		MODIFIER_PROPERTY_ATTACK_RANGE_BONUS,
		MODIFIER_PROPERTY_TRANSLATE_ACTIVITY_MODIFIERS
	}
end

--------------------------------------------------------------------------------

function modifier_storm_spirit_horde_overload:GetModifierAttackRangeBonus()
	return self:GetAbility():GetSpecialValueFor("overload_cast_range")
end

--------------------------------------------------------------------------------

function modifier_storm_spirit_horde_overload:OnAttackLanded(params)
	if not IsServer() then return end
	local hAttacker = params.attacker
	local hTarget = params.target
	local hAbility = self:GetAbility()

	if hAttacker ~= self:GetParent() or not hTarget or hTarget:IsBuilding() or hTarget:IsOther() or params.no_attack_cooldown then
		return
	end

	local hDamageTable = {
		attacker = hAttacker,
		victim = nil,
		damage = hAbility:GetSpecialValueFor("overload_damage") + hAttacker:GetTalentValue("special_bonus_unique_storm_spirit_6"),
		damage_type = hAbility:GetAbilityDamageType(),
		ability = hAbility
	}

	local hEnemies = FindUnitsInRadius(hAttacker:GetTeamNumber(), hTarget:GetAbsOrigin(), nil, hAbility:GetSpecialValueFor("overload_aoe"), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)
	for _, hEnemy in pairs(hEnemies) do
		hDamageTable.victim = hEnemy
		ApplyDamage(hDamageTable)
	end

	EmitSoundOn("Hero_StormSpirit.Overload", hTarget)
	ParticleManager:ReleaseParticleIndex(
		ParticleManager:CreateParticle("particles/units/heroes/hero_stormspirit/stormspirit_overload_discharge.vpcf", PATTACH_ABSORIGIN, hTarget)
	)

	if hAttacker:HasTalent("special_bonus_unique_storm_spirit_7") then
		hEnemies = FindUnitsInRadius(hAttacker:GetTeamNumber(), hTarget:GetAbsOrigin(), nil, 700, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS, FIND_CLOSEST, false)
		if #hEnemies > 1 then
			ProjectileManager:CreateTrackingProjectile({
				EffectName = "particles/units/heroes/hero_stormspirit/stormspirit_base_attack.vpcf",
				Ability = hAbility,
				Source = hTarget,
				bProvidesVision = false,
				Target = hEnemies[2],
				iMoveSpeed = hAttacker:GetProjectileSpeed(),
				bDodgeable = true,
				bReplaceExisting = false,
				iSourceAttachment = DOTA_PROJECTILE_ATTACHMENT_HITLOCATION,
				bIsAttack = true,
				ExtraData = {
					nBouncesLeft = hAttacker:GetTalentValue("special_bonus_unique_storm_spirit_7"),
					nDamage = params.damage
				}
			})
		end
	end

	self:Destroy()
end

--------------------------------------------------------------------------------

function modifier_storm_spirit_horde_overload:GetActivityTranslationModifiers()
	return "overload"
end

--------------------------------------------------------------------------------

modifier_storm_spirit_horde_electric_rave = class({})

--------------------------------------------------------------------------------

function modifier_storm_spirit_horde_electric_rave:OnCreated(kv)
	local hAbility = self:GetAbility()

	self:SetStackCount(hAbility:GetSpecialValueFor("shard_activation_charges"))
	self.nAttackSpeed = hAbility:GetSpecialValueFor("shard_attack_speed_bonus")
	self.nRadius = hAbility:GetSpecialValueFor("overload_aoe")

	if not IsServer() then return end

	local nOverloadFX = ParticleManager:CreateParticle("particles/units/heroes/hero_stormspirit/stormspirit_overload_ambient.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
	ParticleManager:SetParticleControlEnt(nOverloadFX, 0, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_attack1", Vector(0, 0, 0), true)
	self:AddParticle(nOverloadFX, false, false, -1, false, false)
end

--------------------------------------------------------------------------------

function modifier_storm_spirit_horde_electric_rave:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_ATTACK_RANGE_BONUS,
		MODIFIER_EVENT_ON_ATTACK_LANDED,
		MODIFIER_PROPERTY_TRANSLATE_ACTIVITY_MODIFIERS
	}
end

--------------------------------------------------------------------------------

function modifier_storm_spirit_horde_electric_rave:GetModifierAttackRangeBonus()
	if self:GetParent() == self:GetCaster() then
		return self:GetAbility():GetSpecialValueFor("overload_cast_range")
	end
end

--------------------------------------------------------------------------------

function modifier_storm_spirit_horde_electric_rave:GetModifierAttackSpeedBonus_Constant()
	return self.nAttackSpeed
end

--------------------------------------------------------------------------------

function modifier_storm_spirit_horde_electric_rave:GetActivityTranslationModifiers()
	return "overload"
end

--------------------------------------------------------------------------------

function modifier_storm_spirit_horde_electric_rave:OnAttackLanded(params)
	if not IsServer() then return end
	local hAttacker = params.attacker
	local hTarget = params.target
	local hAbility = self:GetAbility()

	if hAttacker ~= self:GetParent() or not hTarget or hTarget:IsBuilding() or hTarget:IsOther() then
		return
	end

	local hDamageTable = {
		attacker = hAttacker,
		victim = nil,
		damage = hAbility:GetSpecialValueFor("overload_damage") + hAttacker:GetTalentValue("special_bonus_unique_storm_spirit_6"),
		damage_type = hAbility:GetAbilityDamageType(),
		ability = hAbility
	}

	local hEnemies = FindUnitsInRadius(hAttacker:GetTeamNumber(), hTarget:GetAbsOrigin(), nil, self.nRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)
	for _, hEnemy in pairs(hEnemies) do
		hDamageTable.victim = hEnemy
		ApplyDamage(hDamageTable)
	end

	EmitSoundOn("Hero_StormSpirit.Overload", hTarget)
	ParticleManager:ReleaseParticleIndex(
		ParticleManager:CreateParticle("particles/units/heroes/hero_stormspirit/stormspirit_overload_discharge.vpcf", PATTACH_ABSORIGIN, hTarget)
	)

	if hAttacker == self:GetCaster() and hAttacker:HasTalent("special_bonus_unique_storm_spirit_7") then
		hEnemies = FindUnitsInRadius(hAttacker:GetTeamNumber(), hTarget:GetAbsOrigin(), nil, 700, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS, FIND_CLOSEST, false)
		if #hEnemies > 1 then
			ProjectileManager:CreateTrackingProjectile({
				EffectName = "particles/units/heroes/hero_stormspirit/stormspirit_base_attack.vpcf",
				Ability = hAbility,
				Source = hTarget,
				bProvidesVision = false,
				Target = hEnemies[2],
				iMoveSpeed = hAttacker:GetProjectileSpeed(),
				bDodgeable = true,
				bReplaceExisting = false,
				iSourceAttachment = DOTA_PROJECTILE_ATTACHMENT_HITLOCATION,
				bIsAttack = true,
				ExtraData = {
					nBouncesLeft = hAttacker:GetTalentValue("special_bonus_unique_storm_spirit_7"),
					nDamage = params.damage
				}
			})
		end
	end

	if not params.no_attack_cooldown then
		self:DecrementStackCount()
	end

	if self:GetStackCount() < 1 then
		self:Destroy()
	end
end

--------------------------------------------------------------------------------

modifier_storm_spirit_horde_overload_debuff = class({})

--------------------------------------------------------------------------------

function modifier_storm_spirit_horde_overload_debuff:IsPurgable()	return true end

--------------------------------------------------------------------------------

function modifier_storm_spirit_horde_overload_debuff:OnCreated(kv)
	local hAbility = self:GetAbility()

	self.nMoveSlow = -hAbility:GetSpecialValueFor("overload_move_slow")
	self.nAttackSlow = -hAbility:GetSpecialValueFor("overload_attack_slow")
end

--------------------------------------------------------------------------------

function modifier_storm_spirit_horde_overload_debuff:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
	}
end

--------------------------------------------------------------------------------

function modifier_storm_spirit_horde_overload_debuff:GetModifierAttackSpeedBonus_Constant()
	return self.nAttackSlow
end

--------------------------------------------------------------------------------

function modifier_storm_spirit_horde_overload_debuff:GetModifierMoveSpeedBonus_Percentage()
	return self.nMoveSlow
end