modifier_generic_animation_translate = class({})

--------------------------------------------------------------------------------
-- Classifications
function modifier_generic_animation_translate:IsHidden()
	return true
end

function modifier_generic_animation_translate:IsDebuff()
	return false
end

function modifier_generic_animation_translate:IsPurgable()
	return false
end

function modifier_generic_animation_translate:GetAttributes()
	return MODIFIER_ATTRIBUTE_PERMANENT
end

--------------------------------------------------------------------------------
-- Initializations
function modifier_generic_animation_translate:OnCreated( kv )

end

function modifier_generic_animation_translate:OnRefresh( kv )
end

function modifier_generic_animation_translate:OnDestroy( kv )

end

--------------------------------------------------------------------------------
-- Modifier Effects
function modifier_generic_animation_translate:DeclareFunctions()
	local funcs = {
		MODIFIER_PROPERTY_TRANSLATE_ACTIVITY_MODIFIERS,
	}

	return funcs
end



function modifier_generic_animation_translate:GetActivityTranslationModifiers(params)
    return "run"
end