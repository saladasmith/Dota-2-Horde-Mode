LinkLuaModifier("modifier_omniknight_horde_hammer_of_purity", 	"heroes/hero_omniknight/omniknight_horde_hammer_of_purity", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------

omniknight_horde_hammer_of_purity = class({})

--------------------------------------------------------------------------------

function omniknight_horde_hammer_of_purity:GetIntrinsicModifierName()
	return "modifier_omniknight_horde_hammer_of_purity"
end

--------------------------------------------------------------------------------

function omniknight_horde_hammer_of_purity:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_omniknight/omniknight_hammer_of_purity_projectile.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_omniknight/omniknight_shard_hammer_of_purity_target.vpcf", context )
    PrecacheResource("particle", "particles/units/heroes/hero_omniknight/omniknight_shard_hammer_of_purity_overhead_debuff.vpcf", context )
end

--------------------------------------------------------------------------------

function omniknight_horde_hammer_of_purity:GetAOERadius()
	return self:GetSpecialValueFor("radius")
end

--------------------------------------------------------------------------------

function omniknight_horde_hammer_of_purity:GetCastRange(vLocation, hTarget)
	return self:GetCaster():Script_GetAttackRange()
end

--------------------------------------------------------------------------------

function omniknight_horde_hammer_of_purity:OnSpellStart()
	self:Hammer(self:GetCursorTarget())
end

--------------------------------------------------------------------------------

function omniknight_horde_hammer_of_purity:Hammer(hTarget)
	local hCaster = self:GetCaster()
	local nRadius = self:GetSpecialValueFor("radius")
	local nDamagePct = self:GetSpecialValueFor("base_damage")
	local nBonusDamage = self:GetSpecialValueFor("bonus_damage")
	local hEnemies = FindUnitsInRadius(hCaster:GetTeamNumber(), hTarget:GetAbsOrigin(), nil, nRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false)

	local hDamageTable = {
		victim = nil,
		attacker = hCaster,
		damage = hCaster:GetAttackDamage() * nDamagePct / 100 + nBonusDamage,
		damage_type = self:GetAbilityDamageType(),
		ability = self,
	}

	hCaster:EmitSound("Hero_Omniknight.HammerOfPurity.Cast")
	EmitSoundOn("Hero_Omniknight.HammerOfPurity.Target", hTarget)

	for _, hEnemy in pairs(hEnemies) do
		hDamageTable.victim = hEnemy
		ApplyDamage(hDamageTable)

		ParticleManager:ReleaseParticleIndex(
			ParticleManager:CreateParticle("particles/units/heroes/hero_omniknight/omniknight_shard_hammer_of_purity_target.vpcf", PATTACH_ABSORIGIN_FOLLOW, hEnemy)
		)
	end

	self:UseResources(true, false, false, true)
end
--------------------------------------------------------------------------------

modifier_omniknight_horde_hammer_of_purity = modifier_omniknight_horde_hammer_of_purity or class({})

--------------------------------------------------------------------------------

function modifier_omniknight_horde_hammer_of_purity:IsHidden() return true end

--------------------------------------------------------------------------------

function modifier_omniknight_horde_hammer_of_purity:DeclareFunctions()
	return {MODIFIER_EVENT_ON_ATTACK_LANDED}
end

--------------------------------------------------------------------------------

function modifier_omniknight_horde_hammer_of_purity:OnAttackLanded(event)
	if IsClient() or event.attacker ~= self:GetParent() then return end

	local hTarget = event.target
	local hAttacker = event.attacker
	local hAbility = self:GetAbility()

	if hAttacker:GetTeamNumber() == hTarget:GetTeamNumber() or hTarget:IsBuilding() or hTarget:IsOther() or not self:CanUseOrb() then
		return 0
	end

	hAttacker:SetCursorCastTarget(hTarget)
	hAbility:OnSpellStart()
	hAttacker:SetCursorCastTarget(nil)
end

--------------------------------------------------------------------------------

function modifier_omniknight_horde_hammer_of_purity:CanUseOrb()
	local hAbility = self:GetAbility()
	local hAttacker = self:GetParent()

	if hAbility:IsFullyCastable() == false then
		return false
	end

	if hAttacker:IsSilenced() or hAttacker:PassivesDisabled() then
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