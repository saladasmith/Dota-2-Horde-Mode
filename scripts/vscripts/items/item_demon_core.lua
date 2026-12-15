	
if item_demon_core == nil then item_demon_core = class({}) end

LinkLuaModifier("modifier_item_demon_core", 			"items/item_demon_core.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_demon_core_debuff", 		"items/item_demon_core.lua", LUA_MODIFIER_MOTION_NONE)

function item_demon_core:Precache( context )
	PrecacheResource( "particle", "particles/items2_fx/radiance_owner.vpcf", context )
	PrecacheResource( "particle", "particles/items2_fx/radiance.vpcf", context )
end

function item_demon_core:GetIntrinsicModifierName()
	return "modifier_item_demon_core"
end

function item_demon_core:GetAbilityTextureName()
    if self:GetToggleState() == false then
    	return "demon_core"
    else
    	return "demon_core"
    end
end

function item_demon_core:OnToggle()
	local caster = self:GetCaster()
	local mod = caster:FindModifierByName("modifier_item_demon_core")
	if mod then
		if mod:GetStackCount() ~= 1 then
			mod:SetStackCount(1)
		else
			mod:SetStackCount(0)
		end
	end
end


if modifier_item_demon_core == nil then modifier_item_demon_core = class({}) end

function modifier_item_demon_core:IsHidden() 			return true end
function modifier_item_demon_core:IsPurgable() 		return false end
function modifier_item_demon_core:RemoveOnDeath() 	return false end
function modifier_item_demon_core:GetAttributes() 	return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_item_demon_core:OnCreated()
	if not self:GetAbility() then self:Destroy() return end
	self.ability = self:GetAbility()
	local parent = self:GetParent()
	self.bonus_damage = self.ability:GetSpecialValueFor("bonus_damage")
	self.aura_radius = self.ability:GetSpecialValueFor("aura_radius")
	self.pfx = "particles/items2_fx/radiance_owner.vpcf"
	if parent.radianceFx ~= nil then
		pfx = parent.radianceFx
	end
	if not IsServer() then return end
	self.burnFx = ParticleManager:CreateParticle(self.pfx, PATTACH_ABSORIGIN_FOLLOW, parent)
	ParticleManager:SetParticleControlEnt(self.burnFx, 0, parent, PATTACH_POINT_FOLLOW, "attach_hitloc", parent:GetAbsOrigin(), true)
	self:AddParticle(self.burnFx, false, false, -1, false, false)
	if self.ability:GetToggleState() == true then
		self:SetStackCount(1)
	end
end

function modifier_item_demon_core:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE
	}
end

function modifier_item_demon_core:GetModifierPreAttack_BonusDamage()
	return self.bonus_damage
end

function modifier_item_demon_core:IsAura() 						return true end
function modifier_item_demon_core:IsAuraActiveOnDeath()			return false end
function modifier_item_demon_core:GetAuraRadius()				if self:GetStackCount() ~= 1 then return self.aura_radius else return 0 end end
function modifier_item_demon_core:GetAuraSearchFlags()			return DOTA_UNIT_TARGET_FLAG_NOT_ANCIENTS end
function modifier_item_demon_core:GetAuraSearchTeam()			return DOTA_UNIT_TARGET_TEAM_ENEMY end
function modifier_item_demon_core:GetAuraSearchType()			return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC end
function modifier_item_demon_core:GetModifierAura()				return "modifier_item_demon_core_debuff" end



modifier_item_demon_core_debuff = class({})

function modifier_item_demon_core_debuff:IsHidden() 		return false end
function modifier_item_demon_core_debuff:GetAttributes() 	return MODIFIER_ATTRIBUTE_NONE end

function modifier_item_demon_core_debuff:GetTexture()
	return "item_demon_core"
end

function modifier_item_demon_core_debuff:OnCreated()
	if not self:GetAbility() then self:Destroy() return end
	local caster = self:GetCaster()
	local parent = self:GetParent()
	self.ability = self:GetAbility()
    self.aura_damage = self.ability:GetSpecialValueFor("aura_damage")
    self.aura_damage_illusions = self.ability:GetSpecialValueFor("aura_damage_illusions")
    self.blind_pct = self.ability:GetSpecialValueFor("blind_pct")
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
		ability = self.ability
    }
    self:StartIntervalThink(1)
end

function modifier_item_demon_core_debuff:AddCustomTransmitterData( )
    return
    {
        aura_damage = self.aura_damage,
        aura_damage_illusions = self.aura_damage_illusions,
        blind_pct = self.blind_pct
    }
end

function modifier_item_demon_core_debuff:HandleCustomTransmitterData( data )
    self.aura_damage = data.aura_damage
    self.aura_damage_illusions = data.aura_damage_illusions
    self.blind_pct = data.blind_pct
end

function modifier_item_demon_core_debuff:OnIntervalThink()
	if not IsServer() then return end
	if self:GetCaster():IsIllusion() then
		self.damageTable.damage = self.aura_damage_illusions
	else
		self.damageTable.damage = self.aura_damage
	end
	ApplyDamage(self.damageTable)
end

function modifier_item_demon_core_debuff:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MISS_PERCENTAGE,
		MODIFIER_PROPERTY_TOOLTIP
	}
end

function modifier_item_demon_core_debuff:GetModifierMiss_Percentage()
	return self.blind_pct
end

function modifier_item_demon_core_debuff:OnTooltip()
	if self:GetCaster():IsIllusion() then
		return self.aura_damage_illusions
	else
		return self.aura_damage
	end
end