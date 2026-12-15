	
if item_horde_radiance_2 == nil then item_horde_radiance_2 = class({}) end

LinkLuaModifier("modifier_item_horde_radiance_2", 			"items/item_horde_radiance_2.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_horde_radiance_2_debuff", 	"items/item_horde_radiance_2.lua", LUA_MODIFIER_MOTION_NONE)

function item_horde_radiance_2:Precache( context )
	PrecacheResource( "particle", "particles/items2_fx/radiance_owner.vpcf", context )
	PrecacheResource( "particle", "particles/items2_fx/radiance.vpcf", context )
end

function item_horde_radiance_2:GetIntrinsicModifierName()
	return "modifier_item_horde_radiance_2"
end

function item_horde_radiance_2:GetAbilityTextureName()
    if self:GetToggleState() == false then
    	return "item_radiance_2"
    else
    	return "item_radiance_inactive"
    end
end

function item_horde_radiance_2:OnToggle()
	local caster = self:GetCaster()
	local mod = caster:FindModifierByName("modifier_item_horde_radiance_2")
	if mod then
		if mod:GetStackCount() ~= 1 then
			mod:SetStackCount(1)
		else
			mod:SetStackCount(0)
		end
	end
end


if modifier_item_horde_radiance_2 == nil then modifier_item_horde_radiance_2 = class({}) end

function modifier_item_horde_radiance_2:IsHidden() 			return true end
function modifier_item_horde_radiance_2:IsPurgable() 		return false end
function modifier_item_horde_radiance_2:RemoveOnDeath() 	return false end
function modifier_item_horde_radiance_2:GetAttributes() 	return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_item_horde_radiance_2:OnCreated()
	local parent = self:GetParent()
	local hAbility = self:GetAbility()

	self.bonus_damage = hAbility:GetSpecialValueFor("bonus_damage")
	self.aura_radius = hAbility:GetSpecialValueFor("aura_radius")
	self.nEvasion = hAbility:GetSpecialValueFor("evasion")

	self.pfx = "particles/items2_fx/radiance_owner.vpcf"

	if parent.radianceFx ~= nil then
		self.pfx = parent.radianceFx
	end
	
	if IsServer() then
		self.burnFx = ParticleManager:CreateParticle(self.pfx, PATTACH_ABSORIGIN_FOLLOW, parent)
		ParticleManager:SetParticleControlEnt(self.burnFx, 0, parent, PATTACH_POINT_FOLLOW, "attach_hitloc", parent:GetAbsOrigin(), true)
		self:AddParticle(self.burnFx, false, false, -1, false, false)

		if self:GetAbility():GetToggleState() == true then
			self:SetStackCount(1)
		end
	end
end

function modifier_item_horde_radiance_2:DeclareFunctions()
	local hFunctions = {
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_EVASION_CONSTANT
	}

	return hFunctions
end

function modifier_item_horde_radiance_2:GetModifierPreAttack_BonusDamage()
	return self.bonus_damage
end

function modifier_item_horde_radiance_2:GetModifierEvasion_Constant()
	return self.nEvasion
end

function modifier_item_horde_radiance_2:IsAura() 					return true end
function modifier_item_horde_radiance_2:IsAuraActiveOnDeath()		return false end
function modifier_item_horde_radiance_2:GetAuraRadius()				if self:GetStackCount() ~= 1 then return self.aura_radius else return 0 end end
function modifier_item_horde_radiance_2:GetAuraSearchFlags()		return 0 end
function modifier_item_horde_radiance_2:GetAuraSearchTeam()			return DOTA_UNIT_TARGET_TEAM_ENEMY end
function modifier_item_horde_radiance_2:GetAuraSearchType()			return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC end
function modifier_item_horde_radiance_2:GetModifierAura()			return "modifier_item_horde_radiance_2_debuff" end

function modifier_item_horde_radiance_2:GetAuraEntityReject( hEntity )
	if hEntity:HasModifier("modifier_item_horde_radiance_debuff") then return 
		hEntity:RemoveModifierByName("modifier_item_horde_radiance_debuff")
	end
	return false
end



modifier_item_horde_radiance_2_debuff = class({})

function modifier_item_horde_radiance_2_debuff:IsHidden() 		return false end
function modifier_item_horde_radiance_2_debuff:GetAttributes() 	return MODIFIER_ATTRIBUTE_NONE end

function modifier_item_horde_radiance_2_debuff:GetTexture()
	return "item_radiance_2"
end

function modifier_item_horde_radiance_2_debuff:OnCreated()
	local caster = self:GetCaster()
	local parent = self:GetParent()
    self.aura_damage = self:GetAbility():GetSpecialValueFor("aura_damage")
    self.aura_damage_illusions = self:GetAbility():GetSpecialValueFor("aura_damage_illusions")
    self.blind_pct = self:GetAbility():GetSpecialValueFor("blind_pct")
    self:SetHasCustomTransmitterData(true)

    if not IsServer() then return end

    local pfx = "particles/items2_fx/radiance.vpcf"
	if caster.radianceBurnFx ~= nil then
		pfx = caster.radianceBurnFx
	end
	local burnedFx = ParticleManager:CreateParticle(pfx, PATTACH_ABSORIGIN_FOLLOW, parent)
	ParticleManager:SetParticleControlEnt(burnedFx, 0, parent, PATTACH_POINT_FOLLOW, "attach_hitloc", parent:GetAbsOrigin(), true)
	ParticleManager:SetParticleControlEnt(burnedFx, 1, caster, PATTACH_POINT_FOLLOW, "attach_hitloc", caster:GetAbsOrigin(), true)
	self:AddParticle(burnedFx, false, false, -1, false, false)

    self.damageTable = {
    	victim = parent,
		attacker = caster,
		damage_type = DAMAGE_TYPE_MAGICAL,
		ability = self:GetAbility()
    }
    self:StartIntervalThink(1)
end

function modifier_item_horde_radiance_2_debuff:AddCustomTransmitterData( )
    return
    {
        aura_damage = self.aura_damage,
        aura_damage_illusions = self.aura_damage_illusions,
        blind_pct = self.blind_pct
    }
end

function modifier_item_horde_radiance_2_debuff:HandleCustomTransmitterData( data )
    self.aura_damage = data.aura_damage
    self.aura_damage_illusions = data.aura_damage_illusions
    self.blind_pct = data.blind_pct
end

function modifier_item_horde_radiance_2_debuff:OnIntervalThink()
	if not IsServer() then return end
	if self:GetCaster():IsIllusion() then
		self.damageTable.damage = self.aura_damage_illusions
	else
		self.damageTable.damage = self.aura_damage
	end
	ApplyDamage(self.damageTable)
end

function modifier_item_horde_radiance_2_debuff:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MISS_PERCENTAGE,
		MODIFIER_PROPERTY_TOOLTIP
	}
end

function modifier_item_horde_radiance_2_debuff:GetModifierMiss_Percentage()
	return self.blind_pct
end

function modifier_item_horde_radiance_2_debuff:OnTooltip()
	if self:GetCaster():IsIllusion() then
		return self.aura_damage_illusions
	else
		return self.aura_damage
	end
end