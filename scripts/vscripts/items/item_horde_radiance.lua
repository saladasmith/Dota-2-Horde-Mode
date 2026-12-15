if item_horde_radiance == nil then item_horde_radiance = class({}) end

--------------------------------------------------------------------------------

LinkLuaModifier("modifier_item_horde_radiance", 		"items/item_horde_radiance", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_horde_radiance_debuff", 	"items/item_horde_radiance", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------

function item_horde_radiance:Precache( context )
	PrecacheResource("particle", "particles/items2_fx/radiance_owner.vpcf", context)
	PrecacheResource("particle", "particles/items2_fx/radiance.vpcf", context)

	PrecacheResource("particle", "particles/econ/events/ti6/radiance_owner_ti6.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti7/radiance_owner_ti7.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti8/radiance_owner_ti8.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti9/radiance_owner_ti9.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti10/radiance_owner_ti10.vpcf", context)
	PrecacheResource("particle", "particles/battlepass/radiance/radiance_owner_nemestice.vpcf", context)
	PrecacheResource("particle", "particles/rewards/fall_2021/radiance_owner_aghanim.vpcf", context)
	PrecacheResource("particle", "particles/rewards/fall_2022/radiance/radiance_owner_lava.vpcf", context)

	PrecacheResource("particle", "particles/econ/events/ti6/radiance_ti6.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti7/radiance_ti7.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti8/radiance_ti8.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti9/radiance_ti9.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti10/radiance_ti10.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/spring_2021/radiance_spring_2021.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/fall_2021/radiance_fall_2021.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/fall_2022/radiance_target_fall2022.vpcf", context)
end

--------------------------------------------------------------------------------

function item_horde_radiance:GetIntrinsicModifierName()
	return "modifier_item_horde_radiance"
end

--------------------------------------------------------------------------------

function item_horde_radiance:GetAbilityTextureName()
    if self:GetToggleState() == false then
    	return "item_radiance"
    else
    	return "item_radiance_inactive"
    end
end

--------------------------------------------------------------------------------

function item_horde_radiance:OnToggle()
	local caster = self:GetCaster()
	local mod = caster:FindModifierByName("modifier_item_horde_radiance")
	if mod then
		if mod:GetStackCount() ~= 1 then
			mod:SetStackCount(1)
		else
			mod:SetStackCount(0)
		end
	end
end

--------------------------------------------------------------------------------

if modifier_item_horde_radiance == nil then modifier_item_horde_radiance = class({}) end

--------------------------------------------------------------------------------

function modifier_item_horde_radiance:IsHidden() 		return true end
function modifier_item_horde_radiance:IsPurgable() 		return false end
function modifier_item_horde_radiance:RemoveOnDeath() 	return false end
function modifier_item_horde_radiance:GetAttributes() 	return MODIFIER_ATTRIBUTE_MULTIPLE end

--------------------------------------------------------------------------------

function modifier_item_horde_radiance:OnCreated()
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
		--ParticleManager:SetParticleControlEnt(self.burnFx, 0, parent, PATTACH_POINT_FOLLOW, "attach_hitloc", parent:GetAbsOrigin(), true)
		--ParticleManager:SetParticleControlEnt(self.burnFx, 1, parent, PATTACH_POINT_FOLLOW, "attach_hitloc", parent:GetAbsOrigin(), true)
		self:AddParticle(self.burnFx, false, false, -1, false, false)

		if hAbility:GetToggleState() == true then
			self:SetStackCount(1)
		end
	end
end

--------------------------------------------------------------------------------

function modifier_item_horde_radiance:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_EVASION_CONSTANT
	}
end

--------------------------------------------------------------------------------

function modifier_item_horde_radiance:GetModifierPreAttack_BonusDamage()
	return self.bonus_damage
end

--------------------------------------------------------------------------------

function modifier_item_horde_radiance:GetModifierEvasion_Constant()
	return self.nEvasion
end

--------------------------------------------------------------------------------

function modifier_item_horde_radiance:IsAura() 					return true end
function modifier_item_horde_radiance:IsAuraActiveOnDeath()		return false end
function modifier_item_horde_radiance:GetAuraRadius()			if self:GetStackCount() ~= 1 then return self.aura_radius else return 0 end end
function modifier_item_horde_radiance:GetAuraSearchFlags()		return 0 end
function modifier_item_horde_radiance:GetAuraSearchTeam()		return DOTA_UNIT_TARGET_TEAM_ENEMY end
function modifier_item_horde_radiance:GetAuraSearchType()		return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC end
function modifier_item_horde_radiance:GetModifierAura()			return "modifier_item_horde_radiance_debuff" end

--------------------------------------------------------------------------------

function modifier_item_horde_radiance:GetAuraEntityReject( hEntity )
	if hEntity:HasModifier("modifier_item_horde_radiance_2_debuff") then return true end
	return false
end

--------------------------------------------------------------------------------

modifier_item_horde_radiance_debuff = class({})

--------------------------------------------------------------------------------

function modifier_item_horde_radiance_debuff:IsHidden() 		return false end
function modifier_item_horde_radiance_debuff:GetAttributes() 	return MODIFIER_ATTRIBUTE_NONE end

--------------------------------------------------------------------------------

function modifier_item_horde_radiance_debuff:GetTexture()
	return "item_radiance"
end

--------------------------------------------------------------------------------

function modifier_item_horde_radiance_debuff:OnCreated()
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

--------------------------------------------------------------------------------

function modifier_item_horde_radiance_debuff:AddCustomTransmitterData( )
    return
    {
        aura_damage = self.aura_damage,
        aura_damage_illusions = self.aura_damage_illusions,
        blind_pct = self.blind_pct
    }
end

--------------------------------------------------------------------------------

function modifier_item_horde_radiance_debuff:HandleCustomTransmitterData( data )
    self.aura_damage = data.aura_damage
    self.aura_damage_illusions = data.aura_damage_illusions
    self.blind_pct = data.blind_pct
end

--------------------------------------------------------------------------------

function modifier_item_horde_radiance_debuff:OnIntervalThink()
	if not IsServer() then return end
	if self:GetParent():IsIllusion() then
		self.damageTable.damage = self.aura_damage_illusions
	else
		self.damageTable.damage = self.aura_damage
	end
	ApplyDamage(self.damageTable)
end

--------------------------------------------------------------------------------

function modifier_item_horde_radiance_debuff:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MISS_PERCENTAGE,
		MODIFIER_PROPERTY_TOOLTIP
	}
end

--------------------------------------------------------------------------------

function modifier_item_horde_radiance_debuff:GetModifierMiss_Percentage()
	return self.blind_pct
end

--------------------------------------------------------------------------------

function modifier_item_horde_radiance_debuff:OnTooltip()
	if self:GetParent():IsIllusion() then
		return self.aura_damage_illusions
	else
		return self.aura_damage
	end
end