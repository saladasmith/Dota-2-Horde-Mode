LinkLuaModifier("modifier_riki_horde_innate_backstab", 	"heroes/hero_riki/riki_horde_innate_backstab", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------

riki_horde_innate_backstab = class({})

--------------------------------------------------------------------------------

function riki_horde_innate_backstab:Precache( context )
    PrecacheResource("particle", "particles/units/heroes/hero_riki/riki_backstab.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_riki/riki_backstab_weak.vpcf", context)
end

--------------------------------------------------------------------------------

function riki_horde_innate_backstab:GetIntrinsicModifierName()
    return "modifier_riki_horde_innate_backstab"
end

--------------------------------------------------------------------------------

modifier_riki_horde_innate_backstab = class({})

--------------------------------------------------------------------------------

function modifier_riki_horde_innate_backstab:IsPurgable()	return false end
function modifier_riki_horde_innate_backstab:IsHidden()		return true end

--------------------------------------------------------------------------------

function modifier_riki_horde_innate_backstab:OnCreated(kv)
	local hAbility = self:GetAbility()

	self.nDamagMult = hAbility:GetSpecialValueFor("damage_multiplier")
	self.nAngle = hAbility:GetSpecialValueFor("backstab_angle")
	self.nNormalMult = hAbility:GetSpecialValueFor("normal_multiplier") / 100

	self.nBonusXP = hAbility:GetSpecialValueFor("bonus_xp")

	if not IsServer() then return end
end

--------------------------------------------------------------------------------

function modifier_riki_horde_innate_backstab:OnRefresh(kv)
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()

	self.nDamagMult = hAbility:GetSpecialValueFor("damage_multiplier")
	self.nAngle = hAbility:GetSpecialValueFor("backstab_angle") / 180
end

--------------------------------------------------------------------------------

function modifier_riki_horde_innate_backstab:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_EVENT_ON_ATTACK_LANDED,
		MODIFIER_PROPERTY_EXP_RATE_BOOST
	}
end

--------------------------------------------------------------------------------

function modifier_riki_horde_innate_backstab:GetModifierPercentageExpRateBoost(event)
	return self.nBonusXP
end

--------------------------------------------------------------------------------

function modifier_riki_horde_innate_backstab:GetModifierPreAttack_BonusDamage(event)
	if not IsServer() then return end
	local hAttacker = event.attacker
	local hTarget = event.target

	if not hTarget or hAttacker ~= self:GetParent() or hAttacker:PassivesDisabled() or hTarget:IsBuilding() or hTarget:IsOther() or hAttacker:IsIllusion() then
		return 0
	end

	local nDamage = self.nDamagMult * hAttacker:GetAgility()
	local vAttackDirection = (hTarget:GetAbsOrigin() - hAttacker:GetAbsOrigin()):Normalized()

	if hAttacker:HasModifier("modifier_riki_horde_blink_strike") or hTarget:GetForwardVector():Dot(vAttackDirection) > self.nAngle then
		return nDamage
	else
		return nDamage * self.nNormalMult
	end
end

--------------------------------------------------------------------------------

function modifier_riki_horde_innate_backstab:OnAttackLanded(event)
	if not IsServer() then return end
	local hAttacker = event.attacker
	local hTarget = event.target

	if hAttacker ~= self:GetParent() or not hTarget then return end

	if hAttacker:PassivesDisabled() or hTarget:IsBuilding() or hTarget:IsOther() then return end

	local vAttackDirection = (hTarget:GetAbsOrigin() - hAttacker:GetAbsOrigin()):Normalized()
	
	if (hTarget:GetForwardVector():Dot(vAttackDirection) > self.nAngle) then
		local nBackstabFX = ParticleManager:CreateParticle("particles/units/heroes/hero_riki/riki_backstab.vpcf", PATTACH_ABSORIGIN_FOLLOW, hTarget)
		ParticleManager:SetParticleControlEnt(nBackstabFX, 0, hTarget, PATTACH_POINT_FOLLOW, "attach_hitloc", hTarget:GetAbsOrigin(), true)
		ParticleManager:SetParticleControlForward(nBackstabFX, 0, hAttacker:GetForwardVector())
		ParticleManager:ReleaseParticleIndex(nBackstabFX)
		EmitSoundOn("Hero_Riki.Backstab", hTarget)
	else
		local nWeakBackstabFX = ParticleManager:CreateParticle("particles/units/heroes/hero_riki/riki_backstab_weak.vpcf", PATTACH_ABSORIGIN_FOLLOW, hTarget)
		ParticleManager:SetParticleControlEnt(nWeakBackstabFX, 0, hTarget, PATTACH_POINT_FOLLOW, "attach_hitloc", hTarget:GetAbsOrigin(), true)
		ParticleManager:SetParticleControlForward(nWeakBackstabFX, 0, hAttacker:GetForwardVector())
		ParticleManager:ReleaseParticleIndex(nWeakBackstabFX)
		hTarget:EmitSoundParams("Hero_Riki.Backstab", 1, 0.75, 0)
	end
end