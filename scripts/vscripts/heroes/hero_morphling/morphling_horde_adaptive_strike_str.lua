LinkLuaModifier("modifier_morphling_horde_adaptive_strike_str", 	"heroes/hero_morphling/morphling_horde_adaptive_strike_str", LUA_MODIFIER_MOTION_NONE)
--------------------------------------------------------------------------------

morphling_horde_adaptive_strike_str = class({})

--------------------------------------------------------------------------------

function morphling_horde_adaptive_strike_str:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_morphling/morphling_adaptive_strike_str_proj.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_morphling/morphling_adaptive_strike_str_proj_no_impact.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_morphling/morphling_adaptive_str_impact.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_morphling/morphling_adaptive_strike_str_horde_aoe.vpcf", context)
end

--------------------------------------------------------------------------------

function morphling_horde_adaptive_strike_str:OnUpgrade()
	local hVanilla = self:GetCaster():FindAbilityByName("morphling_adaptive_strike_str")

	if hVanilla then hVanilla:SetLevel(self:GetLevel()) end
end

--------------------------------------------------------------------------------

function morphling_horde_adaptive_strike_str:GetIntrinsicModifierName()
	return "modifier_morphling_horde_adaptive_strike_str"
end

--------------------------------------------------------------------------------

function morphling_horde_adaptive_strike_str:GetAOERadius()
	return self:GetSpecialValueFor("radius")
end

--------------------------------------------------------------------------------

function morphling_horde_adaptive_strike_str:OnSpellStart()
	local caster = self:GetCaster()

	ProjectileManager:CreateTrackingProjectile({
		vSourceLoc = caster:GetAttachmentOrigin(caster:ScriptLookupAttachment("attach_attack1")),
		Target = self:GetCursorTarget(),
		iMoveSpeed = self:GetSpecialValueFor("projectile_speed"),
		flExpireTime = GameRules:GetGameTime() + 10,
		bDodgeable = true,
		bIgnoreObstructions = true,
		EffectName = "particles/units/heroes/hero_morphling/morphling_adaptive_strike_str_proj_no_impact.vpcf",
		Ability = self
	})

	caster:EmitSound("Hero_Morphling.AdaptiveStrikeStr.Cast")

	local linked_ability = caster:FindAbilityByName("morphling_horde_adaptive_strike_agi")

	if linked_ability then
		local shared_cooldown = self:GetSpecialValueFor("shared_cooldown")
		if linked_ability:GetCooldownTimeRemaining() < shared_cooldown then
			linked_ability:EndCooldown()
			linked_ability:StartCooldown(shared_cooldown)
		end
	end
end

--------------------------------------------------------------------------------

function morphling_horde_adaptive_strike_str:OnProjectileHit(target, location)
	if not target or target:TriggerSpellAbsorb(self) then return end

	local caster = self:GetCaster()
	local origin = caster:GetOrigin()
	local agility = caster:GetAgility()
	local strength = math.floor(caster:GetStrength() + 0.5)

	local min = self:GetSpecialValueFor("stun_min")
	local max = self:GetSpecialValueFor("stun_max")
	local min_knockback = self:GetSpecialValueFor("knockback_min")
	local max_knockback = self:GetSpecialValueFor("knockback_max")

	local pct = math.max(math.min(60, strength / (agility + strength) * 100), 40) - 40
	local scaled_stun = (max - min) * ((pct - 0) / (20 - 0)) + min
	local scaled_knockback = (max_knockback - min_knockback) * ((pct - 0) / (20 - 0)) + min_knockback
	
	local enemies = FindUnitsInRadius(caster:GetTeam(), target:GetOrigin(), nil, self:GetSpecialValueFor("radius"), 
		DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 
		DOTA_UNIT_TARGET_FLAG_NO_INVIS + DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE, 0, false
	)

	local kv = {
		center_x = origin.x,
		center_y = origin.y,
		center_z = origin.z,
		should_stun = true, 
		duration = scaled_stun,
		knockback_duration = scaled_knockback / self:GetSpecialValueFor("knockback_speed"),
		knockback_distance = scaled_knockback,
		knockback_height = 0,
	}

	for _, enemy in pairs(enemies) do
		if min_knockback > 0 then
			if enemy:HasModifier("modifier_knockback") then enemy:RemoveModifierByName("modifier_knockback") end

			enemy:AddNewModifier(caster, self, "modifier_knockback", kv)
		else
			enemy:AddNewModifier(caster, self, "modifier_stunned", {duration = scaled_stun})
		end
	end

	local direction = (target:GetAbsOrigin() - caster:GetAbsOrigin()):Normalized()

	local impact_fx = ParticleManager:CreateParticle("particles/units/heroes/hero_morphling/morphling_adaptive_str_impact.vpcf", PATTACH_ABSORIGIN, caster)
	ParticleManager:SetParticleControlTransformForward(impact_fx, 0, caster:GetAbsOrigin(), direction)
	ParticleManager:SetParticleControlEnt(impact_fx, 1, target, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0, 0, 0), false)
	ParticleManager:ReleaseParticleIndex(impact_fx)

	local area_fx = ParticleManager:CreateParticle("particles/units/heroes/hero_morphling/morphling_adaptive_strike_str_horde_aoe.vpcf", PATTACH_ABSORIGIN_FOLLOW, target)
	ParticleManager:SetParticleControlEnt(area_fx, 1, target, PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", Vector(0, 0, 0), true)
	ParticleManager:ReleaseParticleIndex(area_fx)

	target:EmitSound("Hero_Morphling.AdaptiveStrikeStr.Target")
end

--------------------------------------------------------------------------------

modifier_morphling_horde_adaptive_strike_str = class({})

--------------------------------------------------------------------------------

function modifier_morphling_horde_adaptive_strike_str:IsHidden()          return true end
function modifier_morphling_horde_adaptive_strike_str:IsPurgable()        return false end
function modifier_morphling_horde_adaptive_strike_str:IsPurgeException()  return false end
function modifier_morphling_horde_adaptive_strike_str:RemoveOnDeath()     return false end

--------------------------------------------------------------------------------

function modifier_morphling_horde_adaptive_strike_str:DeclareFunctions()
	return {MODIFIER_PROPERTY_STATS_STRENGTH_BONUS}
end

--------------------------------------------------------------------------------

function modifier_morphling_horde_adaptive_strike_str:GetModifierBonusStats_Strength()
	return self:GetAbility() and self:GetAbility():GetSpecialValueFor("bonus_attributes") or 0
end