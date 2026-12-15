LinkLuaModifier("modifier_horde_shivas_guard_handler", 		"items/item_horde_shivas_guard", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_horde_shivas_guard_debuff", 		"items/item_horde_shivas_guard", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_horde_shivas_guard_blast_slow", 	"items/item_horde_shivas_guard", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------

if item_horde_shivas_guard == nil then item_horde_shivas_guard = class({}) end

--------------------------------------------------------------------------------

function item_horde_shivas_guard:Precache( context )
	PrecacheResource("particle", "particles/items2_fx/shivas_guard_active.vpcf", context)
	PrecacheResource("particle", "particles/items2_fx/shivas_guard_impact.vpcf", context)

	PrecacheResource("particle", "particles/econ/events/newbloom_2015/shivas_guard_active_nian2015.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti7/shivas_guard_active_ti7.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti8/shivas_guard_ti8_active.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti9/shivas_guard_ti9_active.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti10/shivas_guard_ti10_active.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/fall_2022/shivas/shivas_guard_fall2022_active.vpcf", context)

	PrecacheResource("particle", "particles/econ/events/newbloom_2015/shivas_guard_impact_nian2015.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti7/shivas_guard_impact_ti7.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti8/shivas_guard_ti8_impact.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti9/shivas_guard_ti9_impact.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti10/shivas_guard_ti10_impact.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/fall_2022/shivas/shivas_guard_fall2022_impact.vpcf", context)
end

--------------------------------------------------------------------------------

function item_horde_shivas_guard:GetIntrinsicModifierName()
	return "modifier_horde_shivas_guard_handler"
end

--------------------------------------------------------------------------------

function item_horde_shivas_guard:OnSpellStart()
	local caster = self:GetCaster()
	local blast_radius = self:GetSpecialValueFor("blast_radius")
	local blast_speed = self:GetSpecialValueFor("blast_speed")
	local damage = self:GetSpecialValueFor("blast_damage")
	local illusion_mult = self:GetSpecialValueFor("illusion_multiplier_pct") / 100
	local blast_slow_duration = self:GetSpecialValueFor("blast_debuff_duration")
	local blast_resist_duration = self:GetSpecialValueFor("resist_debuff_duration")
	local blast_duration = blast_radius / blast_speed
	local current_loc = caster:GetAbsOrigin()

	local pfx = "particles/items2_fx/shivas_guard_active.vpcf"
	local impact_pfx = "particles/items2_fx/shivas_guard_impact.vpcf"

	if caster.shivasFx ~= nil then
		pfx = caster.shivasFx
		impact_pfx = caster.shivasImpactFx
	end

	local damage_table = {
		attacker = caster,
		victim = nil,
		damage = damage,
		damage_type = DAMAGE_TYPE_MAGICAL,
		ability = self
	}

	local blast_pfx = ParticleManager:CreateParticle(pfx, PATTACH_ABSORIGIN_FOLLOW, caster)
	ParticleManager:SetParticleControl(blast_pfx, 0, caster:GetAbsOrigin())
	ParticleManager:SetParticleControl(blast_pfx, 1, Vector(blast_radius, blast_duration, blast_speed))
	ParticleManager:SetParticleControl(blast_pfx, 2, caster:GetAbsOrigin())
	ParticleManager:DestroyParticle(blast_pfx, false)
	caster:EmitSound("DOTA_Item.ShivasGuard.Activate")

	local targets_hit = {}

	local current_radius = 0
	local tick_interval = 0.25
	Timers:CreateTimer(tick_interval, function()
		AddFOWViewer(caster:GetTeamNumber(), current_loc, 800, 2, false)

		current_radius = current_radius + blast_speed * tick_interval
		current_loc = caster:GetAbsOrigin()

		local enemies = FindUnitsInRadius(caster:GetTeamNumber(), current_loc, nil, current_radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
		for _, enemy in pairs(enemies) do
			if not targets_hit[enemy:entindex()] then
				targets_hit[enemy:entindex()] = true

				damage_table.victim = enemy
				damage_table.damage = enemy:IsIllusion() and (damage * illusion_mult) or damage
				ApplyDamage(damage_table)

				enemy:AddNewModifier(caster, self, "modifier_horde_shivas_guard_blast_slow", {duration = blast_slow_duration * (1 - enemy:GetStatusResistance())})

				local hit_pfx = ParticleManager:CreateParticle(impact_pfx, PATTACH_ABSORIGIN_FOLLOW, enemy)
				ParticleManager:SetParticleControl(hit_pfx, 0, enemy:GetAbsOrigin())
				ParticleManager:SetParticleControl(hit_pfx, 1, caster:GetAbsOrigin())
				ParticleManager:DestroyParticle(hit_pfx, false)
				ParticleManager:ReleaseParticleIndex(hit_pfx)
			end
		end

		if current_radius < blast_radius then
			return tick_interval
		end
	end)
end

--------------------------------------------------------------------------------

if modifier_horde_shivas_guard_handler == nil then modifier_horde_shivas_guard_handler = class({}) end

--------------------------------------------------------------------------------

function modifier_horde_shivas_guard_handler:IsHidden() 		return true end
function modifier_horde_shivas_guard_handler:IsPurgable() 		return false end
function modifier_horde_shivas_guard_handler:RemoveOnDeath() 	return false end
function modifier_horde_shivas_guard_handler:GetAttributes() 	return MODIFIER_ATTRIBUTE_MULTIPLE end

--------------------------------------------------------------------------------

function modifier_horde_shivas_guard_handler:OnCreated()
	if not self:GetAbility() then self:Destroy() return end
	local hAbility = self:GetAbility()

	self.nArmor = hAbility:GetSpecialValueFor("bonus_armor")
	self.nAoe = hAbility:GetSpecialValueFor("bonus_aoe")
	self.nAuraRadius = hAbility:GetSpecialValueFor("aura_radius")
end

--------------------------------------------------------------------------------

function modifier_horde_shivas_guard_handler:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
		MODIFIER_PROPERTY_AOE_BONUS_CONSTANT_STACKING
	}
end

--------------------------------------------------------------------------------

function modifier_horde_shivas_guard_handler:GetModifierPhysicalArmorBonus()
	return self.nArmor
end

--------------------------------------------------------------------------------

function modifier_horde_shivas_guard_handler:GetModifierAoEBonusConstantStacking()
	return self.nAoe
end

--------------------------------------------------------------------------------

function modifier_horde_shivas_guard_handler:IsAura() 					return true end
function modifier_horde_shivas_guard_handler:IsAuraActiveOnDeath()		return false end
function modifier_horde_shivas_guard_handler:GetAuraRadius()			return self.nAuraRadius end
function modifier_horde_shivas_guard_handler:GetAuraSearchFlags()		return DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES end
function modifier_horde_shivas_guard_handler:GetAuraSearchTeam()		return DOTA_UNIT_TARGET_TEAM_ENEMY end
function modifier_horde_shivas_guard_handler:GetAuraSearchType()		return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC end
function modifier_horde_shivas_guard_handler:GetModifierAura()			return "modifier_horde_shivas_guard_debuff" end

--------------------------------------------------------------------------------

function modifier_horde_shivas_guard_handler:GetAuraEntityReject( hEntity )
	if hEntity:HasModifier("modifier_veil_shivas_debuff") then return true end
	return false
end

--------------------------------------------------------------------------------

modifier_horde_shivas_guard_debuff = class({})

--------------------------------------------------------------------------------

function modifier_horde_shivas_guard_debuff:OnCreated()
	if not self:GetAbility() then self:Destroy() return end
	local ability = self:GetAbility()

    self.aura_attack_speed = ability:GetSpecialValueFor("aura_attack_speed")
    self:SetHasCustomTransmitterData(true)
end

--------------------------------------------------------------------------------

function modifier_horde_shivas_guard_debuff:AddCustomTransmitterData( )
    return
    {
        aura_attack_speed = self.aura_attack_speed,
    }
end

--------------------------------------------------------------------------------

function modifier_horde_shivas_guard_debuff:HandleCustomTransmitterData( data )
    self.aura_attack_speed = data.aura_attack_speed
end

--------------------------------------------------------------------------------

function modifier_horde_shivas_guard_debuff:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT
	}
end

--------------------------------------------------------------------------------

function modifier_horde_shivas_guard_debuff:GetModifierAttackSpeedBonus_Constant()
	return self.aura_attack_speed
end

--------------------------------------------------------------------------------

modifier_horde_shivas_guard_blast_slow = class({})

--------------------------------------------------------------------------------

function modifier_horde_shivas_guard_blast_slow:GetTexture()
	return "item_shivas_guard"
end

--------------------------------------------------------------------------------

function modifier_horde_shivas_guard_blast_slow:OnCreated()
	if not self:GetAbility() then self:Destroy() return end
	self.blast_movement_speed = self:GetAbility():GetSpecialValueFor("blast_movement_speed")
end

--------------------------------------------------------------------------------

function modifier_horde_shivas_guard_blast_slow:DeclareFunctions()
	return {MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE}
end

--------------------------------------------------------------------------------

function modifier_horde_shivas_guard_blast_slow:GetModifierMoveSpeedBonus_Percentage()
	return self.blast_movement_speed
end