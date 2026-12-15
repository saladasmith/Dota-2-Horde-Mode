LinkLuaModifier( "modifier_generic_ring_lua", 				"generic/modifier_generic_ring_lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_void_spirit_resonant_pulse_lua", "heroes/hero_void_spirit/modifier/modifier_void_spirit_resonant_pulse_lua", LUA_MODIFIER_MOTION_NONE )

--------------------------------------------------------------------------------

void_spirit_resonant_pulse_lua = class({})

--------------------------------------------------------------------------------

function void_spirit_resonant_pulse_lua:Precache(context)
    PrecacheResource("particle", "particles/status_fx/status_effect_void_spirit_pulse_buff.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_void_spirit/pulse/void_spirit_pulse.vpcf", context )
    PrecacheResource("particle", "particles/units/heroes/hero_void_spirit/pulse/void_spirit_pulse_buff.vpcf", context )
    PrecacheResource("particle", "particles/units/heroes/hero_void_spirit/pulse/void_spirit_pulse_shield.vpcf", context )
    PrecacheResource("particle", "particles/units/heroes/hero_void_spirit/pulse/void_spirit_pulse_impact.vpcf", context )
    PrecacheResource("particle", "particles/units/heroes/hero_void_spirit/pulse/void_spirit_pulse_absorb.vpcf", context )
    PrecacheResource("particle", "particles/units/heroes/hero_void_spirit/pulse/void_spirit_pulse_shield_deflect.vpcf", context )
	PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_void_spirit.vsndevts", context)
end

--------------------------------------------------------------------------------

function void_spirit_resonant_pulse_lua:GetCastRange(vLocation, hTarget)
	return self:GetSpecialValueFor("radius")
end

---------------------------------------------------------------------------------------

function void_spirit_resonant_pulse_lua:OnInventoryContentsChanged()
	if self:GetCaster():HasScepter() and self:GetCooldownTimeRemaining() == 0 and not self:IsFullyCastable() then
		if not self.bFirstTime then
			self.bFirstTime = true
			self:RefreshCharges()
		else
			self:EndCooldown()
		end
	end
end

--------------------------------------------------------------------------------

function void_spirit_resonant_pulse_lua:OnSpellStart()
	local hCaster = self:GetCaster()

	hCaster:AddNewModifier(hCaster, self, "modifier_void_spirit_resonant_pulse_lua", {duration = self:GetSpecialValueFor("buff_duration")})
end

--------------------------------------------------------------------------------

function void_spirit_resonant_pulse_lua:OnProjectileHit(hTarget, vLocation)
	if not hTarget then
		return 0
	end

	local hMod = hTarget:FindModifierByNameAndCaster("modifier_void_spirit_resonant_pulse_lua", self:GetCaster())

	if not hMod then return end
	
	hMod:Absorb()
end