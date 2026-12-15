item_horde_royal_jelly = class({})
LinkLuaModifier("modifier_horde_royal_jelly", "items/item_horde_royal_jelly.lua", LUA_MODIFIER_MOTION_NONE)


function item_horde_royal_jelly:CastFilterResultTarget(hTarget)
	if hTarget:HasModifier("modifier_horde_royal_jelly") then
		return UF_FAIL_CUSTOM
	end
	if hTarget:HasModifier("modifier_arc_warden_tempest_double") then
		return UF_FAIL_NOT_PLAYER_CONTROLLED
	end
	local nResult = UnitFilter( hTarget, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NOT_CREEP_HERO + DOTA_UNIT_TARGET_FLAG_NOT_ANCIENTS + DOTA_UNIT_TARGET_FLAG_NOT_ILLUSIONS + DOTA_UNIT_TARGET_FLAG_NOT_SUMMONED, self:GetCaster():GetTeamNumber() )
	if nResult ~= UF_SUCCESS then
		return nResult
	end
end

function item_horde_royal_jelly:GetCustomCastErrorTarget(hTarget)
	return "#dota_hud_error_royal_jelly_no_stack"
end


if IsServer() then
    function item_horde_royal_jelly:OnSpellStart()
    	local caster = self:GetCaster()
        local target = self:GetCursorTarget()
        local health_regen = self:GetSpecialValueFor("health_regen")
        local mana_regen = self:GetSpecialValueFor("mana_regen")

        if target:HasModifier("modifier_horde_royal_jelly") then
            return
        else
            target:AddNewModifier(target, self, "modifier_horde_royal_jelly", {})
			EmitSoundOn( "horde_royal_jelly", target )
        end

        self:SpendCharge(FrameTime())
    end
end



modifier_horde_royal_jelly = class({})

function modifier_horde_royal_jelly:OnCreated()
    if IsServer() then
        if not self:GetAbility() then self:Destroy() end
    end      
    self.health_regen = self:GetAbility():GetSpecialValueFor("health_regen")
    self.mana_regen = self:GetAbility():GetSpecialValueFor("mana_regen")
end


function modifier_horde_royal_jelly:RemoveOnDeath()
    return false
end


function modifier_horde_royal_jelly:IsPermanent()
    return true
end


function modifier_horde_royal_jelly:DeclareFunctions()
	local funcs = {
        MODIFIER_PROPERTY_MANA_REGEN_CONSTANT,
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
    }
    return funcs
end


function modifier_horde_royal_jelly:GetModifierConstantHealthRegen()
	return self.health_regen
end

function modifier_horde_royal_jelly:GetModifierConstantManaRegen()
	return self.mana_regen
end

function modifier_horde_royal_jelly:AllowIllusionDuplicate()
	return false
end


function modifier_horde_royal_jelly:GetTexture()
	return "item_royal_jelly"
end