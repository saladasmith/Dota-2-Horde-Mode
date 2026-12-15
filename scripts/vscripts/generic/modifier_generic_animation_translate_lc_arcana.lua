modifier_generic_animation_translate_lc_arcana = class({})

--------------------------------------------------------------------------------
-- Classifications
function modifier_generic_animation_translate_lc_arcana:IsHidden()
	return true
end

function modifier_generic_animation_translate_lc_arcana:IsDebuff()
	return false
end

function modifier_generic_animation_translate_lc_arcana:IsPurgable()
	return false
end

function modifier_generic_animation_translate_lc_arcana:GetAttributes()
	return MODIFIER_ATTRIBUTE_PERMANENT
end

--------------------------------------------------------------------------------
-- Initializations
function modifier_generic_animation_translate_lc_arcana:OnCreated( kv )

end

function modifier_generic_animation_translate_lc_arcana:OnRefresh( kv )
end

function modifier_generic_animation_translate_lc_arcana:OnDestroy( kv )

end

--------------------------------------------------------------------------------
-- Modifier Effects
function modifier_generic_animation_translate_lc_arcana:DeclareFunctions()
	local funcs = {
		MODIFIER_PROPERTY_TRANSLATE_ACTIVITY_MODIFIERS,
	}

	return funcs
end



function modifier_generic_animation_translate_lc_arcana:GetActivityTranslationModifiers(params)
    return "arcana"
end