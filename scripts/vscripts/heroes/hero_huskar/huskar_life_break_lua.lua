-- Created by Elfansoer
--------------------------------------------------------------------------------
local tempTable = require("util/tempTable")

huskar_life_break_lua = class({})
LinkLuaModifier( "modifier_huskar_life_break_lua_22", 		"heroes/hero_huskar/modifiers/modifier_huskar_life_break_lua_22", LUA_MODIFIER_MOTION_HORIZONTAL )
LinkLuaModifier( "modifier_huskar_life_break_lua_buff", 	"heroes/hero_huskar/modifiers/modifier_huskar_life_break_lua_buff", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_huskar_life_break_lua_debuff", 	"heroes/hero_huskar/modifiers/modifier_huskar_life_break_lua_debuff", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_huskar_life_break_lua_taunt", 	"heroes/hero_huskar/huskar_life_break_lua", LUA_MODIFIER_MOTION_NONE )
--------------------------------------------------------------------------------

function huskar_life_break_lua:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_huskar/huskar_life_break.vpcf", context )
    PrecacheResource("particle", "particles/status_fx/status_effect_huskar_lifebreak.vpcf", context )
	PrecacheResource("particle", "particles/units/heroes/hero_huskar/huskar_aoe_heal.vpcf", context )
	PrecacheResource("particle", "particles/units/heroes/hero_huskar/huskar_life_break_cast.vpcf", context )
	PrecacheResource("particle", "particles/units/heroes/hero_huskar/huskar_life_break_spellstart.vpcf", context)
	PrecacheResource("particle", "particles/econ/items/huskar/huskar_searing_dominator/huskar_searing_lifebreak_cast.vpcf", context)
	PrecacheResource("particle", "particles/econ/items/huskar/huskar_searing_dominator/huskar_searing_lifebreak_spellstart.vpcf", context)
	PrecacheResource("particle", "particles/econ/items/huskar/huskar_searing_dominator/huskar_searing_life_break.vpcf", context)
end

--------------------------------------------------------------------------------

function huskar_life_break_lua:Spawn()
	if IsServer() then
		self:InitCustomTexture()

		self.pCast = "particles/units/heroes/hero_huskar/huskar_life_break_cast.vpcf"
		self.pSpellStart = "particles/units/heroes/hero_huskar/huskar_life_break_spellstart.vpcf"
		self.pLifebreak = "particles/units/heroes/hero_huskar/huskar_life_break.vpcf"
	end
end

--------------------------------------------------------------------------------

function huskar_life_break_lua:GetAbilityTextureName()
	return self:GetCustomTexture()
end

--------------------------------------------------------------------------------

function huskar_life_break_lua:CosmeticChanged()
	local CustomEffects = CustomNetTables:GetTableValue("player_table", self:GetAbilityName())
	if CustomEffects and CustomEffects.texture then
		self.pCast = sIconToEffectPath[CustomEffects.texture][1]
		self.pSpellStart = sIconToEffectPath[CustomEffects.texture][2]
		self.pLifebreak = sIconToEffectPath[CustomEffects.texture][3]
	end
end

--------------------------------------------------------------------------------

function huskar_life_break_lua:GetManaCost(iLevel)
	return self:GetCaster():GetMaxHealth() * self:GetSpecialValueFor("health_cost_percent")
end

--------------------------------------------------------------------------------

function huskar_life_break_lua:GetCastRange(vLocation, hTarget)
	if self:GetCaster():HasScepter() then
		return self.BaseClass.GetCastRange(self, vLocation, hTarget) + self:GetSpecialValueFor("cast_range_bonus")
	else
		return self.BaseClass.GetCastRange(self, vLocation, hTarget)
	end
end

--------------------------------------------------------------------------------

function huskar_life_break_lua:OnSpellStart()
	local hCaster = self:GetCaster()
	local target = self:GetCursorTarget()
	local hTarget = tempTable:AddATValue( target )
	local duration = 5

	hCaster:Purge(false, true, false, false, false)
	hCaster:AddNewModifier(hCaster, self, "modifier_huskar_life_break_lua_22", {target = hTarget})

	EmitSoundOn( "Hero_Huskar.Life_Break", hCaster )

	local nSpellStartFX = ParticleManager:CreateParticle(self.pSpellStart, PATTACH_ABSORIGIN_FOLLOW, hCaster)
	ParticleManager:SetParticleControlEnt(nSpellStartFX, 1, hCaster, PATTACH_ABSORIGIN_FOLLOW, nil, Vector(0, 0, 0), true)
	ParticleManager:ReleaseParticleIndex(nSpellStartFX)
end


--------------------------------------------------------------------------------
modifier_huskar_life_break_lua_taunt = class({})

function modifier_huskar_life_break_lua_taunt:IsPurgable()			return false end
function modifier_huskar_life_break_lua_taunt:IsPurgeException()	return false end
--------------------------------------------------------------------------------

function modifier_huskar_life_break_lua_taunt:OnCreated(kv)
	if IsServer() then
		local hParent = self:GetParent()
		local hCaster = self:GetCaster()

		local hAttackOrder = 
		{
			UnitIndex = hParent:entindex(),
			OrderType = DOTA_UNIT_ORDER_ATTACK_TARGET,
			TargetIndex = hCaster:entindex(),
			Queue = false
		}

		ExecuteOrderFromTable(hAttackOrder)

		hParent:SetForceAttackTarget(hCaster)

		self:StartIntervalThink(0.1)
	end
end

--------------------------------------------------------------------------------

function modifier_huskar_life_break_lua_taunt:OnIntervalThink()
	local hParent = self:GetParent()
	local hCaster = self:GetCaster()

	if hCaster:HasModifier("modifier_pudge_swallow_hide") or hCaster:HasModifier("modifier_phoenix_supernova_hiding") then
		self:Destroy()
	end

	if hParent:HasModifier("modifier_pudge_swallow_hide") or hParent:HasModifier("modifier_phoenix_supernova_hiding") then
		self:Destroy()
	end

	if (hCaster:GetAbsOrigin() - hParent:GetAbsOrigin()):Length2D() > 2000 then
		self:Destroy()
	end

	if not hCaster:IsAlive() then
		self:Destroy()
	end
end

--------------------------------------------------------------------------------

function modifier_huskar_life_break_lua_taunt:OnDestroy()
	if IsServer() then
		self:GetParent():SetForceAttackTarget(nil)
	end
end

--------------------------------------------------------------------------------

function modifier_huskar_life_break_lua_taunt:CheckState()
	return {
		[MODIFIER_STATE_INVISIBLE] = false,
		[MODIFIER_STATE_MUTED] = true,
		[MODIFIER_STATE_COMMAND_RESTRICTED] = true,
		[MODIFIER_STATE_NO_UNIT_COLLISION] = true,
		[MODIFIER_STATE_TAUNTED] = true,
		[MODIFIER_STATE_FLYING_FOR_PATHING_PURPOSES_ONLY] = true
	}
end

--------------------------------------------------------------------------------

function modifier_huskar_life_break_lua_taunt:GetStatusEffectName()
	return "particles/status_fx/status_effect_beserkers_call.vpcf"
end