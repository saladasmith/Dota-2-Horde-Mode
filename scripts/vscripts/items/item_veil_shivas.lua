LinkLuaModifier("modifier_veil_shivas_handler", 	"items/item_veil_shivas.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_veil_shivas_aura", 		"items/item_veil_shivas.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_veil_shivas_debuff", 		"items/item_veil_shivas.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_veil_shivas_blast_slow", 	"items/item_veil_shivas.lua", LUA_MODIFIER_MOTION_NONE)
-------------------------------------------------------------------------------------------------------------------------

if item_veil_shivas == nil then item_veil_shivas = class({}) end

-------------------------------------------------------------------------------------------------------------------------

function item_veil_shivas:Precache( context )
	PrecacheResource( "particle", "particles/items2_fx/shivas_guard_active.vpcf", context )
	PrecacheResource( "particle", "particles/items2_fx/shivas_guard_impact.vpcf", context )
	PrecacheResource( "particle", "particles/items2_fx/veil_of_discord_debuff.vpcf", context )
end

-------------------------------------------------------------------------------------------------------------------------

function item_veil_shivas:GetIntrinsicModifierName()
	return "modifier_veil_shivas_handler"
end

-------------------------------------------------------------------------------------------------------------------------

function item_veil_shivas:OnSpellStart()
	local hCaster = self:GetCaster()
	local nRadius = self:GetSpecialValueFor("blast_radius")
	local nSpeed = self:GetSpecialValueFor("blast_speed")
	local nDamage = self:GetSpecialValueFor("blast_damage")
	local nIllusionMult = self:GetSpecialValueFor("illusion_multiplier_pct") / 100
	local nSlowDuration = self:GetSpecialValueFor("blast_debuff_duration")
	local nResistDuration = self:GetSpecialValueFor("resist_debuff_duration")
	local flDuration = nRadius / nSpeed
	local vOrigin = hCaster:GetAbsOrigin()

	local vTargets = {}
	local flCurrentRadius = 0
	local flInterval = 0.25
	local pActiveFX = "particles/items2_fx/shivas_guard_active.vpcf"
	local pImpactFX = "particles/items2_fx/shivas_guard_impact.vpcf"

	local hDamageTable = {
		attacker = hCaster,
		victim = nil,
		damage = nDamage,
		damage_type = DAMAGE_TYPE_MAGICAL,
		ability = self
	}

	if hCaster.shivasFx ~= nil then
		pActiveFX = hCaster.shivasFx
		pImpactFX = hCaster.shivasImpactFx
	end

	local nBlastFX = ParticleManager:CreateParticle(pActiveFX, PATTACH_ABSORIGIN_FOLLOW, hCaster)
	ParticleManager:SetParticleControl(nBlastFX, 0, hCaster:GetAbsOrigin())
	ParticleManager:SetParticleControl(nBlastFX, 1, Vector(nRadius, flDuration, nSpeed))
	ParticleManager:SetParticleControl(nBlastFX, 2, hCaster:GetAbsOrigin())
	ParticleManager:ReleaseParticleIndex(nBlastFX)
	EmitSoundOn("VeilShiva.Cast", hCaster)

	Timers:CreateTimer(flInterval, function()
		if not hCaster or hCaster:IsNull() or not self or self:IsNull() then return end
		AddFOWViewer(hCaster:GetTeamNumber(), vOrigin, 800, 2, false)

		flCurrentRadius = flCurrentRadius + nSpeed * flInterval
		vOrigin = hCaster:GetAbsOrigin()

		local hEnemies = FindUnitsInRadius(hCaster:GetTeamNumber(), vOrigin, nil, flCurrentRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)
		for _, hEnemy in pairs(hEnemies) do
			if not vTargets[hEnemy:entindex()] then
				vTargets[hEnemy:entindex()] = true

				hDamageTable.victim = hEnemy
				hDamageTable.damage = hEnemy:IsIllusion() and (nDamage * nIllusionMult) or nDamage
				ApplyDamage(hDamageTable)

				hEnemy:AddNewModifier(hCaster, self, "modifier_veil_shivas_blast_slow", {duration = nSlowDuration * (1 - hEnemy:GetStatusResistance())})

				local nImpactFX = ParticleManager:CreateParticle(pImpactFX, PATTACH_ABSORIGIN_FOLLOW, hEnemy)
				ParticleManager:SetParticleControl(nImpactFX, 0, hEnemy:GetAbsOrigin())
				ParticleManager:SetParticleControl(nImpactFX, 1, hCaster:GetAbsOrigin())
				ParticleManager:ReleaseParticleIndex(nImpactFX)
			end
		end

		if flCurrentRadius < nRadius then
			return flInterval
		end
	end)
end

-------------------------------------------------------------------------------------------------------------------------

if modifier_veil_shivas_handler == nil then modifier_veil_shivas_handler = class({}) end

-------------------------------------------------------------------------------------------------------------------------

function modifier_veil_shivas_handler:IsHidden() 		return true end
function modifier_veil_shivas_handler:IsPurgable() 		return false end
function modifier_veil_shivas_handler:RemoveOnDeath() 	return false end
function modifier_veil_shivas_handler:GetAttributes() 	return MODIFIER_ATTRIBUTE_MULTIPLE end

-------------------------------------------------------------------------------------------------------------------------

function modifier_veil_shivas_handler:OnCreated()
	if not self:GetAbility() then self:Destroy() return end
	local hAbility = self:GetAbility()

	self.nArmor = hAbility:GetSpecialValueFor("bonus_armor")
	self.nAoe = hAbility:GetSpecialValueFor("bonus_aoe")
	self.nAuraRadius = hAbility:GetSpecialValueFor("aura_radius")
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_veil_shivas_handler:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
		MODIFIER_PROPERTY_AOE_BONUS_CONSTANT_STACKING
	}
end

--------------------------------------------------------------------------------

function modifier_veil_shivas_handler:GetModifierPhysicalArmorBonus()
	return self.nArmor
end

--------------------------------------------------------------------------------

function modifier_veil_shivas_handler:GetModifierAoEBonusConstantStacking()
	return self.nAoe
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_veil_shivas_handler:IsAura() 					return true end
function modifier_veil_shivas_handler:IsAuraActiveOnDeath()		return false end
function modifier_veil_shivas_handler:GetAuraRadius()			return self.nAuraRadius end
function modifier_veil_shivas_handler:GetAuraSearchFlags()		return DOTA_UNIT_TARGET_FLAG_NONE end
function modifier_veil_shivas_handler:GetAuraSearchTeam()		return DOTA_UNIT_TARGET_TEAM_ENEMY end
function modifier_veil_shivas_handler:GetAuraSearchType()		return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC end
function modifier_veil_shivas_handler:GetModifierAura()			return "modifier_veil_shivas_debuff" end

-------------------------------------------------------------------------------------------------------------------------

function modifier_veil_shivas_handler:GetAuraEntityReject( hEntity )
	if hEntity:HasModifier("modifier_horde_shivas_guard_debuff") then return 
		hEntity:RemoveModifierByName("modifier_horde_shivas_guard_debuff")
	end

	return false
end

-------------------------------------------------------------------------------------------------------------------------

modifier_veil_shivas_debuff = class({})

-------------------------------------------------------------------------------------------------------------------------

function modifier_veil_shivas_debuff:OnCreated()
	if not self:GetAbility() then self:Destroy() return end
	local ability = self:GetAbility()

    self.aura_attack_speed = ability:GetSpecialValueFor("aura_attack_speed")

    self:SetHasCustomTransmitterData(true)
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_veil_shivas_debuff:AddCustomTransmitterData( )
    return
    {
        aura_attack_speed = self.aura_attack_speed,
    }
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_veil_shivas_debuff:HandleCustomTransmitterData( data )
    self.aura_attack_speed = data.aura_attack_speed
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_veil_shivas_debuff:DeclareFunctions()
	return {MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT}
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_veil_shivas_debuff:GetModifierAttackSpeedBonus_Constant()
	return self.aura_attack_speed
end

-------------------------------------------------------------------------------------------------------------------------

modifier_veil_shivas_blast_slow = class({})

-------------------------------------------------------------------------------------------------------------------------

function modifier_veil_shivas_blast_slow:GetTexture()
	return "item_veil_shivas_guard"
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_veil_shivas_blast_slow:OnCreated()
	self.move_slow = self:GetAbility():GetSpecialValueFor("blast_movement_speed")
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_veil_shivas_blast_slow:DeclareFunctions()
	return {MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE}
end

-------------------------------------------------------------------------------------------------------------------------


function modifier_veil_shivas_blast_slow:GetModifierMoveSpeedBonus_Percentage()
	return self.move_slow
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_veil_shivas_blast_slow:GetEffectName()
	return "particles/econ/events/ti7/shivas_guard_slow.vpcf"
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_veil_shivas_blast_slow:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end