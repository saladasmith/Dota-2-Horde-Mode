LinkLuaModifier("modifier_silencer_horde_glaives_of_wisdom_synaptic", 	"heroes/hero_silencer/silencer_horde_glaives_of_wisdom_synaptic", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------

silencer_horde_glaives_of_wisdom_synaptic = class({})

--------------------------------------------------------------------------------

function silencer_horde_glaives_of_wisdom_synaptic:Precache( context )
    PrecacheResource("particle", "particles/units/heroes/hero_silencer/silencer_glaives_of_wisdom.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_silencer/silencer_glaives_of_wisdom_stack.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_silencer/silencer_glaives_of_wisdom_slow.vpcf", context)
	PrecacheResource("particle", "particles/status_fx/status_effect_frost.vpcf", context)
	
end

--------------------------------------------------------------------------------

function silencer_horde_glaives_of_wisdom_synaptic:GetIntrinsicModifierName()
	return "modifier_silencer_horde_glaives_of_wisdom_synaptic"
end
--------------------------------------------------------------------------------

function silencer_horde_glaives_of_wisdom_synaptic:GetCastRange(vLocation, hTarget)
	return self:GetCaster():Script_GetAttackRange()
end

--------------------------------------------------------------------------------

function silencer_horde_glaives_of_wisdom_synaptic:OnProjectileHit(hTarget, vLocation)
	if not hTarget then
		return 0
	end

	local hCaster = self:GetCaster()
	local nIntDamagePct = self:GetSpecialValueFor("intellect_damage_pct")
	local nStealDuration = self:GetSpecialValueFor("int_steal_duration")

	local nGlaiveDamage = hCaster:GetIntellect(true) * nIntDamagePct / 100

	if hTarget:HasModifier("modifier_silencer_horde_global_silence") then
		nGlaiveDamage = nGlaiveDamage + (nGlaiveDamage * self:GetSpecialValueFor("bonus_glaive_damage") / 100)
	end

	local hDamageTable = {
		attacker = hCaster,
		victim = hTarget,
        damage = hCaster:GetAverageTrueAttackDamage(nil),
        damage_type = DAMAGE_TYPE_PHYSICAL,
        damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_LIFESTEAL + DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION + DOTA_DAMAGE_FLAG_SECONDARY_PROJECTILE_ATTACK,
        ability = self
	}
	ApplyDamage(hDamageTable)
	
	hDamageTable.damage = nGlaiveDamage
	hDamageTable.damage_type = self:GetAbilityDamageType()
	hDamageTable.damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_LIFESTEAL + DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION
	ApplyDamage(hDamageTable)

	SendOverheadEventMessage(nil, OVERHEAD_ALERT_BONUS_SPELL_DAMAGE, hTarget, hDamageTable.damage, nil)
	EmitSoundOn("Hero_Silencer.GlaivesOfWisdom.Damage", hTarget)
	
	local hGlaivesModifier = hCaster:FindModifierByName("modifier_silencer_horde_glaives_of_wisdom_synaptic")

	if hGlaivesModifier then
		hGlaivesModifier:IncrementStackCount()
		Timers:CreateTimer(nStealDuration, function()
			if hGlaivesModifier and not hGlaivesModifier:IsNull() then
				hGlaivesModifier:DecrementStackCount()
			end
		end)
	end
	
end

--------------------------------------------------------------------------------

modifier_silencer_horde_glaives_of_wisdom_synaptic = class({})

--------------------------------------------------------------------------------

function modifier_silencer_horde_glaives_of_wisdom_synaptic:IsPurgable()		return false end
function modifier_silencer_horde_glaives_of_wisdom_synaptic:IsHidden()		return self:GetStackCount() == 0 end

--------------------------------------------------------------------------------

function modifier_silencer_horde_glaives_of_wisdom_synaptic:OnCreated( kv )
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()

	self.nIntDamagePct = hAbility:GetSpecialValueFor("intellect_damage_pct") / 100
	self.nStealDuration = hAbility:GetSpecialValueFor("int_steal_duration")
	self.nIntSteal = hAbility:GetSpecialValueFor("int_steal")
	self.nBounceRange = hAbility:GetSpecialValueFor("bounce_range")
	self.nBounceCount =	hAbility:GetSpecialValueFor("bounce_count")
	self.nUltBonusDamage = hAbility:GetSpecialValueFor("bonus_glaive_damage") / 100
	self.nDebuffDuration = hAbility:GetSpecialValueFor("debuff_linger_duration")

	self.hAttackRecords = {}

	if IsServer() then
		if hParent:IsIllusion() then
			self:Destroy()
			return
		end

		self.hDamageTable = {
			attacker = hParent,
			victim = nil,
	        damage = 0,
	        damage_type = hAbility:GetAbilityDamageType(),
	        damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION,
	        ability = hAbility
		}

		self.hTalentProjectile = {
			EffectName = "particles/units/heroes/hero_silencer/silencer_glaives_of_wisdom.vpcf",
			Ability = hAbility,
			Source = nil,
			bProvidesVision = false,
			Target = nil,
			iMoveSpeed = hParent:GetProjectileSpeed(),
			bDodgeable = true,
			bReplaceExisting = false,
			iSourceAttachment = DOTA_PROJECTILE_ATTACHMENT_HITLOCATION
		}
	end
end

--------------------------------------------------------------------------------

function modifier_silencer_horde_glaives_of_wisdom_synaptic:OnRefresh( kv )
	local hAbility = self:GetAbility()

	self.nIntDamagePct = hAbility:GetSpecialValueFor("intellect_damage_pct") / 100
	self.nStealDuration = hAbility:GetSpecialValueFor("int_steal_duration")
	self.nIntSteal = hAbility:GetSpecialValueFor("int_steal")
	self.nBounceRange = hAbility:GetSpecialValueFor("bounce_range")
	self.nBounceCount =	hAbility:GetSpecialValueFor("bounce_count")
	self.nUltBonusDamage = hAbility:GetSpecialValueFor("bonus_glaive_damage") / 100
	self.nDebuffDuration = hAbility:GetSpecialValueFor("debuff_linger_duration")
end

--------------------------------------------------------------------------------

function modifier_silencer_horde_glaives_of_wisdom_synaptic:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_ATTACK,
		MODIFIER_PROPERTY_PROCATTACK_FEEDBACK,
		MODIFIER_EVENT_ON_ATTACK_RECORD_DESTROY,
		MODIFIER_PROPERTY_PROJECTILE_NAME,
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS
	}
end

--------------------------------------------------------------------------------

function modifier_silencer_horde_glaives_of_wisdom_synaptic:OnAttack( params )
	if not IsServer() then return end
	local hAttacker = params.attacker
	local hTarget = params.target
	local hAbility = self:GetAbility()

	if hAttacker == nil or hAttacker ~= self:GetParent() or hTarget == nil or hAbility == nil then
		return 0
	end

	if not self:CanUseOrb() or not self:IsValidTarget(hTarget) then
		return 0
	end

	self.hAttackRecords[params.record] = true

	if self:CanUseActiveProjectile() then
		EmitSoundOn("Hero_Silencer.GlaivesOfWisdom", hAttacker)
	end

	if params.no_attack_cooldown == false then
		hAbility:UseResources(true, false, false, true)
	end
end

--------------------------------------------------------------------------------

function modifier_silencer_horde_glaives_of_wisdom_synaptic:GetModifierProcAttack_Feedback( params )
	if not IsServer() then return end

	local hAttacker = self:GetParent()
	local hTarget = params.target
	local hAbility = self:GetAbility()

	if hAttacker == nil or hTarget == nil or hAbility == nil then
		return 0
	end

	if not self.hAttackRecords[params.record] then
		return 0
	end

	self.hDamageTable.damage = hAttacker:GetIntellect(true) * self.nIntDamagePct
	self.hDamageTable.victim = hTarget

	if hTarget:HasModifier("modifier_silencer_horde_global_silence") then
		self.hDamageTable.damage = self.hDamageTable.damage + (self.hDamageTable.damage * self.nUltBonusDamage)
	end

	ApplyDamage(self.hDamageTable)
	SendOverheadEventMessage(nil, OVERHEAD_ALERT_BONUS_SPELL_DAMAGE, hTarget, self.hDamageTable.damage, nil)
	EmitSoundOn("Hero_Silencer.GlaivesOfWisdom.Damage", hTarget)
	
	self:IncrementStackCount()

	Timers:CreateTimer(self.nStealDuration, function() 
		if self and not self:IsNull() then
			self:DecrementStackCount() 
		end
	end)

	if params.no_attack_cooldown or self.nBounceCount < 1 then
		return 0
	end

	local nTargets = 0

	local hEnemies = FindUnitsInRadius(hAttacker:GetTeamNumber(), hTarget:GetAbsOrigin(), hTarget, self.nBounceRange, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false)
	for _, hUnit in pairs(hEnemies) do
		if hUnit ~= hTarget then
			self.hTalentProjectile.Source =  hTarget
			self.hTalentProjectile.Target =  hUnit
			ProjectileManager:CreateTrackingProjectile(self.hTalentProjectile)
			nTargets = nTargets + 1

			if nTargets >= self.nBounceCount then break end
		end
	end
end

--------------------------------------------------------------------------------

function modifier_silencer_horde_glaives_of_wisdom_synaptic:GetModifierProjectileName(params)
	if IsServer() then
		if (self:CanUseOrb() and self:CanUseProjectile()) or (self:CanUseActiveProjectile() and self:GetParent():GetCurrentActiveAbility() == self:GetAbility()) then
			return "particles/units/heroes/hero_silencer/silencer_glaives_of_wisdom.vpcf"
		end
	end
end

--------------------------------------------------------------------------------

function modifier_silencer_horde_glaives_of_wisdom_synaptic:GetPriority()
	if self:CanUseOrb() and self:CanUseProjectile() or self:GetParent():GetCurrentActiveAbility() == self:GetAbility() then
		return MODIFIER_PRIORITY_SUPER_ULTRA
	end
end

--------------------------------------------------------------------------------

function modifier_silencer_horde_glaives_of_wisdom_synaptic:OnAttackRecordDestroy(params)
	self.hAttackRecords[params.record] = nil
end

--------------------------------------------------------------------------------

function modifier_silencer_horde_glaives_of_wisdom_synaptic:GetModifierBonusStats_Intellect()
	return self:GetStackCount() * self.nIntSteal
end

--------------------------------------------------------------------------------

function modifier_silencer_horde_glaives_of_wisdom_synaptic:CanUseOrb()
	local hAbility = self:GetAbility()
	local hAttacker = self:GetParent()

	if not hAbility:IsFullyCastable() or hAttacker:IsSilenced() or hAbility:GetEffectiveManaCost(hAbility:GetLevel()) > hAttacker:GetMana() then
		return false
	end

	if hAttacker:GetCurrentActiveAbility() ~= hAbility and hAbility:GetAutoCastState() == false then
		return false
	end

	return true
end

--------------------------------------------------------------------------------

function modifier_silencer_horde_glaives_of_wisdom_synaptic:IsValidTarget(hTarget)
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

function modifier_silencer_horde_glaives_of_wisdom_synaptic:CanUseProjectile()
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

function modifier_silencer_horde_glaives_of_wisdom_synaptic:CanUseActiveProjectile()
	local hAttacker = self:GetParent()
	local hLanceModifier = hAttacker:FindModifierByName("modifier_item_horde_lance")

	if hLanceModifier then
		if hLanceModifier.split_shot_target and not hLanceModifier.global_apply_modifiers then 
			return false
		end
	end

	return true
end