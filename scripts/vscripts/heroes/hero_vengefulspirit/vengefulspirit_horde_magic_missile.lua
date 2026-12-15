vengefulspirit_horde_magic_missile = class({})
--------------------------------------------------------------------------------

function vengefulspirit_horde_magic_missile:Precache( context )
    PrecacheResource("particle", "particles/units/heroes/hero_vengeful/vengeful_magic_missle.vpcf", context )
end

--------------------------------------------------------------------------------

function vengefulspirit_horde_magic_missile:GetAOERadius()
	return self:GetSpecialValueFor( "radius" )
end

--------------------------------------------------------------------------------

function vengefulspirit_horde_magic_missile:OnSpellStart(bNetherSwap)
	local hCaster = self:GetCaster()
	local hTarget = self:GetCursorTarget()
	local nSpeed = self:GetSpecialValueFor("magic_missile_speed")
	local nRadius = self:GetSpecialValueFor("radius")
	local nAttachPoint = DOTA_PROJECTILE_ATTACHMENT_ATTACK_2

	if bNetherSwap then
		nRadius = hCaster:GetTalentValue("special_bonus_unique_vengefulspirit_swap")
		nAttachPoint = DOTA_PROJECTILE_ATTACHMENT_HITLOCATION
	end

	local hMagicMissile = 
	{
		Source = hCaster,
		iSourceAttachment = nAttachPoint,
		Target = nil,
		Ability = self,
		iMoveSpeed = nSpeed,
		EffectName = "particles/units/heroes/hero_vengeful/vengeful_magic_missle.vpcf",
		bDodgeable = true,
	}

	EmitSoundOn("Hero_VengefulSpirit.MagicMissile", hCaster)

	local hEnemies = FindUnitsInRadius(hCaster:GetTeam(), hTarget:GetOrigin(), nil, nRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false )
	for _, hEnemy in pairs(hEnemies) do
		hMagicMissile.Target = hEnemy
		ProjectileManager:CreateTrackingProjectile(hMagicMissile)
	end

	if hCaster:GetName() == "npc_dota_hero_vengefulspirit" and RollPseudoRandomPercentage(5, 0, self) then
		EmitSoundOnEntityForPlayer("HordeVenge.MagicMissileCast", hCaster, hCaster:GetPlayerOwnerID())
	end
end

function vengefulspirit_horde_magic_missile:OnProjectileHit(hTarget, vLocation)
	if not hTarget then
		return 0
	end
	
	local hCaster = self:GetCaster()
	local flDuration = self:GetSpecialValueFor("magic_missile_stun")
	local nDamage = self:GetSpecialValueFor("magic_missile_damage") + self:GetSpecialValueFor("damage_per_lasthit") * (hCaster:GetLastHits() + hCaster:GetDenies())

	if hTarget:TriggerSpellReflect(self) or hTarget:TriggerSpellAbsorb(self) then return end

	local hDamageTable = {
		victim = hTarget, 
		attacker = hCaster,
		damage = nDamage,
		damage_type = self:GetAbilityDamageType(),
		ability = self
	}
	ApplyDamage(hDamageTable)

	hTarget:AddNewModifier(hCaster, self, "modifier_stunned", {duration = flDuration * (1 - hTarget:GetStatusResistance())})
	EmitSoundOn("Hero_VengefulSpirit.MagicMissileImpact", hTarget)

end
