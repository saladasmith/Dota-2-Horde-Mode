LinkLuaModifier("modifier_windrunner_focusfire_cooldown_talent", 	"heroes/hero_windrunner/windrunner_focusfire_cooldown_talent", LUA_MODIFIER_MOTION_NONE)
-------------------------------------------------------------------------------------------------------------------------

windrunner_focusfire_cooldown_talent = windrunner_focusfire_cooldown_talent or class({})

--------------------------------------------------------------------------------

function windrunner_focusfire_cooldown_talent:Spawn()
    if IsServer() then
        self:SetLevel(1)
    end
end

--------------------------------------------------------------------------------

function windrunner_focusfire_cooldown_talent:GetIntrinsicModifierName()
	return "modifier_windrunner_focusfire_cooldown_talent"
end

--------------------------------------------------------------------------------

modifier_windrunner_focusfire_cooldown_talent = class({})

--------------------------------------------------------------------------------

function modifier_windrunner_focusfire_cooldown_talent:IsHidden()	return true end

--------------------------------------------------------------------------------

function modifier_windrunner_focusfire_cooldown_talent:DeclareFunctions()
	return {MODIFIER_EVENT_ON_ABILITY_FULLY_CAST}
end

--------------------------------------------------------------------------------

function modifier_windrunner_focusfire_cooldown_talent:OnAbilityFullyCast(params)
	if IsServer() then
		local hAbility = params.ability
		local hUnit = params.unit
		local hTarget = params.target

		if not hUnit or not hAbility or hUnit ~= self:GetParent() or hAbility:GetName() ~= "windrunner_focusfire" or not hUnit:HasTalent("special_bonus_unique_windranger_2") then
			return 0
		end

		self.hTarget = hTarget
		self.hModifier = hUnit:FindModifierByName("modifier_windrunner_focusfire")

		self:StartIntervalThink(0.2)
	end
end

function modifier_windrunner_focusfire_cooldown_talent:OnIntervalThink()
	if not self.hModifier or self.hModifier:IsNull() then
		self:StartIntervalThink(-1)
	end

	if self.hTarget and not self.hTarget:IsAlive() then
		self:StartIntervalThink(-1)
		local hParent = self:GetParent()
		local hAbility = hParent:FindAbilityByName("windrunner_focusfire")
		local nReduction = hAbility:GetSpecialValueFor("cooldown_reduction_per_kill")
		local flRemaining = hAbility:GetCooldownTimeRemaining()

		hAbility:EndCooldown()

		if flRemaining - nReduction > 0 then
			hAbility:StartCooldown(flRemaining - nReduction)
		end

		self.hTarget = nil
		self.hModifier = nil
	end
end