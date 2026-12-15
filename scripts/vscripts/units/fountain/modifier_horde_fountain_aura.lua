--LinkLuaModifier("modifier_horde_fountain_aura_heal", 	"units/fountain/modifier_horde_fountain_aura.lua", LUA_MODIFIER_MOTION_NONE)
--LinkLuaModifier("modifier_horde_fountain_aura_courier", 	"units/fountain/modifier_horde_fountain_aura.lua", LUA_MODIFIER_MOTION_NONE)


modifier_horde_fountain_aura = class({})

function modifier_horde_fountain_aura:IsHidden() 		return true end
function modifier_horde_fountain_aura:IsAura() 			return true end
function modifier_horde_fountain_aura:IsPurgable()   	return false end
function modifier_horde_fountain_aura:IsPermanent()		return true end


function modifier_horde_fountain_aura:IsAura()                      return true end
function modifier_horde_fountain_aura:GetAuraDuration()				return 3 end
function modifier_horde_fountain_aura:GetAuraRadius()               return 1200 end
function modifier_horde_fountain_aura:GetAuraSearchFlags()          return DOTA_UNIT_TARGET_FLAG_INVULNERABLE + DOTA_UNIT_TARGET_FLAG_PLAYER_CONTROLLED  end
function modifier_horde_fountain_aura:GetAuraSearchTeam()           return DOTA_UNIT_TARGET_TEAM_FRIENDLY end
function modifier_horde_fountain_aura:GetAuraSearchType()           return DOTA_UNIT_TARGET_ALL - DOTA_UNIT_TARGET_BUILDING end
function modifier_horde_fountain_aura:GetModifierAura()             return "modifier_horde_fountain_aura_heal" end



modifier_horde_fountain_aura_heal = class({})

function modifier_horde_fountain_aura_heal:IsHidden()	return false end
function modifier_horde_fountain_aura_heal:IsPurgable() return false end

function modifier_horde_fountain_aura_heal:DeclareFunctions()
	local funcs = {
		MODIFIER_PROPERTY_HEALTH_REGEN_PERCENTAGE,
		MODIFIER_PROPERTY_MANA_REGEN_TOTAL_PERCENTAGE,
	}

	return funcs
end

function modifier_horde_fountain_aura_heal:GetTexture()
	return "Rejuvenation_Aura"
end

function modifier_horde_fountain_aura_heal:OnCreated()
	self.parent = self:GetParent()
	local pfx = "particles/generic_gameplay/radiant_fountain_regen.vpcf"
	if self.parent.fountainRegenFx then
		pfx = self.parent.fountainRegenFx
	end
	local healFx = ParticleManager:CreateParticle(pfx, PATTACH_ABSORIGIN_FOLLOW, self.parent)
	ParticleManager:SetParticleControlEnt(healFx, 0, self.parent, PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", self.parent:GetAbsOrigin(), true)
	ParticleManager:SetParticleControlEnt(healFx, 1, self:GetCaster(), PATTACH_ABSORIGIN, "attach_hitloc", self:GetCaster():GetAbsOrigin(), true)
	self:AddParticle(healFx, false, false, -1, false, false)
	if not IsServer() then return end
	if self.parent and not self.parent:IsNull() and self.parent:IsCourier() then
		self.parent:AddNewModifier(self:GetCaster(), nil, "modifier_horde_fountain_aura_courier", {duration = -1})
	end
	self:StartIntervalThink(0.1)
end

function modifier_horde_fountain_aura_heal:OnIntervalThink()
	if self.parent:HasItemInInventory("item_bottle") then
		local bottle = self.parent:FindItemInInventory("item_bottle")

		if bottle then
			if bottle:GetCurrentCharges() < bottle:GetSpecialValueFor("max_charges") then
				bottle:SetCurrentCharges(bottle:GetSpecialValueFor("max_charges"))
			end
		end
	end
end

function modifier_horde_fountain_aura_heal:GetModifierHealthRegenPercentage(params)
	return 5
end

function modifier_horde_fountain_aura_heal:GetModifierTotalPercentageManaRegen(params)
	return 6
end

function modifier_horde_fountain_aura_heal:OnDestroy()
	if not IsServer() then return end
	if self.parent and not self.parent:IsNull() and self.parent:IsCourier() then
		self.parent:RemoveModifierByNameAndCaster("modifier_horde_fountain_aura_courier", self:GetCaster())
	end
end


modifier_horde_fountain_aura_courier = class({})

function modifier_horde_fountain_aura_courier:IsHidden() 		return true end
function modifier_horde_fountain_aura_courier:IsPurgable()   	return false end


function modifier_horde_fountain_aura_courier:CheckState()
	local state = {
		[MODIFIER_STATE_INVULNERABLE] = true,
		[MODIFIER_STATE_ATTACK_IMMUNE] = true
	}
	return state
end