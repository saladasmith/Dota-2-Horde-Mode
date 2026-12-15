
lifeform_mind_control = class({})

LinkLuaModifier( "modifier_lifeform_mind_control", "bosses/lifeform/modifiers/modifier_lifeform_mind_control", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_lifeform_mind_control_marked", "bosses/lifeform/modifiers/modifier_lifeform_mind_control_marked", LUA_MODIFIER_MOTION_NONE )


--------------------------------------------------------------------------------

function lifeform_mind_control:Precache( context )
	PrecacheResource( "particle", "particles/darkmoon_creep_warning.vpcf", context )
	PrecacheResource( "particle", "particles/items4_fx/mindcontrol_proj.vpcf", context )
	PrecacheResource( "particle", "particles/units/heroes/hero_ogre_magi/ogre_magi_bloodlust_buff.vpcf", context )
	PrecacheResource( "particle", "particles/status_fx/status_effect_void_spirit_pulse_buff.vpcf", context )
	PrecacheResource( "particle", "particles/units/heroes/hero_bounty_hunter/bounty_hunter_track_shield.vpcf", context )
	PrecacheResource( "particle", "particles/units/heroes/hero_void_spirit/planeshift/void_spirit_planeshift.vpcf", context )
end

function lifeform_mind_control:ProcsMagicStick()
	return false
end

--------------------------------------------------------------------------------

function lifeform_mind_control:OnAbilityPhaseStart()
	if IsServer() then
		EmitSoundOn( "Lifeform.MindControl.Alert", self:GetCaster() )
		self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_invulnerable", {duration = self:GetCastPoint()})

		self.nPreviewFX = ParticleManager:CreateParticle( "particles/darkmoon_creep_warning.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetCaster() )
		ParticleManager:SetParticleControlEnt( self.nPreviewFX, 0, self:GetCaster(), PATTACH_ABSORIGIN_FOLLOW, nil, self:GetCaster():GetOrigin(), true )
		ParticleManager:SetParticleControl( self.nPreviewFX, 1, Vector( 150, 150, 150 ) )
		ParticleManager:SetParticleControl( self.nPreviewFX, 15, Vector( 70, 36, 247 ) )
	end

	return true
end

--------------------------------------------------------------------------------

function lifeform_mind_control:OnAbilityPhaseInterrupted()
	if IsServer() then
		ParticleManager:DestroyParticle( self.nPreviewFX, false )
		StopSoundOn( "Lifeform.MindControl.PreCast", self:GetCaster() )
	end 
end

--------------------------------------------------------------------------------

function lifeform_mind_control:OnSpellStart()
	if IsServer() then
		ParticleManager:DestroyParticle( self.nPreviewFX, false )

		self.projectile_speed = self:GetSpecialValueFor("projectile_speed")
		self.attack_radius = self:GetSpecialValueFor( "projectile_radius" )
		self.projectile_distance = self:GetSpecialValueFor( "projectile_distance" )
		self.charm_duration = self:GetSpecialValueFor("charm_duration")
		self.projectile_expire_time = self:GetSpecialValueFor( "projectile_expire_time" )

		EmitSoundOn("PL_MindControl", self:GetCaster())

		local vPos = nil
		if self:GetCursorTarget() then
			vPos = self:GetCursorTarget():GetOrigin()
		else
			vPos = self:GetCursorPosition()
		end

		local vDirection = vPos - self:GetCaster():GetOrigin()
		vDirection.z = 0.0
		vDirection = vDirection:Normalized()

		local info = {
			Target = self:GetCursorTarget(),
			Source = self:GetCaster(),
			Ability = self,
			EffectName = "particles/items4_fx/mindcontrol_proj.vpcf",
			iMoveSpeed = self.projectile_speed,
			vSourceLoc = self:GetCaster():GetOrigin(),
			bDodgeable = false,
			bProvidesVision = false,
			flExpireTime = GameRules:GetGameTime() + self.projectile_expire_time,
		}

		ProjectileManager:CreateTrackingProjectile( info )

		StopSoundOn( "Lifeform.MindControl.PreCast", self:GetCaster() )
		EmitSoundOn( "Lifeform.MindControl.Cast", self:GetCaster() )
	end
end

--------------------------------------------------------------------------------

function lifeform_mind_control:OnProjectileHit( hTarget, vLocation )
	if IsServer() then
		if hTarget ~= nil and ( not hTarget:IsMagicImmune() ) and ( not hTarget:IsInvulnerable() ) then
			hTarget:AddNewModifier( self:GetCaster(), self, "modifier_lifeform_mind_control", { duration = self.charm_duration } )
			EmitSoundOn("Lifeform.MindControl.Active", hTarget)
		end

		return true
	end
end

--------------------------------------------------------------------------------

