LinkLuaModifier( "modifier_item_horde_meteor_hammer_2", 		"items/item_horde_meteor_hammer_2.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_item_horde_meteor_hammer_2_stun", 	"items/item_horde_meteor_hammer_2.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_item_horde_meteor_hammer_2_burn", 	"items/item_horde_meteor_hammer_2.lua", LUA_MODIFIER_MOTION_NONE )

if item_horde_meteor_hammer_2 == nil then item_horde_meteor_hammer_2 = class({}) end

function item_horde_meteor_hammer_2:GetIntrinsicModifierName()
	return "modifier_item_horde_meteor_hammer_2" 
end

function item_horde_meteor_hammer_2:GetAbilityTextureName()
	return "item_meteor_hammer_2" 
end

function item_horde_meteor_hammer_2:GetChannelAnimation()
	return ACT_DOTA_GENERIC_CHANNEL_1
end
function item_horde_meteor_hammer_2:GetAOERadius()
	return self:GetSpecialValueFor("impact_radius")
end

function item_horde_meteor_hammer_2:OnSpellStart()
	local caster = self:GetCaster()
	local position = self:GetCursorPosition()
	local impact_radius = self:GetSpecialValueFor("impact_radius")
	local stun_duration = self:GetSpecialValueFor("stun_duration")

	self.casterFx = ParticleManager:CreateParticle("particles/items4_fx/meteor_hammer_2_cast.vpcf", PATTACH_ABSORIGIN_FOLLOW, caster)
	self.aoeFx = ParticleManager:CreateParticle("particles/items4_fx/meteor_hammer_2_aoe.vpcf", PATTACH_WORLDORIGIN, nil)
	ParticleManager:SetParticleControl(self.aoeFx, 0, position)
	ParticleManager:SetParticleControl(self.aoeFx, 1, Vector(impact_radius, impact_radius, impact_radius))
	caster:StartGesture(ACT_DOTA_GENERIC_CHANNEL_1)
	EmitSoundOn("DOTA_Item.MeteorHammer.Channel", caster)
	AddFOWViewer(caster:GetTeam(), position, impact_radius, self:GetChannelTime()+stun_duration, false)
end

function item_horde_meteor_hammer_2:OnChannelFinish(bInterrupted)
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

	local landFx = ParticleManager:CreateParticle("particles/items4_fx/meteor_hammer_2_spell.vpcf", PATTACH_WORLDORIGIN, caster)
	ParticleManager:SetParticleControl(landFx, 0, position + Vector(0,0,1000))
	ParticleManager:SetParticleControl(landFx, 1, position)
	ParticleManager:SetParticleControl(landFx, 2, Vector(land_time, land_time, land_time))
	ParticleManager:ReleaseParticleIndex(landFx)
	EmitSoundOnLocationWithCaster(position, "DOTA_Item.MeteorHammer.Cast", caster)

	Timers:CreateTimer(land_time, function() self:DropMeteor(position) end)
end

function item_horde_meteor_hammer_2:DropMeteor(position)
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
			enemy:AddNewModifier(caster, self, "modifier_item_horde_meteor_hammer_2_stun", {duration = stun_duration * (1 - enemy:GetStatusResistance())})
			enemy:AddNewModifier(caster, self, "modifier_item_horde_meteor_hammer_2_burn", {duration = burn_duration})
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



if modifier_item_horde_meteor_hammer_2 == nil then modifier_item_horde_meteor_hammer_2 = class({}) end

function modifier_item_horde_meteor_hammer_2:IsHidden()		return true end
function modifier_item_horde_meteor_hammer_2:IsPurgable()		return false end
function modifier_item_horde_meteor_hammer_2:RemoveOnDeath()	return false end
function modifier_item_horde_meteor_hammer_2:GetAttributes()	return MODIFIER_ATTRIBUTE_MULTIPLE end


function modifier_item_horde_meteor_hammer_2:OnCreated()
	self.bonus_all_stats = self:GetAbility():GetSpecialValueFor("bonus_all_stats")
	self.bonus_health_regen = self:GetAbility():GetSpecialValueFor("bonus_health_regen")
	self.bonus_mana_regen = self:GetAbility():GetSpecialValueFor("bonus_mana_regen")
end

function modifier_item_horde_meteor_hammer_2:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
		MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
		MODIFIER_PROPERTY_MANA_REGEN_CONSTANT
	}
end

function modifier_item_horde_meteor_hammer_2:GetModifierBonusStats_Agility()
	return self.bonus_all_stats
end

function modifier_item_horde_meteor_hammer_2:GetModifierBonusStats_Strength()
	return self.bonus_all_stats
end

function modifier_item_horde_meteor_hammer_2:GetModifierBonusStats_Intellect()
	return self.bonus_all_stats
end

function modifier_item_horde_meteor_hammer_2:GetModifierConstantHealthRegen()
	return self.bonus_health_regen
end

function modifier_item_horde_meteor_hammer_2:GetModifierConstantManaRegen()
	return self.bonus_mana_regen
end


if modifier_item_horde_meteor_hammer_2_stun == nil then modifier_item_horde_meteor_hammer_2_stun = class({}) end

function modifier_item_horde_meteor_hammer_2_stun:IsHidden()			return false end
function modifier_item_horde_meteor_hammer_2_stun:IsPurgable()		return false end
function modifier_item_horde_meteor_hammer_2_stun:IsPurgeException()	return true end
function modifier_item_horde_meteor_hammer_2_stun:RemoveOnDeath()		return true end
function modifier_item_horde_meteor_hammer_2_stun:GetAttributes()		return MODIFIER_ATTRIBUTE_NONE end

function modifier_item_horde_meteor_hammer_2_stun:CheckState()
	local state = {
		[MODIFIER_STATE_STUNNED] = true
	}
	return state
end

function modifier_item_horde_meteor_hammer_2_stun:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_OVERRIDE_ANIMATION
	}
end

function modifier_item_horde_meteor_hammer_2_stun:GetOverrideAnimation( )
	return ACT_DOTA_DISABLED
end

function modifier_item_horde_meteor_hammer_2_stun:GetEffectName()
	return "particles/generic_gameplay/generic_stunned.vpcf"
end

function modifier_item_horde_meteor_hammer_2_stun:GetEffectAttachType()
	return PATTACH_OVERHEAD_FOLLOW
end


if modifier_item_horde_meteor_hammer_2_burn == nil then modifier_item_horde_meteor_hammer_2_burn = class({}) end

function modifier_item_horde_meteor_hammer_2_burn:IsHidden()			return false end
function modifier_item_horde_meteor_hammer_2_burn:IsPurgable()			return true end
function modifier_item_horde_meteor_hammer_2_burn:RemoveOnDeath()		return true end
function modifier_item_horde_meteor_hammer_2_burn:GetAttributes()		return MODIFIER_ATTRIBUTE_NONE end

function modifier_item_horde_meteor_hammer_2_burn:OnCreated()
	self.burn_dps = self:GetAbility():GetSpecialValueFor("burn_dps_units")
	self.burn_interval = self:GetAbility():GetSpecialValueFor("burn_interval")
	if self:GetParent():IsBuilding() then
		self.burn_dps = self:GetAbility():GetSpecialValueFor("burn_dps_buildings")
	end
	if not IsServer() then return end
	EmitSoundOn("DOTA_Item.MeteorHammer.Damage", self:GetParent())
	self.damageTable = {
		victim = self:GetParent(), 
		attacker = self:GetCaster(),
		damage = self.burn_dps,
		damage_type = self:GetAbility():GetAbilityDamageType(),
		ability = self:GetAbility()
	}
	self:StartIntervalThink(self.burn_interval)
end

function modifier_item_horde_meteor_hammer_2_burn:OnIntervalThink()
	if not IsServer() then return end
	ApplyDamage(self.damageTable)
	SendOverheadEventMessage(nil, OVERHEAD_ALERT_BONUS_SPELL_DAMAGE, self:GetParent(), self.burn_dps, nil)
end

function modifier_item_horde_meteor_hammer_2_burn:OnDestroy()
	if not IsServer() then return end
	StopSoundOn("DOTA_Item.MeteorHammer.Damage", self:GetParent())
end

function modifier_item_horde_meteor_hammer_2_burn:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_TOOLTIP,
		MODIFIER_PROPERTY_TOOLTIP2
	}
end

function modifier_item_horde_meteor_hammer_2_burn:OnTooltip()
	return self.burn_dps
end

function modifier_item_horde_meteor_hammer_2_burn:OnTooltip2()
	return self.burn_interval
end

function modifier_item_horde_meteor_hammer_2_burn:GetEffectName()
	return "particles/items4_fx/meteor_hammer_2_spell_debuff.vpcf"
end

function modifier_item_horde_meteor_hammer_2_burn:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end