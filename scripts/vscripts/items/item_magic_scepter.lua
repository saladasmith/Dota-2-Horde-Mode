LinkLuaModifier("modifier_item_magic_scepter", 			"items/item_magic_scepter.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_magic_scepter_active", 	"items/item_magic_scepter.lua", LUA_MODIFIER_MOTION_NONE)
-----------------------------------------------------------------------------------------------------------

if item_magic_scepter == nil then item_magic_scepter = class({}) end

-----------------------------------------------------------------------------------------------------------

function item_magic_scepter:GetIntrinsicModifierName()
	return "modifier_item_magic_scepter"
end

-----------------------------------------------------------------------------------------------------------

function item_magic_scepter:OnSpellStart()
	local hCaster = self:GetCaster()
	
    EmitSoundOn("arcane_scepter", hCaster)
    hCaster:AddNewModifier(hCaster, self, "modifier_item_magic_scepter_active", {duration = self:GetSpecialValueFor("active_boost_duration")})
end 

-----------------------------------------------------------------------------------------------------------

if modifier_item_magic_scepter == nil then modifier_item_magic_scepter = class({}) end

-----------------------------------------------------------------------------------------------------------

function modifier_item_magic_scepter:IsHidden()			return true end
function modifier_item_magic_scepter:IsPurgable()		return false end
function modifier_item_magic_scepter:RemoveOnDeath()	return false end
function modifier_item_magic_scepter:GetAttributes()	return MODIFIER_ATTRIBUTE_MULTIPLE end

-----------------------------------------------------------------------------------------------------------

function modifier_item_magic_scepter:OnCreated()
    if not self:GetAbility() then self:Destroy() end
	
	local hAbility = self:GetAbility()
	self.nIntellect = hAbility:GetSpecialValueFor("bonus_intelligence")
	self.flManaRegen = hAbility:GetSpecialValueFor("mana_regen")
	self.flSpellAmpPerInt = hAbility:GetSpecialValueFor("spell_amp_per_int")
	
	self.nCurrentIntellect = self:GetParent():GetIntellect(true)
	self.flReturnedAmp = self.flSpellAmpPerInt

	self:StartIntervalThink(1)

	if not IsServer() then return end

	for _, mod in pairs(self:GetParent():FindAllModifiersByName(self:GetName())) do
		mod:GetAbility():SetSecondaryCharges(_)
	end 
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_magic_scepter:OnDestroy()
	if not IsServer() then return end

	for _, mod in pairs(self:GetParent():FindAllModifiersByName(self:GetName())) do
		mod:GetAbility():SetSecondaryCharges(_)
	end 
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_magic_scepter:OnIntervalThink()
	self.nCurrentIntellect = self:GetParent():GetIntellect(true)

	if self:GetParent():HasModifier("modifier_item_hallowed_scepter") then
		self.flReturnedAmp = 0
	else
		self.flReturnedAmp = self.flSpellAmpPerInt
	end
end

-----------------------------------------------------------------------------------------------------------
 
function modifier_item_magic_scepter:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
		MODIFIER_PROPERTY_MANA_REGEN_CONSTANT,
		MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE
	}
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_magic_scepter:GetModifierBonusStats_Intellect()
	return self.nIntellect
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_magic_scepter:GetModifierConstantManaRegen()
	return self.flManaRegen
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_magic_scepter:GetModifierSpellAmplify_Percentage()
	if self:GetAbility() and self:GetAbility():GetSecondaryCharges() == 1 then
		return self.nCurrentIntellect * self.flReturnedAmp
	end 
end

-----------------------------------------------------------------------------------------------------------

modifier_item_magic_scepter_active = class({})

-----------------------------------------------------------------------------------------------------------

function modifier_item_magic_scepter_active:IsPurgeable() 	return false end 

-----------------------------------------------------------------------------------------------------------

function modifier_item_magic_scepter_active:OnCreated()
	self.nSpellAmp = self:GetAbility():GetSpecialValueFor("active_boost")
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_magic_scepter_active:DeclareFunctions()
	return {MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE}
end 

-----------------------------------------------------------------------------------------------------------

function modifier_item_magic_scepter_active:GetModifierSpellAmplify_Percentage()
	return self.nSpellAmp
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_magic_scepter_active:GetTexture()
    return "item_magic_scepter"
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_magic_scepter_active:GetEffectName()
	return "particles/items4_fx/arcane_scepter.vpcf"
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_magic_scepter_active:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end