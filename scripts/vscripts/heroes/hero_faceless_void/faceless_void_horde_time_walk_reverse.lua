LinkLuaModifier("modifier_faceless_void_horde_time_walk_shardbuff", 	"heroes/hero_faceless_void/faceless_void_horde_time_walk_reverse.lua", LUA_MODIFIER_MOTION_NONE)
--------------------------------------------------------------------------------

faceless_void_horde_time_walk_reverse = class({})

function faceless_void_horde_time_walk_reverse:GetAssociatedPrimaryAbilities()
	return "faceless_void_horde_time_walk"
end

--------------------------------------------------------------------------------

function faceless_void_horde_time_walk_reverse:IsStealable()
	return false
end

--------------------------------------------------------------------------------

function faceless_void_horde_time_walk_reverse:IsHiddenWhenStolen()
	return true
end

--------------------------------------------------------------------------------

function faceless_void_horde_time_walk_reverse:Spawn()
	if not IsServer() then return end
	self:SetActivated(false)
end

--------------------------------------------------------------------------------


function faceless_void_horde_time_walk_reverse:OnSpellStart()
	local hCaster = self:GetCaster()
	local hReverseModifier = hCaster:FindModifierByName("modifier_faceless_void_horde_time_walk_shardbuff")
	local hTimeWalkAbility = hCaster:FindAbilityByName("faceless_void_horde_time_walk")

	if hReverseModifier == nil or hTimeWalkAbility == nil then
		return
	end

	local vPosition = hReverseModifier.vOriginalPosition

	hCaster:EmitSound("Hero_FacelessVoid.TimeWalk")
	hCaster:AddNewModifier(hCaster, hTimeWalkAbility, "modifier_faceless_void_horde_time_walk", {duration = 2, vPositionX = vPosition.x, vPositionY = vPosition.y, vPositionZ = vPosition.z, bReverse = true})
	hReverseModifier:Destroy()
end

--------------------------------------------------------------------------------


modifier_faceless_void_horde_time_walk_shardbuff = class({})

function modifier_faceless_void_horde_time_walk_shardbuff:IsPurgable()			return false end
function modifier_faceless_void_horde_time_walk_shardbuff:IsPurgeException()	return false end
function modifier_faceless_void_horde_time_walk_shardbuff:RemoveOnDeath()		return true end
function modifier_faceless_void_horde_time_walk_shardbuff:GetAttributes()		return MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end

function modifier_faceless_void_horde_time_walk_shardbuff:OnDestroy()
	if not IsServer() then return end
	local hAbility = self:GetAbility()
	if hAbility then
		hAbility:SetActivated(false)
	end
end