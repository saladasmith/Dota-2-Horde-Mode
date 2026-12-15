tinker_horde_heat_seeking_missile = class({})

function tinker_horde_heat_seeking_missile:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_tinker/tinker_missile.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_tinker/tinker_missile_dud.vpcf", context)
	PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_tinker.vsndevts", context)
end


function tinker_horde_heat_seeking_missile:OnSpellStart()
	local caster = self:GetCaster()
	local radius = self:GetSpecialValueFor("radius")
	local targets = self:GetSpecialValueFor("targets")
	local speed = self:GetSpecialValueFor("speed")
	local extra = false

	local pfx = "particles/units/heroes/hero_tinker/tinker_missile_dud.vpcf"

	if caster:HasTalent("special_bonus_unique_tinker_6") then
		targets = targets + caster:GetTalentValue("special_bonus_unique_tinker_6")
	end

	if caster:HasAbility("special_bonus_unique_tinker_missile") and caster:FindAbilityByName("special_bonus_unique_tinker_missile"):GetLevel() > 0 then
		extra = true
	end

	local missileProjectile = {
		EffectName = "particles/units/heroes/hero_tinker/tinker_missile.vpcf",
		Ability = self,
		Source = caster,
		bProvidesVision = false,
		Target = nil,
		iMoveSpeed = speed,
		bDodgeable = true,
		bReplaceExisting = false,
		iSourceAttachment = DOTA_PROJECTILE_ATTACHMENT_ATTACK_3
	}

	--changing for nyx boss specifically
	--local enemies = FindUnitsInRadius(caster:GetTeamNumber(), caster:GetAbsOrigin(), caster, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS, FIND_CLOSEST, false)
	local enemies = FindUnitsInRadius(caster:GetTeamNumber(), caster:GetAbsOrigin(), caster, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NO_INVIS, FIND_CLOSEST, false)
	local hit = {}
	if #enemies > 0 then
		EmitSoundOn("Hero_Tinker.Heat-Seeking_Missile", caster)
		for _, enemy in pairs(enemies) do
			if targets > 0 then
				missileProjectile.Target = enemy
				ProjectileManager:CreateTrackingProjectile(missileProjectile)
				table.insert(hit, enemy)
				targets = targets -1
			end
		end

		if extra then
			Timers:CreateTimer(0.12, function()
				EmitSoundOn("Hero_Tinker.Heat-Seeking_Missile", caster)
				for _, enemy in pairs(hit) do
					missileProjectile.Target = enemy
					ProjectileManager:CreateTrackingProjectile(missileProjectile)
				end
			end)
		end

		if caster:GetName() == "npc_dota_hero_tinker" and RollPseudoRandomPercentage(20, 0, self) then
			EmitSoundOnEntityForPlayer("HordeTinker.MissileCast", caster, caster:GetPlayerOwnerID())
		end

	else
		local failFx = ParticleManager:CreateParticle(pfx, PATTACH_ABSORIGIN, caster)
		ParticleManager:SetParticleControlEnt(failFx, 0, caster, PATTACH_POINT, "ArbitraryChain7_plc7", caster:GetAbsOrigin(), true)
		ParticleManager:ReleaseParticleIndex(failFx)
		EmitSoundOn("Hero_Tinker.Heat-Seeking_Missile_Dud", caster)
	end

end

function tinker_horde_heat_seeking_missile:OnProjectileHit(hTarget, vLocation)
	if not hTarget then
		return 0
	end
	
	local caster = self:GetCaster()
	local damage = self:GetSpecialValueFor("damage")
	local pfx = "particles/units/heroes/hero_tinker/tinker_missle_explosion.vpcf"

	local damageTable = {
		victim = hTarget,
		attacker = caster,
		damage = damage,
		damage_type = self:GetAbilityDamageType(),
		ability = self
	}
	ApplyDamage(damageTable)

	local explosionFx = ParticleManager:CreateParticle(pfx, PATTACH_ABSORIGIN_FOLLOW, hTarget)
	ParticleManager:SetParticleControlEnt(explosionFx, 0, hTarget, PATTACH_POINT, "attach_hitloc", hTarget:GetAbsOrigin(), true)
	ParticleManager:ReleaseParticleIndex(explosionFx)

	EmitSoundOn("Hero_Tinker.Heat-Seeking_Missile.Impact", hTarget)
end