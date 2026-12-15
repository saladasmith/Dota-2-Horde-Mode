LinkLuaModifier( "modifier_item_horde_spell_prism", "items/item_horde_spell_prism.lua.lua", LUA_MODIFIER_MOTION_NONE )
--Abilities
if item_horde_spell_prism == nil then
	item_horde_spell_prism = class({})
end
function item_horde_spell_prism:GetIntrinsicModifierName()
	return "modifier_item_horde_spell_prism"
end
---------------------------------------------------------------------
--Modifiers
if modifier_item_horde_spell_prism == nil then
	modifier_item_horde_spell_prism = class({})
end
function modifier_item_horde_spell_prism:OnCreated(params)
	if IsServer() then
	end
end
function modifier_item_horde_spell_prism:OnRefresh(params)
	if IsServer() then
	end
end
function modifier_item_horde_spell_prism:OnDestroy()
	if IsServer() then
	end
end
function modifier_item_horde_spell_prism:DeclareFunctions()
	return {
	}
end