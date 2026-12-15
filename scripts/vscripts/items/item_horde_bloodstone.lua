LinkLuaModifier("modifier_item_horde_bloodstone", 			"items/item_horde_bloodstone", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_horde_bloodstone_active", 	"items/item_horde_bloodstone", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_horde_bloodstone_debuff", 	"items/item_horde_bloodstone", LUA_MODIFIER_MOTION_NONE)
--LinkLuaModifier("modifier_item_horde_bloodstone_drained", 	"items/item_horde_bloodstone", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------------------------------

if item_horde_bloodstone == nil then item_horde_bloodstone = class({}) end

--------------------------------------------------------------------------------

function item_horde_bloodstone:GetIntrinsicModifierName()
	return "modifier_item_horde_bloodstone" 
end

--------------------------------------------------------------------------------

-- Drained functionality removed in 7.41
--[[function item_horde_bloodstone:CastFilterResult()
	if self:GetCaster():HasModifier("modifier_item_horde_bloodstone_drained") then
		return UF_FAIL_CUSTOM
	end
end

--------------------------------------------------------------------------------

function item_horde_bloodstone:GetCustomCastError()
	return "#dota_hud_error_bloodstone_drained"
end]]

--------------------------------------------------------------------------------

function item_horde_bloodstone:GetCastRange(vLocation, hTarget)
	return self:GetSpecialValueFor("aura_radius")
end

--------------------------------------------------------------------------------

function item_horde_bloodstone:OnSpellStart()
	local hCaster = self:GetCaster()
	local flDuration = self:GetSpecialValueFor("buff_duration")
	local flCooldown = (self:GetCooldown(self:GetLevel()) * hCaster:GetCooldownReduction())

	EmitSoundOn("DOTA_Item.Bloodstone.Cast", hCaster)
	hCaster:AddNewModifier(hCaster, self, "modifier_item_horde_bloodstone_active", {duration = flDuration})
end


--------------------------------------------------------------------------------------------------------

if modifier_item_horde_bloodstone == nil then modifier_item_horde_bloodstone = class({}) end

--------------------------------------------------------------------------------

function modifier_item_horde_bloodstone:IsHidden()				return true end
function modifier_item_horde_bloodstone:IsPurgable()			return false end
function modifier_item_horde_bloodstone:IsAura() 				return true end
function modifier_item_horde_bloodstone:IsAuraActiveOnDeath()	return false end
function modifier_item_horde_bloodstone:GetAuraRadius()			return self.nAuraRadius end
function modifier_item_horde_bloodstone:GetAuraSearchFlags()	return DOTA_UNIT_TARGET_FLAG_NONE end
function modifier_item_horde_bloodstone:GetAuraSearchTeam()		return DOTA_UNIT_TARGET_TEAM_ENEMY end
function modifier_item_horde_bloodstone:GetAuraSearchType()		return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC end
function modifier_item_horde_bloodstone:GetModifierAura()		return "modifier_item_horde_bloodstone_debuff" end
function modifier_item_horde_bloodstone:GetAttributes()			return MODIFIER_ATTRIBUTE_MULTIPLE end

-------------------------------------------------------------------------------------------------------------------------

function modifier_item_horde_bloodstone:GetAuraEntityReject( hEntity )
	if hEntity:HasModifier("modifier_item_veil_of_discord_debuff") or hEntity:HasModifier("modifier_item_deathstone_debuff") then 
		hEntity:RemoveModifierByName("modifier_item_horde_bloodstone_debuff")
		return true
	end

	return false
end

--------------------------------------------------------------------------------

function modifier_item_horde_bloodstone:OnCreated()
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()

	self.nHealth = hAbility:GetSpecialValueFor("bonus_health")
	self.nMana = hAbility:GetSpecialValueFor("bonus_mana")
	self.nIntellect = hAbility:GetSpecialValueFor("bonus_intellect")
	self.nHeroLifesteal = hAbility:GetSpecialValueFor("hero_lifesteal")
	self.nCreepLifesteal = hAbility:GetSpecialValueFor("creep_lifesteal")
	self.nActiveMult = hAbility:GetSpecialValueFor("lifesteal_multiplier")
	self.nAuraRadius = hAbility:GetSpecialValueFor("aura_radius")


	if IsServer() then
		for _, hModifier in pairs(hParent:FindAllModifiersByName(self:GetName())) do
			hModifier:GetAbility():SetSecondaryCharges(_)
		end
	end
end

--------------------------------------------------------------------------------

function modifier_item_horde_bloodstone:OnDestroy()
	if IsServer() then
		for _, hModifier in pairs(self:GetParent():FindAllModifiersByName(self:GetName())) do
			hModifier:GetAbility():SetSecondaryCharges(_)
		end
	end
end

--------------------------------------------------------------------------------

function modifier_item_horde_bloodstone:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_HEALTH_BONUS,
		MODIFIER_PROPERTY_MANA_BONUS,
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
		MODIFIER_EVENT_ON_TAKEDAMAGE
	}
end

--------------------------------------------------------------------------------

function modifier_item_horde_bloodstone:GetModifierHealthBonus()
	return self.nHealth
end

--------------------------------------------------------------------------------

function modifier_item_horde_bloodstone:GetModifierManaBonus()
	return self.nMana
end

--------------------------------------------------------------------------------

function modifier_item_horde_bloodstone:GetModifierBonusStats_Intellect()
	return self.nIntellect
end

--------------------------------------------------------------------------------

function modifier_item_horde_bloodstone:OnTakeDamage(params)
	if IsServer() then
		local hAttacker = params.attacker
		local hTarget = params.unit
		local hAbility = params.inflictor
		local flDamage = params.damage
		local nCategory = params.damage_category
		local nFlags = params.damage_flags

		if hAttacker == nil or hAttacker ~= self:GetParent() or hAbility == nil or hTarget == nil or hAttacker == hTarget then
			return 0
		end

		if hAttacker:HasModifier("modifier_item_deathstone") or hTarget:IsBuilding() or hTarget:IsOther() then
			return 0
		end

		if self:GetAbility():GetSecondaryCharges() ~= 1 then
			return 0
		end

		if bit.band(nFlags, DOTA_DAMAGE_FLAG_REFLECTION ) == DOTA_DAMAGE_FLAG_REFLECTION or bit.band(nFlags, DOTA_DAMAGE_FLAG_NO_SPELL_LIFESTEAL ) == DOTA_DAMAGE_FLAG_NO_SPELL_LIFESTEAL then
			return 0
		end

		if nCategory ~= DOTA_DAMAGE_CATEGORY_SPELL then
			return 0
		end

		local bActive = hAttacker:HasModifier("modifier_item_horde_bloodstone_active")
		local nPctUsed = self.nCreepLifesteal

		if hTarget:IsConsideredHero() or hTarget:IsBossCreature() then
			nPctUsed = self.nHeroLifesteal
		end

		if bActive then
			nPctUsed = nPctUsed * self.nActiveMult
		end

		local flHeal = math.max(flDamage, 0) * (nPctUsed / 100)

		hAttacker:HealWithParams(flHeal, hAbility, false, true, self:GetCaster(), true)

		--[[if bActive then
			hAttacker:GiveMana(flHeal)
			ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/items_fx/arcane_boots_recipient.vpcf", PATTACH_ABSORIGIN_FOLLOW, hAttacker))
		else
			hAttacker:GiveMana(flHeal * self.nManaLifestealPct / 100)
			ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/items_fx/arcane_boots_recipient.vpcf", PATTACH_ABSORIGIN_FOLLOW, hAttacker))
		end]]

		ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/items3_fx/octarine_core_lifesteal.vpcf", PATTACH_ABSORIGIN_FOLLOW, hAttacker))
	end
	return 0
end

------------------------------------------------------------------------------------------

if modifier_item_horde_bloodstone_active == nil then modifier_item_horde_bloodstone_active = class({}) end

--------------------------------------------------------------------------------

function modifier_item_horde_bloodstone_active:IsHidden()			return false end
function modifier_item_horde_bloodstone_active:IsPurgable()			return true end
function modifier_item_horde_bloodstone_active:RemoveOnDeath()		return true end
function modifier_item_horde_bloodstone_active:GetAttributes()		return MODIFIER_ATTRIBUTE_NONE end

--------------------------------------------------------------------------------

function modifier_item_horde_bloodstone_active:OnCreated(kv)
	self.nMultiplier = self:GetAbility():GetSpecialValueFor("spell_lifesteal_while_active")
end

--------------------------------------------------------------------------------

function modifier_item_horde_bloodstone_active:DeclareFunctions()
	return {MODIFIER_PROPERTY_TOOLTIP}
end

--------------------------------------------------------------------------------

function modifier_item_horde_bloodstone_active:OnTooltip()
	return self.nMultiplier
end

--------------------------------------------------------------------------------

function modifier_item_horde_bloodstone_active:GetEffectName()
	return "particles/items_fx/bloodstone_heal.vpcf"
end

--------------------------------------------------------------------------------

function modifier_item_horde_bloodstone_active:GetEffectAttachType()
	return PATTACH_OVERHEAD_FOLLOW
end

--------------------------------------------------------------------------------

function modifier_item_horde_bloodstone_active:GetTexture()
	return "item_bloodstone"
end

--------------------------------------------------------------------------------------------------------

--[[modifier_item_horde_bloodstone_drained = modifier_item_horde_bloodstone_drained or class({})

--------------------------------------------------------------------------------

function modifier_item_horde_bloodstone_drained:IsPurgable() 	return false end
function modifier_item_horde_bloodstone_drained:RemoveOnDeath()	return false end]]


-------------------------------------------------------------------------------------------------------------------------

modifier_item_horde_bloodstone_debuff = class({})

-------------------------------------------------------------------------------------------------------------------------

function modifier_item_horde_bloodstone_debuff:OnCreated()
	if not self:GetAbility() then self:Destroy() return end
	local hAbility = self:GetAbility()

    self.nSpellWeakness = hAbility:GetSpecialValueFor("aura_spell_vulnerability")
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_item_horde_bloodstone_debuff:DeclareFunctions()
	return {MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE}
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_item_horde_bloodstone_debuff:GetModifierIncomingDamage_Percentage(event)
	if IsClient() then return self.nSpellWeakness end
	local nDamageCategory = event.damage_category
	local hTarget = event.target
	
	if hTarget ~= self:GetParent() or nDamageCategory ~= DOTA_DAMAGE_CATEGORY_SPELL then return 0 end
	
	return self.nSpellWeakness
end