LinkLuaModifier("modifier_item_horde_princes_knife", 		"items/item_horde_princes_knife.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_horde_princes_knife_hex", 	"items/item_horde_princes_knife.lua", LUA_MODIFIER_MOTION_NONE)
--------------------------------------------------------------------------------

if item_horde_princes_knife == nil then item_horde_princes_knife = class({}) end

--------------------------------------------------------------------------------

function item_horde_princes_knife:GetIntrinsicModifierName()
	return "modifier_item_horde_princes_knife" 
end

--------------------------------------------------------------------------------

if modifier_item_horde_princes_knife == nil then modifier_item_horde_princes_knife = class({}) end

--------------------------------------------------------------------------------

function modifier_item_horde_princes_knife:IsHidden()		return true end
function modifier_item_horde_princes_knife:IsPurgable()		return false end
function modifier_item_horde_princes_knife:RemoveOnDeath()	return false end

--------------------------------------------------------------------------------

function modifier_item_horde_princes_knife:OnCreated(kv)
	if not self:GetAbility() then self:Destroy() return end

	local hAbility = self:GetAbility()

	self.nProjectileSpeed = hAbility:GetSpecialValueFor("projectile_bonus")
	self.flDuration = hAbility:GetSpecialValueFor("duration")
end

--------------------------------------------------------------------------------

function modifier_item_horde_princes_knife:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PROJECTILE_SPEED_BONUS,
		MODIFIER_EVENT_ON_ATTACK_LANDED,
	}
end

--------------------------------------------------------------------------------

function modifier_item_horde_princes_knife:GetModifierProjectileSpeedBonus()
	if self:GetAbility() then
		if self.bLocked ~= true then
			self.bLocked = true

	        local nCurrentSpeed = self:GetParent():GetProjectileSpeed()
	        local nBonusSpeed = nCurrentSpeed * self.nProjectileSpeed / 100

	        self.bLocked = false

	        return nBonusSpeed + nCurrentSpeed
    	end
	end 
end

--------------------------------------------------------------------------------

function modifier_item_horde_princes_knife:OnAttackLanded(params)
	if IsServer() then
		local hAttacker = params.attacker
		local hTarget = params.target
		local hAbility = self:GetAbility()

		if hAttacker == nil or hAttacker ~= self:GetParent() or hTarget == nil or hAbility == nil then
			return 0
		end

		if hTarget:IsBuilding() or hTarget:IsOther() or hTarget:IsMagicImmune() then
			return 0
		end

		if hAttacker:IsIllusion() or hAttacker:IsMonkeyClone() or not hAbility:IsCooldownReady() then
			return 0
		end

		hTarget:AddNewModifier(hAttacker, hAbility, "modifier_item_horde_princes_knife_hex", {duration = self.flDuration * (1 - hTarget:GetStatusResistance())})
		hAbility:UseResources(false, false, false, true)
	end
end

----------------------------------------------------------------------------------------------------

if modifier_item_horde_princes_knife_hex == nil then modifier_item_horde_princes_knife_hex = class({}) end

--------------------------------------------------------------------------------

function modifier_item_horde_princes_knife_hex:IsPurgable()		return false end
function modifier_item_horde_princes_knife_hex:RemoveOnDeath()	return false end

--------------------------------------------------------------------------------

function modifier_item_horde_princes_knife_hex:GetTexture()	
	return "item_princes_knife"
end

--------------------------------------------------------------------------------

function modifier_item_horde_princes_knife_hex:OnCreated( kv )
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()

	self.nBaseSpeed = hAbility:GetSpecialValueFor( "movespeed" )

	if IsServer() then
		local nHexFX = ParticleManager:CreateParticle("particles/items_fx/item_sheepstick.vpcf", PATTACH_ABSORIGIN_FOLLOW, hParent)
		ParticleManager:SetParticleControl(nHexFX, 0, hParent:GetAbsOrigin())
		self:AddParticle(nHexFX, false, false, -1, false, false)

		EmitSoundOn("DOTA_Item.Sheepstick.Activate", hParent)

		if hParent:IsIllusion() then
			hParent:Kill(hAbility, self:GetCaster())
		end
	end
end

--------------------------------------------------------------------------------

function modifier_item_horde_princes_knife_hex:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BASE_OVERRIDE,
		MODIFIER_PROPERTY_MODEL_CHANGE,
	}
end

--------------------------------------------------------------------------------

function modifier_item_horde_princes_knife_hex:CheckState()
	return {
		[MODIFIER_STATE_HEXED] 		= true,
		[MODIFIER_STATE_DISARMED] 	= true,
		[MODIFIER_STATE_SILENCED] 	= true,
		[MODIFIER_STATE_MUTED] 		= true
	}
end

--------------------------------------------------------------------------------

function modifier_item_horde_princes_knife_hex:GetModifierMoveSpeedOverride()
	return self.nBaseSpeed
end

--------------------------------------------------------------------------------
function modifier_item_horde_princes_knife_hex:GetModifierModelChange()
	return "models/props_gameplay/pig_blue.vmdl"
end