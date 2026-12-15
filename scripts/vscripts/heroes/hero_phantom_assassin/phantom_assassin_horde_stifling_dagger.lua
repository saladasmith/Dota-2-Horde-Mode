LinkLuaModifier("modifier_phantom_assassin_horde_stiflingdagger_caster", 	"heroes/hero_phantom_assassin/phantom_assassin_horde_stifling_dagger", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_phantom_assassin_horde_dagger_recast", 			"heroes/hero_phantom_assassin/phantom_assassin_horde_stifling_dagger", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------

phantom_assassin_horde_stifling_dagger = class({})

--------------------------------------------------------------------------------

function phantom_assassin_horde_stifling_dagger:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_phantom_assassin/phantom_assassin_stifling_dagger.vpcf", context)
end

--------------------------------------------------------------------------------

function phantom_assassin_horde_stifling_dagger:GetIntrinsicModifierName()
	return "modifier_phantom_assassin_horde_stiflingdagger_caster"
end

--------------------------------------------------------------------------------

function phantom_assassin_horde_stifling_dagger:GetAOERadius()
	return self:GetSpecialValueFor("radius")
end

--------------------------------------------------------------------------------

function phantom_assassin_horde_stifling_dagger:GetPlaybackRateOverride()
	return 0.3 / self:GetCastPoint()
end

--------------------------------------------------------------------------------

function phantom_assassin_horde_stifling_dagger:OnSpellStart()
	local hCaster = self:GetCaster()
	local hTarget = self:GetCursorTarget()
	local hTalent = hCaster:FindAbilityByName("special_bonus_unique_phantom_assassin")
	local iSearchRange = self:GetCastRange(hCaster:GetAbsOrigin(), nil) + 300
	local hSecondTarget = nil
	local nAdditionalEnemies = 0

	self:LaunchDagger(hCaster, hTarget, false)

	if hTalent and hTalent:IsTrained() then
		local hEnemies = FindUnitsInRadius(hCaster:GetTeamNumber(), hCaster:GetAbsOrigin(), nil, iSearchRange, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NO_INVIS + DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE, 0, false)
		for _, hEnemy in pairs(hEnemies) do
			if hEnemy ~= hTarget and hEnemy ~= hSecondTarget and nAdditionalEnemies < 2 then
				self:LaunchDagger(hCaster, hEnemy)
				hSecondTarget = hEnemy
				nAdditionalEnemies = nAdditionalEnemies + 1
			end
		end
	end
end

--------------------------------------------------------------------------------

function phantom_assassin_horde_stifling_dagger:LaunchDagger(hSource, hTarget, bRecast)
	if not hTarget then
		return 0
	end

	local hCaster = self:GetCaster()
	local iRadius = self:GetSpecialValueFor("radius")
	local flSpeed = self:GetSpecialValueFor("dagger_speed")

	EmitSoundOn("Hero_PhantomAssassin.Dagger.Cast", hCaster)

	bRecast = bRecast and 1 or 0

	local nAttachment = hSource == hCaster and DOTA_PROJECTILE_ATTACHMENT_ATTACK_2 or DOTA_PROJECTILE_ATTACHMENT_HITLOCATION

	local hDaggerProjectile = {
		EffectName = "particles/units/heroes/hero_phantom_assassin/phantom_assassin_stifling_dagger.vpcf",
		Ability = self,
		Source = hSource,
		bProvidesVision = true,
		iVisionRadius = 450,
		iVisionTeamNumber = hCaster:GetTeamNumber(),
		Target = hTarget,
		iMoveSpeed = flSpeed,
		bDodgeable = true,
		bReplaceExisting = false,
		iSourceAttachment = nAttachment,
		ExtraData = {
			bRecast = bRecast
		},
	}

	ProjectileManager:CreateTrackingProjectile(hDaggerProjectile)
end

--------------------------------------------------------------------------------

function phantom_assassin_horde_stifling_dagger:OnProjectileHit_ExtraData(hTarget, vLocation, ExtraData)
	if not hTarget or not hTarget:IsAlive() then
		return 0
	end

	local hCaster = self:GetCaster()
	local hModifier = hCaster:FindModifierByName("modifier_phantom_assassin_horde_stiflingdagger_caster")
	local flDuration = self:GetSpecialValueFor("duration")
	local iRadius = self:GetSpecialValueFor("radius")
	local nRecastTime = self:GetSpecialValueFor("dagger_recast_time")
	local bRecast = ExtraData.bRecast == 1

	if bRecast then flDuration = flDuration * self:GetSpecialValueFor("dagger_secondary_reduce") / 100 end

	if hTarget:TriggerSpellAbsorb(self) then return end

	local hEnemies = FindUnitsInRadius(hCaster:GetTeamNumber(), hTarget:GetAbsOrigin(), nil, iRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)
	for _, hEnemy in pairs(hEnemies) do
		hModifier.bDaggerRecast = bRecast
		hModifier.bActive = true
		hCaster:PerformAttack(hEnemy, false, hEnemy == hTarget, true, false, false, false, true)
		hModifier.bActive = false
		hModifier.bDaggerRecast = false
		hEnemy:AddNewModifier(hCaster, self, "modifier_phantom_assassin_stiflingdagger", {duration = flDuration * (1 - hEnemy:GetStatusResistance())})
		EmitSoundOn("Hero_PhantomAssassin.Dagger.Target", hEnemy)

		if hEnemy == hTarget and nRecastTime > 0 then
			hTarget:AddNewModifier(hCaster, self, "modifier_phantom_assassin_horde_dagger_recast", {duration = nRecastTime})
		end
	end

end

--------------------------------------------------------------------------------------------------

modifier_phantom_assassin_horde_stiflingdagger_caster = class({})

--------------------------------------------------------------------------------

function modifier_phantom_assassin_horde_stiflingdagger_caster:IsHidden()			return true end
function modifier_phantom_assassin_horde_stiflingdagger_caster:IsPurgable()			return false end
function modifier_phantom_assassin_horde_stiflingdagger_caster:IsPermanent()		return true end
function modifier_phantom_assassin_horde_stiflingdagger_caster:RemoveOnDeath()		return false end

--------------------------------------------------------------------------------

function modifier_phantom_assassin_horde_stiflingdagger_caster:OnCreated(kv)
	if IsServer() then
		self.bActive = false
		self.bDaggerRecast = false

		self.flBaseDamage = self:GetAbility():GetSpecialValueFor("base_damage")
		self.flAttackDamagePercent = self:GetAbility():GetSpecialValueFor("attack_factor")
		self.nDaggerRecastMult = self:GetAbility():GetSpecialValueFor("dagger_secondary_reduce") / 100
	end
end

--------------------------------------------------------------------------------

function modifier_phantom_assassin_horde_stiflingdagger_caster:OnRefresh(kv)
	if IsServer() then
		self.flBaseDamage = self:GetAbility():GetSpecialValueFor("base_damage")
		self.flAttackDamagePercent = self:GetAbility():GetSpecialValueFor("attack_factor")
	end
end

--------------------------------------------------------------------------------

function modifier_phantom_assassin_horde_stiflingdagger_caster:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_DAMAGEOUTGOING_PERCENTAGE,
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE
	}
end

--------------------------------------------------------------------------------

function modifier_phantom_assassin_horde_stiflingdagger_caster:GetModifierDamageOutgoing_Percentage( params )
	if IsServer() then
		if self.bDaggerRecast then
			return self.flAttackDamagePercent / self.nDaggerRecastMult
		end

		if self.bActive == true then
			return self.flAttackDamagePercent
		end
	end
end

--------------------------------------------------------------------------------

function modifier_phantom_assassin_horde_stiflingdagger_caster:GetModifierPreAttack_BonusDamage( params )
	if IsServer() then
		if self.bActive == true then
			return self.flBaseDamage
		end
	end
end

--------------------------------------------------------------------------------

modifier_phantom_assassin_horde_dagger_recast = class({})

--------------------------------------------------------------------------------

function modifier_phantom_assassin_horde_dagger_recast:IsPurgable() return false end

--------------------------------------------------------------------------------

function modifier_phantom_assassin_horde_dagger_recast:OnCreated()
	local hAbility = self:GetAbility()

	self.hParent = self:GetParent()

	if IsClient() then return end
	self.nRange = hAbility:GetEffectiveCastRange(self.hParent:GetOrigin(), self.hParent)
	self:SetStackCount(1)
end

--------------------------------------------------------------------------------

function modifier_phantom_assassin_horde_dagger_recast:OnRefresh()
	if IsClient() then return end
	self:IncrementStackCount()
end

--------------------------------------------------------------------------------

function modifier_phantom_assassin_horde_dagger_recast:DeclareFunctions()
	return {MODIFIER_EVENT_ON_DEATH}
end

--------------------------------------------------------------------------------

function modifier_phantom_assassin_horde_dagger_recast:OnDeath(event)
	if event.unit ~= self.hParent or IsClient() then return end
	local hAbility = self:GetAbility()
	local hCaster = self:GetCaster()
	local nStacks = self:GetStackCount()

	local hEnemies = FindUnitsInRadius(hCaster:GetTeamNumber(), self.hParent:GetOrigin(), nil, self.nRange, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NO_INVIS, FIND_ANY_ORDER, false)

	while nStacks > 0 do
		for _, hEnemy in pairs(hEnemies) do
			if hEnemy ~= self.hParent then
				hAbility:LaunchDagger(self.hParent, hEnemy, true)
				nStacks = nStacks - 1
				if nStacks < 1 then break end
			end
		end
		break
	end
end