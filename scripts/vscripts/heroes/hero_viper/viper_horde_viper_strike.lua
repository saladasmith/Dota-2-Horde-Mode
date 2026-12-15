LinkLuaModifier( "modifier_viper_horde_viper_strike", "heroes/hero_viper/viper_horde_viper_strike", LUA_MODIFIER_MOTION_NONE )

viper_horde_viper_strike = class({})

--------------------------------------------------------------------------------

function viper_horde_viper_strike:Precache( context )
    PrecacheResource("particle", "particles/units/heroes/hero_viper/viper_viper_strike_warmup.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_viper/viper_viper_strike_beam.vpcf", context )
    PrecacheResource("particle", "particles/units/heroes/hero_viper/viper_viper_strike_debuff.vpcf", context )
    PrecacheResource("particle", "particles/status_fx/status_effect_poison_viper.vpcf", context )
end


function viper_horde_viper_strike:OnAbilityPhaseStart()
	local caster = self:GetCaster()

	caster:StartGesture(ACT_DOTA_CAST_ABILITY_4)
	local preCastFx = ParticleManager:CreateParticle("particles/units/heroes/hero_viper/viper_viper_strike_warmup.vpcf", PATTACH_ABSORIGIN_FOLLOW, caster)
	ParticleManager:SetParticleControlEnt(preCastFx, 1, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_wing_barb_1", Vector(0,0,0), true)
	ParticleManager:SetParticleControlEnt(preCastFx, 2, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_wing_barb_2",	Vector(0,0,0), true)
	ParticleManager:SetParticleControlEnt(preCastFx, 3, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_wing_barb_3", Vector(0,0,0), true)
	ParticleManager:SetParticleControlEnt(preCastFx, 4, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_wing_barb_4", Vector(0,0,0), true)
	ParticleManager:ReleaseParticleIndex(preCastFx)

	return true
end

function viper_horde_viper_strike:OnAbilityPhaseInterrupted()
	self:GetCaster():RemoveGesture(ACT_DOTA_CAST_ABILITY_4)
end

--------------------------------------------------------------------------------

function viper_horde_viper_strike:GetAOERadius()
	return self:GetSpecialValueFor( "strike_aoe" )
end

--------------------------------------------------------------------------------

function viper_horde_viper_strike:OnSpellStart()
	local caster = self:GetCaster()
	local target = self:GetCursorTarget()
	local projectile_speed = self:GetSpecialValueFor( "projectile_speed" )
	local radius = self:GetSpecialValueFor("strike_aoe")
	
	local enemies = FindUnitsInRadius(caster:GetTeamNumber(), target:GetOrigin(), target, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false )
	if #enemies > 0 then
		EmitSoundOn( "hero_viper.viperStrike", caster )
		self.maxSfx = 0
		for _,enemy in pairs(enemies) do
			local effect = self:PlayEffects(enemy)
			local info = {
				Target = enemy,
				Source = caster,
				Ability = self,	
				EffectName = "",
				iMoveSpeed = projectile_speed,
				bDodgeable = true,

				ExtraData = {
					effect = effect,
				}
			}
			ProjectileManager:CreateTrackingProjectile(info)
		end
	end
end
--------------------------------------------------------------------------------
-- Projectile
function viper_horde_viper_strike:OnProjectileHit_ExtraData( target, location, ExtraData )
	self.maxSfx = self.maxSfx + 1

	-- stop effects
	self:StopEffects( ExtraData.effect )

	if not target then
		return 0
	end

	-- cancel if linken
	if target:TriggerSpellAbsorb( self ) then return end

	-- references
	local duration = self:GetSpecialValueFor( "duration" )

	-- add debuff
	target:AddNewModifier(
		self:GetCaster(), -- player source
		self, -- ability source
		"modifier_viper_horde_viper_strike", -- modifier name
		{ duration = duration } -- kv
	)

	-- play sound
	local sound_cast = "hero_viper.viperStrikeImpact"
	if self.maxSfx < 2 then
		EmitSoundOn( sound_cast, target )
	end
end

--------------------------------------------------------------------------------
function viper_horde_viper_strike:PlayEffects( target )

	-- Get Resources
	local particle_cast = "particles/units/heroes/hero_viper/viper_viper_strike_beam.vpcf"
	-- Get Data
	local projectile_speed = self:GetSpecialValueFor( "projectile_speed" )

	-- Create Particle
	local effect_cast = ParticleManager:CreateParticle( particle_cast, PATTACH_ABSORIGIN_FOLLOW, self:GetCaster() )
	ParticleManager:SetParticleControl( effect_cast, 6, Vector( projectile_speed, 0, 0 ) )
	ParticleManager:SetParticleControlEnt(
		effect_cast,
		1,
		target,
		PATTACH_POINT_FOLLOW,
		"attach_hitloc",
		Vector(0,0,0), -- unknown
		true -- unknown, true
	)

	-- "attach_barb<1/2/3/4>" is unique to viper model, so use something else
	ParticleManager:SetParticleControlEnt(
		effect_cast,
		2,
		self:GetCaster(),
		PATTACH_POINT_FOLLOW,
		"attach_wing_barb_1",
		Vector(0,0,0), -- unknown
		true -- unknown, true
	)
	ParticleManager:SetParticleControlEnt(
		effect_cast,
		3,
		self:GetCaster(),
		PATTACH_POINT_FOLLOW,
		"attach_wing_barb_2",
		Vector(0,0,0), -- unknown
		true -- unknown, true
	)
	ParticleManager:SetParticleControlEnt(
		effect_cast,
		4,
		self:GetCaster(),
		PATTACH_POINT_FOLLOW,
		"attach_wing_barb_3",
		Vector(0,0,0), -- unknown
		true -- unknown, true
	)
	ParticleManager:SetParticleControlEnt(
		effect_cast,
		5,
		self:GetCaster(),
		PATTACH_POINT_FOLLOW,
		"attach_wing_barb_4",
		Vector(0,0,0), -- unknown
		true -- unknown, true
	)
	---------------------------------


	---------------------------------

	return effect_cast
end

function viper_horde_viper_strike:StopEffects( effect_cast )
	ParticleManager:DestroyParticle( effect_cast, false )
	ParticleManager:ReleaseParticleIndex( effect_cast )
end

--------------------------------------------------------------------------------
modifier_viper_horde_viper_strike = class({})

function modifier_viper_horde_viper_strike:IsHidden() 	return false end
function modifier_viper_horde_viper_strike:IsDebuff() 	return true end
function modifier_viper_horde_viper_strike:IsPurgable()	return false end

--------------------------------------------------------------------------------
-- Initializations
function modifier_viper_horde_viper_strike:OnCreated( kv )
	-- references
	self.as_slow = self:GetAbility():GetSpecialValueFor( "bonus_attack_speed" )
	self.ms_slow = self:GetAbility():GetSpecialValueFor( "bonus_movement_speed" )
	local damage = self:GetAbility():GetSpecialValueFor( "damage" )

	self.start_time = GameRules:GetGameTime()
	self.duration = kv.duration

	if not IsServer() then return end
	-- precache damage
	self.damageTable = {
		victim = self:GetParent(),
		attacker = self:GetCaster(),
		damage = damage,
		damage_type = self:GetAbility():GetAbilityDamageType(),
		ability = self:GetAbility(), --Optional.
	}
	-- ApplyDamage(damageTable)

	-- Start interval
	self:StartIntervalThink( 1 )
	self:OnIntervalThink()
end

function modifier_viper_horde_viper_strike:OnRefresh( kv )
	-- references
	self.as_slow = self:GetAbility():GetSpecialValueFor( "bonus_attack_speed" )
	self.ms_slow = self:GetAbility():GetSpecialValueFor( "bonus_movement_speed" )
	local damage = self:GetAbility():GetSpecialValueFor( "damage" )

	self.start_time = GameRules:GetGameTime()
	self.duration = kv.duration
	
	if not IsServer() then return end
	-- update damage
	self.damageTable.damage = damage

	-- restart interval tick
	self:StartIntervalThink( 1 )
	self:OnIntervalThink()
end

--------------------------------------------------------------------------------
-- Modifier Effects
function modifier_viper_horde_viper_strike:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
	}
end

function modifier_viper_horde_viper_strike:CheckState()
	return {
		[MODIFIER_STATE_PASSIVES_DISABLED] = true
	}
end

function modifier_viper_horde_viper_strike:GetModifierMoveSpeedBonus_Percentage()
	return self.ms_slow * ( 1 - ( GameRules:GetGameTime()-self.start_time )/self.duration )
end
function modifier_viper_horde_viper_strike:GetModifierAttackSpeedBonus_Constant()
	return self.as_slow * ( 1 - ( GameRules:GetGameTime()-self.start_time )/self.duration )
end

--------------------------------------------------------------------------------
-- Interval Effects
function modifier_viper_horde_viper_strike:OnIntervalThink()
	ApplyDamage( self.damageTable )
end

--------------------------------------------------------------------------------
-- Graphics & Animations
function modifier_viper_horde_viper_strike:GetEffectName()
	return "particles/units/heroes/hero_viper/viper_viper_strike_debuff.vpcf"
end

function modifier_viper_horde_viper_strike:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end

function modifier_viper_horde_viper_strike:GetStatusEffectName()
	return "particles/status_fx/status_effect_poison_viper.vpcf"
end

function modifier_viper_horde_viper_strike:StatusEffectPriority()
	return MODIFIER_PRIORITY_HIGH
end