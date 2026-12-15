LinkLuaModifier("borrowed_mirror", 					"heroes/hero_abaddon/borrowed_time_enhancer", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_borrowed_time_enhancer", 	"heroes/hero_abaddon/borrowed_time_enhancer", LUA_MODIFIER_MOTION_NONE)

borrowed_time_enhancer					= borrowed_time_enhancer or class({})
modifier_borrowed_time_enhancer			= modifier_borrowed_time_enhancer or class({})
-----------------------------------------------------------------------------------------------------

function borrowed_time_enhancer:Precache( context )
    PrecacheResource("particle", "particles/items_fx/borrowed_time_avatar.vpcf", context )
end

function borrowed_time_enhancer:Spawn()
    if IsServer() then
        self:SetLevel(1)
    end
end

function borrowed_time_enhancer:GetIntrinsicModifierName()
	return "modifier_borrowed_time_enhancer"
end


function modifier_borrowed_time_enhancer:IsHidden()	
	return true 
end

function modifier_borrowed_time_enhancer:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_ABILITY_FULLY_CAST
	}
end

function modifier_borrowed_time_enhancer:OnAbilityFullyCast(keys)
	if keys.unit == self:GetParent() and keys.ability:GetName() == "abaddon_borrowed_time" then
		local hParent = self:GetParent()
		if hParent:HasTalent("special_bonus_unique_abaddon_immunity") then
			local flDuration = hParent:FindAbilityByName("abaddon_borrowed_time"):GetSpecialValueFor("duration")

			if hParent:HasScepter() then
				flDuration = hParent:FindAbilityByName("abaddon_borrowed_time"):GetSpecialValueFor("duration_scepter")
			end

			hParent:AddNewModifier(hParent, self:GetAbility(), "borrowed_mirror", {duration = flDuration})
		end
	end
end


borrowed_mirror = borrowed_mirror or class ({})

function borrowed_mirror:IsPurgable() 	return false end

function borrowed_mirror:CheckState()
	return {[MODIFIER_STATE_DEBUFF_IMMUNE] = true}
end

function borrowed_mirror:GetEffectName()
    return "particles/items_fx/borrowed_time_avatar.vpcf"
end

function borrowed_mirror:GetEffectAttachType()
    return PATTACH_ABSORIGIN_FOLLOW
end