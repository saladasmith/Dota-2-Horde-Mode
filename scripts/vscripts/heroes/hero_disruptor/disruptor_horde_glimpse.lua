LinkLuaModifier("modifier_disruptor_horde_glimpse", 		"heroes/hero_disruptor/disruptor_horde_glimpse", LUA_MODIFIER_MOTION_NONE)

disruptor_horde_glimpse = class({})

--------------------------------------------------------------------------------

function disruptor_horde_glimpse:GetAOERadius()
	if self:GetCaster():HasTalent("special_bonus_unique_disruptor_glimpse_radius") then
		return self:GetSpecialValueFor( "radius" ) + self:GetCaster():GetTalentValue("special_bonus_unique_disruptor_glimpse_radius")
	else
		return self:GetSpecialValueFor( "radius" )
	end
end

function disruptor_horde_glimpse:Spawn()
	if IsServer() then
		Timers:CreateTimer(0.1, function()
			if self:GetCaster():IsRealHero() then
				ListenToGameEvent("npc_spawned", Dynamic_Wrap(disruptor_horde_glimpse, "OnNPCSpawned"), self)
			end
		end)
	end
end

--------------------------------------------------------------------------------

function disruptor_horde_glimpse:OnSpellStart()
	local hCaster = self:GetCaster()
	local vTargetPosition = self:GetCursorPosition()
	local iRadius = self:GetSpecialValueFor("radius")

	if hCaster:HasTalent("special_bonus_unique_disruptor_glimpse_radius") then
		iRadius = iRadius + hCaster:GetTalentValue("special_bonus_unique_disruptor_glimpse_radius")
	end

	local hEnemies = FindUnitsInRadius(hCaster:GetTeamNumber(), vTargetPosition, hCaster, iRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)

	for _, hEnemy in pairs(hEnemies) do
		local buff = hEnemy:FindModifierByName("modifier_disruptor_horde_glimpse")
		if buff ~= nil and not hEnemy:IsMagicImmune() then
			buff:InitiateGlimpse()
		end
	end

	if hCaster:GetName() == "npc_dota_hero_disruptor" and RollPseudoRandomPercentage(75, 0, self) then
		EmitSoundOnEntityForPlayer("HordeDisruptor.GlimpseCast", hCaster, hCaster:GetPlayerOwnerID())
	end
	
end

--------------------------------------------------------------------------------

function disruptor_horde_glimpse:OnProjectileHit_ExtraData(hTarget, vLocation, extra)
	local hUnit = EntIndexToHScript(extra.UnitIndex)

	if not hUnit or hUnit:IsNull() or not IsValidEntity(hUnit) or not hUnit:IsAlive() or hUnit:IsMagicImmune() or hUnit:IsInvulnerable() then
		return 0
	end


	local hCaster = self:GetCaster()
	local arrival_damage_int = self:GetSpecialValueFor("arrival_damage_int")
	local arrival_damage_radius = self:GetSpecialValueFor("arrival_damage_radius")
	local flCasterIntellect = hCaster:GetIntellect(true)

	if hCaster:HasTalent("special_bonus_unique_disruptor_glimpse_damage") then
		arrival_damage_int = arrival_damage_int + hCaster:GetTalentValue("special_bonus_unique_disruptor_glimpse_damage")
	end

	FindClearSpaceForUnit(hUnit, vLocation, true)
	hUnit:Interrupt()
	StopSoundOn("Hero_Disruptor.Glimpse.Target", hUnit)
	EmitSoundOn("Hero_Disruptor.Glimpse.End", hUnit)

	local damageTable = {
		victim = nil,
		attacker = hCaster,
		damage = flCasterIntellect * arrival_damage_int / 100,
		damage_type = DAMAGE_TYPE_MAGICAL,
		ability = self
	}

	local hEnemies = FindUnitsInRadius(hCaster:GetTeamNumber(), vLocation, hCaster, arrival_damage_radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)
	for _, hEnemy in pairs(hEnemies) do
		damageTable.victim = hEnemy
		ApplyDamage(damageTable)
	end

end

--------------------------------------------------------------------------------

function disruptor_horde_glimpse:OnNPCSpawned( event )
	local spawnedUnit = EntIndexToHScript( event.entindex )
	
	if not spawnedUnit or spawnedUnit:GetClassname() == "npc_dota_thinker" or spawnedUnit:IsPhantom() then
		return
	end

	local hCaster = self:GetCaster()

	if UnitFilter(spawnedUnit, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, hCaster:GetTeamNumber()) then
		spawnedUnit:AddNewModifier( hCaster, self, "modifier_disruptor_horde_glimpse", { duration = -1 } )
	end
end

function disruptor_horde_glimpse:GetCooldown( nLevel )
	return self.BaseClass.GetCooldown( self, nLevel )
end


--------------------------------------------------------------------------------
--------------------------------------------------------------------------------
modifier_disruptor_horde_glimpse = class({})

function modifier_disruptor_horde_glimpse:IsHidden()	return true end
function modifier_disruptor_horde_glimpse:IsPurgable()	return true end

--------------------------------------------------------------------------------

function modifier_disruptor_horde_glimpse:OnCreated( kv )
	if IsServer() then
		self.vPositions = {}
		for i = 1,17 do
			table.insert( self.vPositions, self:GetParent():GetOrigin() )
		end

		self.flExpireTime = -1

		self:OnIntervalThink()
		self:StartIntervalThink( 0.5 )
	end
end

--------------------------------------------------------------------------------

function modifier_disruptor_horde_glimpse:OnIntervalThink()
	if IsServer() then
		if self.flExpireTime ~= -1 and GameRules:GetGameTime() > self.flExpireTime then
			self.flExpireTime = -1
		end

		for i = 1,16 do
			self.vPositions[i] = self.vPositions[i+1]
		end

		self.vPositions[ #self.vPositions ] = self:GetParent():GetOrigin()
	end
end

--------------------------------------------------------------------------------

function modifier_disruptor_horde_glimpse:GetOldestPosition()
	return self.vPositions[1]
end

--------------------------------------------------------------------------------

function modifier_disruptor_horde_glimpse:SetExpireTime( flTime )
	if IsServer() then
		self.flExpireTime = flTime
	end
end

--------------------------------------------------------------------------------

function modifier_disruptor_horde_glimpse:InitiateGlimpse()
	local hUnit = self:GetParent()
	local hCaster = self:GetCaster()
	local vOldLocation = self:GetOldestPosition()

	if hUnit == nil or vOldLocation == nil then
		return 0
	end

	EmitSoundOn("Hero_Disruptor.Glimpse.Target", hUnit)

	local vVelocity = ( vOldLocation - hUnit:GetOrigin() )
	vVelocity.z = 0.0

	local flDist = vVelocity:Length2D()
	vVelocity = vVelocity:Normalized()

	local flDuration = math.max(0.05, math.min(1.8, flDist / 600.0 ))

	--if flDuration <= 0.25 then
	--	return 0
	--end

	local GlimpseProjectile =
	{
		--EffectName 			= "particles/units/heroes/hero_disruptor/disruptor_glimpse_travel.vpcf",
		Ability 			= self:GetAbility(),
		Source 				= hCaster,

		vSpawnOrigin 		= hUnit:GetOrigin(), 
		vVelocity 			= vVelocity * ( flDist / flDuration ),
		fDistance 			= flDist,
		fExpireTime 		=  GameRules:GetGameTime() + 1.8,
		
		bProvidesVision 	= false,

		bHasFrontalCone		= false,
		bReplaceExisting	= false,
		bDeleteOnHit		= true,
		bProvidesVision		= false,				

		ExtraData = {
			UnitIndex = hUnit:entindex()
		}
	}

	ProjectileManager:CreateLinearProjectile(GlimpseProjectile)

	local GlimpseStartFx = ParticleManager:CreateParticle("particles/units/heroes/hero_disruptor/disruptor_glimpse_targetstart.vpcf", PATTACH_CUSTOMORIGIN, nil)
	ParticleManager:SetParticleControlEnt(GlimpseStartFx, 0, hUnit, PATTACH_ABSORIGIN_FOLLOW, nil, hUnit:GetOrigin(), true)
	ParticleManager:SetParticleControl(GlimpseStartFx, 2, Vector(flDuration, flDuration, flDuration))
	ParticleManager:ReleaseParticleIndex(GlimpseStartFx)

	local GlimpseTravelFx = ParticleManager:CreateParticle("particles/units/heroes/hero_disruptor/disruptor_glimpse_travel.vpcf", PATTACH_CUSTOMORIGIN, nil)
	ParticleManager:SetParticleControlEnt(GlimpseTravelFx, 0, hUnit, PATTACH_ABSORIGIN_FOLLOW, nil, hUnit:GetOrigin(), true)
	ParticleManager:SetParticleControl(GlimpseTravelFx, 1, vOldLocation )
	ParticleManager:SetParticleControl(GlimpseTravelFx, 2, Vector( flDuration, flDuration, flDuration ) )
	ParticleManager:ReleaseParticleIndex(GlimpseTravelFx)

	local GlimpseEndFx = ParticleManager:CreateParticle("particles/units/heroes/hero_disruptor/disruptor_glimpse_targetend.vpcf", PATTACH_CUSTOMORIGIN, nil)
	ParticleManager:SetParticleControlEnt(GlimpseEndFx, 0, hUnit, PATTACH_ABSORIGIN_FOLLOW, nil, hUnit:GetOrigin(), true)
	ParticleManager:SetParticleControl(GlimpseEndFx, 1, vOldLocation)
	ParticleManager:SetParticleControl(GlimpseEndFx, 2, Vector( flDuration, flDuration, flDuration))
	ParticleManager:ReleaseParticleIndex(GlimpseEndFx)

	
	EmitSoundOnLocationForAllies( vOldLocation, "Hero_Disruptor.Glimpse.Destination", self:GetCaster() )
end