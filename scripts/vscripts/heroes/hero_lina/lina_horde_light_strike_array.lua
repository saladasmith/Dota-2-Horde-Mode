lina_horde_light_strike_array = class({})

--------------------------------------------------------------------------------

function lina_horde_light_strike_array:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_lina/lina_spell_light_strike_array.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_lina/lina_spell_light_strike_array_ray_team.vpcf", context)
end

--------------------------------------------------------------------------------

function lina_horde_light_strike_array:GetAOERadius()
	return self:GetSpecialValueFor("light_strike_array_aoe")
end

--------------------------------------------------------------------------------

function lina_horde_light_strike_array:OnSpellStart()	
	self:StartLSA(self:GetCursorPosition(), 100, self:GetSpecialValueFor("light_strike_array_delay_time"))
end

--------------------------------------------------------------------------------

function lina_horde_light_strike_array:StartLSA(vLocation, nPower, nDelay)
	local hCaster = self:GetCaster()
	local nRadius = self:GetSpecialValueFor("light_strike_array_aoe") * nPower / 100
	local sParticle = nPower == 100 and "particles/units/heroes/hero_lina/lina_spell_light_strike_array_ray_team.vpcf" or "particles/units/heroes/hero_lina/lina_spell_light_strike_array_ray_team_secondary.vpcf"

	EmitSoundOnLocationWithCaster(vLocation, "Ability.PreLightStrikeArray", hCaster)
	local nPrecastFX = ParticleManager:CreateParticleForTeam(sParticle, PATTACH_ABSORIGIN, hCaster, hCaster:GetTeamNumber())
	ParticleManager:SetParticleControl(nPrecastFX, 0, vLocation)
	ParticleManager:SetParticleControl(nPrecastFX, 1, Vector(nRadius, 0, 0))
	ParticleManager:ReleaseParticleIndex(nPrecastFX)

	Timers:CreateTimer(nDelay, function() self:ActivateLSA(vLocation, nPower) end)
end

--------------------------------------------------------------------------------

function lina_horde_light_strike_array:ActivateLSA(vLocation, nPower, bPulsate)
	local hCaster = self:GetCaster()
	local nRadius = self:GetSpecialValueFor("light_strike_array_aoe") * nPower / 100
	local nStunDuration = self:GetSpecialValueFor("light_strike_array_stun_duration")
	local bApplyBurn = false
	local hInnate = hCaster:FindAbilityByName("lina_horde_slow_burn")
	local nBurnDamage = 0
	local nDamage = self:GetSpecialValueFor("light_strike_array_damage")

	local hFierySoul = hCaster:FindAbilityByName("lina_horde_fiery_soul")
	
	local hDamageTable = {
		attacker = hCaster,
		victim = nil,
		damage = nDamage,
		damage_type = self:GetAbilityDamageType(),
		ability = self
	}

	if hInnate then
		bApplyBurn = true
		nBurnDamage = self:GetSpecialValueFor("light_strike_array_damage") * nPower / 100
	end

	hDamageTable.damage = hDamageTable.damage * nPower / 100

	local hEnemies = FindUnitsInRadius(hCaster:GetTeamNumber(), vLocation, nil, nRadius, self:GetAbilityTargetTeam(), self:GetAbilityTargetType(), self:GetAbilityTargetFlags(), 0, false)

	for _, hEnemy in pairs(hEnemies) do
		hEnemy:AddNewModifier(hCaster, self, "modifier_stunned", {duration = nStunDuration * (1 - hEnemy:GetStatusResistance())})
		hDamageTable.victim = hEnemy

		ApplyDamage(hDamageTable)

		if hFierySoul then
			hFierySoul:CriticalMark(hEnemy)
		end

		if bApplyBurn then
			hEnemy:AddNewModifier(hCaster, hInnate, "modifier_lina_horde_slow_burn", {duration = hInnate:GetSpecialValueFor("burn_duration") * (1 - hEnemy:GetStatusResistance()), damage = nBurnDamage})
		end
	end

	EmitSoundOnLocationWithCaster(vLocation, "Ability.LightStrikeArray", hCaster)
	local nPrecastFX = ParticleManager:CreateParticle("particles/units/heroes/hero_lina/lina_spell_light_strike_array.vpcf", PATTACH_ABSORIGIN, hCaster)
	ParticleManager:SetParticleControl(nPrecastFX, 0, vLocation)
	ParticleManager:SetParticleControl(nPrecastFX, 1, Vector(nRadius, 0, 0))
	ParticleManager:ReleaseParticleIndex(nPrecastFX)

	GridNav:DestroyTreesAroundPoint(vLocation, nRadius, false)
end