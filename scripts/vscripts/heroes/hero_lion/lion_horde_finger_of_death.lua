LinkLuaModifier("modifier_lion_horde_finger_of_death", 			"heroes/hero_lion/lion_horde_finger_of_death", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_lion_horde_finger_punch", 			"heroes/hero_lion/lion_horde_finger_of_death", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_lion_horde_finger_of_death_delay", 	"heroes/hero_lion/lion_horde_finger_of_death", LUA_MODIFIER_MOTION_NONE)

-----------------------------------------------------------------------------------------------------------------------------

lion_horde_finger_of_death = class({})

-----------------------------------------------------------------------------------------------------------------------------

function lion_horde_finger_of_death:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_lion/lion_spell_finger_of_death.vpcf", context )
end

-----------------------------------------------------------------------------------------------------------------------------

function lion_horde_finger_of_death:GetIntrinsicModifierName()
	return "modifier_lion_horde_finger_of_death"
end

-----------------------------------------------------------------------------------------------------------------------------

function lion_horde_finger_of_death:GetCooldown(iLevel)
    if self:GetCaster():HasScepter() then
        return self:GetSpecialValueFor("cooldown_scepter")
    end

    return self.BaseClass.GetCooldown(self, iLevel)
end

-----------------------------------------------------------------------------------------------------------------------------

function lion_horde_finger_of_death:GetAOERadius()
	if self:GetCaster():HasScepter() then
		return self:GetSpecialValueFor( "splash_radius_scepter" )
	end
end

-----------------------------------------------------------------------------------------------------------------------------

function lion_horde_finger_of_death:OnAbilityPhaseStart()
	self.castFx = ParticleManager:CreateParticle("particles/units/heroes/hero_lion/lion_spell_finger_of_death_charge.vpcf", PATTACH_POINT_FOLLOW, self:GetCaster())
	ParticleManager:SetParticleControlEnt(self.castFx, 0, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_attack2", self:GetCaster():GetAbsOrigin(), true)
	return true
end

-----------------------------------------------------------------------------------------------------------------------------

function lion_horde_finger_of_death:OnAbilityPhaseInterrupted()
	if self.castFx then
		ParticleManager:DestroyParticle(self.castFx, false)
		ParticleManager:ReleaseParticleIndex(self.castFx)

		self.castFx = nil
	end
end

-----------------------------------------------------------------------------------------------------------------------------

function lion_horde_finger_of_death:OnSpellStart()
	if self.castFx then
		ParticleManager:ReleaseParticleIndex(self.castFx)
		self.castFx = nil
	end

	local caster = self:GetCaster()
	local target = self:GetCursorTarget()
	local damage = self:GetSpecialValueFor("damage")
	local damage_per_use = self:GetSpecialValueFor("damage_per_use")
	local splash_radius_scepter = self:GetSpecialValueFor("splash_radius_scepter")

	if target:TriggerSpellAbsorb(self) then
		return
	end

	local use_counter = caster:FindModifierByName("modifier_lion_horde_finger_of_death")
	local total_damage = damage + (use_counter:GetStackCount() * damage_per_use)

	local damageTable = {
		victim = target,
		attacker = caster,
		damage = total_damage,
		damage_type = DAMAGE_TYPE_MAGICAL,
		ability = self
	}

	use_counter:IncrementStackCount()
	caster:CalculateStatBonus(true)
	
	EmitSoundOn("Hero_Lion.FingerOfDeath", caster)

	if self:GetCaster():HasScepter() then
		local enemies = FindUnitsInRadius(caster:GetTeamNumber(), target:GetOrigin(), target, splash_radius_scepter, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false )
		for _,enemy in pairs(enemies) do
			damageTable.victim = enemy
			ApplyDamage(damageTable)
			self:FireParticles(enemy)
		end
		EmitSoundOn("Hero_Lion.FingerOfDeathImpact", target)
	else
		ApplyDamage(damageTable)
		self:FireParticles(target)
		EmitSoundOn( "Hero_Lion.FingerOfDeathImpact", target )
	end

	if self:GetSpecialValueFor("punch_duration") > 0 then
		caster:AddNewModifier(caster, self, "modifier_lion_horde_finger_punch", {duration = self:GetSpecialValueFor("punch_duration")})
	end
end

-----------------------------------------------------------------------------------------------------------------------------

function lion_horde_finger_of_death:FireParticles(hTarget)
	local hCaster = self:GetCaster()
	local vCasterLocation = hCaster:GetAbsOrigin()
	local vTargetLocation = hTarget:GetAbsOrigin()

	local distance = CalcDistanceBetweenEntityOBB(hCaster, hTarget)
	local direction = (vCasterLocation - vTargetLocation):Normalized()

	local immortal_cp6 = (direction * (distance * 0.35)) + vTargetLocation + Vector(0, 0, 150)
	local immortal_cp10 = (direction * (distance * 0.65)) + vTargetLocation + Vector(0, 0, 150)
	
	local fingerFx = ParticleManager:CreateParticle("particles/units/heroes/hero_lion/lion_spell_finger_of_death.vpcf", PATTACH_ABSORIGIN, hCaster)	
	ParticleManager:SetParticleControlEnt(fingerFx, 0, hCaster, PATTACH_POINT_FOLLOW, "attach_attack2", vCasterLocation, true)
	ParticleManager:SetParticleControlEnt(fingerFx, 1, hTarget, PATTACH_POINT_FOLLOW, "attach_hitloc", vTargetLocation, true)			
	ParticleManager:SetParticleControl(fingerFx, 2, vTargetLocation)
	ParticleManager:SetParticleControl(fingerFx, 6, immortal_cp6)
	ParticleManager:SetParticleControl(fingerFx, 10, immortal_cp10)
	ParticleManager:ReleaseParticleIndex(fingerFx)
end

-----------------------------------------------------------------------------------------------------------------------------

modifier_lion_horde_finger_of_death = class({})

-----------------------------------------------------------------------------------------------------------------------------

function modifier_lion_horde_finger_of_death:IsPermanent()	return true end

-----------------------------------------------------------------------------------------------------------------------------

function modifier_lion_horde_finger_of_death:DeclareFunctions()
	return {
        MODIFIER_PROPERTY_TOOLTIP,
        MODIFIER_PROPERTY_HEALTH_BONUS
    }
end

-----------------------------------------------------------------------------------------------------------------------------

function modifier_lion_horde_finger_of_death:OnTooltip()
	return self:GetAbility():GetSpecialValueFor("damage_per_use") * self:GetStackCount()
end

-----------------------------------------------------------------------------------------------------------------------------

function modifier_lion_horde_finger_of_death:GetModifierHealthBonus()
	return self:GetParent():GetTalentValue("special_bonus_unique_lion_11") * self:GetStackCount()
end

-----------------------------------------------------------------------------------------------------------------------------

modifier_lion_horde_finger_punch = class({})

-----------------------------------------------------------------------------------------------------------------------------

function modifier_lion_horde_finger_punch:IsPurgable() return false end

-----------------------------------------------------------------------------------------------------------------------------

function modifier_lion_horde_finger_punch:OnCreated()
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()

	self.nPunchRange = hAbility:GetSpecialValueFor("punch_attack_range")
	self.nDamage = hAbility:GetSpecialValueFor("punch_bonus_damage_base") + hAbility:GetSpecialValueFor("punch_bonus_damage_per_stack") * hParent:GetModifierStackCount("modifier_lion_horde_finger_of_death", hParent)
	self.nGracePeriod = hAbility:GetSpecialValueFor("punch_grace_period")

	self.nStartWidth = hAbility:GetSpecialValueFor("cleave_starting_width")
	self.nEndWidth = hAbility:GetSpecialValueFor("cleave_ending_width")
	self.nDistance = hAbility:GetSpecialValueFor("cleave_distance")
	self.nCleaveDamage = hAbility:GetSpecialValueFor("cleave_damage") / 100

	if IsClient() then return end

	hParent:SetAttackCapability(DOTA_UNIT_CAP_MELEE_ATTACK)
end

-----------------------------------------------------------------------------------------------------------------------------

function modifier_lion_horde_finger_punch:OnRefresh()
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()

	self.nDamage = hAbility:GetSpecialValueFor("punch_bonus_damage_base") + hAbility:GetSpecialValueFor("punch_bonus_damage_per_stack") * hParent:GetModifierStackCount("modifier_lion_horde_finger_of_death", hParent)
	self.nCleaveDamage = hAbility:GetSpecialValueFor("cleave_damage") / 100
end

-----------------------------------------------------------------------------------------------------------------------------

function modifier_lion_horde_finger_punch:OnDestroy()
	if IsClient() then return end
	self:GetParent():SetAttackCapability(DOTA_UNIT_CAP_RANGED_ATTACK)
end

-----------------------------------------------------------------------------------------------------------------------------

function modifier_lion_horde_finger_punch:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_MAX_ATTACK_RANGE,
		MODIFIER_EVENT_ON_ATTACK_LANDED,
		--MODIFIER_EVENT_ON_PROCESS_CLEAVE, not much to do here
		MODIFIER_PROPERTY_TRANSLATE_ACTIVITY_MODIFIERS,
		MODIFIER_PROPERTY_TRANSLATE_ATTACK_SOUND,
		--MODIFIER_EVENT_ON_CLEAVE_ATTACK_LANDED, does not work
		MODIFIER_EVENT_ON_TAKEDAMAGE
	}
end

-----------------------------------------------------------------------------------------------------------------------------

function modifier_lion_horde_finger_punch:GetModifierPreAttack_BonusDamage()
	return self.nDamage
end

-----------------------------------------------------------------------------------------------------------------------------

function modifier_lion_horde_finger_punch:GetModifierMaxAttackRange()
	return self.nPunchRange
end

-----------------------------------------------------------------------------------------------------------------------------

function modifier_lion_horde_finger_punch:OnAttackLanded(event)
	if IsClient() or event.attacker ~= self:GetParent() then return end
	local hAttacker = event.attacker
	local hTarget = event.target
	local nDamage = event.original_damage
	
	if hTarget:IsBuilding() or hTarget:IsOther() or hTarget:GetTeam() == hAttacker:GetTeam() then return end

	DoCleaveAttack(hAttacker, hTarget, self:GetAbility(), nDamage * self.nCleaveDamage, self.nStartWidth, self.nEndWidth, self.nDistance, "particles/items_fx/battlefury_cleave.vpcf")

	if hTarget:IsConsideredHero() then
		hTarget:AddNewModifier(hAttacker, self:GetAbility(), "modifier_lion_horde_finger_of_death_delay", {duration = self.nGracePeriod})
	end
end

-----------------------------------------------------------------------------------------------------------------------------

function modifier_lion_horde_finger_punch:GetActivityTranslationModifiers()
	return "melee"
end

-----------------------------------------------------------------------------------------------------------------------------

function modifier_lion_horde_finger_punch:GetAttackSound()
	return "Hero_Lion.Punch.Attack"
end

-----------------------------------------------------------------------------------------------------------------------------

function modifier_lion_horde_finger_punch:OnTakeDamage(event)
	if IsClient() or event.attacker ~= self:GetParent() or event.inflictor ~= self:GetAbility() then return end

	local hAttacker = event.attacker
	local hTarget = event.unit

	if hTarget:IsBuilding() or hTarget:IsOther() or hTarget:GetTeam() == hAttacker:GetTeam() or not hTarget:IsConsideredHero() then return end

	hTarget:AddNewModifier(hAttacker, self:GetAbility(), "modifier_lion_horde_finger_of_death_delay", {duration = self.nGracePeriod})
end

-----------------------------------------------------------------------------------------------------------------------------

modifier_lion_horde_finger_of_death_delay = class({})

-----------------------------------------------------------------------------------------------------------------------------

function modifier_lion_horde_finger_of_death_delay:IsPurgable() return false end

-----------------------------------------------------------------------------------------------------------------------------

function modifier_lion_horde_finger_of_death_delay:OnDestroy()
	if IsClient() then return end
	local hParent = self:GetParent()
	local hModifier = self:GetCaster():FindModifierByName("modifier_lion_horde_finger_of_death")

	Timers:CreateTimer(FrameTime(), function()
		if hModifier and not hModifier:IsNull() then
			if not hParent or hParent:IsNull() or not hParent:IsAlive() then
				hModifier:IncrementStackCount()
			end
		end
	end)
end