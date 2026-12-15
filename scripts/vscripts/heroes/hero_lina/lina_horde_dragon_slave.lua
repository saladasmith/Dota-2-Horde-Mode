lina_horde_dragon_slave = class({})

--------------------------------------------------------------------------------

function lina_horde_dragon_slave:Precache( context )
	PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_lina.vsndevts", context)
	PrecacheResource("particle", "particles/units/heroes/hero_lina/lina_spell_dragon_slave.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_lina/lina_spell_dragon_slave_impact.vpcf", context)
end

--------------------------------------------------------------------------------

function lina_horde_dragon_slave:Spawn()
	if IsClient() then return end
	self.Dragon_Projectiles = {}
end

--------------------------------------------------------------------------------

function lina_horde_dragon_slave:OnSpellStart()
	self.Dragon_Projectiles = self.Dragon_Projectiles or {}	

	local hCaster = self:GetCaster()
	local vPosition = self:GetCursorPosition()

	if (vPosition - hCaster:GetOrigin()):Length2D() < 1 then
		vPosition = vPosition + hCaster:GetForwardVector() * 10
	end

	self:FireDragonSlave(vPosition, 100, self:GetCursorTarget())
end

--------------------------------------------------------------------------------

function lina_horde_dragon_slave:FireDragonSlave(vLocation, nDamagePct, hTarget)
	local hCaster = self:GetCaster()
	local vOrigin = hCaster:GetOrigin()
	local nSpeed = self:GetSpecialValueFor("dragon_slave_speed")

	local nDistance = self:GetEffectiveCastRange(vLocation, hCaster)
	local vDirection = vLocation - vOrigin

	vDirection.z = 0
	vDirection = vDirection:Normalized()

	local nDragonHandle = ProjectileManager:CreateLinearProjectile({
		Ability				= self,
		EffectName			= "particles/units/heroes/hero_lina/lina_spell_dragon_slave.vpcf",
		vSpawnOrigin		= vOrigin,
		fDistance			= nDistance,
		fStartRadius		= self:GetSpecialValueFor("dragon_slave_width_initial"),
		fEndRadius			= self:GetSpecialValueFor("dragon_slave_width_end"),
		Source				= hCaster,
		bHasFrontalCone		= true,
		bReplaceExisting	= false,
		iUnitTargetTeam		= self:GetAbilityTargetTeam(),
		iUnitTargetFlags	= self:GetAbilityTargetFlags(),
		iUnitTargetType		= self:GetAbilityTargetType(),
		fExpireTime 		= GameRules:GetGameTime() + (nDistance / nSpeed) + 2,
		bDeleteOnHit		= false,
		vVelocity			= vDirection * nSpeed,
		bProvidesVision		= false
	})

	self.Dragon_Projectiles[nDragonHandle] = {
		vStartPosition = vOrigin,
		LSACount = 0,
		nDamagePct = nDamagePct
	}

	hCaster:EmitSound("Hero_Lina.DragonSlave")
end

--------------------------------------------------------------------------------

function lina_horde_dragon_slave:OnProjectileHitHandle(hTarget, vLocation, iProjectileHandle)
	if not hTarget then self:ClearID(iProjectileHandle) return end

	local hCaster = self:GetCaster()
	local nDamage = self:GetSpecialValueFor("dragon_slave_damage")
	local hFierySoul = hCaster:FindAbilityByName("lina_horde_fiery_soul")

	if hFierySoul and hFierySoul:GetSpecialValueFor("bonus_spell_damage") > 0 then
		nDamage = nDamage + hFierySoul:GetSpecialValueFor("bonus_spell_damage") * hCaster:GetModifierStackCount("modifier_lina_horde_fiery_soul", hCaster)
	end

	local hInnate = hCaster:FindAbilityByName("lina_horde_slow_burn")

	if hInnate then
		local nBurnDamage = self:GetSpecialValueFor("dragon_slave_damage") * self.Dragon_Projectiles[iProjectileHandle]["nDamagePct"] / 100
		hTarget:AddNewModifier(hCaster, hInnate, "modifier_lina_horde_slow_burn", {duration = hInnate:GetSpecialValueFor("burn_duration") * (1 - hTarget:GetStatusResistance()), damage = nBurnDamage})
	end

	nDamage = nDamage * self.Dragon_Projectiles[iProjectileHandle]["nDamagePct"] / 100

	ApplyDamage({
		attacker = hCaster,
		victim = hTarget,
		damage = nDamage,
		damage_type = self:GetAbilityDamageType(),
		ability = self
	})

	local hInnate = hCaster:FindAbilityByName("lina_horde_fiery_soul")

	if hInnate then
		hInnate:CriticalMark(hTarget)
	end

	ParticleManager:ReleaseParticleIndex(
		ParticleManager:CreateParticle("particles/units/heroes/hero_lina/lina_spell_dragon_slave_impact.vpcf", PATTACH_ABSORIGIN_FOLLOW, hTarget)
	)
end

--------------------------------------------------------------------------------

function lina_horde_dragon_slave:ClearID(iProjectileHandle)
	if self.Dragon_Projectiles[iProjectileHandle] then
		for i = 0, #self.Dragon_Projectiles[iProjectileHandle] do
			self.Dragon_Projectiles[iProjectileHandle][i] = nil
		end
	end

	self.Dragon_Projectiles[iProjectileHandle] = nil
end