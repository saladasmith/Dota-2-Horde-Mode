	
if item_hallowed_mail == nil then item_hallowed_mail = class({}) end
LinkLuaModifier("modifier_item_hallowed_mail_handler", "items/item_hallowed_mail.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_hallowed_mail_aura", "items/item_hallowed_mail.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_hallowed_mail_debuff", "items/item_hallowed_mail.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_hallowed_mail_effect", "items/item_hallowed_mail.lua", LUA_MODIFIER_MOTION_NONE)

function item_hallowed_mail:Precache( context )
	PrecacheResource( "particle", "particles/items2_fx/radiance_owner.vpcf", context )
	PrecacheResource( "particle", "particles/items2_fx/radiance.vpcf", context )
end

function item_hallowed_mail:GetIntrinsicModifierName()
	return "modifier_item_hallowed_mail_handler"
end

function item_hallowed_mail:OnSpellStart()
	if not IsServer() then return end
	local caster = self:GetCaster()
	local modifier = "modifier_item_hallowed_mail_handler"
	if caster:HasModifier(modifier) then
		caster:FindModifierByName(modifier):SetStackCount(1)
		caster:AddNewModifier(caster, self, "modifier_item_hallowed_mail_effect", {duration = self:GetSpecialValueFor("duration")})
		EmitSoundOn("DOTA_Item.BladeMail.Activate", caster)
		Timers:CreateTimer(self:GetSpecialValueFor("duration"), function()
			if caster:HasModifier(modifier) then caster:FindModifierByName(modifier):SetStackCount(0) end
			EmitSoundOn("DOTA_Item.BladeMail.Deactivate", caster)
		end)
	end
end

----------------------------------------------------------------------------------------------------------------
if modifier_item_hallowed_mail_handler == nil then modifier_item_hallowed_mail_handler = class({}) end

function modifier_item_hallowed_mail_handler:IsHidden() 		return true end
function modifier_item_hallowed_mail_handler:IsPurgable() 		return false end
function modifier_item_hallowed_mail_handler:IsPurgable() 		return false end
function modifier_item_hallowed_mail_handler:RemoveOnDeath()	return true end
function modifier_item_hallowed_mail_handler:GetAttributes() 	return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_item_hallowed_mail_handler:OnCreated()
	if self:GetAbility() then
		self.ability = self:GetAbility()
		self.aura_radius = self:GetAbility():GetSpecialValueFor("aura_radius")
		self.bonus_damage = self.ability:GetSpecialValueFor("bonus_damage")
		self.bonus_armor = self.ability:GetSpecialValueFor("bonus_armor")
		self.nEvasion = self.ability:GetSpecialValueFor("evasion")
		if not IsServer() then return end
		local parent = self:GetParent()
        self:SetStackCount(0)
        self.passive_return = self:GetAbility():GetSpecialValueFor("passive_reflection_pct")
        self.active_return = self:GetAbility():GetSpecialValueFor("active_reflection_pct")
        local pfx = "particles/items2_fx/radiance_owner.vpcf"
		if parent.radianceFx ~= nil then
			pfx = parent.radianceFx
		end
		self.burnFx = ParticleManager:CreateParticle(pfx, PATTACH_ABSORIGIN_FOLLOW, parent)
		--ParticleManager:SetParticleControlEnt(self.burnFx, 0, parent, PATTACH_POINT_FOLLOW, "attach_hitloc", parent:GetAbsOrigin(), true)
		self:AddParticle(self.burnFx, false, false, -1, false, false)
	else
		self:Destroy()
		return
	end
end

function modifier_item_hallowed_mail_handler:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
		MODIFIER_PROPERTY_EVASION_CONSTANT,
		MODIFIER_EVENT_ON_TAKEDAMAGE
	}
end

function modifier_item_hallowed_mail_handler:GetModifierPreAttack_BonusDamage()
	return self.bonus_damage
end

function modifier_item_hallowed_mail_handler:GetModifierPhysicalArmorBonus()
	return self.bonus_armor
end

function modifier_item_hallowed_mail_handler:GetModifierEvasion_Constant()
	return self.nEvasion
end

-------------------------------------------------------------------------------------------

function modifier_item_hallowed_mail_handler:OnTakeDamage(params)
	if IsClient() or params.unit ~= self:GetParent() or self:GetParent():IsIllusion() then return end
	
	local hAttacker = params.atacker
	local hUnit = params.unit

	if hAttacker:GetTeam() == hUnit:GetTeam() or hAttacker:IsBuilding() or hAttacker:IsMagicImmune() or bit.band(params.damage_flags, DOTA_DAMAGE_FLAG_HPLOSS) == DOTA_DAMAGE_FLAG_HPLOSS or bit.band(params.damage_flags, DOTA_DAMAGE_FLAG_REFLECTION) == DOTA_DAMAGE_FLAG_REFLECTION then return end

	local returnTable = {
		attacker = self:GetParent(),
		victim = hAttacker,
		damage = params.original_damage,
		damage_type = params.damage_type,
		damage_flags = DOTA_DAMAGE_FLAG_REFLECTION + DOTA_DAMAGE_FLAG_NO_SPELL_LIFESTEAL + DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION,
		ability = self.ability
	}

    if self:GetStackCount() == 0 then 
    	returnTable.damage = returnTable.damage * self.passive_return / 100
    else
    	returnTable.damage = returnTable.damage * (self.passive_return + self.active_return) / 100
    end

	ApplyDamage(returnTable)
end

-------------------------------------------------------------------------------------------

function modifier_item_hallowed_mail_handler:IsAura() 					return true end
function modifier_item_hallowed_mail_handler:IsAuraActiveOnDeath()		return false end
function modifier_item_hallowed_mail_handler:GetAuraRadius()			return self.aura_radius end
function modifier_item_hallowed_mail_handler:GetAuraSearchFlags()		return DOTA_UNIT_TARGET_FLAG_NONE end
function modifier_item_hallowed_mail_handler:GetAuraSearchTeam()		return DOTA_UNIT_TARGET_TEAM_ENEMY end
function modifier_item_hallowed_mail_handler:GetAuraSearchType()		return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC end
function modifier_item_hallowed_mail_handler:GetModifierAura()			return "modifier_item_hallowed_mail_debuff" end


---------------------------------------------------------------------------------------------------------------------

modifier_item_hallowed_mail_debuff = class({})

function modifier_item_hallowed_mail_debuff:IsHidden() return false end

function modifier_item_hallowed_mail_debuff:GetTexture()
	return "item_hallowed_mail"
end

function modifier_item_hallowed_mail_debuff:OnCreated()
	local caster = self:GetCaster()
	local parent = self:GetParent()
    self.aura_damage = self:GetAbility():GetSpecialValueFor("aura_damage")
    self.aura_damage_pct = self:GetAbility():GetSpecialValueFor("aura_damage_pct")
    self.blind_pct = self:GetAbility():GetSpecialValueFor("blind_pct")
    if not IsServer() then return end
    self.damageTable = {
    	victim = self:GetParent(),
		attacker = self:GetCaster(),
		damage_type = DAMAGE_TYPE_MAGICAL,
		ability = self:GetAbility()
    }

    local pfx = "particles/items2_fx/radiance.vpcf"
	if caster.radianceBurnFx ~= nil then
		pfx = caster.radianceBurnFx
	end
   	local burnedFx = ParticleManager:CreateParticle(pfx, PATTACH_ABSORIGIN_FOLLOW, parent)
	ParticleManager:SetParticleControlEnt(burnedFx, 0, parent, PATTACH_POINT_FOLLOW, "attach_hitloc", parent:GetAbsOrigin(), true)
	ParticleManager:SetParticleControlEnt(burnedFx, 1, caster, PATTACH_POINT_FOLLOW, "attach_hitloc", caster:GetAbsOrigin(), true)
	self:AddParticle(burnedFx, false, false, -1, false, false)
    self:StartIntervalThink(1)
end

function modifier_item_hallowed_mail_debuff:OnRefresh()
    self.aura_damage = self:GetAbility():GetSpecialValueFor("aura_damage")
    self.aura_damage_pct = self:GetAbility():GetSpecialValueFor("aura_damage_pct")
end

function modifier_item_hallowed_mail_debuff:AddCustomTransmitterData( )
    return
    {
        aura_damage = self.aura_damage,
        aura_damage_pct = self.aura_damage_pct,
    }
end

function modifier_item_hallowed_mail_debuff:HandleCustomTransmitterData( data )
    self.aura_damage = data.aura_damage
    self.aura_damage_pct = data.aura_damage_pct
end

function modifier_item_hallowed_mail_debuff:OnIntervalThink()
	if not IsServer() then return end
	local strength = self:GetCaster():GetStrength()
    local totalDamage = self.aura_damage + (self.aura_damage_pct * strength / 100)
    self.damageTable.damage = totalDamage
    ApplyDamage(self.damageTable)
end

function modifier_item_hallowed_mail_debuff:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MISS_PERCENTAGE,
		MODIFIER_PROPERTY_TOOLTIP,
	}
end

function modifier_item_hallowed_mail_debuff:GetModifierMiss_Percentage()
	return self.blind_pct
end

function modifier_item_hallowed_mail_debuff:OnTooltip()
	return (self.aura_damage + (self.aura_damage_pct * self:GetCaster():GetStrength() / 100))
end

--------------------------------------------------------------------------------------------------------


modifier_item_hallowed_mail_effect = class({})

function modifier_item_hallowed_mail_effect:IsHidden() return false end


function modifier_item_hallowed_mail_effect:GetStatusEffectName()
	return "particles/status_fx/status_effect_blademail.vpcf"
end

function modifier_item_hallowed_mail_effect:GetEffectName()
	return "particles/items_fx/blademail.vpcf"
end

function modifier_item_hallowed_mail_effect:StatusEffectPriority()
	return MODIFIER_PRIORITY_ULTRA
end

function modifier_item_hallowed_mail_effect:GetTexture()
	return "item_hallowed_mail"
end