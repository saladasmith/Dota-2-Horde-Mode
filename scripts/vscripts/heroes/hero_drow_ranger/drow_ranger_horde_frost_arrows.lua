LinkLuaModifier("modifier_drow_ranger_horde_frost_arrows", 					"heroes/hero_drow_ranger/drow_ranger_horde_frost_arrows", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_drow_ranger_horde_frost_arrows_slow", 			"heroes/hero_drow_ranger/drow_ranger_horde_frost_arrows", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_drow_ranger_horde_frost_arrows_hypothermia", 		"heroes/hero_drow_ranger/drow_ranger_horde_frost_arrows", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_drow_ranger_horde_frost_arrows_hypothermia_slow", "heroes/hero_drow_ranger/drow_ranger_horde_frost_arrows", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------

drow_ranger_horde_frost_arrows = class({})

--------------------------------------------------------------------------------

function drow_ranger_horde_frost_arrows:Precache( context )
    PrecacheResource("particle", "particles/units/heroes/hero_drow/drow_frost_arrow.vpcf", context)
    PrecacheResource("particle", "particles/status_fx/status_effect_drow_frost_arrow.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_drow/drow_frost_arrow_debuff.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_drow/drow_hypothermia_counter_stack.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_drow/drow_shard_hypothermia_projectile.vpcf", context)
end

--------------------------------------------------------------------------------

function drow_ranger_horde_frost_arrows:GetIntrinsicModifierName()
	return "modifier_drow_ranger_horde_frost_arrows"
end

--------------------------------------------------------------------------------

function drow_ranger_horde_frost_arrows:GetCastRange(vLocation, hTarget)
	return self:GetCaster():Script_GetAttackRange()
end

--------------------------------------------------------------------------------

function drow_ranger_horde_frost_arrows:GetAOERadius()
	return self:GetSpecialValueFor("radius")
end

--------------------------------------------------------------------------------

function drow_ranger_horde_frost_arrows:OnProjectileHit_ExtraData(hTarget, vLocation, extra)
	if not hTarget or not hTarget:IsAlive() then
		return 0
	end

	local caster = self:GetCaster()
	local stacks = extra.stacks
	local shard_stack_explosion_damage = self:GetSpecialValueFor("shard_stack_explosion_damage")
	local shard_slow_duration = self:GetSpecialValueFor("shard_slow_duration")

	local damageTable = {
		attacker = caster,
		victim = hTarget,
		damage = shard_stack_explosion_damage * stacks,
		damage_type = DAMAGE_TYPE_MAGICAL,
		ability = self,
	}
	ApplyDamage(damageTable)
	hTarget:AddNewModifier(caster, self, "modifier_drow_ranger_horde_frost_arrows_hypothermia_slow", {duration = shard_slow_duration * (1 - hTarget:GetStatusResistance())})
	EmitSoundOn("HordeDrowRanger.HypothermiaTarget", hTarget)
end

--------------------------------------------------------------------------------

function drow_ranger_horde_frost_arrows:OnInventoryContentsChanged()
	local hIntrinsic = self:GetCaster():FindModifierByName(self:GetIntrinsicModifierName())

	if hIntrinsic then
		hIntrinsic:OnRefresh()
	end
end

--------------------------------------------------------------------------------

modifier_drow_ranger_horde_frost_arrows = class({})

function modifier_drow_ranger_horde_frost_arrows:IsPurgable()	return false end
function modifier_drow_ranger_horde_frost_arrows:IsHidden()		return true end

--------------------------------------------------------------------------------

function modifier_drow_ranger_horde_frost_arrows:OnCreated( kv )
	if not IsServer() then return end

	if self:GetParent():IsIllusion() then
		self:Destroy()
		return
	end

	local hAbility = self:GetAbility()

	self.damage = hAbility:GetSpecialValueFor("damage")
	self.radius = hAbility:GetSpecialValueFor("radius")
	self.duration = hAbility:GetDuration()
	self.shard_hypothermia_duration = hAbility:GetSpecialValueFor("shard_hypothermia_duration")
	self.shard_bonus_damage = hAbility:GetSpecialValueFor("shard_bonus_damage")
	self.attack_records = {}

	self.damageTable = {
		attacker = self:GetParent(),
		damage = self.damage,
		damage_type = hAbility:GetAbilityDamageType(),
		ability = hAbility,
	}
end

--------------------------------------------------------------------------------

function modifier_drow_ranger_horde_frost_arrows:OnRefresh( kv )
	if not IsServer() then return end
	local hAbility = self:GetAbility()

	self.damage = hAbility:GetSpecialValueFor("damage")
	self.shard_hypothermia_duration = hAbility:GetSpecialValueFor("shard_hypothermia_duration")
	self.shard_bonus_damage = hAbility:GetSpecialValueFor("shard_bonus_damage")
	self.damageTable.damage = self.damage
end

--------------------------------------------------------------------------------

function modifier_drow_ranger_horde_frost_arrows:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_ATTACK,
		MODIFIER_PROPERTY_PROCATTACK_BONUS_DAMAGE_PHYSICAL,
		MODIFIER_EVENT_ON_ATTACK_RECORD_DESTROY,
		MODIFIER_PROPERTY_PROJECTILE_NAME
	}
end

--------------------------------------------------------------------------------

function modifier_drow_ranger_horde_frost_arrows:OnAttack( params )
	if IsServer() then
		local hAttacker = params.attacker
		local hTarget = params.target
		local hAbility = self:GetAbility()

		if hAttacker == nil or hAttacker ~= self:GetParent() or hTarget == nil or hAbility == nil then
			return 0
		end

		if not self:CanUseOrb() then
			return 0
		end

		if not self:IsValidTarget(hTarget) then
			return 0
		end

		self.attack_records[params.record] = true

		if self:CanUseActiveProjectile() then
			EmitSoundOn("Hero_DrowRanger.FrostArrows", hAttacker)
		end

		if params.no_attack_cooldown == false then
			hAbility:UseResources(true, false, false, true)
		end
	end

	return 0
end

--------------------------------------------------------------------------------

function modifier_drow_ranger_horde_frost_arrows:GetModifierProcAttack_BonusDamage_Physical( params )
	if IsServer() then
		local hAttacker = self:GetParent()
		local hTarget = params.target
		local hAbility = self:GetAbility()
		local iShardBonus = 0

		if hAttacker == nil or hTarget == nil or hAbility == nil then
			return 0
		end

		if not self.attack_records[params.record] then
			return 0
		end

		local units = FindUnitsInRadius(hAttacker:GetTeam(), hTarget:GetOrigin(), hTarget, self.radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)
		for _, unit in pairs(units) do
			if unit ~= hTarget then
				self.damageTable.victim = unit
				ApplyDamage(self.damageTable)
			end
			
			unit:AddNewModifier(hAttacker, hAbility, "modifier_drow_ranger_horde_frost_arrows_slow", {duration = self.duration * (1 - unit:GetStatusResistance())})
			if hAttacker:HasScepter() then
				unit:AddNewModifier(hAttacker, hAbility, "modifier_drow_ranger_horde_frost_arrows_hypothermia", {duration = self.shard_hypothermia_duration * (1 - unit:GetStatusResistance())})
				iShardBonus = self.shard_bonus_damage * unit:FindModifierByName("modifier_drow_ranger_horde_frost_arrows_hypothermia"):GetStackCount()
			end
		end

		return self.damage + iShardBonus
	end
end

--------------------------------------------------------------------------------

function modifier_drow_ranger_horde_frost_arrows:GetModifierProjectileName(params)
	if IsServer() then
		if (self:CanUseOrb() and self:CanUseProjectile()) or (self:CanUseActiveProjectile() and self:GetParent():GetCurrentActiveAbility() == self:GetAbility()) then
			return "particles/units/heroes/hero_drow/drow_frost_arrow.vpcf"
		end
	end
end

--------------------------------------------------------------------------------

function modifier_drow_ranger_horde_frost_arrows:GetPriority()
	if self:CanUseOrb() and self:CanUseProjectile() or self:GetParent():GetCurrentActiveAbility() == self:GetAbility() then
		return MODIFIER_PRIORITY_SUPER_ULTRA
	end
end

--------------------------------------------------------------------------------

function modifier_drow_ranger_horde_frost_arrows:OnAttackRecordDestroy(params)
	self.attack_records[params.record] = nil
end

--------------------------------------------------------------------------------

function modifier_drow_ranger_horde_frost_arrows:CanUseOrb()
	local hAbility = self:GetAbility()
	local hAttacker = self:GetParent()

	if hAbility:IsFullyCastable() == false then
		return false
	end

	if hAttacker:IsSilenced() then
		return false
	end

	if hAttacker:GetCurrentActiveAbility() ~= hAbility and hAbility:GetAutoCastState() == false then
		return false
	end

	if hAbility:GetManaCost(hAbility:GetLevel()) > hAttacker:GetMana() then
		return false
	end

	return true
end

--------------------------------------------------------------------------------

function modifier_drow_ranger_horde_frost_arrows:IsValidTarget(hTarget)
	local hAttacker = self:GetParent()

	if not hTarget or hTarget:GetClassname() == "dota_item_rune" or hTarget:GetClassname() == "dota_item_drop" then
		return false
	end

	if hTarget:IsInvulnerable() or hTarget:IsBuilding() or hTarget:IsOther() or hTarget:GetTeamNumber() == hAttacker:GetTeamNumber() then
		return false
	end

	return true
end

--------------------------------------------------------------------------------

function modifier_drow_ranger_horde_frost_arrows:CanUseProjectile()
	local hAttacker = self:GetParent()
	local hTarget = hAttacker:GetAggroTarget() or hAttacker:GetCursorCastTarget()

	if not self:IsValidTarget(hTarget) then
		return false
	end

	if hAttacker:HasModifier("modifier_item_horde_lance") then
		local lance_mod = hAttacker:FindModifierByName("modifier_item_horde_lance")
		if lance_mod.split_shot_target == true and lance_mod.global_apply_modifiers == false then 
			return false
		end
	end

	return true
end

--------------------------------------------------------------------------------

function modifier_drow_ranger_horde_frost_arrows:CanUseActiveProjectile()
	local hAttacker = self:GetParent()

	if hAttacker:HasModifier("modifier_item_horde_lance") then
		local lance_mod = hAttacker:FindModifierByName("modifier_item_horde_lance")
		if lance_mod.split_shot_target == true and lance_mod.global_apply_modifiers == false then 
			return false
		end
	end

	return true
end

--------------------------------------------------------------------------------

modifier_drow_ranger_horde_frost_arrows_slow = class({})

--------------------------------------------------------------------------------

function modifier_drow_ranger_horde_frost_arrows_slow:OnCreated( kv )
	self.frost_arrows_movement_speed = self:GetAbility():GetSpecialValueFor("frost_arrows_movement_speed") * -1
	self.status_fx = "particles/status_fx/status_effect_drow_frost_arrow.vpcf"
	self.debuff_fx = "particles/units/heroes/hero_drow/drow_frost_arrow_debuff.vpcf"
	
	local CustomEffects = CustomNetTables:GetTableValue("player_table", self:GetAbility():GetAbilityName())
	if CustomEffects and CustomEffects.texture and CustomEffects.texture == "drow_ranger_marksmanship_ti9" then
		self.debuff_fx = "particles/econ/items/drow/drow_ti9_immortal/drow_ti9_frost_arrow_debuff.vpcf"
		self.status_fx = "particles/econ/items/drow/drow_ti9_immortal/status_effect_drow_ti9_frost_arrow.vpcf"
	end
end

--------------------------------------------------------------------------------

function modifier_drow_ranger_horde_frost_arrows_slow:DeclareFunctions()
	return {MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE}
end

--------------------------------------------------------------------------------

function modifier_drow_ranger_horde_frost_arrows_slow:GetModifierMoveSpeedBonus_Percentage()
	return self.frost_arrows_movement_speed
end

--------------------------------------------------------------------------------

function modifier_drow_ranger_horde_frost_arrows_slow:GetEffectName()
	return self.debuff_fx
end

--------------------------------------------------------------------------------

function modifier_drow_ranger_horde_frost_arrows_slow:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end

--------------------------------------------------------------------------------

function modifier_drow_ranger_horde_frost_arrows_slow:GetStatusEffectName()
	return self.status_fx
end

--------------------------------------------------------------------------------


modifier_drow_ranger_horde_frost_arrows_hypothermia = class({})

--------------------------------------------------------------------------------

function modifier_drow_ranger_horde_frost_arrows_hypothermia:OnCreated( kv )
	local hAbility = self:GetAbility()

	self.nHealReduction = -hAbility:GetSpecialValueFor("shard_heal_reduction")
	self.nExplosionRadius = hAbility:GetSpecialValueFor("shard_explosion_radius")
	self.nSpeed = hAbility:GetSpecialValueFor("shard_projectile_speed")
	self.nMaxStacks = hAbility:GetSpecialValueFor("shard_max_stacks")

	if not IsServer() then return end
	self:SetStackCount(1)

	self.nHypothermiaFX = ParticleManager:CreateParticle("particles/units/heroes/hero_drow/drow_hypothermia_counter_stack.vpcf", PATTACH_OVERHEAD_FOLLOW, self:GetParent())
	ParticleManager:SetParticleControl(self.nHypothermiaFX, 1, Vector(0, 1, 0))
	self:AddParticle(self.nHypothermiaFX, false, false, -1, false, true)

end

--------------------------------------------------------------------------------

function modifier_drow_ranger_horde_frost_arrows_hypothermia:OnRefresh( kv )
	if IsServer() then
		self:SetStackCount(math.min(self.nMaxStacks, self:GetStackCount()+1))
		ParticleManager:SetParticleControl(self.nHypothermiaFX, 1, Vector(0, self:GetStackCount(), 0))
	end
end

--------------------------------------------------------------------------------

function modifier_drow_ranger_horde_frost_arrows_hypothermia:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_HEAL_AMPLIFY_PERCENTAGE_TARGET,
		MODIFIER_PROPERTY_HP_REGEN_AMPLIFY_PERCENTAGE,
		MODIFIER_PROPERTY_LIFESTEAL_AMPLIFY_PERCENTAGE,
		MODIFIER_PROPERTY_SPELL_LIFESTEAL_AMPLIFY_PERCENTAGE,
		MODIFIER_EVENT_ON_DEATH
	}
end

--------------------------------------------------------------------------------

function modifier_drow_ranger_horde_frost_arrows_hypothermia:GetModifierHealAmplify_PercentageTarget(params)
	return self.nHealReduction * self:GetStackCount()
end

function modifier_drow_ranger_horde_frost_arrows_hypothermia:GetModifierHPRegenAmplify_Percentage(params)
	return self.nHealReduction * self:GetStackCount()
end

function modifier_drow_ranger_horde_frost_arrows_hypothermia:GetModifierLifestealRegenAmplify_Percentage(params)
	return self.nHealReduction * self:GetStackCount()
end

function modifier_drow_ranger_horde_frost_arrows_hypothermia:GetModifierSpellLifestealRegenAmplify_Percentage(params)
	return self.nHealReduction * self:GetStackCount()
end

function modifier_drow_ranger_horde_frost_arrows_hypothermia:OnDeath(params)
	if not IsServer() then return end
	local hParent = self:GetParent()

	if params.unit ~= hParent then
		return 0
	end

	local hProjectile = {
		EffectName = "particles/units/heroes/hero_drow/drow_shard_hypothermia_projectile.vpcf",
		Ability = self:GetAbility(),
		Source = hParent,
		bProvidesVision = false,
		Target = nil,
		iMoveSpeed = self.nSpeed,
		bDodgeable = true,
		bReplaceExisting = false,
		iSourceAttachment = DOTA_PROJECTILE_ATTACHMENT_HITLOCATION,
		ExtraData = {
			stacks = self:GetStackCount()
		}
	}

	local nHypothermiaDeathFX = ParticleManager:CreateParticle("particles/units/heroes/hero_drow/drow_shard_hypothermia_death.vpcf", PATTACH_ABSORIGIN, hParent)
	ParticleManager:SetParticleControl(nHypothermiaDeathFX, 0, hParent:GetAbsOrigin())
	ParticleManager:SetParticleControl(nHypothermiaDeathFX, 3, hParent:GetAbsOrigin())
	ParticleManager:ReleaseParticleIndex(nHypothermiaDeathFX)

	EmitSoundOn("HordeDrowRanger.HypothermiaHost", hParent)

	local hEnemies = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), hParent:GetOrigin(), hParent, self.nExplosionRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false)
	for _, hEnemy in pairs(hEnemies) do
		if hEnemy ~= hParent then
			hProjectile.Target = hEnemy
			ProjectileManager:CreateTrackingProjectile(hProjectile)
		end
	end
end

--------------------------------------------------------------------------------

function modifier_drow_ranger_horde_frost_arrows_hypothermia:ShouldUseOverheadOffset()
	return true
end

--------------------------------------------------------------------------------

modifier_drow_ranger_horde_frost_arrows_hypothermia_slow = class({})

--------------------------------------------------------------------------------

function modifier_drow_ranger_horde_frost_arrows_hypothermia_slow:OnCreated( kv )
	self.nMoveSlow = self:GetAbility():GetSpecialValueFor("shard_slow") * -1
	self.sStatusFX = "particles/status_fx/status_effect_drow_frost_arrow.vpcf"

	local CustomEffects = CustomNetTables:GetTableValue("player_table", self:GetAbility():GetAbilityName())

	if CustomEffects and CustomEffects.texture and CustomEffects.texture == "drow_ranger_marksmanship_ti9" then
		self.sStatusFX = "particles/econ/items/drow/drow_ti9_immortal/status_effect_drow_ti9_frost_arrow.vpcf"
	end
end

--------------------------------------------------------------------------------


function modifier_drow_ranger_horde_frost_arrows_hypothermia_slow:DeclareFunctions()
	return {MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE}
end

--------------------------------------------------------------------------------

function modifier_drow_ranger_horde_frost_arrows_hypothermia_slow:GetModifierMoveSpeedBonus_Percentage()
	return self.nMoveSlow
end

--------------------------------------------------------------------------------

function modifier_drow_ranger_horde_frost_arrows_hypothermia_slow:GetStatusEffectName()
	return self.sStatusFX
end