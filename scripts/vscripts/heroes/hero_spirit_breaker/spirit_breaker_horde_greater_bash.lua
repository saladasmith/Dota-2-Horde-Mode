LinkLuaModifier("modifier_spirit_breaker_horde_greater_bash", 	"heroes/hero_spirit_breaker/spirit_breaker_horde_greater_bash.lua", LUA_MODIFIER_MOTION_NONE)
--------------------------------------------------------------------------------

spirit_breaker_horde_greater_bash = class({})
--------------------------------------------------------------------------------

function spirit_breaker_horde_greater_bash:Precache( context )
    PrecacheResource("particle", "particles/units/heroes/hero_spirit_breaker/spirit_breaker_greater_bash.vpcf", context)
end

--------------------------------------------------------------------------------

function spirit_breaker_horde_greater_bash:Spawn()
	if not IsServer() then return end
	self:SetLevel(1)
end

--------------------------------------------------------------------------------

function spirit_breaker_horde_greater_bash:GetIntrinsicModifierName()
    return "modifier_spirit_breaker_horde_greater_bash"
end

--------------------------------------------------------------------------------


modifier_spirit_breaker_horde_greater_bash = class({})

function modifier_spirit_breaker_horde_greater_bash:IsPurgable()	return false end
function modifier_spirit_breaker_horde_greater_bash:IsHidden()		return true end
--------------------------------------------------------------------------------

function modifier_spirit_breaker_horde_greater_bash:OnCreated(kv)
	local hAbility = self:GetAbility()
	self.nChance = hAbility:GetSpecialValueFor("chance_pct")
	self.nSpeedToDamage = hAbility:GetSpecialValueFor("damage")
	self.flDuration = hAbility:GetSpecialValueFor("duration")
	self.flKnockbackDuration = hAbility:GetSpecialValueFor("knockback_duration")
	self.flKnockbackDistance = hAbility:GetSpecialValueFor("knockback_distance")
	self.flKnockbackHeight = hAbility:GetSpecialValueFor("knockback_height")
	self.nRadius = hAbility:GetSpecialValueFor("radius")

	self.nTalentChance = 0
	self.nTalentDamage = 0

	if self:GetParent():IsIllusion() then
		self:Destroy()
	end

	if IsServer() then
		self.hDamageTable = {
			victim = nil,
			attacker = self:GetParent(),
			damage = 0,
			damage_type = hAbility:GetAbilityDamageType(),
			ability = hAbility
		}

		self.hKnockbackKV = {
			center_x = 0,
			center_y = 0,
			center_z = 0,
			should_stun = true, 
			duration = self.flDuration,
			knockback_duration = self.flKnockbackDuration,
			knockback_distance = self.flKnockbackDistance,
			knockback_height = self.flKnockbackHeight,
		}

		self:StartIntervalThink(1)
	end
end

--------------------------------------------------------------------------------

function modifier_spirit_breaker_horde_greater_bash:OnRefresh(kv)
	local hAbility = self:GetAbility()
	self.nChance = hAbility:GetSpecialValueFor("chance_pct")
	self.nSpeedToDamage = hAbility:GetSpecialValueFor("damage")
	self.flDuration = hAbility:GetSpecialValueFor("duration")
	self.flKnockbackDuration = hAbility:GetSpecialValueFor("knockback_duration")
	self.flKnockbackDistance = hAbility:GetSpecialValueFor("knockback_distance")
	self.flKnockbackHeight = hAbility:GetSpecialValueFor("knockback_height")
	self.nRadius = hAbility:GetSpecialValueFor("radius")

	if IsServer() then
		self.hKnockbackKV = {
			center_x = 0,
			center_y = 0,
			center_z = 0,
			should_stun = true, 
			duration = self.flDuration,
			knockback_duration = self.flKnockbackDuration,
			knockback_distance = self.flKnockbackDistance,
			knockback_height = self.flKnockbackHeight,
		}
	end
end

--------------------------------------------------------------------------------

function modifier_spirit_breaker_horde_greater_bash:OnIntervalThink()
	local hCaster = self:GetCaster()

	if hCaster:HasTalent("special_bonus_unique_spirit_breaker_1") then
		self.nTalentChance = hCaster:GetTalentValue("special_bonus_unique_spirit_breaker_1")
	end

	if hCaster:HasTalent("special_bonus_unique_spirit_breaker_3") then
		self.nTalentDamage = hCaster:GetTalentValue("special_bonus_unique_spirit_breaker_3")
	end

	if hCaster:HasTalent("special_bonus_unique_spirit_breaker_1") and hCaster:HasTalent("special_bonus_unique_spirit_breaker_3") then
		self:StartIntervalThink(-1)
	end
end

--------------------------------------------------------------------------------

function modifier_spirit_breaker_horde_greater_bash:DeclareFunctions()
	local funcs = {
		MODIFIER_EVENT_ON_ATTACK_LANDED,
	}

	return funcs
end

--------------------------------------------------------------------------------

function modifier_spirit_breaker_horde_greater_bash:OnAttackLanded(params)
	if IsServer() then
		local hAttacker = params.attacker
		local hTarget = params.target
		local hAbility = self:GetAbility()

		if not hAbility or not hAttacker or not hTarget or hAttacker ~= self:GetParent() or hAttacker:PassivesDisabled() or hTarget:IsOther() or hTarget:IsBuilding() then
			return 0
		end

		if not hAbility:IsFullyCastable() or not RollPseudoRandom(self.nChance + self.nTalentChance, hAttacker) then
			return 0
		end

		hAbility:UseResources(false, false, false, true)

		local hEnemies = FindUnitsInRadius(hAttacker:GetTeamNumber(), hTarget:GetAbsOrigin(), nil, self.nRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false)
		for _, hEnemy in pairs(hEnemies) do
			self:Bash(hEnemy)
		end
	end
end

--------------------------------------------------------------------------------

function modifier_spirit_breaker_horde_greater_bash:Bash(hTarget)
	if not hTarget:IsAlive() then
		return 0
	end
	
	local hAttacker = self:GetParent()
	local vOrigin = hAttacker:GetAbsOrigin()

	self.hKnockbackKV.center_x = vOrigin.x
	self.hKnockbackKV.center_y = vOrigin.y
	self.hKnockbackKV.center_z = vOrigin.z

	if hTarget:HasModifier("modifier_knockback") then
		hTarget:RemoveModifierByName("modifier_knockback")
	end

	hTarget:AddNewModifier(hAttacker, self:GetAbility(), "modifier_knockback", self.hKnockbackKV)

	self.hDamageTable.damage = hAttacker:GetMoveSpeedModifier(hAttacker:GetBaseMoveSpeed(), false) * (self.nSpeedToDamage + self.nTalentDamage) / 100
	self.hDamageTable.victim = hTarget

	ApplyDamage(self.hDamageTable)


	EmitSoundOn("Hero_Spirit_Breaker.GreaterBash", hTarget)

	local nBashFX = ParticleManager:CreateParticle("particles/units/heroes/hero_spirit_breaker/spirit_breaker_greater_bash.vpcf", PATTACH_ABSORIGIN, hAttacker)
	ParticleManager:SetParticleControlEnt(nBashFX, 0, hTarget, PATTACH_POINT_FOLLOW, "attach_hitloc", hTarget:GetAbsOrigin(), true)
	ParticleManager:SetParticleControlOrientation(nBashFX, 1, -hAttacker:GetForwardVector(), hAttacker:GetRightVector(), hAttacker:GetUpVector())
	ParticleManager:SetParticleControlEnt(nBashFX, 2, hTarget, PATTACH_POINT_FOLLOW, "attach_hitloc", hTarget:GetAbsOrigin(), true)
	ParticleManager:ReleaseParticleIndex(nBashFX)
end