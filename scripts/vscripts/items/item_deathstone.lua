LinkLuaModifier("modifier_item_deathstone", 			"items/item_deathstone", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_deathstone_active", 		"items/item_deathstone", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_deathstone_debuff", 		"items/item_deathstone", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_deathstone_drained", 	"items/item_deathstone", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------------------------------

if item_deathstone == nil then item_deathstone = class({}) end

--------------------------------------------------------------------------------

function item_deathstone:GetIntrinsicModifierName()
	return "modifier_item_deathstone" 
end

--------------------------------------------------------------------------------

function item_deathstone:CastFilterResultTarget(hTarget)
	local hCaster = self:GetCaster()
	if hTarget == hCaster then
		if hCaster:HasModifier("modifier_item_deathstone_drained") then
			return UF_FAIL_CUSTOM
		else
			return UF_SUCCESS
		end
	else
		return UnitFilter(hTarget, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, hCaster:GetTeamNumber())
	end
end

--------------------------------------------------------------------------------

function item_deathstone:GetAOERadius()
	return self:GetSpecialValueFor("radius")
end

--------------------------------------------------------------------------------

function item_deathstone:OnSpellStart()
	local hCaster = self:GetCaster()
	local hTarget = self:GetCursorTarget()
	local nDamage = self:GetSpecialValueFor("damage")
	local nRadius = self:GetSpecialValueFor("radius")
	local sDagonFX = hCaster.dagonFx or "particles/items_fx/dagon.vpcf"

	if hTarget == hCaster then
		self:SelfCast()
		return
	end

	if hTarget:TriggerSpellAbsorb(self) then
		return nil
	end	

	local hDamageTable = {
		attacker = hCaster,
		victim = nil,
		damage = nDamage,
		damage_type = DAMAGE_TYPE_MAGICAL,
		ability = self,
	}

	EmitSoundOn("DOTA_Item.Dagon.Activate", hCaster)

	local hEnemies = FindUnitsInRadius(hCaster:GetTeamNumber(), hTarget:GetAbsOrigin(), nil, nRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false)
	for _, hEnemy in pairs(hEnemies) do
		hDamageTable.victim = hEnemy
		ApplyDamage(hDamageTable)

		local nEnergyFX = ParticleManager:CreateParticle(sDagonFX, PATTACH_RENDERORIGIN_FOLLOW, hCaster)
		ParticleManager:SetParticleControlEnt(nEnergyFX, 0, hCaster, PATTACH_POINT_FOLLOW, "attach_attack1", hCaster:GetAbsOrigin(), false)
		ParticleManager:SetParticleControlEnt(nEnergyFX, 1, hEnemy, PATTACH_POINT_FOLLOW, "attach_hitloc", hEnemy:GetAbsOrigin(), false)
		ParticleManager:SetParticleControl(nEnergyFX, 2, Vector(nDamage, 0, 0))
		ParticleManager:ReleaseParticleIndex(nEnergyFX)
	end
end

function item_deathstone:SelfCast()
	local hCaster = self:GetCaster()
	local flHealthCost = hCaster:GetHealth() * self:GetSpecialValueFor("hp_cost") / 100

	ApplyDamage({
		victim = hCaster,
		attacker = hCaster,
		damage = flHealthCost,
		damage_type = DAMAGE_TYPE_PURE,
		damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_LIFESTEAL + DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION + DOTA_DAMAGE_FLAG_NO_DAMAGE_MULTIPLIERS + DOTA_DAMAGE_FLAG_HPLOSS,
		ability = self
	})

	EmitSoundOn("DOTA_Item.Bloodstone.Cast", hCaster)
	hCaster:AddNewModifier(hCaster, self, "modifier_item_deathstone_active", {duration = self:GetSpecialValueFor("buff_duration")})
	hCaster:AddNewModifier(hCaster, self, "modifier_item_deathstone_drained", {duration = self:GetSpecialValueFor("active_cd") * hCaster:GetCooldownReduction()})
end


--------------------------------------------------------------------------------------------------------

if modifier_item_deathstone == nil then modifier_item_deathstone = class({}) end

--------------------------------------------------------------------------------

function modifier_item_deathstone:IsHidden()			return true end
function modifier_item_deathstone:IsPurgable()			return false end
function modifier_item_deathstone:GetAttributes()		return MODIFIER_ATTRIBUTE_MULTIPLE end
function modifier_item_deathstone:IsAura() 				return true end
function modifier_item_deathstone:IsAuraActiveOnDeath()	return false end
function modifier_item_deathstone:GetAuraRadius()		return self.nAuraRadius end
function modifier_item_deathstone:GetAuraSearchFlags()	return DOTA_UNIT_TARGET_FLAG_NONE end
function modifier_item_deathstone:GetAuraSearchTeam()	return DOTA_UNIT_TARGET_TEAM_ENEMY end
function modifier_item_deathstone:GetAuraSearchType()	return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC end
function modifier_item_deathstone:GetModifierAura()		return "modifier_item_deathstone_debuff" end
function modifier_item_deathstone:GetAttributes()		return MODIFIER_ATTRIBUTE_MULTIPLE end

--------------------------------------------------------------------------------

function modifier_item_deathstone:OnCreated()
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()

	self.nIntellect = hAbility:GetSpecialValueFor("bonus_int")
	self.nStrength = hAbility:GetSpecialValueFor("bonus_str")
	self.nAgility = hAbility:GetSpecialValueFor("bonus_agi")
	self.nHealth = hAbility:GetSpecialValueFor("bonus_health")
	self.nMana = hAbility:GetSpecialValueFor("bonus_mana")
	self.nHeroLifesteal = hAbility:GetSpecialValueFor("hero_lifesteal")
	self.nCreepLifesteal = hAbility:GetSpecialValueFor("creep_lifesteal")
	self.nManaLifestealPct = hAbility:GetSpecialValueFor("mana_lifesteal")
	self.nActiveMult = hAbility:GetSpecialValueFor("lifesteal_multiplier")
	self.nThreshold = hAbility:GetSpecialValueFor("hp_threshold")
	self.nActiveCD = hAbility:GetSpecialValueFor("active_cd")
	self.nBuffDuration = hAbility:GetSpecialValueFor("buff_duration")
	self.nAuraRadius = hAbility:GetSpecialValueFor("aura_radius")

	if IsServer() then
		for _, hModifier in pairs(hParent:FindAllModifiersByName(self:GetName())) do
			hModifier:GetAbility():SetSecondaryCharges(_)
		end
	end
end

--------------------------------------------------------------------------------

function modifier_item_deathstone:OnDestroy()
	if IsServer() then
		for _, hModifier in pairs(self:GetParent():FindAllModifiersByName(self:GetName())) do
			hModifier:GetAbility():SetSecondaryCharges(_)
		end
	end
end

--------------------------------------------------------------------------------

function modifier_item_deathstone:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
		MODIFIER_PROPERTY_HEALTH_BONUS,
		MODIFIER_PROPERTY_MANA_BONUS,
		MODIFIER_EVENT_ON_TAKEDAMAGE
	}
end

--------------------------------------------------------------------------------

function modifier_item_deathstone:GetModifierBonusStats_Intellect()
	return self.nIntellect
end

--------------------------------------------------------------------------------

function modifier_item_deathstone:GetModifierBonusStats_Strength()
	return self.nStrength
end

--------------------------------------------------------------------------------

function modifier_item_deathstone:GetModifierBonusStats_Agility()
	return self.nAgility
end

--------------------------------------------------------------------------------

function modifier_item_deathstone:GetModifierHealthBonus()
	return self.nHealth
end

--------------------------------------------------------------------------------

function modifier_item_deathstone:GetModifierManaBonus()
	return self.nMana
end

--------------------------------------------------------------------------------

function modifier_item_deathstone:OnTakeDamage(params)
	if IsServer() then
		if params.attacker == self:GetParent() then
			self:HandleSpellLifesteal(params)
		elseif params.unit == self:GetParent() then
			self:HandleHealthThreshold(params)
		end
	end

	return 0
end

--------------------------------------------------------------------------------

function modifier_item_deathstone:HandleHealthThreshold(params)
	local hCaster = self:GetParent()
	local hAbility = self:GetAbility()
	
	if hCaster:GetHealthPercent() > self.nThreshold then return end

	EmitSoundOn("DOTA_Item.Bloodstone.Cast", hCaster)
	hCaster:AddNewModifier(hCaster, hAbility, "modifier_item_deathstone_active", {duration = self.nBuffDuration})
end

--------------------------------------------------------------------------------

function modifier_item_deathstone:HandleSpellLifesteal(params)
	local hAttacker = params.attacker
	local hTarget = params.unit
	local hAbility = params.inflictor
	local flDamage = params.damage
	local nCategory = params.damage_category
	local nFlags = params.damage_flags
	

	if hAttacker == nil or hAttacker ~= self:GetParent() or hAbility == nil or hTarget == nil or hAttacker == hTarget then
		return 0
	end

	if hTarget:IsBuilding() or hTarget:IsOther() then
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

	local bActive = hAttacker:HasModifier("modifier_item_deathstone_active")
	local nPctUsed = self.nCreepLifesteal

	if hTarget:IsConsideredHero() or hTarget:IsBossCreature() then
		nPctUsed = self.nHeroLifesteal
	end

	if bActive then
		nPctUsed = nPctUsed * self.nActiveMult
	end

	local flHeal = math.max(flDamage, 0) * (nPctUsed / 100)

	hAttacker:HealWithParams(flHeal, hAbility, false, true, self:GetCaster(), true)

	if bActive then
		hAttacker:GiveMana(flHeal)
		ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/items_fx/arcane_boots_recipient.vpcf", PATTACH_ABSORIGIN_FOLLOW, hAttacker))
	else
		hAttacker:GiveMana(flHeal * self.nManaLifestealPct / 100)
		ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/items_fx/arcane_boots_recipient.vpcf", PATTACH_ABSORIGIN_FOLLOW, hAttacker))
	end

	ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/items3_fx/octarine_core_lifesteal.vpcf", PATTACH_ABSORIGIN_FOLLOW, hAttacker))
end

------------------------------------------------------------------------------------------

if modifier_item_deathstone_active == nil then modifier_item_deathstone_active = class({}) end

--------------------------------------------------------------------------------

function modifier_item_deathstone_active:IsHidden()				return false end
function modifier_item_deathstone_active:IsPurgable()			return true end
function modifier_item_deathstone_active:RemoveOnDeath()		return true end
function modifier_item_deathstone_active:GetAttributes()		return MODIFIER_ATTRIBUTE_NONE end

--------------------------------------------------------------------------------

function modifier_item_deathstone_active:OnCreated(kv)
	self.nMultiplier = self:GetAbility():GetSpecialValueFor("lifesteal_multiplier")
end

--------------------------------------------------------------------------------

function modifier_item_deathstone_active:DeclareFunctions()
	return {MODIFIER_PROPERTY_TOOLTIP}
end

--------------------------------------------------------------------------------

function modifier_item_deathstone_active:OnTooltip()
	return self.nMultiplier
end

--------------------------------------------------------------------------------

function modifier_item_deathstone_active:GetEffectName()
	return "particles/items_fx/bloodstone_heal.vpcf"
end

--------------------------------------------------------------------------------

function modifier_item_deathstone_active:GetEffectAttachType()
	return PATTACH_OVERHEAD_FOLLOW
end

--------------------------------------------------------------------------------

function modifier_item_deathstone_active:GetTexture()
	return "item_death_stone"
end

-------------------------------------------------------------------------------------------------------------------------

modifier_item_deathstone_debuff = class({})

-------------------------------------------------------------------------------------------------------------------------

function modifier_item_deathstone_debuff:OnCreated()
	if not self:GetAbility() then self:Destroy() return end
	local hAbility = self:GetAbility()

    self.nSpellWeakness = hAbility:GetSpecialValueFor("aura_spell_vulnerability")
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_item_deathstone_debuff:DeclareFunctions()
	return {MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE}
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_item_deathstone_debuff:GetModifierIncomingDamage_Percentage(event)
	if IsClient() then return self.nSpellWeakness end
	local nDamageCategory = event.damage_category
	local hTarget = event.target
	
	if hTarget ~= self:GetParent() or nDamageCategory ~= DOTA_DAMAGE_CATEGORY_SPELL then return 0 end
	
	return self.nSpellWeakness
end

--------------------------------------------------------------------------------------------------------

modifier_item_deathstone_drained = modifier_item_deathstone_drained or class({})

--------------------------------------------------------------------------------

function modifier_item_deathstone_drained:IsPurgable() 		return false end
function modifier_item_deathstone_drained:RemoveOnDeath()	return false end