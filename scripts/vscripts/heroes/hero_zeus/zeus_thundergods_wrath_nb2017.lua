zeus_thundergods_wrath_nb2017 = class({})

--------------------------------------------------------------------------------

function zeus_thundergods_wrath_nb2017:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_zuus/zuus_thundergods_wrath.vpcf", context )
    PrecacheResource("particle", "particles/units/heroes/hero_zuus/zuus_thundergods_wrath_start.vpcf", context)
end

--------------------------------------------------------------------------------

function zeus_thundergods_wrath_nb2017:CastFilterResult()
	local hBoltAbility = self:GetCaster():FindAbilityByName("zuus_lightning_bolt")
	
	if (hBoltAbility and hBoltAbility:GetLevel() > 0) then
		return UF_SUCCESS
	else
		return UF_FAIL_CUSTOM
	end
end

--------------------------------------------------------------------------------

function zeus_thundergods_wrath_nb2017:GetCustomCastError()
	return "#dota_hud_error_no_lightning_bolt"
end

--------------------------------------------------------------------------------

function zeus_thundergods_wrath_nb2017:OnStolen(hSourceAbility)
	local hCaster = self:GetCaster()
	local hRealCaster = hSourceAbility:GetCaster()

	hCaster:AddAbility("zuus_lightning_bolt")

	local hBolt = hCaster:FindAbilityByName("zuus_lightning_bolt")

	hBolt:SetHidden(true)
	hBolt:SetLevel(hRealCaster:FindAbilityByName("zuus_lightning_bolt"):GetLevel())
end

--------------------------------------------------------------------------------

function zeus_thundergods_wrath_nb2017:OnUnStolen()
	self:GetCaster():RemoveAbility("zuus_lightning_bolt")
end

--------------------------------------------------------------------------------

function zeus_thundergods_wrath_nb2017:OnAbilityPhaseStart()
	if IsServer() then
		local hCaster = self:GetCaster()

		self.nFXIndex = ParticleManager:CreateParticle( "particles/units/heroes/hero_zuus/zuus_thundergods_wrath_start.vpcf", PATTACH_ABSORIGIN_FOLLOW, hCaster )
		ParticleManager:SetParticleControlEnt( self.nFXIndex, 1, hCaster, PATTACH_POINT_FOLLOW, "attach_attack1", hCaster:GetOrigin(), true );
		ParticleManager:SetParticleControlEnt( self.nFXIndex, 2, hCaster, PATTACH_POINT_FOLLOW, "attach_attack2", hCaster:GetOrigin(), true );
		EmitSoundOn( "Hero_Zuus.GodsWrath.PreCast", hCaster )
	end

	return true
end

--------------------------------------------------------------------------------

function zeus_thundergods_wrath_nb2017:OnAbilityPhaseInterrupted()
	if IsServer() then
		if self.nFXIndex then
			ParticleManager:DestroyParticle( self.nFXIndex, true )
			self.nFXIndex = nil
		end
	end
end

--------------------------------------------------------------------------------

function zeus_thundergods_wrath_nb2017:OnSpellStart()
	if self.nFXIndex then
		ParticleManager:ReleaseParticleIndex( self.nFXIndex )
		self.nFXIndex = nil
	end

	local hCaster = self:GetCaster()
	local flDuration = self:GetSpecialValueFor( "cloud_duration" )
	local heroes = HeroList:GetAllHeroes()

	for i=1,#heroes do
		local hHero = heroes[i]
		if hHero then
			if hHero:IsAlive() and hHero:IsRealHero() and not hHero:IsTempestDouble() and not hHero:IsClone() and not hHero:IsMonkeyClone() and not hHero:IsHordePet() and hHero:GetTeamNumber() == hCaster:GetTeamNumber() then
				local vStartPosition = hHero:GetOrigin() + Vector( 0, 0, 4000.0 )
				local nFXIndex = ParticleManager:CreateParticle( "particles/units/heroes/hero_zuus/zuus_thundergods_wrath.vpcf", PATTACH_CUSTOMORIGIN, hCaster )
				ParticleManager:SetParticleControl( nFXIndex, 0, vStartPosition )
				ParticleManager:SetParticleControlEnt( nFXIndex, 1, hHero, PATTACH_POINT_FOLLOW, "attach_hitloc", hHero:GetOrigin(), true )
				ParticleManager:ReleaseParticleIndex( nFXIndex )
				EmitSoundOn( "Hero_Zuus.GodsWrath.Target" , hHero )

				local hCloud = CreateUnitByName( "npc_dota_zeus_cloud", hHero:GetOrigin(), true, hCaster, hCaster, hCaster:GetTeamNumber() )
				hCloud:SetOwner( hCaster )
				hCloud:SetControllableByPlayer( hCaster:GetPlayerOwnerID(), false )
				hCloud:AddNewModifier( hCaster, self, "modifier_zuus_cloud", {} )
				hCloud:AddNewModifier( hCaster, self, "modifier_kill", { duration =  flDuration } )
				hCloud:AddNewModifier( hCaster, self, "modifier_phased", {})
				FindClearSpaceForUnit( hCloud, hHero:GetOrigin(), true )
			end
		end
	end
end

--------------------------------------------------------------------------------
