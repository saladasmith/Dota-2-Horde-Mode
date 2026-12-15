LinkLuaModifier("modifier_snapfire_horde_buckshot", 	"heroes/hero_snapfire/snapfire_horde_buckshot", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------

snapfire_horde_buckshot = class({})

-------------------------------------------------------------------------------------------------------------------------

function snapfire_horde_buckshot:Precache(context)
	PrecacheResource("particle", "particles/units/heroes/hero_snapfire/hero_snapfire_shells_projectile.vpcf", context)
end

--------------------------------------------------------------------------------

function snapfire_horde_buckshot:GetIntrinsicModifierName()
	return "modifier_snapfire_horde_buckshot"
end

--------------------------------------------------------------------------------

function snapfire_horde_buckshot:OnProjectileHit(hTarget, vLocation)
	if not hTarget then
		return 0
	end

	local hCaster = self:GetCaster()
	hCaster:PerformAttack(hTarget, false, true, true, false, false, true, true)

	ApplyDamage({
		attacker = hCaster,
		victim = hTarget,
        damage = hCaster:GetAverageTrueAttackDamage(nil) * self:GetSpecialValueFor("split_shot_damage_pct") / 100,
        damage_type = DAMAGE_TYPE_PHYSICAL,
        damage_flags = DOTA_DAMAGE_FLAG_SECONDARY_PROJECTILE_ATTACK,
        ability = self
	})

	EmitSoundOn("Hero_Snapfire.ProjectileImpact", hTarget)	
end

--------------------------------------------------------------------------------

modifier_snapfire_horde_buckshot = class({})

--------------------------------------------------------------------------------

function modifier_snapfire_horde_buckshot:IsPurgable()	return false end
function modifier_snapfire_horde_buckshot:IsHidden()	return true end

--------------------------------------------------------------------------------

function modifier_snapfire_horde_buckshot:OnCreated(kv)
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()
	
	if IsClient() then return end
	self.AttackRecords = {}

	self.nMissChance = hAbility:GetSpecialValueFor("miss_chance")
	self.nGlanceDamage = 100 - hAbility:GetSpecialValueFor("glancing_shot_damage_pct")
	self.nDamageAmp = hAbility:GetSpecialValueFor("damage_amp") / 100
	self.nSplitCount = hAbility:GetSpecialValueFor("split_shot")

	self.hAttackProjectile = {
		EffectName = "particles/units/heroes/hero_snapfire/hero_snapfire_base_attack.vpcf",
		Ability = hAbility,
		Source = nil,
		bProvidesVision = false,
		Target = nil,
		iMoveSpeed = hParent:GetProjectileSpeed(),
		bDodgeable = true,
		bIsAttack = true,
		bReplaceExisting = false,
		iSourceAttachment = DOTA_PROJECTILE_ATTACHMENT_HITLOCATION
	}
end

--------------------------------------------------------------------------------

function modifier_snapfire_horde_buckshot:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PROCATTACK_BONUS_DAMAGE_PHYSICAL,
		MODIFIER_EVENT_ON_ATTACK_RECORD,
		MODIFIER_EVENT_ON_ATTACK_FAIL,
		MODIFIER_EVENT_ON_ATTACK_RECORD_DESTROY,
		MODIFIER_PROPERTY_DAMAGEOUTGOING_PERCENTAGE
	}
end

--------------------------------------------------------------------------------

function modifier_snapfire_horde_buckshot:GetModifierProcAttack_BonusDamage_Physical(event)
	if IsClient() then return end
	if self.AttackRecords[event.record] then 
		self:SplitShot(event.target)
		return 0
	end
	return self.nDamageAmp * event.original_damage
end

--------------------------------------------------------------------------------

function modifier_snapfire_horde_buckshot:OnAttackRecord(event)
	if IsClient() or event.attacker ~= self:GetParent() or event.attacker:IsIllusion() then return end
	local hAttacker = event.attacker
	local hTarget = event.target

	if not hTarget or hTarget:IsOther() or event.no_attack_cooldown or not RollPseudoRandomPercentage(self.nMissChance, DOTA_PSEUDO_RANDOM_SNAPFIRE_GLANCING, hAttacker) then
		return 0
	end

	self.AttackRecords[event.record] = true
end

--------------------------------------------------------------------------------

function modifier_snapfire_horde_buckshot:OnAttackFail(event)
	if IsClient() or event.attacker ~= self:GetParent() then return end
	self:SplitShot(event.target)
end

--------------------------------------------------------------------------------

function modifier_snapfire_horde_buckshot:OnAttackRecordDestroy(event)
	if self.AttackRecords[event.record] then
		self.AttackRecords[event.record] = nil
	end
end

--------------------------------------------------------------------------------

function modifier_snapfire_horde_buckshot:SplitShot(hTarget)
	if not hTarget or hTarget:IsNull() or self.nSplitCount < 1 then return end
	local hParent = self:GetParent()
	local nTargets = 0

	local hEnemies = FindUnitsInRadius(hParent:GetTeamNumber(), hTarget:GetAbsOrigin(), nil, hParent:Script_GetAttackRange(), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS + DOTA_UNIT_TARGET_FLAG_NOT_ATTACK_IMMUNE, 0, false)

	for _, hUnit in pairs(hEnemies) do
		if hUnit ~= hTarget then
			self.hAttackProjectile.Source = hTarget
			self.hAttackProjectile.Target = hUnit
			ProjectileManager:CreateTrackingProjectile(self.hAttackProjectile)
			nTargets = nTargets + 1

			if nTargets >= self.nSplitCount then break end
		end
	end
end

--------------------------------------------------------------------------------

function modifier_snapfire_horde_buckshot:GetModifierDamageOutgoing_Percentage(event)
	if IsServer() and self.AttackRecords[event.record] then
		return -self.nGlanceDamage
	end
end