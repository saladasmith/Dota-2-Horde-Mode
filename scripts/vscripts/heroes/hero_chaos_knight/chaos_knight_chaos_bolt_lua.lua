chaos_knight_chaos_bolt_lua = class({})

local CLOVEN_BOLT_BOTH = 0
local CLOVEN_BOLT_STUN = 1
local CLOVEN_BOLT_DAMAGE = 2

--------------------------------------------------------------------------------

function chaos_knight_chaos_bolt_lua:Precache( context )
    PrecacheResource("particle", "particles/units/heroes/hero_chaos_knight/chaos_knight_chaos_bolt.vpcf", context )
    PrecacheResource("particle", "particles/units/heroes/hero_chaos_knight/chaos_knight_bolt_msg.vpcf", context )
end

--------------------------------------------------------------------------------

function chaos_knight_chaos_bolt_lua:GetAOERadius()
	return self:GetSpecialValueFor("bolt_aoe")
end

--------------------------------------------------------------------------------

function chaos_knight_chaos_bolt_lua:OnSpellStart()
	self:LaunchBolt(self:GetCaster(), self:GetCursorTarget(), CLOVEN_BOLT_BOTH)
end

--------------------------------------------------------------------------------

function chaos_knight_chaos_bolt_lua:LaunchBolt(hSource, hTarget, nBoltType)	
	local hBoltProjectile = {
		EffectName = "particles/units/heroes/hero_chaos_knight/chaos_knight_chaos_bolt.vpcf",
		Source = hSource,
		Target = hTarget,
		Ability = self,
		iMoveSpeed = self:GetSpecialValueFor("chaos_bolt_speed"),		
		bDodgeable = true,
		ExtraData = {
			nBoltType = nBoltType
		}
	}

	ProjectileManager:CreateTrackingProjectile(hBoltProjectile)
	hSource:EmitSound("Hero_ChaosKnight.ChaosBolt.Cast")
end

--------------------------------------------------------------------------------

function chaos_knight_chaos_bolt_lua:OnProjectileHit_ExtraData( hTarget, vLocation, kv )
	if not hTarget or hTarget:IsInvulnerable() then
		return true
	end

	if hTarget:TriggerSpellAbsorb( self ) then
		return true
	end

	if kv.nBoltType == CLOVEN_BOLT_STUN then
		self:ClovenStun(hTarget)
		return
	elseif kv.nBoltType == CLOVEN_BOLT_DAMAGE then
		self:ClovenDamage(hTarget)
		return
	end

	local hCaster = self:GetCaster()
	local damage_min = self:GetSpecialValueFor("damage_min")
	local damage_max = self:GetSpecialValueFor("damage_max")
	local stun_min = self:GetSpecialValueFor("stun_min")
	local stun_max = self:GetSpecialValueFor("stun_max")
	local nBounceRange = self:GetEffectiveCastRange(vLocation, hTarget) * self:GetSpecialValueFor("bounce_range_pct") / 100


	local rand = math.random()
	local damage_act = self:Expand(rand,damage_min,damage_max)
	local stun_act = self:Expand(1-rand,stun_min,stun_max)

	local tDamageTable = {
		attacker = hCaster,
		victim = nil, 
		damage = damage_act,
		damage_type = self:GetAbilityDamageType(),
		ability = self
	}

	local hEnemies = FindUnitsInRadius(hCaster:GetTeam(), hTarget:GetOrigin(), nil, self:GetSpecialValueFor("bolt_aoe"), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false)

	for _, hEnemy in pairs(hEnemies) do
		tDamageTable.victim = hEnemy
		ApplyDamage(tDamageTable)

		hEnemy:AddNewModifier(hCaster, self, "modifier_stunned", {duration = stun_act * (1 - hEnemy:GetStatusResistance())})

		local nBoltMsgFX = ParticleManager:CreateParticle("particles/units/heroes/hero_chaos_knight/chaos_knight_bolt_msg.vpcf", PATTACH_CUSTOMORIGIN, hCaster)
		ParticleManager:SetParticleControlEnt(nBoltMsgFX, 0, hEnemy, PATTACH_OVERHEAD_FOLLOW, nil, Vector(0, 0, 0), true)
		ParticleManager:SetParticleControl(nBoltMsgFX, 1, Vector(9, math.floor(damage_act + 0.5), 4))
		ParticleManager:SetParticleControl(nBoltMsgFX, 2, Vector(2, string.len(tostring(math.floor(damage_act))) + 1, 0))
		ParticleManager:SetParticleControl(nBoltMsgFX, 3, Vector(8, math.floor(stun_act + 0.5), 0))
		ParticleManager:SetParticleControl(nBoltMsgFX, 4, Vector(2, 1, 0))

		ParticleManager:ReleaseParticleIndex(nBoltMsgFX)
	end	

	EmitSoundOn("Hero_ChaosKnight.ChaosBolt.Impact", hTarget)

	if nBounceRange > 0 then
		local hBoltEnemies = FindUnitsInRadius(hCaster:GetTeam(), hTarget:GetOrigin(), nil, nBounceRange, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS, FIND_FARTHEST, false)
		local bStun = false
		local bDamage = false

		for _, hEnemy in pairs(hBoltEnemies) do
			if hEnemy ~= hTarget then
				if not bStun then
					self:LaunchBolt(hTarget, hEnemy, CLOVEN_BOLT_STUN)
					bStun = true
				elseif not bDamage then
					self:LaunchBolt(hTarget, hEnemy, CLOVEN_BOLT_DAMAGE)
					bDamage = true
					break
				end
			end
		end
	end
	
	if kv.nBoltType == CLOVEN_BOLT_BOTH then self:SpawnIllusions(hTarget) end

	return true
end

--------------------------------------------------------------------------------

function chaos_knight_chaos_bolt_lua:ClovenStun(hTarget)
	local hCaster = self:GetCaster()

	local nStunDuration = self:Expand(1 - math.random(), self:GetSpecialValueFor("stun_min"), self:GetSpecialValueFor("stun_max"))
	local hEnemies = FindUnitsInRadius(hCaster:GetTeam(), hTarget:GetOrigin(), nil, self:GetSpecialValueFor("bolt_aoe"), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false)

	for _, hEnemy in pairs(hEnemies) do
		hEnemy:AddNewModifier(hCaster, self, "modifier_stunned", {duration = nStunDuration * (1 - hEnemy:GetStatusResistance())})

		local nBoltMsgFX = ParticleManager:CreateParticle("particles/units/heroes/hero_chaos_knight/chaos_knight_bolt_msg.vpcf", PATTACH_CUSTOMORIGIN, hCaster)
		ParticleManager:SetParticleControlEnt(nBoltMsgFX, 0, hEnemy, PATTACH_OVERHEAD_FOLLOW, nil, Vector(0, 0, 0), true)
		ParticleManager:SetParticleControl(nBoltMsgFX, 3, Vector(8, math.floor(nStunDuration + 0.5), 0))
		ParticleManager:SetParticleControl(nBoltMsgFX, 4, Vector(2, 1, 0))
		ParticleManager:ReleaseParticleIndex(nBoltMsgFX)
	end	

	EmitSoundOn("Hero_ChaosKnight.ChaosBolt.Impact", hTarget)
end

--------------------------------------------------------------------------------

function chaos_knight_chaos_bolt_lua:ClovenDamage(hTarget)
	local hCaster = self:GetCaster()
	local nDamage = self:Expand(math.random(), self:GetSpecialValueFor("damage_min"), self:GetSpecialValueFor("damage_max"))

	local tDamageTable = {
		attacker = hCaster,
		victim = nil, 
		damage = nDamage,
		damage_type = self:GetAbilityDamageType(),
		ability = self
	}

	local hEnemies = FindUnitsInRadius(hCaster:GetTeam(), hTarget:GetOrigin(), nil, self:GetSpecialValueFor("bolt_aoe"), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false)

	for _, hEnemy in pairs(hEnemies) do
		tDamageTable.victim = hEnemy
		ApplyDamage(tDamageTable)

		local nBoltMsgFX = ParticleManager:CreateParticle("particles/units/heroes/hero_chaos_knight/chaos_knight_bolt_msg.vpcf", PATTACH_CUSTOMORIGIN, hCaster)
		ParticleManager:SetParticleControlEnt(nBoltMsgFX, 0, hEnemy, PATTACH_OVERHEAD_FOLLOW, nil, Vector(0, 0, 0), true)
		ParticleManager:SetParticleControl(nBoltMsgFX, 1, Vector(9, math.floor(nDamage + 0.5), 4))
		ParticleManager:SetParticleControl(nBoltMsgFX, 2, Vector(2, string.len(tostring(math.floor(nDamage))) + 1, 0))
		ParticleManager:ReleaseParticleIndex(nBoltMsgFX)
	end

	EmitSoundOn("Hero_ChaosKnight.ChaosBolt.Impact", hTarget)
end

--------------------------------------------------------------------------------

function chaos_knight_chaos_bolt_lua:SpawnIllusions(hTarget)
	print("spawn")
	local hCaster = self:GetCaster()
	local hPhantasm = hCaster:FindAbilityByName("chaos_knight_phantasm")

	if not hCaster:HasShard() or not hPhantasm then return end

	local illusion_damage_outgoing = hPhantasm:GetSpecialValueFor("outgoing_damage_tooltip") - self:GetSpecialValueFor("illusion_damage_reduction_pct")
	local illusion_damage_incoming = hPhantasm:GetSpecialValueFor("incoming_damage_tooltip")
	local nMaxIllusions = self:GetSpecialValueFor("shard_illusions")
	
	if RollPseudoRandomPercentage(self:GetSpecialValueFor("shard_extra_chance"), DOTA_PSEUDO_RANDOM_CUSTOM_GAME_1, hCaster) then
		nMaxIllusions = nMaxIllusions + 1
	end

	local modifierParams = {
		outgoing_damage = illusion_damage_outgoing - 100,
		incoming_damage = illusion_damage_incoming - 100,
		bounty_base = 0,
		bounty_growth = 0,
		outgoing_damage_structure = illusion_damage_outgoing - 100,
		outgoing_damage_roshan = illusion_damage_outgoing - 100,
		duration = self:GetSpecialValueFor("illusion_duration")
	}

	local hEnemies = FindUnitsInRadius(hCaster:GetTeam(), hTarget:GetOrigin(), nil, self:GetSpecialValueFor("bolt_aoe"), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false)

	for _, hEnemy in pairs(hEnemies) do
		local hIllusions = CreateIllusions(hCaster, hCaster, modifierParams, 1, 0, false, false)

		for _, hIllusion in pairs(hIllusions) do
			FindClearRandomPositionAroundUnit(hIllusion, hEnemy, 58)

			Timers:CreateTimer(FrameTime(), function()
				ExecuteOrderFromTable({
					OrderType = DOTA_UNIT_ORDER_ATTACK_TARGET,
					UnitIndex = hIllusion:entindex(),
					TargetIndex = hEnemy:entindex()
				})
			end)
		end

		nMaxIllusions = nMaxIllusions - #hIllusions

		if nMaxIllusions < 1 then break end
	end
end

--------------------------------------------------------------------------------

function chaos_knight_chaos_bolt_lua:Expand( value, min, max )
	return (max-min)*value + min
end