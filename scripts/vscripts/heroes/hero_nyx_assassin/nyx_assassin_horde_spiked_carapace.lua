
LinkLuaModifier( "modifier_nyx_assassin_horde_spiked_carapace", "heroes/hero_nyx_assassin/nyx_assassin_horde_spiked_carapace", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_nyx_assassin_horde_spiked_carapace_stun", "heroes/hero_nyx_assassin/nyx_assassin_horde_spiked_carapace", LUA_MODIFIER_MOTION_NONE )


nyx_assassin_horde_spiked_carapace = class({})

function nyx_assassin_horde_spiked_carapace:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_nyx_assassin/nyx_assassin_spiked_carapace.vpcf", context )
	PrecacheResource("particle", "particles/units/heroes/hero_nyx_assassin/status_effect_nyx_assassin_spiked_carapace.vpcf", context )
	PrecacheResource("particle", "particles/units/heroes/hero_nyx_assassin/nyx_assassin_spiked_carapace_hit.vpcf", context )
end

function nyx_assassin_horde_spiked_carapace:OnSpellStart()
	local caster = self:GetCaster()
	local duration = self:GetSpecialValueFor("reflect_duration")

	caster:AddNewModifier(caster, self, "modifier_nyx_assassin_horde_spiked_carapace", {duration = duration})
	EmitSoundOn("Hero_NyxAssassin.SpikedCarapace", caster)
	
	if caster:GetName() == "npc_dota_hero_nyx_assassin" and RollPseudoRandomPercentage(30, 0, self) then
		EmitSoundOnEntityForPlayer("HordeNyx.CarapaceCast", caster, caster:GetPlayerOwnerID())
	end
	
end


------------------------------------------------------------------------------------------------------------------------------------------------
if modifier_nyx_assassin_horde_spiked_carapace == nil then modifier_nyx_assassin_horde_spiked_carapace = class({}) end


function modifier_nyx_assassin_horde_spiked_carapace:IsHidden()		return false end
function modifier_nyx_assassin_horde_spiked_carapace:IsPurgable()		return false end
function modifier_nyx_assassin_horde_spiked_carapace:RemoveOnDeath()	return true end
function modifier_nyx_assassin_horde_spiked_carapace:GetAttributes()	return MODIFIER_ATTRIBUTE_NONE end


function modifier_nyx_assassin_horde_spiked_carapace:OnCreated(params)
	self.stun_duration = self:GetAbility():GetSpecialValueFor("stun_duration")
	self.damage_reflect_pct = self:GetAbility():GetSpecialValueFor("damage_reflect_pct")

	local parent = self:GetParent()
	local burrow_aoe = self:GetAbility():GetSpecialValueFor("burrow_aoe")

	local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_nyx_assassin/nyx_assassin_spiked_carapace.vpcf", PATTACH_CUSTOMORIGIN_FOLLOW, parent)
	ParticleManager:SetParticleControlEnt(pfx, 0, parent, PATTACH_POINT_FOLLOW, "attach_hitloc", parent:GetAbsOrigin(), true)
	self:AddParticle(pfx, false, false, -1, false, false)

	if not IsServer() then return end
	local burrowDamageTable = {
		attacker = parent,
		damage_type = DAMAGE_TYPE_PURE,
		damage_flags = DOTA_DAMAGE_FLAG_REFLECTION + DOTA_DAMAGE_FLAG_NO_SPELL_LIFESTEAL + DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION,
		ability = self:GetAbility()
	}
	self.damaged_units = {}

	if parent:HasModifier("modifier_nyx_assassin_burrow") then
		local enemies = FindUnitsInRadius( parent:GetTeam(), parent:GetOrigin(), parent, burrow_aoe, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false )
		if #enemies > 0 then
			for _,enemy in pairs(enemies) do
				enemy:AddNewModifier(parent, self, "modifier_nyx_assassin_horde_spiked_carapace_stun", {duration = self.stun_duration * (1 - enemy:GetStatusResistance()) })
				burrowDamageTable.victim = enemy
				burrowDamageTable.damage = enemy:GetAverageTrueAttackDamage(enemy)
				ApplyDamage(burrowDamageTable)
				self.damaged_units[enemy:entindex()] = true
			end
		end
	end

end

function modifier_nyx_assassin_horde_spiked_carapace:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_TAKEDAMAGE,
		MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_PHYSICAL,
		MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_MAGICAL,
		MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_PURE
	}
end

function modifier_nyx_assassin_horde_spiked_carapace:GetAbsoluteNoDamagePure(params)
	if params.attacker and not params.attacker:IsTower() and self.damaged_units[params.attacker:entindex()] ~= true and self:IsValidDamage(params) then
		return 1 
	end
end

function modifier_nyx_assassin_horde_spiked_carapace:GetAbsoluteNoDamagePhysical(params)
	if params.attacker and not params.attacker:IsTower() and self.damaged_units[params.attacker:entindex()] ~= true and self:IsValidDamage(params) then
		return 1 
	end
end

function modifier_nyx_assassin_horde_spiked_carapace:GetAbsoluteNoDamageMagical(params)
	if params.attacker and not params.attacker:IsTower() and self.damaged_units[params.attacker:entindex()] ~= true and self:IsValidDamage(params) then
		return 1 
	end
end

function modifier_nyx_assassin_horde_spiked_carapace:IsValidDamage(params)
	return bit.band(params.damage_flags, DOTA_DAMAGE_FLAG_HPLOSS) ~= DOTA_DAMAGE_FLAG_HPLOSS and params.damage_type ~= DAMAGE_TYPE_HP_REMOVAL
end

function modifier_nyx_assassin_horde_spiked_carapace:OnTakeDamage(params)
	if not IsServer() then return end
	local hAttacker = params.attacker
	local hTarget = params.unit

	if not hTarget or not hAttacker then
		return 0
	end

	if hAttacker:IsBuilding() or hAttacker:IsMagicImmune() or bit.band(params.damage_flags, DOTA_DAMAGE_FLAG_HPLOSS) == DOTA_DAMAGE_FLAG_HPLOSS or params.damage_type == DAMAGE_TYPE_HP_REMOVAL then
		return 0
	end

	if hTarget ~= self:GetParent() then
		return 0
	end

	if self.damaged_units[hAttacker:entindex()] and self.damaged_units[hAttacker:entindex()] == true then
		return 0
	end

	local parent = self:GetParent()

	self.damaged_units[hAttacker:entindex()] = true

	local returnTable = {
		attacker = parent,
		victim = hAttacker,
		damage_type = params.damage_type,
		damage_flags = DOTA_DAMAGE_FLAG_REFLECTION + DOTA_DAMAGE_FLAG_NO_SPELL_LIFESTEAL + DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION,
		ability = self:GetAbility()
    }

	returnTable.damage = params.original_damage * self.damage_reflect_pct / 100

	if hAttacker:IsAlive() then 
		hAttacker:AddNewModifier(parent, self:GetAbility(), "modifier_nyx_assassin_horde_spiked_carapace_stun", {duration = self.stun_duration * (1 - hAttacker:GetStatusResistance())})
		ApplyDamage(returnTable)
	end
end

function modifier_nyx_assassin_horde_spiked_carapace:GetStatusEffectName()
	return "particles/units/heroes/hero_nyx_assassin/status_effect_nyx_assassin_spiked_carapace.vpcf"
end


------------------------------------------------------------------------------------------------------------------------------------------------
if modifier_nyx_assassin_horde_spiked_carapace_stun == nil then modifier_nyx_assassin_horde_spiked_carapace_stun = class({}) end


function modifier_nyx_assassin_horde_spiked_carapace_stun:IsHidden()			return false end
function modifier_nyx_assassin_horde_spiked_carapace_stun:IsPurgable()			return false end
function modifier_nyx_assassin_horde_spiked_carapace_stun:RemoveOnDeath()		return true end
function modifier_nyx_assassin_horde_spiked_carapace_stun:GetAttributes()		return MODIFIER_ATTRIBUTE_NONE end

function modifier_nyx_assassin_horde_spiked_carapace_stun:OnCreated(table)
	if IsServer() then
		local parent = self:GetParent()
		EmitSoundOn("Hero_NyxAssassin.SpikedCarapace.Stun", parent)
		local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_nyx_assassin/nyx_assassin_spiked_carapace_hit.vpcf", PATTACH_CUSTOMORIGIN_FOLLOW, parent)
		ParticleManager:SetParticleControl(pfx, 0, parent:GetAbsOrigin())
		ParticleManager:SetParticleControlEnt(pfx, 1, parent, PATTACH_POINT_FOLLOW, "attach_hitloc", parent:GetAbsOrigin(), true)
		ParticleManager:SetParticleControl(pfx, 2, Vector(1,0,0))
		self:AddParticle(pfx, false, false, -1, false, false)
	end
end

function modifier_nyx_assassin_horde_spiked_carapace_stun:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_OVERRIDE_ANIMATION
	}
end

function modifier_nyx_assassin_horde_spiked_carapace_stun:CheckState()
	local state = {
		[MODIFIER_STATE_STUNNED] = true,
	}
	return state
end

function modifier_nyx_assassin_horde_spiked_carapace_stun:GetOverrideAnimation( params )
	return ACT_DOTA_DISABLED
end

function modifier_nyx_assassin_horde_spiked_carapace_stun:GetEffectName()
	return "particles/generic_gameplay/generic_stunned.vpcf"
end

function modifier_nyx_assassin_horde_spiked_carapace_stun:GetEffectAttachType()
	return PATTACH_OVERHEAD_FOLLOW
end