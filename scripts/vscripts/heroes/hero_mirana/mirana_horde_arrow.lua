mirana_horde_arrow = class({})

--------------------------------------------------------------------------------

function mirana_horde_arrow:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_mirana/mirana_spell_arrow.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_mirana/mirana_spell_arrow_fx.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_mirana/mirana_starfall_attack.vpcf", context)
end

--------------------------------------------------------------------------------

function mirana_horde_arrow:Spawn()
	if IsServer() then
		self.Arrow_Projectiles = {}
	end
end

--------------------------------------------------------------------------------

function mirana_horde_arrow:OnSpellStart()
	local hCaster = self:GetCaster()
	local vPosition = self:GetCursorPosition()
	self:FireArrow(vPosition, true)
	EmitSoundOn("Hero_Mirana.ArrowCast", hCaster)
	EmitSoundOn("Hero_Mirana.Arrow", hCaster)

	if hCaster:HasTalent("special_bonus_unique_mirana_2") then
		self:FireArrow(RotatePosition(hCaster:GetAbsOrigin(), QAngle(0, -30, 0), vPosition), false)
		EmitSoundOn("Hero_Mirana.ArrowCast", hCaster)
		self:FireArrow(RotatePosition(hCaster:GetAbsOrigin(), QAngle(0, 30, 0), vPosition), false)
		EmitSoundOn("Hero_Mirana.ArrowCast", hCaster)
	end
end

--------------------------------------------------------------------------------

function mirana_horde_arrow:FireArrow(vPosition, bMainArrow)
	local hCaster = self:GetCaster()
	local vDirection = vPosition - hCaster:GetAbsOrigin()

	vDirection.z = 0
	vDirection = vDirection:Normalized()

	local flSpeed = self:GetSpecialValueFor("arrow_speed")
	local flWidth = self:GetSpecialValueFor("arrow_width")
	local flDistance = self:GetSpecialValueFor("arrow_range")
	local iVisionRadius = self:GetSpecialValueFor("arrow_vision")
	
	local pAttachment = "attach_attack1"
	local vSpawnOrigin = hCaster:GetAttachmentOrigin(hCaster:ScriptLookupAttachment(pAttachment))

	local ArrowProjectile = {
		Ability				= self,
		EffectName			= "particles/units/heroes/hero_mirana/mirana_spell_arrow.vpcf",
		vSpawnOrigin		= vSpawnOrigin,
		fDistance			= flDistance,
		fStartRadius		= flWidth,
		fEndRadius			= flWidth,
		Source				= hCaster,
		bHasFrontalCone		= true,
		bReplaceExisting	= false,
		iUnitTargetTeam		= DOTA_UNIT_TARGET_TEAM_ENEMY,
		iUnitTargetFlags	= DOTA_UNIT_TARGET_FLAG_NONE,
		iUnitTargetType		= DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
		fExpireTime 		= GameRules:GetGameTime() + (flDistance / flSpeed) + 2,
		bDeleteOnHit		= false,
		vVelocity			= vDirection * flSpeed,
		bProvidesVision		= true,
		iVisionRadius 		= iVisionRadius,
		iVisionTeamNumber 	= hCaster:GetTeamNumber(),
	}

	local ArroxFxProjectile = {
		EffectName			= "particles/units/heroes/hero_mirana/mirana_spell_arrow_fx.vpcf",
		vSpawnOrigin		= vSpawnOrigin,
		fDistance			= flDistance,
		bReplaceExisting	= false,
		fExpireTime 		= GameRules:GetGameTime() + (flDistance / flSpeed) + 2,
		bDeleteOnHit		= false,
		vVelocity			= vDirection * flSpeed,
	}
	
	local nArrowHandle = ProjectileManager:CreateLinearProjectile(ArrowProjectile)
	ProjectileManager:CreateLinearProjectile(ArroxFxProjectile)

	self.Arrow_Projectiles[nArrowHandle] = {}
	self.Arrow_Projectiles[nArrowHandle]["vStartPosition"] = hCaster:GetAbsOrigin()
	if bMainArrow then
		self.Arrow_Projectiles[nArrowHandle]["bShardThink"] = true
	end
end

--------------------------------------------------------------------------------

function mirana_horde_arrow:OnProjectileThinkHandle(iProjectileHandle)
	local hCaster = self:GetCaster()
	if hCaster:HasScepter() and self.Arrow_Projectiles[iProjectileHandle]["bShardThink"] then
		local hStarstormAbility = hCaster:FindAbilityByName("mirana_starfall")
		
		if not hStarstormAbility then
			local hAllies = FindUnitsInRadius(hCaster:GetTeam(), hCaster:GetOrigin(), hCaster, -1, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NOT_ILLUSIONS+DOTA_UNIT_TARGET_FLAG_INVULNERABLE+DOTA_UNIT_TARGET_FLAG_DEAD+DOTA_UNIT_TARGET_FLAG_OUT_OF_WORLD, 0, false )
			for _, hAlly in pairs(hAllies) do
				if hAlly:GetName() == "npc_dota_hero_mirana" then
					hStarstormAbility = hAlly:FindAbilityByName("mirana_starfall")
				end
			end
		end

		if not hStarstormAbility or hStarstormAbility:GetLevel() < 1 then
			return 0
		end

		local vLocation = ProjectileManager:GetLinearProjectileLocation(iProjectileHandle)
		local iSearchRadius = self:GetSpecialValueFor("scepter_radius")
		local flDamage = hStarstormAbility:GetSpecialValueFor("damage")

		local hEnemies = FindUnitsInRadius(hCaster:GetTeamNumber(), vLocation, nil, iSearchRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false)
		for _,hEnemy in pairs(hEnemies) do
			if self.Arrow_Projectiles[iProjectileHandle][hEnemy:entindex()] ~= true then
				self.Arrow_Projectiles[iProjectileHandle][hEnemy:entindex()] = true
				self:Starstorm(hEnemy, flDamage)
			end
		end		
	end
end

--------------------------------------------------------------------------------

function mirana_horde_arrow:Starstorm(hTarget, flDamage)
	if not hTarget or hTarget:IsNull() then
		return 0
	end

	local nStarstormFx = ParticleManager:CreateParticle("particles/units/heroes/hero_mirana/mirana_starfall_attack.vpcf", PATTACH_ABSORIGIN_FOLLOW, hTarget)
	ParticleManager:SetParticleControl(nStarstormFx, 1, hTarget:GetAbsOrigin())
	ParticleManager:SetParticleControl(nStarstormFx, 3, hTarget:GetAbsOrigin())
	ParticleManager:ReleaseParticleIndex(nStarstormFx)
	EmitSoundOn("Ability.Starfall", hTarget)

	Timers:CreateTimer(0.57, function()
		if not hTarget:IsAlive() then
			return
		end
		
		local damageTable = {
			victim = hTarget,
			attacker = self:GetCaster(),
			damage = flDamage,
			damage_type = DAMAGE_TYPE_MAGICAL,
			ability = self
		}

		ApplyDamage(damageTable)
		EmitSoundOn("Ability.StarfallImpact", hTarget)
	end)
end

--------------------------------------------------------------------------------

function mirana_horde_arrow:OnProjectileHitHandle(hTarget, vLocation, iProjectileHandle)
	if hTarget then
		local hCaster = self:GetCaster()
		local hStarstormAbility = hCaster:FindAbilityByName("mirana_starfall")
		local flMaxStunRange = self:GetSpecialValueFor("arrow_max_stunrange")
		local flMinStunDuration = self:GetSpecialValueFor("arrow_min_stun")
		local flMaxStunDuration = self:GetSpecialValueFor("arrow_max_stun")
		local flMaxBonusDamage = self:GetSpecialValueFor("arrow_bonus_damage")
		local iVisionRadius = self:GetSpecialValueFor("arrow_vision")
		local flActualDuration = flMinStunDuration

		local damageTable = {
			victim = hTarget,
			attacker = hCaster,
			damage = self:GetAbilityDamage(),
			damage_type = self:GetAbilityDamageType(),
			ability = self
		}

		local flCurrentDistance = (self.Arrow_Projectiles[iProjectileHandle]["vStartPosition"] - ProjectileManager:GetLinearProjectileLocation(iProjectileHandle)):Length2D()

		if flCurrentDistance >= flMaxStunRange then
			flActualDuration = flMaxStunDuration
			damageTable.damage = damageTable.damage + flMaxBonusDamage
		else
			local flPercentage = flCurrentDistance / flMaxStunRange
			flActualDuration = math.max(flMinStunDuration, flMaxStunDuration * flPercentage)
			damageTable.damage = damageTable.damage + (flMaxBonusDamage * flPercentage)
		end
		
		ApplyDamage(damageTable)

		hTarget:AddNewModifier(hCaster, self, "modifier_stunned", {duration = flActualDuration * (1 - hTarget:GetStatusResistance())})
		SendOverheadEventMessage(nil, 4, hTarget, math.floor(flActualDuration), nil)
		EmitSoundOn("Hero_Mirana.ArrowImpact", hTarget)

		if hCaster:HasScepter() and self.Arrow_Projectiles[iProjectileHandle]["bShardThink"] and hStarstormAbility and hStarstormAbility:IsTrained() then
			local flDamage = hStarstormAbility:GetAbilityDamage()
			self:Starstorm(hTarget, flDamage * self:GetSpecialValueFor("scepter_starstorm_target_pct") / 100)
		end
	else
		self:ClearID(iProjectileHandle)
	end
end

--------------------------------------------------------------------------------

function mirana_horde_arrow:ClearID(iProjectileHandle)
	if self.Arrow_Projectiles[iProjectileHandle] then
		for i=0, #self.Arrow_Projectiles[iProjectileHandle] do
			self.Arrow_Projectiles[iProjectileHandle][i] = nil
		end
	end
	self.Arrow_Projectiles[iProjectileHandle] = nil
end