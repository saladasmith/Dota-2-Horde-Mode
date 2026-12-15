LinkLuaModifier("modifier_antimage_horde_mana_break", 		"heroes/hero_antimage/antimage_horde_mana_break", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_antimage_horde_mana_break_slow", 	"heroes/hero_antimage/antimage_horde_mana_break", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_antimage_horde_mana_focus", 		"heroes/hero_antimage/antimage_horde_mana_break", LUA_MODIFIER_MOTION_NONE)
--------------------------------------------------------------------------------------------------------

antimage_horde_mana_break = class({})

------------------------------------------------------------------------------------------

function antimage_horde_mana_break:Precache( context )
    PrecacheResource("particle", "particles/generic_gameplay/generic_manaburn.vpcf", context)
    PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_antimage.vsndevts", context)
end

------------------------------------------------------------------------------------------

function antimage_horde_mana_break:GetIntrinsicModifierName()
    return "modifier_antimage_horde_mana_break"
end

--------------------------------------------------------------------------------------------------------

modifier_antimage_horde_mana_break = class({})

------------------------------------------------------------------------------------------

function modifier_antimage_horde_mana_break:IsPurgable()	return false end
function modifier_antimage_horde_mana_break:IsHidden()		return true end

------------------------------------------------------------------------------------------

function modifier_antimage_horde_mana_break:OnCreated(kv)
	local hAbility = self:GetAbility()

	self.nBurnDamagePct = hAbility:GetSpecialValueFor("percent_damage_per_burn")
	self.nManaPerHit = hAbility:GetSpecialValueFor("mana_per_hit")
	self.nManaPctPerHit = hAbility:GetSpecialValueFor("mana_per_hit_pct")
	self.nIllusionPct = hAbility:GetSpecialValueFor("illusion_percentage")
	self.nRadius = hAbility:GetSpecialValueFor("radius")
	self.flDuration = hAbility:GetSpecialValueFor("slow_duration")
end

------------------------------------------------------------------------------------------

function modifier_antimage_horde_mana_break:OnRefresh(kv)
	local hAbility = self:GetAbility()

	self.nManaPerHit = hAbility:GetSpecialValueFor("mana_per_hit")
	self.nManaPctPerHit = hAbility:GetSpecialValueFor("mana_per_hit_pct")
end

--------------------------------------------------------------------------------

function modifier_antimage_horde_mana_break:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PROCATTACK_BONUS_DAMAGE_PHYSICAL
	}
end

------------------------------------------------------------------------------------------

function modifier_antimage_horde_mana_break:GetModifierProcAttack_BonusDamage_Physical(params)
	if IsServer() then
		local hAttacker = self:GetParent()
		local hTarget = params.target
		local flBurnedMana = 0
		local flDamage = 0

		if not hAttacker or not hTarget then
			return 0
		end

		if hAttacker:PassivesDisabled() or hTarget:IsBuilding() or hTarget:IsOther() or hTarget:IsMagicImmune() then
			return 0
		end

		if hTarget:GetMaxMana() > 0 then
			flBurnedMana = self.nManaPerHit + (hTarget:GetMaxMana() * self.nManaPctPerHit / 100)
			flBurnedMana = math.min(hTarget:GetMana(), flBurnedMana)

			if hAttacker:HasModifier("modifier_antimage_empowered_mana_break") then
				flBurnedMana = hTarget:GetMaxMana() * self:GetAbility():GetSpecialValueFor("empowered_max_burn_pct") / 100
				hAttacker:FindModifierByName("modifier_antimage_empowered_mana_break"):Destroy()
				hTarget:AddNewModifier(hAttacker, self:GetAbility(), "modifier_antimage_empowered_mana_break_debuff", {duration = self:GetAbility():GetSpecialValueFor("empowered_mana_break_debuff_duration")})
			end

			if hAttacker:IsIllusion() then
				flBurnedMana = flBurnedMana * self.nIllusionPct / 100
			end


			if hTarget:GetMana() == flBurnedMana and hAttacker:HasTalent("special_bonus_unique_antimage_5") then
				hTarget:AddNewModifier(hAttacker, self:GetAbility(), "modifier_antimage_horde_mana_break_slow", {duration = self.flDuration * (1 - hTarget:GetStatusResistance())})
			end

			hTarget:Script_ReduceMana(flBurnedMana, self:GetAbility())
			flDamage = flBurnedMana * self.nBurnDamagePct / 100
		else
			flDamage = self.nManaPerHit * self.nBurnDamagePct / 100

			if hAttacker:IsIllusion() then
				flDamage = flDamage * self.nIllusionPct / 100
			end

		end

		local hDamageTable = {
			victim = nil,
			attacker = hAttacker,
			damage = flDamage,
			damage_type = DAMAGE_TYPE_PHYSICAL,
			ability = self:GetAbility()
		}

		local units = FindUnitsInRadius(hAttacker:GetTeamNumber(), hTarget:GetOrigin(), nil, self.nRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)
		for _, unit in pairs(units) do
			hDamageTable.victim = unit
			ApplyDamage(hDamageTable)
		end

		ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/generic_gameplay/generic_manaburn.vpcf", PATTACH_ABSORIGIN, hTarget))
		EmitSoundOn(hTarget:GetManaPercent() < 50 and "Hero_Antimage.ManaBreak.LowMana" or "Hero_Antimage.ManaBreak", hTarget)

		return flDamage
	end
end

--------------------------------------------------------------------------------------------------------

modifier_antimage_horde_mana_break_slow = class({})

------------------------------------------------------------------------------------------

function modifier_antimage_horde_mana_break_slow:IsPurgable()	return true end

------------------------------------------------------------------------------------------

function modifier_antimage_horde_mana_break_slow:OnCreated(kv)
	self.nSlow = -self:GetAbility():GetSpecialValueFor("move_slow")
end

--------------------------------------------------------------------------------

function modifier_antimage_horde_mana_break_slow:DeclareFunctions()
	return {MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE}
end

--------------------------------------------------------------------------------

function modifier_antimage_horde_mana_break_slow:GetModifierMoveSpeedBonus_Percentage()
	return self.nSlow
end

------------------------------------------------------------------------------------------

modifier_antimage_horde_mana_focus = class({})

------------------------------------------------------------------------------------------

function modifier_antimage_horde_mana_focus:IsPurgable()	return false end

------------------------------------------------------------------------------------------

function modifier_antimage_horde_mana_focus:OnCreated()
	self.nAttackSpeed = self:GetAbility():GetSpecialValueFor("bonus_attack_speed")

	if IsClient() then return end
	
	self:SetStackCount(1)

	Timers:CreateTimer(self:GetDuration(), function()
		if self and not self:IsNull() then
			self:DecrementStackCount()
		end
	end)
end

------------------------------------------------------------------------------------------

function modifier_antimage_horde_mana_focus:OnRefresh()
	self.nAttackSpeed = self:GetAbility():GetSpecialValueFor("bonus_attack_speed")

	if IsClient() then return end

	self:IncrementStackCount()
	Timers:CreateTimer(self:GetDuration(), function()
		if self and not self:IsNull() then
			self:DecrementStackCount()
		end
	end)
end

------------------------------------------------------------------------------------------

function modifier_antimage_horde_mana_focus:DeclareFunctions()
	return {MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT}
end

------------------------------------------------------------------------------------------

function modifier_antimage_horde_mana_focus:GetModifierAttackSpeedBonus_Constant()
	return self.nAttackSpeed * self:GetStackCount()
end