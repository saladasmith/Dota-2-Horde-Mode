LinkLuaModifier("modifier_bane_horde_ichor_of_nyctasha", "heroes/hero_bane/bane_horde_ichor_of_nyctasha", LUA_MODIFIER_MOTION_NONE)

------------------------------------------------------------------------------

if bane_horde_ichor_of_nyctasha == nil then
	bane_horde_ichor_of_nyctasha = class({})
end

------------------------------------------------------------------------------

if modifier_bane_horde_ichor_of_nyctasha == nil then
	modifier_bane_horde_ichor_of_nyctasha = class({})
end

function modifier_bane_horde_ichor_of_nyctasha:DeclareFunctions()
	return {MODIFIER_PROPERTY_STATUS_RESISTANCE_CASTER}
end

function modifier_bane_horde_ichor_of_nyctasha:GetModifierStatusResistanceCaster()

end