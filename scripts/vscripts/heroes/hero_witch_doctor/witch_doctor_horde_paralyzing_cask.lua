witch_doctor_horde_paralyzing_cask = class({})

function witch_doctor_horde_paralyzing_cask:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_witchdoctor/witchdoctor_cask.vpcf", context)
end


function witch_doctor_horde_paralyzing_cask:GetAOERadius()
	return self:GetSpecialValueFor("radius")
end


function witch_doctor_horde_paralyzing_cask:OnSpellStart()
	local hCaster = self:GetCaster()
	local hTarget =  self:GetCursorTarget()
	local nBounces = self:GetSpecialValueFor("bounces")

	EmitSoundOn("Hero_WitchDoctor.Paralyzing_Cask_Cast", hCaster)

	self:LaunchSkull(hCaster, hTarget, nBounces, true, nBounces)

	if hCaster:GetName() == "npc_dota_hero_witch_doctor" then
		EmitSoundOnEntityForPlayer("WitchDoctor.CaskCast", hCaster, hCaster:GetPlayerOwnerID())
	end
end

function witch_doctor_horde_paralyzing_cask:LaunchSkull(hSource, hTarget, nBounces, bMain, nOriginalBounces)
	if not hTarget then
		return 0
	end
	
	local hCaster = self:GetCaster()
	local iSpeed = self:GetSpecialValueFor("speed")
	local iAttachment = DOTA_PROJECTILE_ATTACHMENT_HITLOCATION

	if bMain then
		iAttachment = DOTA_PROJECTILE_ATTACHMENT_ATTACK_1
	end

	local hSkullProjectile = {
		EffectName = "particles/units/heroes/hero_witchdoctor/witchdoctor_cask.vpcf",
		Ability = self,
		Source = hSource,
		bProvidesVision = false,
		Target = hTarget,
		iMoveSpeed = iSpeed,
		bDodgeable = false,
		bReplaceExisting = false,
		iSourceAttachment = iAttachment,
		ExtraData = {
			nBounces = nBounces,
			nOriginalBounces = nOriginalBounces
		}
	}

	ProjectileManager:CreateTrackingProjectile(hSkullProjectile)
end

function witch_doctor_horde_paralyzing_cask:OnProjectileHit_ExtraData(hTarget, vLocation, hExtra)
	local hCaster = self:GetCaster()
	local flDuration = self:GetSpecialValueFor("duration")
	local iBounceRange = self:GetSpecialValueFor("bounce_range")
	local iDamageRadius = self:GetSpecialValueFor("radius")
	local nBounces = hExtra.nBounces
	local nOriginalBounces = hExtra.nOriginalBounces
	local bBounced = false

	local nBounceDamage = self:GetSpecialValueFor("bounce_bonus_damage") * (nOriginalBounces - nBounces)

	print(nBounceDamage)

	local hDamageTable = {
		victim = hTarget,
		attacker = hCaster,
		damage = self:GetAbilityDamage() + nBounceDamage,
		damage_type = self:GetAbilityDamageType(),
		ability = self
	}

	if not hTarget:TriggerSpellAbsorb(self) then
		ApplyDamage(hDamageTable)
		hTarget:AddNewModifier(hCaster, self, "modifier_stunned", {duration = flDuration * (1 - hTarget:GetStatusResistance())})
		EmitSoundOn("Hero_WitchDoctor.Paralyzing_Cask_Bounce", hTarget)
	end

	local hEnemies = FindUnitsInRadius(hCaster:GetTeamNumber(), hTarget:GetAbsOrigin(), nil, iDamageRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false)
	for _, hEnemy in pairs(hEnemies) do
		if hEnemy ~= hTarget then
			hDamageTable.victim = hEnemy
			ApplyDamage(hDamageTable)
		end
	end

	if nBounces == 0 then
		return
	end

	hEnemies = FindUnitsInRadius(hCaster:GetTeamNumber(), hTarget:GetAbsOrigin(), nil, iBounceRange, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false)
	for _, hEnemy in pairs(hEnemies) do
		if hEnemy ~= hTarget then
			Timers:CreateTimer(self:GetSpecialValueFor("bounce_delay"), function() self:LaunchSkull(hTarget, hEnemy, nBounces-1, false, nOriginalBounces) end)
			break
		end
	end
end