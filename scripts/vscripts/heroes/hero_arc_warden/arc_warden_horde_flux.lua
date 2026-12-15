LinkLuaModifier("modifier_arc_warden_horde_flux", 			"heroes/hero_arc_warden/arc_warden_horde_flux", LUA_MODIFIER_MOTION_NONE)
-------------------------------------------------------------------------------------------------------------------------

arc_warden_horde_flux = class({})

-------------------------------------------------------------------------------------------------------------------------

function arc_warden_horde_flux:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_arc_warden/arc_warden_flux_cast.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_arc_warden/arc_warden_flux_tgt.vpcf", context)
	PrecacheResource("particle", "particles/generic_gameplay/generic_silenced.vpcf", context)
	PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_abaddon.vsndevts", context)
end

-------------------------------------------------------------------------------------------------------------------------

function arc_warden_horde_flux:GetAOERadius()
	return self:GetSpecialValueFor("radius")
end

-------------------------------------------------------------------------------------------------------------------------

function arc_warden_horde_flux:OnSpellStart()
	local hCaster = self:GetCaster()
	local target = self:GetCursorTarget()
	local duration = self:GetSpecialValueFor("duration")
	local radius = self:GetSpecialValueFor("radius")

	if target:TriggerSpellAbsorb(self) then return 0 end

	EmitSoundOn("Hero_ArcWarden.Flux.Cast", hCaster)

	local nFluxFX = ParticleManager:CreateParticle("particles/units/heroes/hero_arc_warden/arc_warden_flux_cast.vpcf", PATTACH_ABSORIGIN_FOLLOW, hCaster)
	ParticleManager:SetParticleControlEnt(nFluxFX, 0, hCaster, PATTACH_POINT_FOLLOW, "attach_attack1", hCaster:GetAbsOrigin(), true)
	ParticleManager:SetParticleControlEnt(nFluxFX, 1, target, PATTACH_POINT_FOLLOW, "attach_hitloc", target:GetAbsOrigin(), true)
	ParticleManager:SetParticleControlEnt(nFluxFX, 2, hCaster, PATTACH_POINT_FOLLOW, "attach_attack2", hCaster:GetAbsOrigin(), true)
	ParticleManager:ReleaseParticleIndex(nFluxFX)

	local units = FindUnitsInRadius(hCaster:GetTeam(), target:GetOrigin(), nil, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)
	for _,unit in pairs(units) do
		unit:AddNewModifier(hCaster, self, "modifier_arc_warden_horde_flux", {duration = duration})
	end 

	if hCaster:GetName() == "npc_dota_hero_arc_warden" and RollPseudoRandomPercentage(50, 0, self) then
		EmitSoundOnEntityForPlayer("HordeArcWarden.FluxCast", hCaster, hCaster:GetPlayerOwnerID())
	end
end

-------------------------------------------------------------------------------------------------------------------------

modifier_arc_warden_horde_flux = class({})

function modifier_arc_warden_horde_flux:IsHidden()		return false end
function modifier_arc_warden_horde_flux:IsPurgable() 	return true end
function modifier_arc_warden_horde_flux:GetAttributes()	return MODIFIER_ATTRIBUTE_MULTIPLE end
-------------------------------------------------------------------------------------------------------------------------

function modifier_arc_warden_horde_flux:OnCreated()
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()

	self.nDamage = hAbility:GetSpecialValueFor("damage_per_second")
	self.nMoveSlow = hAbility:GetSpecialValueFor("move_speed_slow_pct")
	self.nInterval = hAbility:GetSpecialValueFor("think_interval")
	self.bSilenced = self:GetCaster():HasScepter()

	if IsServer() then
		self.nMoveSlow = self.nMoveSlow * (1 - hParent:GetStatusResistance())
		
		self.damageTable = {
			victim = hParent,
			attacker = self:GetCaster(),
			damage = self.nDamage * self.nInterval,
			damage_type = hAbility:GetAbilityDamageType(),
			ability = hAbility
		}
		
		local nFluxFX = ParticleManager:CreateParticle("particles/units/heroes/hero_arc_warden/arc_warden_flux_tgt.vpcf", PATTACH_ABSORIGIN_FOLLOW, hParent)
		ParticleManager:SetParticleControlEnt(nFluxFX, 2, hParent, PATTACH_ABSORIGIN_FOLLOW, nil, hParent:GetAbsOrigin(), true)
		ParticleManager:SetParticleControl(nFluxFX, 4, Vector(1, 0, 0))
		self:AddParticle(nFluxFX, false, false, -1, false, false)
		EmitSoundOn("Hero_ArcWarden.Flux.Target", hParent)
		
		self:StartIntervalThink(self.nInterval)
		self:OnIntervalThink()
	elseif self.bSilenced then
		local nSilenceFX = ParticleManager:CreateParticle("particles/generic_gameplay/generic_silenced.vpcf", PATTACH_OVERHEAD_FOLLOW, hParent)
		self:AddParticle(nSilenceFX, false, false, -1, false, true)
	end

	self:SetHasCustomTransmitterData(true)
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_arc_warden_horde_flux:AddCustomTransmitterData()
	return {
		nMoveSlow = self.nMoveSlow
	}
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_arc_warden_horde_flux:HandleCustomTransmitterData(params)
	self.nMoveSlow = params.nMoveSlow
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_arc_warden_horde_flux:OnIntervalThink()
	ApplyDamage(self.damageTable)
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_arc_warden_horde_flux:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
		MODIFIER_PROPERTY_TOOLTIP
	}
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_arc_warden_horde_flux:CheckState()
	return {
		[MODIFIER_STATE_SILENCED] = self.bSilenced
	}
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_arc_warden_horde_flux:GetModifierMoveSpeedBonus_Percentage()
	return -self.nMoveSlow
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_arc_warden_horde_flux:OnTooltip()
	return self.nDamage
end

--------------------------------------------------------------------------------

function modifier_arc_warden_horde_flux:ShouldUseOverheadOffset()
	return true
end