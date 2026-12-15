LinkLuaModifier( "modifier_item_horde_dagon", "items/item_horde_dagon.lua", LUA_MODIFIER_MOTION_NONE )

------------------------------------------------------------------------------------------------

if item_horde_dagon == nil then item_horde_dagon = class({}) end
item_horde_dagon_2 = item_horde_dagon
item_horde_dagon_3 = item_horde_dagon
item_horde_dagon_4 = item_horde_dagon
item_horde_dagon_5 = item_horde_dagon

------------------------------------------------------------------------------------------------


function item_horde_dagon:Precache(context)
	PrecacheResource("particle", "particles/items_fx/dagon.vpcf", context)

	PrecacheResource("particle", "particles/econ/events/winter_major_2017/dagon_wm07.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti7/dagon_ti7.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti4/dagon_ti4.vpcf", context)
	PrecacheResource("particle", "particles/battlepass/dagon/dagon_4.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/fall_2021/dagon_fall_2021.vpcf", context)
end

------------------------------------------------------------------------------------------------

function item_horde_dagon:GetIntrinsicModifierName()
	return "modifier_item_horde_dagon" 
end

------------------------------------------------------------------------------------------------

function item_horde_dagon:GetAOERadius()
	return self:GetSpecialValueFor("radius") 
end

------------------------------------------------------------------------------------------------

function item_horde_dagon:OnSpellStart()
	local hTarget = self:GetCursorTarget()

	if hTarget:TriggerSpellAbsorb(self) then
		return nil
	end

	local hCaster = self:GetCaster()
	local nDamage = self:GetSpecialValueFor("damage")
	local sParticle = "particles/items_fx/dagon.vpcf"

	local tDamageTable = {
		ability = self,
		attacker = hCaster,
		victim = nil,
		damage = nDamage,
		damage_type = DAMAGE_TYPE_MAGICAL,
	}

	if hCaster.dagonFx ~= nil then
		sParticle = hCaster.dagonFx
	end

	EmitSoundOn("DOTA_Item.Dagon.Activate", hCaster)

	local hEnemies = FindUnitsInRadius(hCaster:GetTeam(), hTarget:GetOrigin(), hTarget, self:GetSpecialValueFor("radius"), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false)
	for _, hEnemy in pairs(hEnemies) do
		tDamageTable.victim = hEnemy
		ApplyDamage(tDamageTable)

		local nDagonFX = ParticleManager:CreateParticle(sParticle, PATTACH_RENDERORIGIN_FOLLOW, hCaster)
		ParticleManager:SetParticleControlEnt(nDagonFX, 0, hCaster, PATTACH_POINT_FOLLOW, "attach_attack1", hCaster:GetAbsOrigin(), false)
		ParticleManager:SetParticleControlEnt(nDagonFX, 1, hEnemy, PATTACH_POINT_FOLLOW, "attach_hitloc", hEnemy:GetAbsOrigin(), false)
		ParticleManager:SetParticleControl(nDagonFX, 2, Vector(nDamage, 0, 0))
		ParticleManager:ReleaseParticleIndex(nDagonFX)
	end
end

------------------------------------------------------------------------------------------

if modifier_item_horde_dagon == nil then modifier_item_horde_dagon = class({}) end

------------------------------------------------------------------------------------------------

function modifier_item_horde_dagon:IsHidden()		return true end
function modifier_item_horde_dagon:IsPurgable()		return false end
function modifier_item_horde_dagon:RemoveOnDeath()	return false end
function modifier_item_horde_dagon:GetAttributes()	return MODIFIER_ATTRIBUTE_MULTIPLE end

------------------------------------------------------------------------------------------------

function modifier_item_horde_dagon:AllowIllusionDuplicate()
	return false
end

------------------------------------------------------------------------------------------------

function modifier_item_horde_dagon:OnCreated()
	if not self:GetAbility() then self:Destroy() return end
	local hAbility = self:GetAbility()

	self.nStats = hAbility:GetSpecialValueFor("bonus_all_stats")
	self.nHealth = hAbility:GetSpecialValueFor("bonus_health")
	self.nMana = hAbility:GetSpecialValueFor("bonus_mana")
	self.nCastRange = hAbility:GetSpecialValueFor("cast_range_bonus")
end

------------------------------------------------------------------------------------------------

function modifier_item_horde_dagon:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
		MODIFIER_PROPERTY_HEALTH_BONUS,
		MODIFIER_PROPERTY_MANA_BONUS,
		MODIFIER_PROPERTY_CAST_RANGE_BONUS	
	}
end

------------------------------------------------------------------------------------------------

function modifier_item_horde_dagon:GetModifierBonusStats_Intellect()
	return self.nStats
end

------------------------------------------------------------------------------------------------

function modifier_item_horde_dagon:GetModifierBonusStats_Strength()
	return self.nStats
end

------------------------------------------------------------------------------------------------

function modifier_item_horde_dagon:GetModifierBonusStats_Agility()
	return self.nStats
end

------------------------------------------------------------------------------------------------

function modifier_item_horde_dagon:GetModifierHealthBonus()
	return self.nHealth
end

------------------------------------------------------------------------------------------------

function modifier_item_horde_dagon:GetModifierManaBonus()
	return self.nMana
end

------------------------------------------------------------------------------------------------

function modifier_item_horde_dagon:GetModifierCastRangeBonus()
	return self.nCastRange
end