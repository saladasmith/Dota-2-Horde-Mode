
lifeform_torrents = class({})
LinkLuaModifier( "modifier_lifeform_torrents_thinker", "bosses/lifeform/modifiers/modifier_lifeform_torrents_thinker", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_temple_guardian_immunity", "bosses/lifeform/modifiers/modifier_temple_guardian_immunity", LUA_MODIFIER_MOTION_NONE )

--------------------------------------------------------------------------------

function lifeform_torrents:Precache( context )
	PrecacheResource( "particle", "particles/darkmoon_creep_warning.vpcf", context )
	PrecacheResource( "particle", "particles/act_2/siltbreaker_channel.vpcf", context )
	PrecacheResource( "particle", "particles/act_2/siltbreaker_spell_torrent_bubbles.vpcf", context )
	PrecacheResource( "particle", "particles/units/heroes/hero_kunkka/kunkka_spell_torrent_splash.vpcf", context )
end


function lifeform_torrents:OnAbilityPhaseStart()
	if IsServer() then
		self.channel_duration = self:GetSpecialValueFor( "channel_duration" )
		local fImmuneDuration = self.channel_duration + self:GetCastPoint()
		self:GetCaster():AddNewModifier( self:GetCaster(), self, "modifier_temple_guardian_immunity", { duration = fImmuneDuration } )

		self.nChannelFX = ParticleManager:CreateParticle( "particles/act_2/siltbreaker_channel.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetCaster() )
		self:GetCaster().bInTorrents = true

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

function lifeform_torrents:OnAbilityPhaseInterrupted()
	if IsServer() then
		ParticleManager:DestroyParticle( self.nChannelFX, false )

		self:GetCaster().bInTorrents = false

		ParticleManager:DestroyParticle( self.nPreviewFX, false )
		StopSoundOn( "Lifeform.MindControl.PreCast", self:GetCaster() )

		--self:GetCaster():RemoveGesture( ACT_DOTA_SWIM )
	end 
end

--------------------------------------------------------------------------------

function lifeform_torrents:OnSpellStart()
	if IsServer() then
		ParticleManager:DestroyParticle( self.nPreviewFX, false )
		EmitSoundOn("PL_Torrents", self:GetCaster())
		self.effect_radius = self:GetSpecialValueFor( "effect_radius" )
		self.interval = self:GetSpecialValueFor( "interval" )

		self.flNextCast = 0.0

	end
end

-----------------------------------------------------------------------------

function lifeform_torrents:OnChannelThink( flInterval )
	if IsServer() then
		self.flNextCast = self.flNextCast + flInterval
		if self.flNextCast >= self.interval  then

			-- Try not to overlap thinker locations, but use the last position attempted if we spend too long in the loop
			local nMaxAttempts = 10
			local nAttempts = 0
			local vPos = nil

			repeat
				vPos = self:GetCaster():GetOrigin() + RandomVector( RandomInt( 50, self.effect_radius ) )

				vPos.z = GetGroundPosition(vPos, nil).z

				local hThinkersNearby = Entities:FindAllByClassnameWithin( "npc_dota_thinker", vPos, 550 )
				local hOverlappingThinkers = {}

				for _, hThinker in pairs( hThinkersNearby ) do
					if ( hThinker:HasModifier( "modifier_lifeform_torrents_thinker" ) ) then
						table.insert( hOverlappingThinkers, hThinker )
					end
				end
				nAttempts = nAttempts + 1
				if nAttempts >= nMaxAttempts then
					break
				end
			until ( #hOverlappingThinkers == 0 )

			CreateModifierThinker( self:GetCaster(), self, "modifier_lifeform_torrents_thinker", {}, vPos, self:GetCaster():GetTeamNumber(), false )
			self.flNextCast = self.flNextCast - self.interval
		end
		
	end
end

-----------------------------------------------------------------------------

function lifeform_torrents:OnChannelFinish( bInterrupted )
	if IsServer() then
		self:GetCaster():RemoveModifierByName( "modifier_omninight_guardian_angel" )
		ParticleManager:DestroyParticle( self.nChannelFX, false )
		self:GetCaster().bInTorrents = false

		--self:GetCaster():RemoveGesture( ACT_DOTA_SWIM_IDLE )
	end
end

-----------------------------------------------------------------------------

