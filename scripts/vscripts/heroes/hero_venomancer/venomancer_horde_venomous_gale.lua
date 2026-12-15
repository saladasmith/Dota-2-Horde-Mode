LinkLuaModifier( "modifier_venomancer_horde_venomous_gale", "heroes/hero_venomancer/venomancer_horde_venomous_gale", LUA_MODIFIER_MOTION_NONE )
--------------------------------------------------------------------------------


venomancer_horde_venomous_gale = class({})
--------------------------------------------------------------------------------

function venomancer_horde_venomous_gale:Precache( context )
    PrecacheResource("particle", "particles/units/heroes/hero_venomancer/venomancer_venomous_gale.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_venomancer/venomancer_venomous_gale_impact.vpcf", context)
end

--------------------------------------------------------------------------------

function venomancer_horde_venomous_gale:Spawn()
	if IsServer() then
		self.Gale_Projectiles = {}
	end
end

--------------------------------------------------------------------------------

function venomancer_horde_venomous_gale:OnSpellStart()
	if self.thinker and not self.thinker:IsNull() then
		self.thinker:Destroy()
	end

	local hCaster = self:GetCaster()
	local vPosition = self:GetCursorPosition()
	local nSpeed = self:GetSpecialValueFor("speed")
	local nRadius = self:GetSpecialValueFor("radius")
	local nVisionRadius = self:GetSpecialValueFor("vision_radius")
	local flDistance = self:GetCastRange(vPosition, nil) + hCaster:GetCastRangeBonus() + 25

	local vDirection = vPosition - hCaster:GetAbsOrigin()
	vDirection.z = 0
	vDirection = vDirection:Normalized()

	local hGaleProjectile = {
		Ability				= self,
		EffectName			= "particles/units/heroes/hero_venomancer/venomancer_venomous_gale.vpcf",
		vSpawnOrigin		= hCaster:GetAbsOrigin(),
		fDistance			= flDistance,
		fStartRadius		= nRadius,
		fEndRadius			= nRadius,
		Source				= hCaster,
		bHasFrontalCone		= false,
		bReplaceExisting	= false,
		iUnitTargetTeam		= DOTA_UNIT_TARGET_TEAM_ENEMY,
		iUnitTargetFlags	= DOTA_UNIT_TARGET_FLAG_NONE,
		iUnitTargetType		= DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
		fExpireTime 		= GameRules:GetGameTime() + (flDistance / nSpeed) + 2,
		bDeleteOnHit		= false,
		vVelocity			= vDirection * nSpeed,
		bProvidesVision		= true,
		iVisionRadius 		= nVisionRadius,
		iVisionTeamNumber 	= hCaster:GetTeamNumber(),
	}

	self.Gale_Projectiles[ProjectileManager:CreateLinearProjectile(hGaleProjectile)] = false

	EmitSoundOn("Hero_Venomancer.VenomousGale", hCaster)
end


function venomancer_horde_venomous_gale:OnProjectileHitHandle(hTarget, vLocation, iProjectileHandle)
	if not hTarget then
		self.Gale_Projectiles[iProjectileHandle] = nil
		return 0
	end

	local hCaster = self:GetCaster()
	local flDuration = self:GetSpecialValueFor("duration")

	hTarget:AddNewModifier(hCaster, self, "modifier_venomancer_horde_venomous_gale", {duration = flDuration * (1 - hTarget:GetStatusResistance())})

	EmitSoundOn("Hero_Venomancer.VenomousGaleImpact", hTarget)
	ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/units/heroes/hero_venomancer/venomancer_venomous_gale_impact.vpcf", PATTACH_ABSORIGIN, hTarget))

	if self:GetSpecialValueFor("create_wards") > 0 and self.Gale_Projectiles[iProjectileHandle] ~= true then
		self.Gale_Projectiles[iProjectileHandle] = true
		self:SpawnWards(hTarget)
	end
end


function venomancer_horde_venomous_gale:SpawnWards(hTarget)
	if not hTarget then
		return 0
	end

	local hCaster = self:GetCaster()
	local vOrigin = hTarget:GetAbsOrigin()
	local hWardAbility = hCaster:FindAbilityByName("venomancer_plague_ward")

	if not hWardAbility then
		local hAllies = FindUnitsInRadius(hCaster:GetTeam(), hCaster:GetOrigin(), hCaster, -1, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NOT_ILLUSIONS+DOTA_UNIT_TARGET_FLAG_INVULNERABLE+DOTA_UNIT_TARGET_FLAG_DEAD+DOTA_UNIT_TARGET_FLAG_OUT_OF_WORLD, 0, false )
		for _, hAlly in pairs(hAllies) do
			if hAlly:GetName() == "npc_dota_hero_venomancer" then
				hWardAbility = hAlly:FindAbilityByName("venomancer_plague_ward")
			end
		end
	end

	if not hWardAbility or not hWardAbility:IsTrained() then
		return
	end

	local vRightPosition = vOrigin + hTarget:GetRightVector()*100
	local vLeftPosition = vOrigin - hTarget:GetRightVector()*100

	self:CreateWard(hTarget, vRightPosition)
	self:CreateWard(hTarget, vLeftPosition)

end

function venomancer_horde_venomous_gale:CreateWard(hTarget, vPosition)
	if not hTarget then
		return 0
	end

	local hCaster = self:GetCaster()
	local hWardAbility = hCaster:FindAbilityByName("venomancer_plague_ward")
	local flDuration = hWardAbility:GetSpecialValueFor("duration")
	local sWard = "npc_dota_venomancer_plague_ward_" .. hWardAbility:GetLevel()
	
	local vDirection = vPosition - hTarget:GetAbsOrigin()
	vDirection.z = 0
	vDirection:Normalized()

	local hWard = CreateUnitByName(sWard, vPosition, true, hCaster, hCaster, hCaster:GetTeamNumber())
	hWard:SetControllableByPlayer(hCaster:GetPlayerID(), true)
	hWard:SetForwardVector(vDirection)

	hWard:AddNewModifier(hCaster, self, "modifier_kill", {duration = flDuration})
	hWard:AddNewModifier(hCaster, self, "modifier_magic_immune", {duration = flDuration})

	if hCaster:HasTalent("special_bonus_unique_venomancer") then
		hWard:AddNewModifier(hCaster, hWardAbility, "modifier_plague_wards_bonus", {duration = flDuration})
	end

	EmitSoundOn("Hero_Venomancer.Plague_Ward", hWard)
	ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/units/heroes/hero_venomancer/venomancer_ward_cast.vpcf", PATTACH_ABSORIGIN, hWard))
end

--------------------------------------------------------------------------------

modifier_venomancer_horde_venomous_gale = class({})

--------------------------------------------------------------------------------

function modifier_venomancer_horde_venomous_gale:OnCreated( kv )
	local hParent = self:GetParent()
	local hCaster = self:GetCaster()
	local hAbility = self:GetAbility()

	self.nStrikeDamage = hAbility:GetSpecialValueFor("strike_damage")
	self.nTickDamage = hAbility:GetSpecialValueFor("tick_damage")
	self.flInterval = hAbility:GetSpecialValueFor("tick_interval")
	self.nMovementSlow = hAbility:GetSpecialValueFor("movement_slow")
	self.flMaxDuration = hAbility:GetSpecialValueFor("duration")

	self.nShardDamage = hAbility:GetSpecialValueFor("explosion_damage")
	self.nShardStun = hAbility:GetSpecialValueFor("explosion_stun_duration")

	if IsServer() then
		self.hDamageTable = {
			victim = hParent,
			attacker = hCaster,
			damage = self.nStrikeDamage,
			damage_type = DAMAGE_TYPE_MAGICAL,
			ability = hAbility
		}

		ApplyDamage(self.hDamageTable)

		self.hDamageTable.damage = self.nTickDamage

		self:StartIntervalThink(self.flInterval)
	end
end

function modifier_venomancer_horde_venomous_gale:OnDestroy()
	if IsClient() then return end
	local hParent = self:GetParent()
	local hCaster = self:GetCaster()
	local hAbility = self:GetAbility()

	if not hCaster:HasShard() then return end

	ApplyDamage({
		victim = hParent,
		attacker = hCaster,
		damage = self.nShardDamage,
		damage_type = DAMAGE_TYPE_MAGICAL,
		ability = hAbility
	})

	hParent:AddNewModifier(hCaster, hAbility, "modifier_stunned", {duration = self.nShardStun * (1 - hParent:GetStatusResistance())})
end

--------------------------------------------------------------------------------

function modifier_venomancer_horde_venomous_gale:OnIntervalThink()
	ApplyDamage(self.hDamageTable)
	SendOverheadEventMessage(nil, OVERHEAD_ALERT_BONUS_SPELL_DAMAGE, self:GetParent(), self.hDamageTable.damage, nil)
end

--------------------------------------------------------------------------------

function modifier_venomancer_horde_venomous_gale:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
		MODIFIER_PROPERTY_TOOLTIP,
		MODIFIER_EVENT_ON_DEATH
	}
end

--------------------------------------------------------------------------------

function modifier_venomancer_horde_venomous_gale:CheckState()
	local state = {}

	if self:GetParent():GetHealthPercent() <= 25 then
		state[MODIFIER_STATE_SPECIALLY_DENIABLE] = true
	end

	return state
end

--------------------------------------------------------------------------------

function modifier_venomancer_horde_venomous_gale:OnDeath(event)
	if not IsServer() then return end

	local hCaster = self:GetCaster()
	local hTarget = event.unit
	local hAbility = hCaster:FindAbilityByName("venomancer_poison_nova")

	if hTarget ~= self:GetParent() or not hAbility or not hCaster:HasScepter() then
		return
	end

	if hAbility:IsCooldownReady() then
		CreateModifierThinker(hCaster, hAbility, "modifier_venomancer_poison_nova_thinker", {}, hTarget:GetAbsOrigin(), hCaster:GetTeamNumber(), false)
		hAbility:UseResources(false, false, false, true)

		EmitSoundOnLocationWithCaster(hTarget:GetAbsOrigin(), "Hero_Venomancer.PoisonNova", hCaster)
	end
end

--------------------------------------------------------------------------------

function modifier_venomancer_horde_venomous_gale:GetModifierMoveSpeedBonus_Percentage()
	return self.nMovementSlow * (self:GetRemainingTime() / self.flMaxDuration)
end

--------------------------------------------------------------------------------

function modifier_venomancer_horde_venomous_gale:OnTooltip()
	return self.nTickDamage
end

--------------------------------------------------------------------------------

function modifier_venomancer_horde_venomous_gale:GetEffectName()
	return "particles/units/heroes/hero_venomancer/venomancer_gale_poison_debuff.vpcf"
end

--------------------------------------------------------------------------------

function modifier_venomancer_horde_venomous_gale:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end

--------------------------------------------------------------------------------

function modifier_venomancer_horde_venomous_gale:GetStatusEffectName()
	return "particles/status_fx/status_effect_poison_venomancer.vpcf"
end