morphling_horde_adaptive_strike_agi = class({})

--------------------------------------------------------------------------------

function morphling_horde_adaptive_strike_agi:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_morphling/morphling_adaptive_strike_agi_proj.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_morphling/morphling_adaptive_strike.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_morphling/morphling_adaptive_strike_horde_aoe.vpcf", context)
end

--------------------------------------------------------------------------------

function morphling_horde_adaptive_strike_agi:OnUpgrade()
	local hVanilla = self:GetCaster():FindAbilityByName("morphling_adaptive_strike_agi")

	if hVanilla then hVanilla:SetLevel(self:GetLevel()) end
end

--------------------------------------------------------------------------------

function morphling_horde_adaptive_strike_agi:GetAOERadius()
	return self:GetSpecialValueFor("radius")
end

--------------------------------------------------------------------------------

function morphling_horde_adaptive_strike_agi:OnSpellStart()
	local caster = self:GetCaster()

	ProjectileManager:CreateTrackingProjectile({
		vSourceLoc = caster:GetAttachmentOrigin(caster:ScriptLookupAttachment("attach_attack1")),
		Target = self:GetCursorTarget(),
		iMoveSpeed = self:GetSpecialValueFor("projectile_speed"),
		flExpireTime = GameRules:GetGameTime() + 10,
		bDodgeable = true,
		bIgnoreObstructions = true,
		EffectName = "particles/units/heroes/hero_morphling/morphling_adaptive_strike_agi_proj.vpcf",
		Ability = self
	})

	caster:EmitSound("Hero_Morphling.AdaptiveStrikeAgi.Cast")
end

--------------------------------------------------------------------------------

function morphling_horde_adaptive_strike_agi:OnProjectileHit(target, location)
    if not target or target:TriggerSpellAbsorb(self) then return end

    local caster = self:GetCaster()
    local agility = caster:GetAgility()
    local strength = caster:GetStrength()
    

    local damage_base = self:GetSpecialValueFor("damage_base")
    local damage_min_mult = self:GetSpecialValueFor("damage_min")
    local damage_max_mult = self:GetSpecialValueFor("damage_max")
    
    local stun_min = self:GetSpecialValueFor("stun_min")
    local stun_max = self:GetSpecialValueFor("stun_max")
    
    local knockback_min = self:GetSpecialValueFor("knockback_min")
    local knockback_max = self:GetSpecialValueFor("knockback_max")
    local knockback_duration = self:GetSpecialValueFor("knockback_duration")

    local ratio_threshold = 1.5

    local damage_multiplier = damage_min_mult

    if agility > strength * ratio_threshold then
        damage_multiplier = damage_max_mult
    end

    local stun_duration = stun_min
    local knockback_distance = knockback_min

    if strength > agility * ratio_threshold then
        stun_duration = stun_max
        knockback_distance = knockback_max
    end

    local final_damage = damage_base + (agility * damage_multiplier)
    
    local enemies = FindUnitsInRadius(
        caster:GetTeam(), 
        target:GetOrigin(), 
        nil, 
        self:GetSpecialValueFor("radius"), 
        DOTA_UNIT_TARGET_TEAM_ENEMY, 
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 
        DOTA_UNIT_TARGET_FLAG_NO_INVIS + DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE, 
        0, 
        false
    )

    local damage_table = {
        attacker = caster,
        damage = final_damage,
        damage_type = self:GetAbilityDamageType(),
        ability = self
    }

	local knockback_properties = {
		center_x = caster:GetOrigin().x,
		center_y = caster:GetOrigin().y,
		center_z = caster:GetOrigin().z,
		duration = knockback_duration,
		knockback_duration = knockback_duration,
		knockback_distance = knockback_distance,
		knockback_height = 0,
		should_stun = 0
	}

    for _, enemy in pairs(enemies) do
        damage_table.victim = enemy
        ApplyDamage(damage_table)

		if enemy:HasModifier("modifier_knockback") then enemy:RemoveModifierByName("modifier_knockback") end
		enemy:AddNewModifier(caster, self, "modifier_knockback", knockback_properties)

		if stun_duration > 0 then
			target:AddNewModifier(caster, self, "modifier_stunned", { duration = stun_duration })
		end
    end

	if stun_duration > 0 then
		target:EmitSound("Hero_Morphling.AdaptiveStrikeStr.Target")
	end

    local impact_fx = ParticleManager:CreateParticle("particles/units/heroes/hero_morphling/morphling_adaptive_strike.vpcf", PATTACH_ABSORIGIN_FOLLOW, target)
    ParticleManager:SetParticleControlEnt(impact_fx, 1, target, PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", Vector(0, 0, 0), true)
    ParticleManager:ReleaseParticleIndex(impact_fx)

    local area_fx = ParticleManager:CreateParticle("particles/units/heroes/hero_morphling/morphling_adaptive_strike_horde_aoe.vpcf", PATTACH_ABSORIGIN_FOLLOW, target)
    ParticleManager:SetParticleControlEnt(area_fx, 1, target, PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", Vector(0, 0, 0), true)
    ParticleManager:ReleaseParticleIndex(area_fx)

    target:EmitSound("Hero_Morphling.AdaptiveStrikeAgi.Target")
end