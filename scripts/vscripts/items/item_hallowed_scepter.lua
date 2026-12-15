LinkLuaModifier("modifier_item_hallowed_scepter", 			"items/item_hallowed_scepter.lua", LUA_MODIFIER_MOTION_NONE)	
LinkLuaModifier("modifier_item_hallowed_scepter_active", 	"items/item_hallowed_scepter.lua", LUA_MODIFIER_MOTION_NONE)
-----------------------------------------------------------------------------------------------------------

if item_hallowed_scepter == nil then item_hallowed_scepter = class({}) end

-----------------------------------------------------------------------------------------------------------

function item_hallowed_scepter:GetIntrinsicModifierName()
	return "modifier_item_hallowed_scepter"
end

-----------------------------------------------------------------------------------------------------------

function item_hallowed_scepter:IsRefreshable()
	return false
end

-----------------------------------------------------------------------------------------------------------

function item_hallowed_scepter:OnSpellStart()
	local hCaster = self:GetCaster()
	
    EmitSoundOn("arcane_scepter", hCaster)
	EmitSoundOn("DOTA_Item.HallowedScepter.Refresh", hCaster)
    hCaster:AddNewModifier(hCaster, self, "modifier_item_hallowed_scepter_active", {duration = self:GetSpecialValueFor("active_boost_duration")})
	self:RefreshEverything()
end

-----------------------------------------------------------------------------------------------------------

function item_hallowed_scepter:RefreshEverything()
	local hCaster = self:GetCaster()

	for i = 0, DOTA_MAX_ABILITIES - 1 do
		local hAbility = hCaster:GetAbilityByIndex(i)
		if hAbility and hAbility:IsRefreshable() then
			hAbility:EndCooldown()
			hAbility:RefreshCharges()
		end
	end

	for j = 0, DOTA_ITEM_INVENTORY_SIZE - 1 do 
		local hItem = hCaster:GetItemInSlot(j)
		if hItem and (hItem:IsRefreshable()) then
			hItem:EndCooldown()
		end
	end

	local hNeutralItem = hCaster:GetItemInSlot(DOTA_ITEM_NEUTRAL_ACTIVE_SLOT)
	if hNeutralItem and hNeutralItem:IsRefreshable() then
		hNeutralItem:SetFrozenCooldown(false)
		hNeutralItem:EndCooldown()
	end

	local nRefreshFX = ParticleManager:CreateParticle("particles/items2_fx/hallowed_refresh.vpcf", PATTACH_CUSTOMORIGIN, hCaster)
	ParticleManager:SetParticleControlEnt(nRefreshFX, 0, hCaster, PATTACH_POINT_FOLLOW, "attach_hitloc", hCaster:GetAbsOrigin(), true)
	ParticleManager:ReleaseParticleIndex(nRefreshFX)
end

-----------------------------------------------------------------------------------------------------------

if modifier_item_hallowed_scepter == nil then modifier_item_hallowed_scepter = class({}) end

-----------------------------------------------------------------------------------------------------------

function modifier_item_hallowed_scepter:IsHidden()		return true end
function modifier_item_hallowed_scepter:IsPurgable()	return false end
function modifier_item_hallowed_scepter:RemoveOnDeath()	return false end
function modifier_item_hallowed_scepter:GetAttributes()	return MODIFIER_ATTRIBUTE_MULTIPLE end

-----------------------------------------------------------------------------------------------------------

function modifier_item_hallowed_scepter:OnCreated()
	if not self:GetAbility() then self:Destroy() end
	
	local hAbility = self:GetAbility()
	self.nIntellect = hAbility:GetSpecialValueFor("bonus_intelligence")
	self.flManaRegen = hAbility:GetSpecialValueFor("mana_regen")
	self.flSpellAmpPerInt = hAbility:GetSpecialValueFor("spell_amp_per_int")
	self.flSpellAmpIntellect_Bonus = hAbility:GetSpecialValueFor("int_spell_amp_bonus")
	self.nDamage = hAbility:GetSpecialValueFor("bonus_damage")
	
	self.nCurrentIntellect = self:GetParent():GetIntellect(true)
	self.flTotalSpellAmpPerInt = self.flSpellAmpPerInt

	self:StartIntervalThink(1)

	if not IsServer() then return end

	if self:GetParent():GetPrimaryAttribute() == DOTA_ATTRIBUTE_INTELLECT then
		self.flTotalSpellAmpPerInt = self.flSpellAmpPerInt + self.flSpellAmpIntellect_Bonus
	end

	self:SetHasCustomTransmitterData(true)

	for _, mod in pairs(self:GetParent():FindAllModifiersByName(self:GetName())) do
		mod:GetAbility():SetSecondaryCharges(_)
	end  
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_hallowed_scepter:OnDestroy()
	if not IsServer() then return end

	for _, mod in pairs(self:GetParent():FindAllModifiersByName(self:GetName())) do
		mod:GetAbility():SetSecondaryCharges(_)
	end 
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_hallowed_scepter:AddCustomTransmitterData( )
	return{flTotalSpellAmpPerInt = self.flTotalSpellAmpPerInt}
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_hallowed_scepter:HandleCustomTransmitterData(hData)
	self.flTotalSpellAmpPerInt = hData.flTotalSpellAmpPerInt
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_hallowed_scepter:OnIntervalThink()
	self.nCurrentIntellect = self:GetParent():GetIntellect(true)
end

-----------------------------------------------------------------------------------------------------------
 
function modifier_item_hallowed_scepter:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
		MODIFIER_PROPERTY_MANA_REGEN_CONSTANT,
		MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE,
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE
	}
end 

-----------------------------------------------------------------------------------------------------------

function modifier_item_hallowed_scepter:GetModifierPreAttack_BonusDamage()
	return self.nDamage
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_hallowed_scepter:GetModifierBonusStats_Intellect()
	return self.nIntellect
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_hallowed_scepter:GetModifierConstantManaRegen()
	return self.flManaRegen
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_hallowed_scepter:GetModifierSpellAmplify_Percentage()
	if self:GetAbility() and self:GetAbility():GetSecondaryCharges() == 1 then
		return self.nCurrentIntellect * self.flTotalSpellAmpPerInt
	end 
end

-----------------------------------------------------------------------------------------------------------

modifier_item_hallowed_scepter_active = class({})

-----------------------------------------------------------------------------------------------------------

function modifier_item_hallowed_scepter_active:IsPurgeable() 	return false end 

-----------------------------------------------------------------------------------------------------------

function modifier_item_hallowed_scepter_active:OnCreated()
	self.nSpellAmp = self:GetAbility():GetSpecialValueFor("active_boost")
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_hallowed_scepter_active:DeclareFunctions()
	return {MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE}
end 

-----------------------------------------------------------------------------------------------------------

function modifier_item_hallowed_scepter_active:GetModifierSpellAmplify_Percentage()
	return self.nSpellAmp
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_hallowed_scepter_active:GetTexture()
    return "item_arcane_scepter"
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_hallowed_scepter_active:GetEffectName()
	return "particles/items4_fx/arcane_scepter.vpcf" 
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_hallowed_scepter_active:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW 
end