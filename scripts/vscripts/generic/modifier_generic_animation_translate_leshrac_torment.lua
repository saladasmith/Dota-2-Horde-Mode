modifier_generic_animation_translate_leshrac_torment = class({})

--------------------------------------------------------------------------------
-- Classifications
function modifier_generic_animation_translate_leshrac_torment:IsHidden()
	return true
end

function modifier_generic_animation_translate_leshrac_torment:IsDebuff()
	return false
end

function modifier_generic_animation_translate_leshrac_torment:IsPurgable()
	return false
end

function modifier_generic_animation_translate_leshrac_torment:GetAttributes()
	return MODIFIER_ATTRIBUTE_PERMANENT
end

--------------------------------------------------------------------------------
-- Initializations
function modifier_generic_animation_translate_leshrac_torment:OnCreated( kv )

end

function modifier_generic_animation_translate_leshrac_torment:OnRefresh( kv )
end

function modifier_generic_animation_translate_leshrac_torment:OnDestroy( kv )

end

--------------------------------------------------------------------------------
-- Modifier Effects
function modifier_generic_animation_translate_leshrac_torment:DeclareFunctions()
	local funcs = {
		MODIFIER_PROPERTY_TRANSLATE_ACTIVITY_MODIFIERS,
	}

	return funcs
end



function modifier_generic_animation_translate_leshrac_torment:GetActivityTranslationModifiers(params)
    return "torment"
end