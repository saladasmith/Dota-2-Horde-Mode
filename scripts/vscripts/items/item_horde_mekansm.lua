require("libraries/popups")

--------------------------------------------------------------------------------

LinkLuaModifier("modifier_item_horde_mekansm_aura", 		"items/item_horde_mekansm.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_horde_mekansm_aura_buff", 	"items/item_horde_mekansm.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_horde_mekansm_noheal", 		"items/item_horde_mekansm.lua", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------
	
if item_horde_mekansm == nil then item_horde_mekansm = class({}) end

--------------------------------------------------------------------------------

function item_horde_mekansm:Precache(context)
	PrecacheResource("particle", "particles/items2_fx/mekanism.vpcf", context)
	PrecacheResource("particle", "particles/items2_fx/mekanism_recipient.vpcf", context)

	PrecacheResource("particle", "particles/econ/events/ti6/mekanism_ti6.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti7/mekanism_ti7.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti8/mekanism_ti8.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti9/mekanism_ti9.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti10/mekanism_ti10.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/fall_2022/mekanism/mekanism_fall2022.vpcf", context)

	PrecacheResource("particle", "particles/econ/events/ti6/mekanism_recipient_ti6.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti7/mekanism_recipient_ti7.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti8/mekanism_recipient_ti8.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti9/mekanism_recipient_ti9.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti10/mekanism_recipient_ti10.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/fall_2022/mekanism/mekanism_recipient_fall2022.vpcf", context)
end

--------------------------------------------------------------------------------

function item_horde_mekansm:GetIntrinsicModifierName()
	return "modifier_item_horde_mekansm_aura"
end

--------------------------------------------------------------------------------

function item_horde_mekansm:OnSpellStart()
	local caster = self:GetCaster()
	local heal_amount = self:GetSpecialValueFor("heal_amount")
	local heal_radius = self:GetSpecialValueFor("heal_radius")
	local healPfx = "particles/items2_fx/mekanism.vpcf"
	local healRecipientPfx = "particles/items2_fx/mekanism_recipient.vpcf"

	if caster.mekansmFx ~= nil then
		healPfx = caster.mekansmFx
		healRecipientPfx = caster.mekansmRecipientFx
	end

	ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle(healPfx, PATTACH_ABSORIGIN_FOLLOW, caster))
	EmitSoundOn("DOTA_Item.Mekansm.Activate", caster)

	local allies = FindUnitsInRadius(caster:GetTeamNumber(), caster:GetAbsOrigin(), caster, heal_radius, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_ALL - DOTA_UNIT_TARGET_BUILDING - DOTA_UNIT_TARGET_OTHER, DOTA_UNIT_TARGET_FLAG_INVULNERABLE + DOTA_UNIT_TARGET_FLAG_OUT_OF_WORLD, FIND_ANY_ORDER, false)
	if #allies > 0 then
		for _,ally in pairs(allies) do
			if not ally:HasModifier("modifier_item_horde_mekansm_noheal") and not ally:HasModifier("modifier_item_horde_guardian_greaves_noheal") then
				ally:Heal(heal_amount, caster)
				ally:AddNewModifier(caster, self, "modifier_item_horde_mekansm_noheal", {duration = (self:GetCooldown(self:GetLevel()) * caster:GetCooldownReduction())-1})
				local healFx = ParticleManager:CreateParticle(healRecipientPfx, PATTACH_ABSORIGIN_FOLLOW, ally)
				ParticleManager:SetParticleControlEnt(healFx, 1, ally, PATTACH_ABSORIGIN_FOLLOW, nil, ally:GetAbsOrigin(), true)
				ParticleManager:ReleaseParticleIndex(healFx)
				PopupHealing(ally, heal_amount)
				EmitSoundOn("DOTA_Item.Mekansm.Target", ally)
			end
		end
	end
end

--------------------------------------------------------------------------------

if modifier_item_horde_mekansm_aura == nil then modifier_item_horde_mekansm_aura = class({}) end

--------------------------------------------------------------------------------

function modifier_item_horde_mekansm_aura:IsHidden() 		return true end
function modifier_item_horde_mekansm_aura:IsPurgable() 		return false end
function modifier_item_horde_mekansm_aura:RemoveOnDeath() 	return false end
function modifier_item_horde_mekansm_aura:GetAttributes()	return MODIFIER_ATTRIBUTE_MULTIPLE end

--------------------------------------------------------------------------------

function modifier_item_horde_mekansm_aura:OnCreated()
	if not self:GetAbility() then self:Destroy() return end
	self.ability = self:GetAbility()
	self.aura_radius = self.ability:GetSpecialValueFor("aura_radius")
	self.bonus_armor = self.ability:GetSpecialValueFor("bonus_armor")
end

--------------------------------------------------------------------------------

function modifier_item_horde_mekansm_aura:DeclareFunctions()
	return {MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS}
end

--------------------------------------------------------------------------------

function modifier_item_horde_mekansm_aura:GetModifierPhysicalArmorBonus()
	return self.bonus_armor
end

--------------------------------------------------------------------------------

function modifier_item_horde_mekansm_aura:IsAura() 					return true end
function modifier_item_horde_mekansm_aura:IsAuraActiveOnDeath()		return false end
function modifier_item_horde_mekansm_aura:GetAuraRadius()			return self.aura_radius end
function modifier_item_horde_mekansm_aura:GetAuraSearchFlags()		return DOTA_UNIT_TARGET_FLAG_NONE end
function modifier_item_horde_mekansm_aura:GetAuraSearchTeam()		return DOTA_UNIT_TARGET_TEAM_FRIENDLY end
function modifier_item_horde_mekansm_aura:GetAuraSearchType()		return DOTA_UNIT_TARGET_ALL - DOTA_UNIT_TARGET_BUILDING - DOTA_UNIT_TARGET_OTHER end
function modifier_item_horde_mekansm_aura:GetModifierAura()			return "modifier_item_horde_mekansm_aura_buff" end

------------------------------------------------------------------------------------------------------------------------

modifier_item_horde_mekansm_aura_buff = class({})

--------------------------------------------------------------------------------

function modifier_item_horde_mekansm_aura_buff:IsHidden() 		return false end
function modifier_item_horde_mekansm_aura_buff:IsPurgable() 	return false end
function modifier_item_horde_mekansm_aura_buff:GetAttributes()	return MODIFIER_ATTRIBUTE_NONE end

--------------------------------------------------------------------------------

function modifier_item_horde_mekansm_aura_buff:GetTexture()
	return "item_mekansm"
end

--------------------------------------------------------------------------------

function modifier_item_horde_mekansm_aura_buff:OnCreated()
	if not self:GetAbility() then self:Destroy() return end
	self.ability = self:GetAbility()
    self.aura_health_regen = self.ability:GetSpecialValueFor("aura_health_regen")
    self:SetHasCustomTransmitterData(true)
end

--------------------------------------------------------------------------------

function modifier_item_horde_mekansm_aura_buff:AddCustomTransmitterData( )
    return {aura_health_regen = self.aura_health_regen}
end

--------------------------------------------------------------------------------

function modifier_item_horde_mekansm_aura_buff:HandleCustomTransmitterData( data )
    self.aura_health_regen = data.aura_health_regen
    self.aura_armor = data.aura_armor
end

--------------------------------------------------------------------------------

function modifier_item_horde_mekansm_aura_buff:DeclareFunctions()
	return {MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT}
end

--------------------------------------------------------------------------------

function modifier_item_horde_mekansm_aura_buff:GetModifierConstantHealthRegen()
	return self.aura_health_regen
end

--------------------------------------------------------------------------------

modifier_item_horde_mekansm_noheal = class({})

--------------------------------------------------------------------------------

function modifier_item_horde_mekansm_noheal:IsHidden()	 		return false end
function modifier_item_horde_mekansm_noheal:IsPurgable() 		return false end
function modifier_item_horde_mekansm_noheal:RemoveOnDeath() 	return true end
function modifier_item_horde_mekansm_noheal:GetAttributes()		return MODIFIER_ATTRIBUTE_NONE end