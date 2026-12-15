modifier_generic_animation_translate_lc_dualwield = class({})

--------------------------------------------------------------------------------
-- Classifications
function modifier_generic_animation_translate_lc_dualwield:IsHidden()
	return true
end

function modifier_generic_animation_translate_lc_dualwield:IsDebuff()
	return false
end

function modifier_generic_animation_translate_lc_dualwield:IsPurgable()
	return false
end

function modifier_generic_animation_translate_lc_dualwield:GetAttributes()
	return MODIFIER_ATTRIBUTE_PERMANENT
end

--------------------------------------------------------------------------------
-- Initializations
function modifier_generic_animation_translate_lc_dualwield:OnCreated( kv )

end

function modifier_generic_animation_translate_lc_dualwield:OnRefresh( kv )
end

function modifier_generic_animation_translate_lc_dualwield:OnDestroy( kv )

end

--------------------------------------------------------------------------------
-- Modifier Effects
function modifier_generic_animation_translate_lc_dualwield:DeclareFunctions()
	local funcs = {
		MODIFIER_PROPERTY_TRANSLATE_ACTIVITY_MODIFIERS,
	}

	return funcs
end



function modifier_generic_animation_translate_lc_dualwield:GetActivityTranslationModifiers(params)
    return "dualwield"
end