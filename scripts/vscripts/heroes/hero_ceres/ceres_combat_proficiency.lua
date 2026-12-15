LinkLuaModifier("modifier_ceres_combat_proficiency", 	"heroes/hero_ceres/ceres_combat_proficiency", LUA_MODIFIER_MOTION_NONE)
--------------------------------------------------------------------------------

ceres_combat_proficiency = class({})

--------------------------------------------------------------------------------

function ceres_combat_proficiency:Precache( context )
    PrecacheResource("particle", "particles/units/heroes/hero_ceres/ceres_combat_proficiency.vpcf", context)
end

--------------------------------------------------------------------------------

function ceres_combat_proficiency:Spawn()
	if IsServer() then
		self:SetLevel(1)
	end
end

--------------------------------------------------------------------------------

function ceres_combat_proficiency:GetIntrinsicModifierName()
	return "modifier_ceres_combat_proficiency"
end

--------------------------------------------------------------------------------

modifier_ceres_combat_proficiency = class({})

function modifier_ceres_combat_proficiency:IsPurgable()			return false end
function modifier_ceres_combat_proficiency:IsPermanent()		return true end
function modifier_ceres_combat_proficiency:RemoveOnDeath()		return false end
function modifier_ceres_combat_proficiency:IsPurgeException()	return false end

--------------------------------------------------------------------------------

function modifier_ceres_combat_proficiency:OnCreated( kv )
	local hAbility = self:GetAbility()

	self.flAgilityPerStack = hAbility:GetSpecialValueFor("agi_per_kill")

	self:StartIntervalThink(0.5)
end

--------------------------------------------------------------------------------

function modifier_ceres_combat_proficiency:OnIntervalThink()
	if self:GetParent():HasTalent("special_bonus_unique_ceres_combat_proficiency") then
		self.flAgilityPerStack = self.flAgilityPerStack + self:GetParent():GetTalentValue("special_bonus_unique_ceres_combat_proficiency")
		self:StartIntervalThink(-1)
	end
end

--------------------------------------------------------------------------------

function modifier_ceres_combat_proficiency:DeclareFunctions()
	local hFunctions = {
		MODIFIER_EVENT_ON_DEATH,
		MODIFIER_PROPERTY_STATS_AGILITY_BONUS
	}

	return hFunctions
end

--------------------------------------------------------------------------------

function modifier_ceres_combat_proficiency:GetModifierBonusStats_Agility()
	return self.flAgilityPerStack * self:GetStackCount()
end

--------------------------------------------------------------------------------

function modifier_ceres_combat_proficiency:OnDeath(params)
	if IsServer() then
		local hAbility = self:GetAbility()
		local hTarget = params.unit
		local hAttacker = params.attacker

		if hAttacker == nil or hAttacker ~= self:GetParent() or hTarget == nil or hAbility == nil then
			return 0
		end

		if hTarget:IsBuilding() or hTarget:IsOther() then
			return 0
		end

		if hAttacker:PassivesDisabled() then
			return 0
		end

		local nStackFX = ParticleManager:CreateParticle("particles/units/heroes/hero_ceres/ceres_combat_proficiency.vpcf", PATTACH_OVERHEAD_FOLLOW, hTarget)
		ParticleManager:SetParticleControl(nStackFX, 1, Vector(11, 0, 0))
		ParticleManager:ReleaseParticleIndex(nStackFX)

		self:IncrementStackCount()
	end
end