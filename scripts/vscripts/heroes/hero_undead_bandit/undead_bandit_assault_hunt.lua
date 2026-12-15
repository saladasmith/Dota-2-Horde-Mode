LinkLuaModifier("modifier_undead_bandit_assault_hunt", 				"heroes/hero_undead_bandit/undead_bandit_assault_hunt", LUA_MODIFIER_MOTION_HORIZONTAL)
LinkLuaModifier("modifier_undead_bandit_assault_hunt_mark",			"heroes/hero_undead_bandit/undead_bandit_assault_hunt", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_undead_bandit_assault_hunt_mark_shard",	"heroes/hero_undead_bandit/undead_bandit_assault_hunt", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------

undead_bandit_assault_hunt = class({})

--------------------------------------------------------------------------------

function undead_bandit_assault_hunt:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/undead_bandit/undead_bandit_assault_hunt_mark.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/undead_bandit/undead_bandit_assault_hunt_shard.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/undead_bandit/undead_bandit_assault_hunt_flight.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/undead_bandit/undead_bandit_assault_hunt_mark_takeoff.vpcf", context)
end

--------------------------------------------------------------------------------

function undead_bandit_assault_hunt:GetAssociatedSecondaryAbilities()
	return "undead_bandit_assault_hunt_end"
end

--------------------------------------------------------------------------------

function undead_bandit_assault_hunt:GetCastRange(vLocation, hTarget)
	return IsServer() and 0 or self:GetSpecialValueFor("radius")
end

--------------------------------------------------------------------------------

function undead_bandit_assault_hunt:OnSpellStart()
	local hCaster = self:GetCaster()
	local vOrigin = hCaster:GetAbsOrigin()
	local vPosition = vOrigin - hCaster:GetForwardVector() * 500

	vPosition = (vPosition - vOrigin):Normalized() * 2000 + vOrigin

	hCaster:AddNewModifier(hCaster, self, "modifier_undead_bandit_assault_hunt", {duration = self:GetSpecialValueFor("duration"), x = vPosition.x, y = vPosition.y, z = vPosition.z})

	ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/units/heroes/undead_bandit/undead_bandit_assault_hunt_mark_takeoff.vpcf", PATTACH_ABSORIGIN, hCaster))

	self:SwitchAbility()
end

--------------------------------------------------------------------------------

function undead_bandit_assault_hunt:SwitchAbility()
	local hCaster = self:GetCaster()
	local hEndAbility = hCaster:FindAbilityByName("undead_bandit_assault_hunt_end")
	
	hEndAbility:SetLevel(self:GetLevel())
	hCaster:SwapAbilities(self:GetAbilityName(), hEndAbility:GetAbilityName(), false, true)
end

--------------------------------------------------------------------------------

modifier_undead_bandit_assault_hunt = class({})

--------------------------------------------------------------------------------

function modifier_undead_bandit_assault_hunt:IsPurgable() return false end

--------------------------------------------------------------------------------

function modifier_undead_bandit_assault_hunt:OnCreated(kv)
	if not IsServer() then return end
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()
	
	self.nBaseDamage = hAbility:GetSpecialValueFor("base_damage")
	self.nDamagePct = hAbility:GetSpecialValueFor("damage_pct") / 100
	self.nHeal = hAbility:GetSpecialValueFor("heal") / 100
	self.nDuration = hAbility:GetSpecialValueFor("mark_duration")
	self.nDuration = hAbility:GetSpecialValueFor("mark_duration")
	self.nRadius = hAbility:GetSpecialValueFor("radius")
	self.nSpeed = hAbility:GetSpecialValueFor("speed")
	self.vOrigin = hParent:GetAbsOrigin()
	self.vTargetPos = Vector(kv.x, kv.y, kv.z)
	self.vDirection = (self.vTargetPos - self.vOrigin):Normalized()

	self.vOriginalFront = hParent:GetForwardVector()

	hParent:SetForwardVector(Vector(self.vOriginalFront.x, self.vOriginalFront.y, self.vOriginalFront.z - 0.6))

	self.hHitEnemies = {}

	self.hDamageTable = {
		attacker = hParent,
		victim = nil,
		damage = self.nBaseDamage + self.nDamagePct * hParent:GetAverageTrueAttackDamage(nil),
		damage_type = hAbility:GetAbilityDamageType(),
		ability = hAbility
	}

	local nFlightFX = ParticleManager:CreateParticle("particles/units/heroes/undead_bandit/undead_bandit_assault_hunt_flight.vpcf", PATTACH_ABSORIGIN_FOLLOW, hParent)
	self:AddParticle(nFlightFX, false, false, -1, false, false)

	if not self:ApplyHorizontalMotionController() then
		self:Destroy()
		return
	end

	EmitSoundOn("UndeadBandit.AssaultHunt.Fly", hParent)
	self:StartIntervalThink(0.5)
end

function modifier_undead_bandit_assault_hunt:OnIntervalThink()
	EmitSoundOn("UndeadBandit.AssaultHunt.FlyStart", self:GetParent())
end

--------------------------------------------------------------------------------

function modifier_undead_bandit_assault_hunt:OnDestroy()
	if not IsServer() then return end
	local hParent = self:GetParent()
	local vLocation = hParent:GetAbsOrigin()

	hParent:SetForwardVector(Vector(hParent:GetForwardVector().x, hParent:GetForwardVector().y, self.vOriginalFront.z))

	hParent:RemoveHorizontalMotionController(self)
	GridNav:DestroyTreesAroundPoint(hParent:GetAbsOrigin(), 200, true)
	FindClearSpaceForUnit(hParent, vLocation, false)

	hParent:SwapAbilities("undead_bandit_assault_hunt_end", self:GetAbility():GetAbilityName(), false, true)

	StopSoundOn("UndeadBandit.AssaultHunt.Fly", hParent)
end

--------------------------------------------------------------------------------

function modifier_undead_bandit_assault_hunt:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_OVERRIDE_ANIMATION,
		MODIFIER_PROPERTY_TRANSLATE_ACTIVITY_MODIFIERS
	}
end

--------------------------------------------------------------------------------

function modifier_undead_bandit_assault_hunt:CheckState()
	return {
		[MODIFIER_STATE_FLYING] = true,
		[MODIFIER_STATE_ALLOW_PATHING_THROUGH_CLIFFS] = true,
		[MODIFIER_STATE_ALLOW_PATHING_THROUGH_FISSURE] = true,
		[MODIFIER_STATE_ALLOW_PATHING_THROUGH_OBSTRUCTIONS] = true,
		[MODIFIER_STATE_ALLOW_PATHING_THROUGH_TREES] = true
	}
end

--------------------------------------------------------------------------------

function modifier_undead_bandit_assault_hunt:UpdateDirectionReal(vPos, bUpdateHero)
	local hParent = self:GetParent()

	self.vDirection = ((vPos - hParent:GetAbsOrigin())):Normalized()

	if bUpdateHero then
		hParent:FaceTowards(hParent:GetAbsOrigin() + self.vDirection * 500)
	end
end

--------------------------------------------------------------------------------

function modifier_undead_bandit_assault_hunt:UpdateDirection(event)
	local hParent = self:GetParent()
	local nOrder = event.order_type
	local vPos = Vector(event.position_x, event.position_y, event.position_z)
	local bShouldUpdate = false

	if nOrder == DOTA_UNIT_ORDER_MOVE_TO_POSITION or nOrder == DOTA_UNIT_ORDER_MOVE_TO_DIRECTION then
		bShouldUpdate = true
	elseif nOrder == DOTA_UNIT_ORDER_ATTACK_TARGET or nOrder == DOTA_UNIT_ORDER_MOVE_TO_TARGET then
		local vTargetPos = EntIndexToHScript( event.entindex_target ):GetAbsOrigin()
		vPos = Vector(vTargetPos.x, vTargetPos.y, vTargetPos.z)
		bShouldUpdate = true
	end

	vPos = self:ExtendPoint(vPos, hParent:GetAbsOrigin())

	if bShouldUpdate then
		self:UpdateDirectionReal(vPos, true)
		return true
	end
end

function modifier_undead_bandit_assault_hunt:ExtendPoint(vPoint, vOrigin)
	local directionToPoint = (vPoint - vOrigin):Normalized()

	return vPoint + directionToPoint * 15000
end

--------------------------------------------------------------------------------

function modifier_undead_bandit_assault_hunt:GetOverrideAnimation()
	return ACT_DOTA_RUN
end

--------------------------------------------------------------------------------

function modifier_undead_bandit_assault_hunt:GetActivityTranslationModifiers()
	return "haste"
end

-----------------------------------------------------------------------------------------------------------

function modifier_undead_bandit_assault_hunt:UpdateHorizontalMotion(hParent, dt)
	local vOrigin = hParent:GetAbsOrigin()
	local vDirection = hParent:GetForwardVector()

	if self:CheckDebuffs() then
		self:Destroy()
		return
	end

	self:CheckEnemies()

	self:UpdateDirectionReal(vOrigin + vDirection * 1000, false)
	hParent:SetAbsOrigin(vOrigin + self.nSpeed * self.vDirection * dt)
end

-----------------------------------------------------------------------------------------------------------

function modifier_undead_bandit_assault_hunt:OnHorizontalMotionInterrupted()
	self:Destroy()
end

-----------------------------------------------------------------------------------------------------------

function modifier_undead_bandit_assault_hunt:CheckDebuffs()
	local hParent = self:GetParent()

	if hParent:IsStunned() or hParent:IsHexed() or hParent:IsRooted() then
		return true
	end

	return false
end

-----------------------------------------------------------------------------------------------------------

function modifier_undead_bandit_assault_hunt:CheckEnemies()
	local hParent = self:GetParent()
	local hAbility = self:GetAbility()
	local bShard = hParent:HasShard()
	local hEnemies = FindUnitsInRadius(hParent:GetTeamNumber(), hParent:GetAbsOrigin(), nil, self.nRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false)

	for _, hEnemy in pairs(hEnemies) do
		if not self.hHitEnemies[hEnemy] then
			self.hHitEnemies[hEnemy] = true
			
			if bShard then
				hEnemy:AddNewModifier(hParent, hAbility, "modifier_undead_bandit_assault_hunt_mark_shard", {duration = self.nDuration * (1 - hEnemy:GetStatusResistance())})
			end

			hEnemy:AddNewModifier(hParent, hAbility, "modifier_undead_bandit_assault_hunt_mark", {duration = self.nDuration * (1 - hEnemy:GetStatusResistance())})

			self.hDamageTable.victim = hEnemy
			self.hDamageTable.damage = self.nBaseDamage + self.nDamagePct * hParent:GetAverageTrueAttackDamage(hEnemy)
			ApplyDamage(self.hDamageTable)

			hParent:HealWithParams(self.hDamageTable.damage * self.nHeal, hAbility, true, true, hParent, false)

			ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/generic_gameplay/generic_lifesteal.vpcf", PATTACH_ABSORIGIN_FOLLOW, hParent))
			EmitSoundOn("UndeadBandit.AssaultHunt.Hit", hEnemy)
		end
	end
end

--------------------------------------------------------------------------------

modifier_undead_bandit_assault_hunt_mark = class({})

--------------------------------------------------------------------------------

function modifier_undead_bandit_assault_hunt_mark:OnCreated(kv)
	self.nCritMult = self:GetAbility():GetSpecialValueFor("mark_crit")
end

--------------------------------------------------------------------------------

function modifier_undead_bandit_assault_hunt_mark:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PREATTACK_TARGET_CRITICALSTRIKE,
		MODIFIER_EVENT_ON_ATTACK_LANDED,
		MODIFIER_PROPERTY_TOOLTIP
	}
end

--------------------------------------------------------------------------------

function modifier_undead_bandit_assault_hunt_mark:GetModifierPreAttack_Target_CriticalStrike(event)
	if not IsServer() then return end
	return event.attacker == self:GetCaster() and self.nCritMult or 0
end

--------------------------------------------------------------------------------

function modifier_undead_bandit_assault_hunt_mark:OnAttackLanded(event)
	if not IsServer() then return end

	if event.attacker == self:GetCaster() and event.target == self:GetParent() then
		self:Destroy()
	end
end

--------------------------------------------------------------------------------

function modifier_undead_bandit_assault_hunt_mark:OnTooltip()
	return self.nCritMult
end

--------------------------------------------------------------------------------

function modifier_undead_bandit_assault_hunt_mark:GetEffectName()
	return "particles/units/heroes/undead_bandit/undead_bandit_assault_hunt_mark.vpcf"
end

--------------------------------------------------------------------------------

function modifier_undead_bandit_assault_hunt_mark:GetEffectAttachType()
	return PATTACH_OVERHEAD_FOLLOW
end

--------------------------------------------------------------------------------

function modifier_undead_bandit_assault_hunt_mark:ShouldUseOverheadOffset()
	return true
end


--------------------------------------------------------------------------------

modifier_undead_bandit_assault_hunt_mark_shard = class({})

--------------------------------------------------------------------------------

function modifier_undead_bandit_assault_hunt_mark_shard:OnCreated(kv)
	self.nArmorReduction = self:GetAbility():GetSpecialValueFor("shard_mark_armor_reduction")
end

--------------------------------------------------------------------------------

function modifier_undead_bandit_assault_hunt_mark_shard:DeclareFunctions()
	return {MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS}
end

--------------------------------------------------------------------------------

function modifier_undead_bandit_assault_hunt_mark_shard:GetModifierPhysicalArmorBonus()
	return self.nArmorReduction
end

--------------------------------------------------------------------------------

function modifier_undead_bandit_assault_hunt_mark_shard:GetEffectName()
	return "particles/units/heroes/undead_bandit/undead_bandit_assault_hunt_shard.vpcf"
end

--------------------------------------------------------------------------------

function modifier_undead_bandit_assault_hunt_mark_shard:GetEffectAttachType()
	return PATTACH_OVERHEAD_FOLLOW
end

--------------------------------------------------------------------------------

function modifier_undead_bandit_assault_hunt_mark_shard:ShouldUseOverheadOffset()
	return true
end