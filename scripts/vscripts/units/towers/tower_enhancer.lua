tower_enhancer = class({})
modifier_tower_enhancer = class({})
function tower_enhancer:GetIntrinsicModifierName() return "modifier_tower_enhancer" end
function modifier_tower_enhancer:IsHidden() if self:GetAbility() then return self:GetAbility():GetLevel() < 1 end end
function modifier_tower_enhancer:IsPurgable() return false end
function modifier_tower_enhancer:RemoveOnDeath() return false end
function modifier_tower_enhancer:GetAttributes() return MODIFIER_ATTRIBUTE_NONE end
local function calc(self)
    local lvl = self:GetAbility():GetLevel()
    self.armor = self:GetAbility():GetSpecialValueFor("bonus_armor") * lvl
    self.hp = self:GetAbility():GetSpecialValueFor("bonus_health") * lvl
    self.hp_regen = self:GetAbility():GetSpecialValueFor("bonus_health_regen_pct") * lvl
    self.damage = self:GetAbility():GetSpecialValueFor("bonus_damage") * lvl
    self.attack_speed = self:GetAbility():GetSpecialValueFor("bonus_attack_speed") * lvl
end
function modifier_tower_enhancer:OnCreated() if not IsServer() then return end calc(self) self:SetHasCustomTransmitterData(true) end
function modifier_tower_enhancer:OnRefresh() if not IsServer() then return end calc(self) self:SetHasCustomTransmitterData(true) end
function modifier_tower_enhancer:AddCustomTransmitterData() return {armor=self.armor,hp=self.hp,hp_regen=self.hp_regen,damage=self.damage,attack_speed=self.attack_speed} end
function modifier_tower_enhancer:HandleCustomTransmitterData(d) self.armor=d.armor self.hp=d.hp self.hp_regen=d.hp_regen self.damage=d.damage self.attack_speed=d.attack_speed end
function modifier_tower_enhancer:DeclareFunctions() return {MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,MODIFIER_PROPERTY_EXTRA_HEALTH_BONUS,MODIFIER_PROPERTY_HEALTH_REGEN_PERCENTAGE,MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT} end
function modifier_tower_enhancer:GetModifierPhysicalArmorBonus() return self.armor end
function modifier_tower_enhancer:GetModifierExtraHealthBonus() return self.hp end
function modifier_tower_enhancer:GetModifierHealthRegenPercentage() return self.hp_regen end
function modifier_tower_enhancer:GetModifierPreAttack_BonusDamage() return self.damage end
function modifier_tower_enhancer:GetModifierAttackSpeedBonus_Constant() return self.attack_speed end
function modifier_tower_enhancer:GetTexture() return "tower_enhance" end
