if item_horde_aeon_disk == nil then item_horde_aeon_disk = class({}) end
LinkLuaModifier( "modifier_item_horde_aeon_disk", 		"items/item_horde_aeon_disk.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_item_horde_aeon_disk_buff", 	"items/item_horde_aeon_disk.lua", LUA_MODIFIER_MOTION_NONE )
-----------------------------------------------------------------------------------------------------------

function item_horde_aeon_disk:GetIntrinsicModifierName()
	return "modifier_item_horde_aeon_disk" 
end

-----------------------------------------------------------------------------------------------------------

if modifier_item_horde_aeon_disk == nil then modifier_item_horde_aeon_disk = class({}) end

function modifier_item_horde_aeon_disk:IsHidden()		return true end
function modifier_item_horde_aeon_disk:IsPurgable()		return false end
function modifier_item_horde_aeon_disk:RemoveOnDeath()	return false end
function modifier_item_horde_aeon_disk:GetAttributes()	return MODIFIER_ATTRIBUTE_MULTIPLE end
-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_aeon_disk:OnCreated()
	local hAbility = self:GetAbility()
	self.nBonusHealth = hAbility:GetSpecialValueFor("bonus_health")
	self.nBonusMana = hAbility:GetSpecialValueFor("bonus_mana")
	self.nHealthPercent = hAbility:GetSpecialValueFor("health_threshold_pct")
	self.flDuration = hAbility:GetSpecialValueFor("buff_duration")
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_aeon_disk:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_HEALTH_BONUS,
		MODIFIER_PROPERTY_MANA_BONUS,
		MODIFIER_EVENT_ON_TAKEDAMAGE
	}
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_aeon_disk:GetModifierHealthBonus()
	return self.nBonusHealth
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_aeon_disk:GetModifierManaBonus()
	return self.nBonusMana
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_aeon_disk:OnTakeDamage(params)
	if IsServer() then
		local flDamage = params.damage
		local hAttacker = params.attacker
		local hTarget = params.unit
		local hAbility = self:GetAbility()

		if not hTarget or hTarget ~= self:GetParent() or hTarget:IsIllusion() or not hAbility or not hAttacker then
			return 0
		end

		if hTarget:FindAllModifiersByName(self:GetName())[1] ~= self or not hAbility:IsCooldownReady() then
			return 0
		end

		if bit.band(params.damage_flags, DOTA_DAMAGE_FLAG_HPLOSS) == DOTA_DAMAGE_FLAG_HPLOSS or hTarget == hAttacker then
			return 0
		end

		if hTarget:GetHealthPercent() >= self.nHealthPercent then
			return 0
		end

		if (hTarget:GetHealth() + flDamage) / hTarget:GetMaxHealth() * 100 >= self.nHealthPercent then
			hTarget:SetHealth(hTarget:GetMaxHealth() * self.nHealthPercent / 100)
		end


		hTarget:Purge(false, true, false, true, true)
		hTarget:AddNewModifier(hTarget, hAbility, "modifier_item_horde_aeon_disk_buff", {duration = self.flDuration})
		EmitSoundOn("DOTA_Item.ComboBreaker", hTarget)

		hAbility:UseResources(false, false, false, true)
	end

	return 0
end

-----------------------------------------------------------------------------------------------------------

if modifier_item_horde_aeon_disk_buff == nil then modifier_item_horde_aeon_disk_buff = class({}) end

function modifier_item_horde_aeon_disk_buff:IsPurgable()	return true end
function modifier_item_horde_aeon_disk_buff:GetAttributes()	return MODIFIER_ATTRIBUTE_NONE end
-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_aeon_disk_buff:OnCreated(kv)
	local hParent = self:GetParent()
	local hAbility = self:GetAbility()
	self.nStatusResistance = hAbility:GetSpecialValueFor("status_resistance")
	self.nDamageTaken = hAbility:GetSpecialValueFor("damage_received")
	self.nDamageDealt = hAbility:GetSpecialValueFor("damage_reduction")

	if IsServer() then
		local nComboBreakerFX = ParticleManager:CreateParticle("particles/items4_fx/combo_breaker_buff.vpcf", PATTACH_ABSORIGIN_FOLLOW, hParent)
		ParticleManager:SetParticleControlEnt(nComboBreakerFX, 1, hParent, PATTACH_POINT_FOLLOW, "attach_hitloc", hParent:GetAbsOrigin(), true)
		self:AddParticle(nComboBreakerFX, false, false, -1, false, false)
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_aeon_disk_buff:DeclareFunctions()
	local funcs = {
		MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE,
		MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE,
		MODIFIER_PROPERTY_STATUS_RESISTANCE_STACKING,
	}

	return funcs
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_aeon_disk_buff:GetModifierIncomingDamage_Percentage() 
	return self.nDamageTaken
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_aeon_disk_buff:GetModifierTotalDamageOutgoing_Percentage()
	return self.nDamageDealt
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_aeon_disk_buff:GetModifierStatusResistanceStacking()
	return self.nStatusResistance
end