LinkLuaModifier("modifier_morphling_horde_replicate",           "heroes/hero_morphling/morphling_horde_replicate", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------

morphling_horde_replicate = class({})

--------------------------------------------------------------------------------

function morphling_horde_replicate:IsStealable()
    return false
end

--------------------------------------------------------------------------------

function morphling_horde_replicate:Spawn()
    if not IsServer() then return end
    self.hAttrModifier = {
        [DOTA_ATTRIBUTE_STRENGTH] = "modifier_morphling_scepter_stats_drain_strength_debuff",
        [DOTA_ATTRIBUTE_AGILITY] = "modifier_morphling_scepter_stats_drain_agility_debuff",
        [DOTA_ATTRIBUTE_INTELLECT] = "modifier_morphling_scepter_stats_drain_intelligence_debuff",
    }

    Timers:CreateTimer(FrameTime(), function()
        local hCaster = self:GetCaster()

        local hAgiStrike = hCaster:FindAbilityByName("morphling_adaptive_strike_agi")
        --local hStrStrike = hCaster:FindAbilityByName("morphling_adaptive_strike_str")
        
        if hAgiStrike then hAgiStrike:SetHidden(true) end
        --if hStrStrike then hStrStrike:SetHidden(true) end
    end)
end

--------------------------------------------------------------------------------

function morphling_horde_replicate:OnUpgrade()
    local hMorphAbility = self:GetCaster():FindAbilityByName("morphling_replicate")

    if hMorphAbility then
        hMorphAbility:SetLevel(self:GetLevel())
    end
end

--------------------------------------------------------------------------------

function morphling_horde_replicate:CastFilterResultTarget(hTarget)
	local nResult = UnitFilter(
		hTarget,
		DOTA_UNIT_TARGET_TEAM_FRIENDLY,
		DOTA_UNIT_TARGET_HERO,
		DOTA_UNIT_TARGET_FLAG_PLAYER_CONTROLLED + DOTA_UNIT_TARGET_FLAG_NOT_CREEP_HERO,
		self:GetCaster():GetTeamNumber()
	)

	if nResult ~= UF_SUCCESS then
		return nResult
	end

    if hTarget == self:GetCaster() then
        return UF_FAIL_NOT_PLAYER_CONTROLLED
    end

	return UF_SUCCESS
end

--------------------------------------------------------------------------------

function morphling_horde_replicate:GetCooldown(iLevel)
    if self:GetCaster():HasScepter() then
        return self.BaseClass.GetCooldown(self, iLevel) - self:GetSpecialValueFor("scepter_cooldown_reduction")
    else
        return self.BaseClass.GetCooldown(self, iLevel)
    end
end

--------------------------------------------------------------------------------

function morphling_horde_replicate:OnSpellStart()
    local hCaster = self:GetCaster()
    local hTarget = self:GetCursorTarget()
    local hMorphAbility = hCaster:FindAbilityByName("morphling_replicate")
    local flDuration = hMorphAbility:GetSpecialValueFor("duration")

    if not hMorphAbility then return end

    -- Extremely dumb hacky bullshit
    hCaster:SwapAbilities("morphling_horde_replicate", "morphling_replicate", false, true)
    --hCaster:SwapAbilities("morphling_horde_adaptive_strike_str", "morphling_adaptive_strike_str", false, true)
    hCaster:SwapAbilities("morphling_horde_adaptive_strike_agi", "morphling_adaptive_strike_agi", false, true)
    
	Timers:CreateTimer(FrameTime(), function()
		hCaster:SetCursorCastTarget(hTarget)
		hMorphAbility:OnSpellStart()
		hCaster:SetCursorCastTarget(nil)

		hCaster:AddNewModifier(hCaster, self, "modifier_morphling_horde_replicate", {duration = flDuration + 0.1})

		if hCaster:HasScepter() then
			Timers:CreateTimer(FrameTime()*2, function()
				local hMainHero = PlayerResource:GetSelectedHeroEntity(hTarget:GetPlayerOwnerID())

				if hMainHero then
					local hDebuff = hMainHero:FindModifierByName(self.hAttrModifier[hMainHero:GetPrimaryAttribute()])

					if hDebuff then
						hDebuff:Destroy()
					end
				end
			end)
		end
	end)
end

--------------------------------------------------------------------------------

modifier_morphling_horde_replicate = class({})

--------------------------------------------------------------------------------

function modifier_morphling_horde_replicate:IsHidden()          return true end
function modifier_morphling_horde_replicate:IsPurgable()        return false end
function modifier_morphling_horde_replicate:IsPurgeException()  return false end
function modifier_morphling_horde_replicate:RemoveOnDeath()     return true end

--------------------------------------------------------------------------------

function modifier_morphling_horde_replicate:OnDestroy()
    if not IsServer() then return end
    local hParent = self:GetParent()

    Timers:CreateTimer(0.1, function()
        hParent:SwapAbilities("morphling_replicate", "morphling_horde_replicate", false, true)
    end)

    if not self.bOriginal then
        --hParent:SwapAbilities("morphling_adaptive_strike_str", "morphling_horde_adaptive_strike_str", false, true)
        hParent:SwapAbilities("morphling_adaptive_strike_agi", "morphling_horde_adaptive_strike_agi", false, true)
    end
end

--------------------------------------------------------------------------------

function modifier_morphling_horde_replicate:DeclareFunctions()
    return {MODIFIER_EVENT_ON_ABILITY_EXECUTED}
end

--------------------------------------------------------------------------------

function modifier_morphling_horde_replicate:OnAbilityExecuted(event)
    local hParent = self:GetParent()

    if not event.unit == hParent or event.ability:GetName() ~= "morphling_morph_replicate" then return end
    if hParent:HasModifier("modifier_morphling_replicate") then
        Timers:CreateTimer(FrameTime(), function ()
            self.bOriginal = true
            --hParent:SwapAbilities("morphling_adaptive_strike_str", "morphling_horde_adaptive_strike_str", false, true)
            hParent:SwapAbilities("morphling_adaptive_strike_agi", "morphling_horde_adaptive_strike_agi", false, true)
        end)
    else
        self.bOriginal = false
        --hParent:SwapAbilities("morphling_horde_adaptive_strike_str", "morphling_adaptive_strike_str", false, true)
        hParent:SwapAbilities("morphling_horde_adaptive_strike_agi", "morphling_adaptive_strike_agi", false, true)
    end
end