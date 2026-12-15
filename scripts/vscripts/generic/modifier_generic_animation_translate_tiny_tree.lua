modifier_generic_animation_translate_tiny_tree = class({})

--------------------------------------------------------------------------------
-- Classifications
function modifier_generic_animation_translate_tiny_tree:IsHidden()
	return true
end

function modifier_generic_animation_translate_tiny_tree:IsDebuff()
	return false
end

function modifier_generic_animation_translate_tiny_tree:IsPurgable()
	return false
end

function modifier_generic_animation_translate_tiny_tree:GetAttributes()
	return MODIFIER_ATTRIBUTE_PERMANENT
end


function modifier_generic_animation_translate_tiny_tree:OnCreated(kv)
	if IsServer() then
		local hParent = self:GetParent()
		
		local nSetFX = ParticleManager:CreateParticle("particles/econ/items/tiny/tiny_bad_to_the_bone/tiny_bad_to_the_bone_back.vpcf", PATTACH_ABSORIGIN_FOLLOW, hParent)
		local nWeaponFX = ParticleManager:CreateParticle("particles/econ/items/abaddon/abaddon_everblack/abaddon_everblack_shoulder_ambient_bone.vpcf", PATTACH_OVERHEAD_FOLLOW, hParent)
		self:AddParticle(nSetFX, false, false, -1, false, false)
		self:AddParticle(nWeaponFX, false, false, -1, false, false)
	end
end

--------------------------------------------------------------------------------
-- Modifier Effects
function modifier_generic_animation_translate_tiny_tree:DeclareFunctions()
	local funcs = {
		MODIFIER_PROPERTY_TRANSLATE_ACTIVITY_MODIFIERS,
	}

	return funcs
end



function modifier_generic_animation_translate_tiny_tree:GetActivityTranslationModifiers(params)
    return "tree"
end