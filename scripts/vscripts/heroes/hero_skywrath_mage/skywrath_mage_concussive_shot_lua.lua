-- Created by Elfansoer
--[[
Ability checklist (erase if done/checked):
- Scepter Upgrade
- Break behavior
- Linken/Reflect behavior
- Spell Immune/Invulnerable/Invisible behavior
- Illusion behavior
- Stolen behavior
]]
--------------------------------------------------------------------------------
skywrath_mage_concussive_shot_lua = class({})
LinkLuaModifier( "modifier_skywrath_mage_concussive_shot_lua", "heroes/hero_skywrath_mage/skywrath_mage_concussive_shot_lua", LUA_MODIFIER_MOTION_NONE )

function skywrath_mage_concussive_shot_lua:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_skywrath_mage/skywrath_mage_concussive_shot.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_skywrath_mage/skywrath_mage_concussive_shot_cast.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_skywrath_mage/skywrath_mage_concussive_shot_failure.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_skywrath_mage/skywrath_mage_concussive_shot_slow_debuff.vpcf", context)
	PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_skywrath_mage.vsndevts", context)
end

function skywrath_mage_concussive_shot_lua:GetCastRange(vLocation, hTarget)
	if self:GetCaster():HasTalent("special_bonus_unique_skywrath_4") then
		return 50000
	else
		return self.BaseClass.GetCastRange(self, vLocation, hTarget)
	end
end

--------------------------------------------------------------------------------
-- Ability Start
function skywrath_mage_concussive_shot_lua:OnSpellStart()
	-- unit identifier
	local caster = self:GetCaster()

	-- load data
	local search_radius = self:GetSpecialValueFor( "launch_radius" )

	local projectile_name = "particles/units/heroes/hero_skywrath_mage/skywrath_mage_concussive_shot.vpcf"
	local projectile_speed = self:GetSpecialValueFor( "speed" )
	local projectile_vision = self:GetSpecialValueFor( "shot_vision" )


	if caster:HasTalent("special_bonus_unique_skywrath_4") then
    	search_radius = -1
	end


	-- search enemy heroes
	local enemies = FindUnitsInRadius(
		caster:GetTeamNumber(),	-- int, your team number
		caster:GetOrigin(),	-- point, center point
		nil,	-- handle, cacheUnit. (not known)
		search_radius,	-- float, radius. or use FIND_UNITS_EVERYWHERE
		DOTA_UNIT_TARGET_TEAM_ENEMY,	-- int, team filter
		DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,	-- int, type filter
		DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES + DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS,	-- int, flag filter
		FIND_CLOSEST,	-- int, order filter
		false	-- bool, can grow cache
	)

	local target = enemies[1]

	-- if no one found, it's dud
	if not target then
		self:PlayEffects2()
		return
	end

	-- create projectile
	local info = {
		Target = target,
		Source = caster,
		Ability = self,	
		
		EffectName = projectile_name,
		iMoveSpeed = projectile_speed,
		bDodgeable = true,                           -- Optional
	
		bVisibleToEnemies = true,                         -- Optional

		bProvidesVision = true,                           -- Optional
		iVisionRadius = 400,                              -- Optional
		iVisionTeamNumber = caster:GetTeamNumber(),        -- Optional
	}
	ProjectileManager:CreateTrackingProjectile(info)	

	-- play effects
	self:PlayEffects1( target )
	
	-- scepter effects
	if caster:HasScepter() then
		enemies = FindUnitsInRadius(
			caster:GetTeamNumber(),	-- int, your team number
			caster:GetOrigin(),	-- point, center point
			nil,	-- handle, cacheUnit. (not known)
			search_radius,	-- float, radius. or use FIND_UNITS_EVERYWHERE
			DOTA_UNIT_TARGET_TEAM_ENEMY,	-- int, team filter
			DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,	-- int, type filter
			DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS,	-- int, flag filter
			0,	-- int, order filter
			false	-- bool, can grow cache
		)

		local target_2 = nil
		local target_3 = nil

		for _, enemy in pairs(enemies) do
			if enemy ~= target then
				if not target_2 then
					target_2 = enemy
				elseif not target_3 then
					target_3 = enemy
					break
				end
			end
		end

		if target_2 and (not target_2:IsMagicImmune()) then
			info.Target = target_2
			ProjectileManager:CreateTrackingProjectile(info)
			self:PlayEffects1( target_2 )
		end

		if target_3 and (not target_3:IsMagicImmune()) then
			info.Target = target_3
			ProjectileManager:CreateTrackingProjectile(info)
			self:PlayEffects1( target_3 )
		end
	end

	if caster:GetName() == "npc_dota_hero_skywrath_mage" and RollPseudoRandom(75, self) then
		EmitSoundOnEntityForPlayer("HordeSkywrathMage.ConcussiveShotCast", caster, caster:GetPlayerOwnerID())
	end
	
end
--------------------------------------------------------------------------------
-- Projectile
function skywrath_mage_concussive_shot_lua:OnProjectileHit( target, location )
	if not target then
		return 0
	end

	-- get data
	local radius = self:GetSpecialValueFor( "slow_radius" )
	local damage = self:GetSpecialValueFor( "damage" )
	local duration = self:GetSpecialValueFor( "slow_duration" )
	local creep_mult = self:GetSpecialValueFor( "creep_damage_pct" )
	local vision = self:GetSpecialValueFor( "shot_vision" )
	local vision_duration = self:GetSpecialValueFor( "vision_duration" )

	-- precache damage
	local damageTable = {
		-- victim = target,
		attacker = self:GetCaster(),
		-- damage = 500,
		damage_type = self:GetAbilityDamageType(),
		ability = self, --Optional.
	}
	-- ApplyDamage(damageTable)

	-- find units nearby
	local enemies = FindUnitsInRadius(
		self:GetCaster():GetTeamNumber(),	-- int, your team number
		target:GetOrigin(),	-- point, center point
		nil,	-- handle, cacheUnit. (not known)
		radius,	-- float, radius. or use FIND_UNITS_EVERYWHERE
		DOTA_UNIT_TARGET_TEAM_ENEMY,	-- int, team filter
		DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,	-- int, type filter
		0,	-- int, flag filter
		0,	-- int, order filter
		false	-- bool, can grow cache
	)

	for _,enemy in pairs(enemies) do
		damageTable.victim = enemy
		damageTable.damage = damage
		if enemy:IsCreep() then
			damageTable.damage = damage * (creep_mult/100)
		end
		ApplyDamage( damageTable )

		-- slow
		enemy:AddNewModifier(
			self:GetCaster(), -- player source
			self, -- ability source
			"modifier_skywrath_mage_concussive_shot_lua", -- modifier name
			{ duration = duration } -- kv
		)
	end

	-- vision
	AddFOWViewer(
		self:GetCaster():GetTeamNumber(), --nTeamID
		target:GetOrigin(), --vLocation
		vision, --flRadius
		vision_duration, --flDuration
		false --bObstructedVision
	)

	EmitSoundOn( "Hero_SkywrathMage.ConcussiveShot.Target", target )
end

--------------------------------------------------------------------------------
function skywrath_mage_concussive_shot_lua:PlayEffects1( target )
	-- Get Resources
	local particle_cast = "particles/units/heroes/hero_skywrath_mage/skywrath_mage_concussive_shot_cast.vpcf"
	local sound_cast = "Hero_SkywrathMage.ConcussiveShot.Cast"

	-- get data
	local projectile_speed = self:GetSpecialValueFor( "speed" )

	-- Create Particle
	local effect_cast = ParticleManager:CreateParticle( particle_cast, PATTACH_ABSORIGIN_FOLLOW, self:GetCaster() )
	ParticleManager:SetParticleControlEnt(
		effect_cast,
		0,
		self:GetCaster(),
		PATTACH_POINT_FOLLOW,
		"attach_hitloc",
		Vector(0,0,0), -- unknown
		true -- unknown, true
	)
	ParticleManager:SetParticleControlEnt(
		effect_cast,
		1,
		target,
		PATTACH_POINT_FOLLOW,
		"attach_hitloc",
		Vector(0,0,0), -- unknown
		true -- unknown, true
	)
	ParticleManager:SetParticleControl( effect_cast, 2, Vector( projectile_speed, 0, 0 ) )
	ParticleManager:ReleaseParticleIndex( effect_cast )

	-- Create Sound
	EmitSoundOn( sound_cast, self:GetCaster() )
end

function skywrath_mage_concussive_shot_lua:PlayEffects2()
	-- Get Resources
	local particle_cast = "particles/units/heroes/hero_skywrath_mage/skywrath_mage_concussive_shot_failure.vpcf"

	-- Create Particle
	local effect_cast = ParticleManager:CreateParticle( particle_cast, PATTACH_ABSORIGIN_FOLLOW, self:GetCaster() )
	ParticleManager:ReleaseParticleIndex( effect_cast )
end



--------------------------------------------------------------------------------
modifier_skywrath_mage_concussive_shot_lua = class({})

--------------------------------------------------------------------------------
-- Classifications
function modifier_skywrath_mage_concussive_shot_lua:IsHidden()
	return false
end

function modifier_skywrath_mage_concussive_shot_lua:IsDebuff()
	return true
end

function modifier_skywrath_mage_concussive_shot_lua:IsStunDebuff()
	return false
end

function modifier_skywrath_mage_concussive_shot_lua:IsPurgable()
	return true
end
--------------------------------------------------------------------------------
-- Initializations
function modifier_skywrath_mage_concussive_shot_lua:OnCreated( kv )
	-- references
	self.slow = -self:GetAbility():GetSpecialValueFor( "movement_speed_pct" )
end

function modifier_skywrath_mage_concussive_shot_lua:OnRefresh( kv )
	-- references
	self.slow = -self:GetAbility():GetSpecialValueFor( "movement_speed_pct" )
end

function modifier_skywrath_mage_concussive_shot_lua:OnRemoved()
end

function modifier_skywrath_mage_concussive_shot_lua:OnDestroy()
end

--------------------------------------------------------------------------------
-- Modifier Effects
function modifier_skywrath_mage_concussive_shot_lua:DeclareFunctions()
	local funcs = {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
	}

	return funcs
end

function modifier_skywrath_mage_concussive_shot_lua:GetModifierMoveSpeedBonus_Percentage()
	return self.slow
end

--------------------------------------------------------------------------------
-- Graphics & Animations
function modifier_skywrath_mage_concussive_shot_lua:GetEffectName()
	return "particles/units/heroes/hero_skywrath_mage/skywrath_mage_concussive_shot_slow_debuff.vpcf"
end

function modifier_skywrath_mage_concussive_shot_lua:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end