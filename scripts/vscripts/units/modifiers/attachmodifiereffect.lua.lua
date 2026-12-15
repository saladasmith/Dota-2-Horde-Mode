LinkLuaModifier( "modifier_AttachModifierEffect", "units/modifiers/AttachModifierEffect.lua.lua", LUA_MODIFIER_MOTION_NONE )
--Abilities
if AttachModifierEffect == nil then
	AttachModifierEffect = class({})
end
function AttachModifierEffect:GetIntrinsicModifierName()
	return "modifier_AttachModifierEffect"
end
---------------------------------------------------------------------
--Modifiers
if modifier_AttachModifierEffect == nil then
	modifier_AttachModifierEffect = class({})
end
function modifier_AttachModifierEffect:OnCreated(params)
	if IsServer() then
	end
end
function modifier_AttachModifierEffect:OnRefresh(params)
	if IsServer() then
	end
end
function modifier_AttachModifierEffect:OnDestroy()
	if IsServer() then
	end
end
function modifier_AttachModifierEffect:DeclareFunctions()
	return {
	}
end