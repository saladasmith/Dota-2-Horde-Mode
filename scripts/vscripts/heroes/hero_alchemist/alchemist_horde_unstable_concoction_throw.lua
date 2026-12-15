alchemist_horde_unstable_concoction_throw = class({})

--------------------------------------------------------------------------------

function alchemist_horde_unstable_concoction_throw:GetAssociatedPrimaryAbilities()
	return "alchemist_horde_unstable_concoction"
end

--------------------------------------------------------------------------------

function alchemist_horde_unstable_concoction_throw:IsHiddenWhenStolen()
	return true
end

--------------------------------------------------------------------------------

function alchemist_horde_unstable_concoction_throw:OnUpgrade()
	local concoction = self:GetCaster():FindAbilityByName( "alchemist_horde_unstable_concoction" )
	if concoction then
		concoction:SetLevel(self:GetLevel())
	end
end

--------------------------------------------------------------------------------

function alchemist_horde_unstable_concoction_throw:GetAOERadius()
	return self:GetSpecialValueFor("midair_explosion_radius")
end

--------------------------------------------------------------------------------

function alchemist_horde_unstable_concoction_throw:OnSpellStart()
	local caster = self:GetCaster()
	local target = self:GetCursorTarget()
	local concoction_modifier = caster:FindModifierByName("modifier_alchemist_horde_unstable_concoction")
	if not concoction_modifier then 
		return
	end

	local remaining = concoction_modifier:GetRemainingTime()

	if remaining <= 1 and caster:GetName() == "npc_dota_hero_alchemist" then
		EmitSoundOnEntityForPlayer("HordeAlchemist.ConcoctionTightThrow", caster, caster:GetPlayerOwnerID())
	end

	local concoction = {
		EffectName = "particles/units/heroes/hero_alchemist/alchemist_unstable_concoction_projectile.vpcf",
		Ability = self,
		Source = caster,
		Target = target,
		iMoveSpeed = self:GetSpecialValueFor("projectile_speed"),
		bDodgeable = false,
		bReplaceExisting = false,
		iSourceAttachment = DOTA_PROJECTILE_ATTACHMENT_ATTACK_3,
		bVisibleToEnemies = true,
		ExtraData = {
			remaining = remaining
		}
	}

	ProjectileManager:CreateTrackingProjectile(concoction)
	EmitSoundOn("Hero_Alchemist.UnstableConcoction.Throw", caster)
	concoction_modifier:Destroy()
end

--------------------------------------------------------------------------------

function alchemist_horde_unstable_concoction_throw:OnProjectileHit_ExtraData(hTarget, vLocation, extra)
	if not hTarget then
		return 0
	end

	local caster = self:GetCaster()
	local brew_time = self:GetSpecialValueFor("brew_time")
	local min_stun = self:GetSpecialValueFor("min_stun")
	local max_stun = self:GetSpecialValueFor("max_stun")
	local min_damage = self:GetSpecialValueFor("min_damage")
	local max_damage = self:GetSpecialValueFor("max_damage")
	local midair_explosion_radius = self:GetSpecialValueFor("midair_explosion_radius")

	if caster:HasTalent("special_bonus_unique_alchemist_2") then
		max_damage = max_damage + caster:GetTalentValue("special_bonus_unique_alchemist_2")
	end

	if caster:HasTalent("special_bonus_unique_alchemist") then
		midair_explosion_radius = midair_explosion_radius + caster:GetTalentValue("special_bonus_unique_alchemist")
	end

	local current_brew_time = math.min(brew_time + 0.5 - extra.remaining, brew_time)
	local debuff_scale = (current_brew_time / brew_time)
	local stun_duration = min_stun + ((max_stun - min_stun) * debuff_scale)
	local damage = min_damage + ((max_damage - min_damage) * debuff_scale)

	local damageTable = {
		victim = nil,
		attacker = caster,
		damage = damage,
		damage_type = DAMAGE_TYPE_PHYSICAL,
		ability = self
	}

	EmitSoundOn("Hero_Alchemist.UnstableConcoction.Stun", hTarget)

	local units = FindUnitsInRadius(caster:GetTeamNumber(), hTarget:GetAbsOrigin(), caster, midair_explosion_radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)
	for _,unit in pairs(units) do
		damageTable.victim = unit
		ApplyDamage(damageTable)
		unit:AddNewModifier(caster, self, "modifier_alchemist_horde_unstable_concoction_debuff", {duration = stun_duration * (1 - unit:GetStatusResistance())})
	end
end