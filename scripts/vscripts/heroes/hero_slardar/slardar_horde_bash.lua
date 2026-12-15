LinkLuaModifier("modifier_slardar_horde_bash", 		"heroes/hero_slardar/slardar_horde_bash", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------

slardar_horde_bash = class({})

--------------------------------------------------------------------------------

function slardar_horde_bash:GetIntrinsicModifierName()
    return "modifier_slardar_horde_bash"
end

--------------------------------------------------------------------------------

modifier_slardar_horde_bash = class({})

function modifier_slardar_horde_bash:IsPurgable()	return false end
function modifier_slardar_horde_bash:IsHidden()		return self:GetStackCount() == 0 end

--------------------------------------------------------------------------------

function modifier_slardar_horde_bash:OnCreated(kv)
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()

	self.nDamage = hAbility:GetSpecialValueFor("bonus_damage")
	self.flDuration = hAbility:GetSpecialValueFor("duration")
	self.nCount = hAbility:GetSpecialValueFor("attack_count")
	self.nRadius = hAbility:GetSpecialValueFor("radius")
	self.nTalentDamage = 0


	if hParent:IsIllusion() then
		self:Destroy()
	end

	if IsServer() then
		self.hDamageTable = {
			attacker = hParent,
			victim = nil,
			damage = self.nDamage + self.nTalentDamage,
			damage_type = hAbility:GetAbilityDamageType(),
			ability = hAbility
		}
	end
end

--------------------------------------------------------------------------------

function modifier_slardar_horde_bash:OnRefresh(kv)
	local hAbility = self:GetAbility()

	self.nDamage = hAbility:GetSpecialValueFor("bonus_damage")
	self.flDuration = hAbility:GetSpecialValueFor("duration")
	self.nCount = hAbility:GetSpecialValueFor("attack_count")
	self.nRadius = hAbility:GetSpecialValueFor("radius")
end

--------------------------------------------------------------------------------

function modifier_slardar_horde_bash:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_ATTACK_LANDED,
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE
	}
end

--------------------------------------------------------------------------------

function modifier_slardar_horde_bash:IsInWater()
	return self:GetParent():HasModifier("modifier_slardar_sprint_river") or self:GetParent():HasModifier("modifier_slardar_puddle")
end

--------------------------------------------------------------------------------

function modifier_slardar_horde_bash:OnAttackLanded(params)
	if IsServer() then
		local hAttacker = params.attacker
		local hTarget = params.target
		local hAbility = self:GetAbility()
		local nCurrentCount = self:GetStackCount()

		if not hAttacker or not hTarget or not hAbility then
			return 0
		end

		if hAttacker ~= self:GetParent() or hAttacker:PassivesDisabled() then
			return 0
		end

		if hTarget:IsBuilding() or hTarget:IsOther() or hTarget:GetTeamNumber() == hAttacker:GetTeamNumber() then
			return 0
		end

		if nCurrentCount < self.nCount then
			self:IncrementStackCount()
			return 0
		end

		self:SetStackCount(0)

		if self.nTalentDamage == 0 and hAttacker:HasTalent("special_bonus_unique_slardar_2") then
			self.nTalentDamage = hAttacker:GetTalentValue("special_bonus_unique_slardar_2")
		end

		self.hDamageTable.damage = self.nDamage + self.nTalentDamage

		local hEnemies = FindUnitsInRadius(hAttacker:GetTeamNumber(), hTarget:GetOrigin(), nil, self.nRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false)
		for _, hEnemy in pairs(hEnemies) do
			if hEnemy == hTarget then
				hEnemy:AddNewModifier(hAttacker, hAbility, "modifier_bashed", {duration = self.flDuration * (1 - hEnemy:GetStatusResistance())})
			else
				hEnemy:AddNewModifier(hAttacker, hAbility, "modifier_bashed", {duration = (self.flDuration / 2) * (1 - hEnemy:GetStatusResistance())})
			end

			self.hDamageTable.victim = hEnemy
			ApplyDamage(self.hDamageTable)
			EmitSoundOn("Hero_Slardar.Bash", hEnemy)
		end
	end
end