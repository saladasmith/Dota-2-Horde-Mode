if item_glimmerdark_shield == nil then item_glimmerdark_shield = class({}) end
LinkLuaModifier( "modifier_item_glimmerdark_shield", 			"items/item_glimmerdark_shield.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_item_glimmerdark_shield_buff", 		"items/item_glimmerdark_shield.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_item_glimmerdark_shield_shield",		"items/item_glimmerdark_shield.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_item_glimmerdark_shield_cooldown", 	"items/item_glimmerdark_shield.lua", LUA_MODIFIER_MOTION_NONE )

-----------------------------------------------------------------------------------------------------------

function item_glimmerdark_shield:Precache( context )
    PrecacheResource("particle", "particles/items4_fx/combo_breaker_buff.vpcf", context)
	PrecacheResource("particle", "particles/items/glimmerdark_buff.vpcf", context)
	PrecacheResource("particle", "particles/items/glimmerdark_explosion.vpcf", context)
	PrecacheResource("particle", "particles/items/glimmerdark_attacked.vpcf", context)
end

-----------------------------------------------------------------------------------------------------------

function item_glimmerdark_shield:GetIntrinsicModifierName()
	return "modifier_item_glimmerdark_shield" 
end

-----------------------------------------------------------------------------------------------------------

function item_glimmerdark_shield:CastFilterResultTarget(hTarget)
	local hCaster = self:GetCaster()

	if hTarget == hCaster then
		return UF_FAIL_CUSTOM
	elseif hTarget:IsIllusion() then
		return UF_FAIL_CUSTOM
	else
		return UnitFilter( hTarget, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NOT_CREEP_HERO + DOTA_UNIT_TARGET_FLAG_NOT_ANCIENTS + DOTA_UNIT_TARGET_FLAG_NOT_ILLUSIONS + DOTA_UNIT_TARGET_FLAG_NOT_SUMMONED, hCaster:GetTeamNumber())
	end
end

-----------------------------------------------------------------------------------------------------------

function item_glimmerdark_shield:GetCustomCastErrorTarget(hTarget)
	if hTarget:IsIllusion() then
		return "#dota_hud_error_cant_cast_on_illusion"
	else
		return "#dota_hud_error_cant_cast_on_self"
	end
end

-----------------------------------------------------------------------------------------------------------

function item_glimmerdark_shield:OnSpellStart()
	local hCaster = self:GetCaster()
	local hTarget = self:GetCursorTarget()
	local flDuration = self:GetSpecialValueFor("hecatomb_duration")
	local flComboBreakerDuration = self:GetSpecialValueFor("buff_duration")
	local nSacrificeValue = self:GetSpecialValueFor("hecatomb_sacrifice")
	local nShieldValue = self:GetSpecialValueFor("hecatomb_value") / 100

	local nMaxHealth = hCaster:GetMaxHealth()

	local flDamageValue = nMaxHealth * nSacrificeValue / 100

	local hDamageTable = {
		victim = hCaster,
		attacker = hCaster,
		damage = flDamageValue,
		damage_type = DAMAGE_TYPE_PURE,
		damage_flags = DOTA_DAMAGE_FLAG_NO_DAMAGE_MULTIPLIERS + DOTA_DAMAGE_FLAG_NO_SPELL_LIFESTEAL + DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION + DOTA_DAMAGE_FLAG_HPLOSS,
		ability = self
	}

	ApplyDamage(hDamageTable)

	hTarget:Purge(false, true, false, true, true)
	hTarget:AddNewModifier(hCaster, self, "modifier_item_glimmerdark_shield_buff", {duration = flComboBreakerDuration})
	hTarget:AddNewModifier(hCaster, self, "modifier_item_glimmerdark_shield_shield", {duration = 15, flShieldValue = flDamageValue * nShieldValue})

	EmitSoundOn("DOTA_Item.ComboBreaker", hTarget)
	EmitSoundOn("Item_GlimmerdarkShield.Target", hTarget)
end

-----------------------------------------------------------------------------------------------------------

if modifier_item_glimmerdark_shield == nil then modifier_item_glimmerdark_shield = class({}) end

function modifier_item_glimmerdark_shield:IsHidden()		return true end
function modifier_item_glimmerdark_shield:IsPurgable()		return false end
function modifier_item_glimmerdark_shield:RemoveOnDeath()	return false end
function modifier_item_glimmerdark_shield:GetAttributes()	return MODIFIER_ATTRIBUTE_MULTIPLE end
-----------------------------------------------------------------------------------------------------------

function modifier_item_glimmerdark_shield:OnCreated()
	local hAbility = self:GetAbility()
	self.nBonusArmor = hAbility:GetSpecialValueFor("bonus_armor")
	self.nBonusHealth = hAbility:GetSpecialValueFor("bonus_health")
	self.nBonusMana = hAbility:GetSpecialValueFor("bonus_mana")
	self.nBonusMagicResistance = hAbility:GetSpecialValueFor("bonus_magic_res")
	self.nHealthPercent = hAbility:GetSpecialValueFor("health_threshold_pct")
	self.flDuration = hAbility:GetSpecialValueFor("buff_duration")

	if IsServer() then
		for _, hModifier in pairs(self:GetParent():FindAllModifiersByName(self:GetName())) do
			hModifier:GetAbility():SetSecondaryCharges(_)
		end
	end
end

--------------------------------------------------------------------------------

function modifier_item_glimmerdark_shield:OnDestroy()
	if IsServer() then
		for _, hModifier in pairs(self:GetParent():FindAllModifiersByName(self:GetName())) do
			hModifier:GetAbility():SetSecondaryCharges(_)
		end
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_glimmerdark_shield:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
		MODIFIER_PROPERTY_HEALTH_BONUS,
		MODIFIER_PROPERTY_MANA_BONUS,
		MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS,
		MODIFIER_EVENT_ON_TAKEDAMAGE
	}
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_glimmerdark_shield:GetModifierPhysicalArmorBonus()
	return self.nBonusArmor
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_glimmerdark_shield:GetModifierHealthBonus()
	return self.nBonusHealth
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_glimmerdark_shield:GetModifierManaBonus()
	return self.nBonusMana
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_glimmerdark_shield:GetModifierMagicalResistanceBonus()
	return self.nBonusMagicResistance
end


-----------------------------------------------------------------------------------------------------------

function modifier_item_glimmerdark_shield:OnTakeDamage(params)
	if IsServer() then
		local flDamage = params.damage
		local hAttacker = params.attacker
		local hTarget = params.unit
		local hAbility = self:GetAbility()

		if not hTarget or hTarget ~= self:GetParent() or hTarget:IsIllusion() or not hAbility or not hAttacker then
			return 0
		end

		if hAbility:GetSecondaryCharges() ~= 1 then
			return 0
		end

		if bit.band(params.damage_flags, DOTA_DAMAGE_FLAG_HPLOSS) == DOTA_DAMAGE_FLAG_HPLOSS or hTarget == hAttacker then
			return 0
		end

		if hTarget:HasModifier("modifier_item_glimmerdark_shield_cooldown") or hTarget:GetHealthPercent() >= self.nHealthPercent then
			return 0
		end

		if (hTarget:GetHealth() + flDamage) / hTarget:GetMaxHealth() * 100 >= self.nHealthPercent then
			hTarget:SetHealth(hTarget:GetMaxHealth() * self.nHealthPercent / 100)
		end
		
		hTarget:Purge(false, true, false, true, true)
		hTarget:AddNewModifier(hTarget, hAbility, "modifier_item_glimmerdark_shield_buff", {duration = self.flDuration})
		EmitSoundOn("DOTA_Item.ComboBreaker", hTarget)

		local flCooldown = (hAbility:GetCooldown(hAbility:GetLevel()) * hTarget:GetCooldownReduction())

		hTarget:AddNewModifier(hTarget, hAbility, "modifier_item_glimmerdark_shield_cooldown", {duration = flCooldown})
	end
	
	return 0
end

-----------------------------------------------------------------------------------------------------------

if modifier_item_glimmerdark_shield_buff == nil then modifier_item_glimmerdark_shield_buff = class({}) end

function modifier_item_glimmerdark_shield_buff:IsPurgable()	return true end
function modifier_item_glimmerdark_shield_buff:GetAttributes()	return MODIFIER_ATTRIBUTE_NONE end
-----------------------------------------------------------------------------------------------------------

function modifier_item_glimmerdark_shield_buff:OnCreated(kv)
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

function modifier_item_glimmerdark_shield_buff:DeclareFunctions()
	local funcs = {
		MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE,
		MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE,
		MODIFIER_PROPERTY_STATUS_RESISTANCE_STACKING,
	}

	return funcs
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_glimmerdark_shield_buff:GetModifierIncomingDamage_Percentage() 
	return self.nDamageTaken
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_glimmerdark_shield_buff:GetModifierTotalDamageOutgoing_Percentage()
	return self.nDamageDealt
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_glimmerdark_shield_buff:GetModifierStatusResistanceStacking()
	return self.nStatusResistance
end

-----------------------------------------------------------------------------------------------------------

if modifier_item_glimmerdark_shield_shield == nil then modifier_item_glimmerdark_shield_shield = class({}) end

function modifier_item_glimmerdark_shield_shield:IsPurgable()		return true end
function modifier_item_glimmerdark_shield_shield:GetAttributes()	return MODIFIER_ATTRIBUTE_NONE end
-----------------------------------------------------------------------------------------------------------

function modifier_item_glimmerdark_shield_shield:OnCreated(kv)
	if IsServer() then
		local hParent = self:GetParent()

		self.flShieldValue = kv.flShieldValue

		local nShieldFX = ParticleManager:CreateParticle("particles/items/glimmerdark_buff.vpcf", PATTACH_ABSORIGIN_FOLLOW, hParent)
		ParticleManager:SetParticleControlEnt(nShieldFX, 0, hParent, PATTACH_POINT_FOLLOW, "attach_hitloc", hParent:GetAbsOrigin(), true)
		ParticleManager:SetParticleControlEnt(nShieldFX, 4, hParent, PATTACH_POINT_FOLLOW, "attach_hitloc", hParent:GetAbsOrigin(), true)
		self:AddParticle(nShieldFX, false, false, -1, false, false)
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_glimmerdark_shield_shield:OnDestroy()
	if IsServer() then
		local hParent = self:GetParent()
		EmitSoundOn("Item_GlimmerdarkShield.Destruction", hParent)
		EmitSoundOn("Item_GlimmerdarkShield.Target", hParent)
		ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/items/glimmerdark_explosion.vpcf", PATTACH_ABSORIGIN, hParent))
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_glimmerdark_shield_shield:DeclareFunctions()
	local funcs = {
		MODIFIER_PROPERTY_INCOMING_PHYSICAL_DAMAGE_CONSTANT,
		MODIFIER_PROPERTY_INCOMING_SPELL_DAMAGE_CONSTANT
	}

	return funcs
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_glimmerdark_shield_shield:GetModifierIncomingPhysicalDamageConstant( params )
	if IsServer() then
		local hParent = self:GetParent()
		local flDamage = params.damage

		if hParent:HasModifier("modifier_item_glimmerdark_shield_buff") then
			return 0 
		end

		ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/items/glimmerdark_attacked.vpcf", PATTACH_ABSORIGIN, hParent))
		EmitSoundOn("Item_GlimmerdarkShield.Absorb", hParent)

		if flDamage > self.flShieldValue then
			self:Destroy()
			return self.flShieldValue * -1
		else
			self.flShieldValue = self.flShieldValue - flDamage
			return flDamage * -1
		end
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_glimmerdark_shield_shield:GetModifierIncomingSpellDamageConstant( params )
	if IsServer() then
		local hParent = self:GetParent()
		local flDamage = params.damage

		if hParent:HasModifier("modifier_item_glimmerdark_shield_buff") then
			return 0 
		end

		ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/items/glimmerdark_attacked.vpcf", PATTACH_ABSORIGIN, hParent))
		EmitSoundOn("Item_GlimmerdarkShield.Absorb", hParent)

		if flDamage > self.flShieldValue then
			self:Destroy()
			return self.flShieldValue * -1
		else
			self.flShieldValue = self.flShieldValue - flDamage
			return flDamage * -1
		end
	end
end


------------------------------------------------------------------------------------------------------------------------
modifier_item_glimmerdark_shield_cooldown = class({})

function modifier_item_glimmerdark_shield_cooldown:IsHidden()	 		return false end
function modifier_item_glimmerdark_shield_cooldown:IsPurgable() 		return false end
function modifier_item_glimmerdark_shield_cooldown:IsPurgeException()	return false end
function modifier_item_glimmerdark_shield_cooldown:RemoveOnDeath() 		return false end
function modifier_item_glimmerdark_shield_cooldown:GetAttributes()		return MODIFIER_ATTRIBUTE_NONE end