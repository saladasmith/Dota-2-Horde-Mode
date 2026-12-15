LinkLuaModifier("modifier_item_horde_meteor_hammer", 		"items/item_horde_meteor_hammer", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_horde_meteor_hammer_stun", 	"items/item_horde_meteor_hammer", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_horde_meteor_hammer_burn", 	"items/item_horde_meteor_hammer", LUA_MODIFIER_MOTION_NONE)

------------------------------------------------------------------------------------------

if item_horde_meteor_hammer == nil then item_horde_meteor_hammer = class({}) end

------------------------------------------------------------------------------------------

function item_horde_meteor_hammer:GetIntrinsicModifierName()
	return "modifier_item_horde_meteor_hammer" 
end

------------------------------------------------------------------------------------------

function item_horde_meteor_hammer:GetChannelAnimation()
	return ACT_DOTA_GENERIC_CHANNEL_1
end

------------------------------------------------------------------------------------------

function item_horde_meteor_hammer:GetAOERadius()
	return self:GetSpecialValueFor("impact_radius")
end

------------------------------------------------------------------------------------------

function item_horde_meteor_hammer:OnSpellStart()
	local caster = self:GetCaster()
	local position = self:GetCursorPosition()
	local impact_radius = self:GetSpecialValueFor("impact_radius")
	local stun_duration = self:GetSpecialValueFor("stun_duration")

	self.casterFx = ParticleManager:CreateParticle("particles/items4_fx/meteor_hammer_cast.vpcf", PATTACH_ABSORIGIN_FOLLOW, caster)
	self.aoeFx = ParticleManager:CreateParticle("particles/items4_fx/meteor_hammer_aoe.vpcf", PATTACH_WORLDORIGIN, nil)
	ParticleManager:SetParticleControl(self.aoeFx, 0, position)
	ParticleManager:SetParticleControl(self.aoeFx, 1, Vector(impact_radius, impact_radius, impact_radius))
	caster:StartGesture(ACT_DOTA_GENERIC_CHANNEL_1)
	EmitSoundOn("DOTA_Item.MeteorHammer.Channel", caster)
	AddFOWViewer(caster:GetTeam(), position, impact_radius, self:GetChannelTime()+stun_duration, false)
end

------------------------------------------------------------------------------------------

function item_horde_meteor_hammer:OnChannelFinish(bInterrupted)
	if not self or self:IsNull() then
		return 0
	end

	local caster = self:GetCaster()
	local position = self:GetCursorPosition()
	local land_time = self:GetSpecialValueFor("land_time")

	StopSoundOn("DOTA_Item.MeteorHammer.Channel", caster)
	caster:FadeGesture(ACT_DOTA_GENERIC_CHANNEL_1)

	ParticleManager:DestroyParticle(self.casterFx, bInterrupted)
	ParticleManager:DestroyParticle(self.aoeFx, bInterrupted)

	if bInterrupted then return end

	local landFx = ParticleManager:CreateParticle("particles/items4_fx/meteor_hammer_spell.vpcf", PATTACH_WORLDORIGIN, caster)
	ParticleManager:SetParticleControl(landFx, 0, position + Vector(0,0,1000))
	ParticleManager:SetParticleControl(landFx, 1, position)
	ParticleManager:SetParticleControl(landFx, 2, Vector(land_time, land_time, land_time))
	ParticleManager:ReleaseParticleIndex(landFx)
	EmitSoundOnLocationWithCaster(position, "DOTA_Item.MeteorHammer.Cast", caster)

	Timers:CreateTimer(land_time, function() self:DropMeteor(position) end)
end

------------------------------------------------------------------------------------------

function item_horde_meteor_hammer:DropMeteor(position)
	if not self or self:IsNull() then
		return 0
	end
	
	local caster = self:GetCaster()
	local burn_duration = self:GetSpecialValueFor("burn_duration")
	local stun_duration = self:GetSpecialValueFor("stun_duration")
	local land_time = self:GetSpecialValueFor("land_time")
	local impact_radius = self:GetSpecialValueFor("impact_radius")
	local impact_damage_buildings = self:GetSpecialValueFor("impact_damage_buildings")
	local impact_damage_units = self:GetSpecialValueFor("impact_damage_units")

	local damageTable = {
		attacker = caster,
		damage_type = self:GetAbilityDamageType(),
		ability = self
	}

	EmitSoundOnLocationWithCaster(position, "DOTA_Item.MeteorHammer.Impact", caster)
	GridNav:DestroyTreesAroundPoint(position, impact_radius, true)

	local enemies = FindUnitsInRadius(caster:GetTeamNumber(), position, nil, impact_radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_BUILDING, 0, FIND_ANY_ORDER, false)
	if #enemies > 0 then
		for _, enemy in pairs(enemies) do
			enemy:AddNewModifier(caster, self, "modifier_item_horde_meteor_hammer_stun", {duration = stun_duration * (1 - enemy:GetStatusResistance())})
			enemy:AddNewModifier(caster, self, "modifier_item_horde_meteor_hammer_burn", {duration = burn_duration})
			damageTable.victim = enemy
			if enemy:IsBuilding() then
				damageTable.damage = impact_damage_buildings
			else
				damageTable.damage = impact_damage_units
			end
			ApplyDamage(damageTable)
		end
	end

end

------------------------------------------------------------------------------------------

if modifier_item_horde_meteor_hammer == nil then modifier_item_horde_meteor_hammer = class({}) end

------------------------------------------------------------------------------------------

function modifier_item_horde_meteor_hammer:IsHidden()		return true end
function modifier_item_horde_meteor_hammer:IsPurgable()		return false end
function modifier_item_horde_meteor_hammer:RemoveOnDeath()	return false end
function modifier_item_horde_meteor_hammer:GetAttributes()	return MODIFIER_ATTRIBUTE_MULTIPLE end

------------------------------------------------------------------------------------------

function modifier_item_horde_meteor_hammer:OnCreated()
	local ability = self:GetAbility()

	self.bonus_strength = ability:GetSpecialValueFor("bonus_strength")
	self.bonus_agility = ability:GetSpecialValueFor("bonus_agility")
	self.bonus_intellect = ability:GetSpecialValueFor("bonus_intellect")
	self.spell_amp = ability:GetSpecialValueFor("spell_amp")
	self.mana_regen_multiplier = ability:GetSpecialValueFor("mana_regen_multiplier")
	self.spell_lifesteal_amp = ability:GetSpecialValueFor("spell_lifesteal_amp")

	if IsServer() then
		for _, hModifier in pairs(self:GetParent():FindAllModifiersByName(self:GetName())) do
			hModifier:GetAbility():SetSecondaryCharges(_)
		end
	end
end

------------------------------------------------------------------------------------------------------

function modifier_item_horde_meteor_hammer:OnDestroy()
	if IsServer() then
		for _, mod in pairs(self:GetParent():FindAllModifiersByName(self:GetName())) do
			mod:GetAbility():SetSecondaryCharges(_)
		end
	end
end

------------------------------------------------------------------------------------------

function modifier_item_horde_meteor_hammer:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
		MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE_UNIQUE,
		MODIFIER_PROPERTY_MP_REGEN_AMPLIFY_PERCENTAGE,
		MODIFIER_PROPERTY_SPELL_LIFESTEAL_AMPLIFY_PERCENTAGE
	}
end

------------------------------------------------------------------------------------------

function modifier_item_horde_meteor_hammer:GetModifierBonusStats_Strength()
	return self.bonus_strength
end

------------------------------------------------------------------------------------------

function modifier_item_horde_meteor_hammer:GetModifierBonusStats_Agility()
	return self.bonus_agility
end

------------------------------------------------------------------------------------------

function modifier_item_horde_meteor_hammer:GetModifierBonusStats_Intellect()
	return self.bonus_intellect
end

------------------------------------------------------------------------------------------

function modifier_item_horde_meteor_hammer:GetModifierSpellAmplify_PercentageUnique()
	return self.spell_amp
end

------------------------------------------------------------------------------------------

function modifier_item_horde_meteor_hammer:GetModifierMPRegenAmplify_Percentage()
	return self.mana_regen_multiplier
end

------------------------------------------------------------------------------------------

function modifier_item_horde_meteor_hammer:GetModifierSpellLifestealRegenAmplify_Percentage()
	return self.spell_lifesteal_amp
end

------------------------------------------------------------------------------------------

if modifier_item_horde_meteor_hammer_stun == nil then modifier_item_horde_meteor_hammer_stun = class({}) end

function modifier_item_horde_meteor_hammer_stun:IsPurgable()		return false end
function modifier_item_horde_meteor_hammer_stun:IsPurgeException()	return true end
function modifier_item_horde_meteor_hammer_stun:RemoveOnDeath()		return true end

------------------------------------------------------------------------------------------

function modifier_item_horde_meteor_hammer_stun:CheckState()
	return {[MODIFIER_STATE_STUNNED] = true}
end

------------------------------------------------------------------------------------------

function modifier_item_horde_meteor_hammer_stun:DeclareFunctions()
	return {MODIFIER_PROPERTY_OVERRIDE_ANIMATION}
end

------------------------------------------------------------------------------------------

function modifier_item_horde_meteor_hammer_stun:GetOverrideAnimation( )
	return ACT_DOTA_DISABLED
end

------------------------------------------------------------------------------------------

function modifier_item_horde_meteor_hammer_stun:GetEffectName()
	return "particles/generic_gameplay/generic_stunned.vpcf"
end

------------------------------------------------------------------------------------------

function modifier_item_horde_meteor_hammer_stun:GetEffectAttachType()
	return PATTACH_OVERHEAD_FOLLOW
end

------------------------------------------------------------------------------------------

if modifier_item_horde_meteor_hammer_burn == nil then modifier_item_horde_meteor_hammer_burn = class({}) end

------------------------------------------------------------------------------------------

function modifier_item_horde_meteor_hammer_burn:OnCreated()
	local ability = self:GetAbility()
	local parent = self:GetParent()

	self.burn_dps = ability:GetSpecialValueFor("burn_dps_units")
	self.burn_interval = ability:GetSpecialValueFor("burn_interval")
	self.move_slow = -ability:GetSpecialValueFor("burn_slow")

	if parent:IsBuilding() then
		self.burn_dps = ability:GetSpecialValueFor("burn_dps_buildings")
	end

	if not IsServer() then return end
	EmitSoundOn("DOTA_Item.MeteorHammer.Damage", parent)

	self.damageTable = {
		victim = parent, 
		attacker = self:GetCaster(),
		damage = self.burn_dps,
		damage_type = ability:GetAbilityDamageType(),
		ability = ability
	}

	self:StartIntervalThink(self.burn_interval)
end

------------------------------------------------------------------------------------------

function modifier_item_horde_meteor_hammer_burn:OnIntervalThink()
	if not IsServer() then return end
	ApplyDamage(self.damageTable)
	SendOverheadEventMessage(nil, OVERHEAD_ALERT_BONUS_SPELL_DAMAGE, self:GetParent(), self.burn_dps, nil)
end

------------------------------------------------------------------------------------------

function modifier_item_horde_meteor_hammer_burn:OnDestroy()
	if not IsServer() then return end
	StopSoundOn("DOTA_Item.MeteorHammer.Damage", self:GetParent())
end

------------------------------------------------------------------------------------------

function modifier_item_horde_meteor_hammer_burn:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
		MODIFIER_PROPERTY_TOOLTIP,
		MODIFIER_PROPERTY_TOOLTIP2
	}
end

------------------------------------------------------------------------------------------

function modifier_item_horde_meteor_hammer_burn:GetModifierMoveSpeedBonus_Percentage()
	return self.move_slow
end

------------------------------------------------------------------------------------------

function modifier_item_horde_meteor_hammer_burn:OnTooltip()
	return self.burn_dps
end

------------------------------------------------------------------------------------------

function modifier_item_horde_meteor_hammer_burn:OnTooltip2()
	return self.burn_interval
end

------------------------------------------------------------------------------------------

function modifier_item_horde_meteor_hammer_burn:GetEffectName()
	return "particles/items4_fx/meteor_hammer_spell_debuff.vpcf"
end

------------------------------------------------------------------------------------------

function modifier_item_horde_meteor_hammer_burn:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end