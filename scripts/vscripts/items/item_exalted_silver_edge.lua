LinkLuaModifier("modifier_item_exalted_silver_edge_passive", 			"items/item_exalted_silver_edge.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_exalted_silver_edge_invis", 				"items/item_exalted_silver_edge.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_exalted_silver_edge_invis_break_debuff", "items/item_exalted_silver_edge.lua", LUA_MODIFIER_MOTION_NONE)
-----------------------------------------------------------------------------------------------------------

item_exalted_silver_edge = item_exalted_silver_edge or class({})

-----------------------------------------------------------------------------------------------------------

function item_exalted_silver_edge:GetIntrinsicModifierName()
	return "modifier_item_exalted_silver_edge_passive"
end

-----------------------------------------------------------------------------------------------------------

function item_exalted_silver_edge:OnSpellStart()
	local caster    =   self:GetCaster()
	local duration  =   self:GetSpecialValueFor("windwalk_duration")
	local fade_time =   self:GetSpecialValueFor("windwalk_fade_time")

	EmitSoundOn("DOTA_Item.InvisibilitySword.Activate", caster)

	caster:AddNewModifier(caster, self, "modifier_item_exalted_silver_edge_invis", {duration = duration})
	Timers:CreateTimer(fade_time, function()
		local particle_invis_start_fx = ParticleManager:CreateParticle("particles/generic_hero_status/status_invisibility_start.vpcf", PATTACH_ABSORIGIN, caster)
		ParticleManager:SetParticleControl(particle_invis_start_fx, 0, caster:GetAbsOrigin())
		ParticleManager:ReleaseParticleIndex(particle_invis_start_fx)
	end)
end

-----------------------------------------------------------------------------------------------------------

modifier_item_exalted_silver_edge_invis = modifier_item_exalted_silver_edge_invis or class({})

function modifier_item_exalted_silver_edge_invis:IsDebuff() 	return false end
function modifier_item_exalted_silver_edge_invis:IsHidden() 	return false end
function modifier_item_exalted_silver_edge_invis:IsPurgable() 	return false end
-----------------------------------------------------------------------------------------------------------

function modifier_item_exalted_silver_edge_invis:OnCreated()
	local hAbility = self:GetAbility()

	self.flFadeTime = hAbility:GetSpecialValueFor("windwalk_fade_time")
	self.nMoveSpeed = hAbility:GetSpecialValueFor("windwalk_movement_speed")
	self.nDamage = hAbility:GetSpecialValueFor("windwalk_bonus_damage")
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_exalted_silver_edge_invis:CheckState()
	return {
		[MODIFIER_STATE_NO_UNIT_COLLISION] = true,
		[MODIFIER_STATE_INVISIBLE] = true,
		[MODIFIER_STATE_CANNOT_MISS] = true
	}
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_exalted_silver_edge_invis:GetPriority()
	return MODIFIER_PRIORITY_NORMAL
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_exalted_silver_edge_invis:DeclareFunctions() 
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE_POST_CRIT,
		MODIFIER_PROPERTY_INVISIBILITY_LEVEL,
		MODIFIER_EVENT_ON_ATTACK_LANDED,
		MODIFIER_EVENT_ON_ABILITY_EXECUTED,
	}
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_exalted_silver_edge_invis:GetModifierMoveSpeedBonus_Percentage()
	return self.nMoveSpeed 
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_exalted_silver_edge_invis:GetModifierPreAttack_BonusDamagePostCrit()
	return self.nDamage 
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_exalted_silver_edge_invis:GetModifierInvisibilityLevel()
	return 1
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_exalted_silver_edge_invis:OnAttackLanded(params)
	if IsServer() then
		local hAttacker = params.attacker
		local hTarget = params.target
		local hAbility = self:GetAbility()

		if hAttacker ~= self:GetParent() then return end

		if not hTarget:IsBuilding() then
			local flDuration = hAbility:GetSpecialValueFor("backstab_duration")

			hTarget:AddNewModifier(hAttacker, hAbility, "modifier_item_exalted_silver_edge_invis_break_debuff", {duration = flDuration * (1 - hTarget:GetStatusResistance())})

			EmitSoundOn("DOTA_Item.SilverEdge.Target", hTarget)
		end

		self:Destroy()
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_exalted_silver_edge_invis:OnAbilityExecuted( keys )
	if IsServer() then
		local parent =	self:GetParent()
		if keys.unit == parent and self:GetElapsedTime() > self.flFadeTime then
			self:Destroy()
		end
	end
end

----------------------------------------------------------------------------------------------

modifier_item_exalted_silver_edge_passive = modifier_item_exalted_silver_edge_passive or class({})

function modifier_item_exalted_silver_edge_passive:IsHidden()		return true end
function modifier_item_exalted_silver_edge_passive:IsPurgable()		return false end
function modifier_item_exalted_silver_edge_passive:RemoveOnDeath() 	return false end
function modifier_item_exalted_silver_edge_passive:GetAttributes() 	return MODIFIER_ATTRIBUTE_MULTIPLE end
-----------------------------------------------------------------------------------------------------------

function modifier_item_exalted_silver_edge_passive:OnCreated()
	local hAbility = self:GetAbility()
	self.nBonusDamage = hAbility:GetSpecialValueFor("bonus_damage")
	self.nBonusAttackSpeed = hAbility:GetSpecialValueFor("bonus_attack_speed")
	self.nBackstabChance = hAbility:GetSpecialValueFor("passive_backstab_chance")
	self.nBackstabDamage = hAbility:GetSpecialValueFor("passive_backstab_damage")

    if IsServer() then
		self:SetStackCount(2)
		
		for _, mod in pairs(self:GetParent():FindAllModifiersByName(self:GetName())) do
			mod:GetAbility():SetSecondaryCharges(_)
		end
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_exalted_silver_edge_passive:OnDestroy()
	if not IsServer() then return end

	for _, mod in pairs(self:GetParent():FindAllModifiersByName(self:GetName())) do
		mod:GetAbility():SetSecondaryCharges(_)
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_exalted_silver_edge_passive:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_PROCATTACK_BONUS_DAMAGE_PHYSICAL,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_EVENT_ON_ATTACK,
		MODIFIER_EVENT_ON_ATTACK_LANDED
	}
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_exalted_silver_edge_passive:GetModifierPreAttack_BonusDamage()
	return self.nBonusDamage
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_exalted_silver_edge_passive:GetModifierAttackSpeedBonus_Constant()
	return self.nBonusAttackSpeed
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_exalted_silver_edge_passive:OnAttackLanded(params)
	if IsServer() then
		local hTarget = params.target
		local hAttacker = params.attacker
		local nRecord = params.record
		local hAbility = self:GetAbility()

		if hAttacker ~= self:GetParent() then return end

		if hAbility and hAttacker and self:GetAbility():GetSecondaryCharges() == 1 and self.break_proc then
			self.break_proc = false
			if not hAttacker:IsMagicImmune() then
				hTarget:AddNewModifier(self:GetParent(), hAbility, "modifier_item_exalted_silver_edge_invis_break_debuff", {duration = hAbility:GetSpecialValueFor("passive_backstab_duration") * (1 - params.target:GetStatusResistance())})
				hTarget:EmitSound("DOTA_Item.SilverEdge.Target")
			end
		end
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_exalted_silver_edge_passive:GetModifierProcAttack_BonusDamage_Physical()
	if self.break_proc then
		return self.nBackstabDamage
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_exalted_silver_edge_passive:OnAttack(params)
	if not IsServer() then return end
	if self:GetAbility() and params.attacker == self:GetParent() and params.target.IsBuilding and not params.target:IsBuilding() and self:GetAbility():GetSecondaryCharges() == 1 then
		if RollPercentage(self.nBackstabChance) then
			self.break_proc = true
		end
	end
end

----------------------------------------------------------------------------------------------

modifier_item_exalted_silver_edge_invis_break_debuff = modifier_item_exalted_silver_edge_invis_break_debuff or class({})

function modifier_item_exalted_silver_edge_invis_break_debuff:IsDebuff() 	return true end
function modifier_item_exalted_silver_edge_invis_break_debuff:IsHidden() 	return false end
function modifier_item_exalted_silver_edge_invis_break_debuff:IsPurgable() 	return false end
-----------------------------------------------------------------------------------------------------------

function modifier_item_exalted_silver_edge_invis_break_debuff:OnCreated()
	if IsServer() then
		local nBreakFX = ParticleManager:CreateParticle("particles/generic_gameplay/generic_break.vpcf", PATTACH_OVERHEAD_FOLLOW, self:GetParent())
		self:AddParticle(nBreakFX, false, false, -1, false, true)
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_exalted_silver_edge_invis_break_debuff:ShouldUseOverheadOffset()
	return true
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_exalted_silver_edge_invis_break_debuff:CheckState()
	return {
		[MODIFIER_STATE_PASSIVES_DISABLED] = true
	}
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_exalted_silver_edge_invis_break_debuff:GetEffectName()
	return "particles/items3_fx/silver_edge.vpcf"
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_exalted_silver_edge_invis_break_debuff:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end