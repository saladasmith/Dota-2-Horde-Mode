LinkLuaModifier("modifier_mirana_horde_invis", 			"heroes/hero_mirana/mirana_horde_invis", LUA_MODIFIER_MOTION_NONE)
--------------------------------------------------------------------------------

mirana_horde_invis = class({})

--------------------------------------------------------------------------------

function mirana_horde_invis:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_mirana/mirana_moonlight_cast.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_mirana/mirana_moonlight_recipient.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_mirana/mirana_moonlight_recipient_timer.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_mirana/mirana_moonlight_owner.vpcf", context)
end

--------------------------------------------------------------------------------

function mirana_horde_invis:Spawn()
	if IsClient() then return end
	Timers:CreateTimer(0.1, function()
		local hPlayerHero = PlayerResource:GetSelectedHeroEntity(self:GetCaster():GetPlayerOwnerID())

		if hPlayerHero.bSwappedAbilities then return end

		hPlayerHero.bSwappedAbilities = true
		
		self:SetHidden(false)
		
		if hPlayerHero:HasAbility("mirana_invis") then hPlayerHero:RemoveAbility("mirana_invis") end

		if hPlayerHero:HasAbility("mirana_solar_flare") then hPlayerHero:RemoveAbility("mirana_horde_invis") end
	end)
end

--------------------------------------------------------------------------------

function mirana_horde_invis:GetBehavior()
	return DOTA_ABILITY_BEHAVIOR_NO_TARGET + DOTA_ABILITY_BEHAVIOR_DONT_RESUME_ATTACK + DOTA_ABILITY_BEHAVIOR_IGNORE_BACKSWING
end

--------------------------------------------------------------------------------

function mirana_horde_invis:OnSpellStart()
	local hCaster = self:GetCaster()
	local flDuration = self:GetSpecialValueFor("duration")
	local nTeam = hCaster:GetTeamNumber()

	ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/units/heroes/hero_mirana/mirana_moonlight_cast.vpcf", PATTACH_ABSORIGIN_FOLLOW, hCaster))

	local hAllies = HeroList:GetAllHeroes()
	for _, hAlly in pairs(hAllies) do
		if hAlly:IsAlive() and hAlly:GetTeamNumber() == nTeam then
			hAlly:AddNewModifier(hCaster, self, "modifier_mirana_horde_invis", {duration = flDuration})
			EmitSoundOn("Ability.MoonlightShadow", hAlly)

			ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/units/heroes/hero_mirana/mirana_moonlight_recipient.vpcf", PATTACH_ABSORIGIN_FOLLOW, hAlly))
		end
	end

	if hCaster:GetName() == "npc_dota_hero_mirana" then
		EmitSoundOnEntityForPlayer("HordeMirana.MoonlightShadowCast", hCaster, hCaster:GetPlayerOwnerID())
	end
end

--------------------------------------------------------------------------------

modifier_mirana_horde_invis = class({})

--------------------------------------------------------------------------------

function modifier_mirana_horde_invis:IsPurgable()	return false end

--------------------------------------------------------------------------------

function modifier_mirana_horde_invis:OnCreated(kv)
	local hAbility = self:GetAbility()
	self.nMoveSpeed = hAbility:GetSpecialValueFor("bonus_movement_speed")
	self.nBatReduction = hAbility:GetSpecialValueFor("bat_reduction")
	self.nEvasion = hAbility:GetSpecialValueFor("evasion")

	self.bBatCheck = false

	if IsServer() then
		local nTimerFX = ParticleManager:CreateParticle("particles/units/heroes/hero_mirana/mirana_moonlight_recipient_timer.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
		self:AddParticle(nTimerFX, false, false, -1, false, false)
	end
end

--------------------------------------------------------------------------------

function modifier_mirana_horde_invis:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
		MODIFIER_PROPERTY_EVASION_CONSTANT,
		MODIFIER_PROPERTY_BASE_ATTACK_TIME_CONSTANT,
		MODIFIER_PROPERTY_TOOLTIP
	}
end

--------------------------------------------------------------------------------

function modifier_mirana_horde_invis:GetModifierMoveSpeedBonus_Percentage()
	return self.nMoveSpeed	
end

--------------------------------------------------------------------------------

function modifier_mirana_horde_invis:GetModifierBaseAttackTimeConstant()
	if self.bBatCheck ~= true then
		self.bBatCheck = true
        local flCurrentBat = self:GetParent():GetBaseAttackTime()
        local flNewBat = flCurrentBat - flCurrentBat * self.nBatReduction / 100        
        self.bBatCheck = false

        if self:GetParent():HasModifier("modifier_item_horde_pirate_hat") then
        	flNewBat = flNewBat - 0.2
        end

        return flNewBat
    end
end

--------------------------------------------------------------------------------

function modifier_mirana_horde_invis:GetModifierEvasion_Constant(params)
	return self.nEvasion
end

--------------------------------------------------------------------------------

function modifier_mirana_horde_invis:OnTooltip()
	return self.nBatReduction
end

--------------------------------------------------------------------------------

function modifier_mirana_horde_invis:GetEffectName()
	return "particles/units/heroes/hero_mirana/mirana_moonlight_owner.vpcf"
end

--------------------------------------------------------------------------------

function modifier_mirana_horde_invis:GetEffectAttachType()
	return PATTACH_OVERHEAD_FOLLOW
end

--------------------------------------------------------------------------------

function modifier_mirana_horde_invis:GetStatusEffectName()
	return "MoonlightShadowStatusEffect"
end

--------------------------------------------------------------------------------

function modifier_mirana_horde_invis:StatusEffectPriority()
	return MODIFIER_PRIORITY_HIGH
end