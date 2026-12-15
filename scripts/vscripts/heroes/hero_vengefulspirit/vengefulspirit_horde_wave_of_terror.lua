LinkLuaModifier("modifier_vengefulspirit_horde_wave_of_terror", 		"heroes/hero_vengefulspirit/vengefulspirit_horde_wave_of_terror", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_vengefulspirit_horde_wave_of_terror_debuff", 	"heroes/hero_vengefulspirit/vengefulspirit_horde_wave_of_terror", LUA_MODIFIER_MOTION_NONE)
--------------------------------------------------------------------------------

vengefulspirit_horde_wave_of_terror = class({})

function vengefulspirit_horde_wave_of_terror:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_phantom_assassin/phantom_assassin_shard_fan_of_knives.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_phantom_assassin/phantom_assassin_shard_fan_of_knives_dot.vpcf", context)
end

--------------------------------------------------------------------------------

function vengefulspirit_horde_wave_of_terror:Spawn()
	if IsServer() then
		self.Wave_Projectiles = {}
	end
end

--------------------------------------------------------------------------------

function vengefulspirit_horde_wave_of_terror:GetIntrinsicModifierName()
	return "modifier_vengefulspirit_horde_wave_of_terror"
end

--------------------------------------------------------------------------------

function vengefulspirit_horde_wave_of_terror:OnSpellStart()
	local hCaster = self:GetCaster()
	local vPosition = self:GetCursorPosition()
	local nSpeed = self:GetSpecialValueFor("wave_speed")
	local nWidth = self:GetSpecialValueFor("wave_width")
	local nVisionRadius = self:GetSpecialValueFor("vision_aoe")
	local flVisionDuration = self:GetSpecialValueFor("vision_duration")
	local nDistance = self:GetCastRange(vPosition, hCaster)

	local vDirection = (vPosition - hCaster:GetAbsOrigin())
	vDirection.z = 0
	vDirection = vDirection:Normalized()

	local vVelocity = vDirection * nSpeed
	
	local hWaveProjectile = {
		vSpawnOrigin = hCaster:GetAbsOrigin(),
		vVelocity = vVelocity,
		fDistance = nDistance,
		fStartRadius = nWidth,
		fEndRadius = nWidth,
		fExpireTime = GameRules:GetGameTime() + 2,
		iUnitTargetTeam = DOTA_UNIT_TARGET_TEAM_ENEMY,
		iUnitTargetFlags = DOTA_UNIT_TARGET_FLAG_NONE,
		iUnitTargetType = DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
		bHasFrontalCone = false,

		EffectName = "particles/units/heroes/hero_vengeful/vengeful_wave_of_terror.vpcf",
		Ability = self,
		Source = hCaster,
		bProvidesVision = true,
		iVisionRadius = nVisionRadius,
		iVisionTeamNumber = hCaster:GetTeamNumber(),
	}

	self.Wave_Projectiles[ProjectileManager:CreateLinearProjectile(hWaveProjectile)] = {}

	EmitSoundOn("Hero_VengefulSpirit.WaveOfTerror", hCaster)
end

--------------------------------------------------------------------------------------------------

function vengefulspirit_horde_wave_of_terror:OnProjectileThink_ExtraData(vLocation, hExtra)
	AddFOWViewer(self:GetCaster():GetTeamNumber(), vLocation, self:GetSpecialValueFor("vision_aoe"), self:GetSpecialValueFor("vision_duration"), false)
end

--------------------------------------------------------------------------------------------------

function vengefulspirit_horde_wave_of_terror:OnProjectileHitHandle(hTarget, vLocation, iProjectileHandle)
	local hCaster = self:GetCaster()
	local flDuration = self:GetDuration()

	if not hTarget then
		self:ClearID(iProjectileHandle)
		return 
	end

	if self.Wave_Projectiles[iProjectileHandle][hTarget:entindex()] ~= true then
		self.Wave_Projectiles[iProjectileHandle][hTarget:entindex()] = true

		local hDamageTable = {
			victim = hTarget,
			attacker = hCaster,
			damage = self:GetAbilityDamage(),
			damage_type = self:GetAbilityDamageType(),
			ability = self
		}

		ApplyDamage(hDamageTable)
		hTarget:AddNewModifier(hCaster, self, "modifier_vengefulspirit_horde_wave_of_terror_debuff", {duration = flDuration * (1 - hTarget:GetStatusResistance())})
	end

	return false
end

--------------------------------------------------------------------------------

function vengefulspirit_horde_wave_of_terror:ClearID(iProjectileHandle)
	if self.Wave_Projectiles[iProjectileHandle] then
		for i=0, #self.Wave_Projectiles[iProjectileHandle] do
			self.Wave_Projectiles[iProjectileHandle][i] = nil
		end
	end
	self.Wave_Projectiles[iProjectileHandle] = nil
end

--------------------------------------------------------------------------------------------------

modifier_vengefulspirit_horde_wave_of_terror = class({})

function modifier_vengefulspirit_horde_wave_of_terror:IsHidden()			return not self:GetParent():HasShard() end
function modifier_vengefulspirit_horde_wave_of_terror:IsPurgable()			return false end
function modifier_vengefulspirit_horde_wave_of_terror:IsPurgeException()	return false end
function modifier_vengefulspirit_horde_wave_of_terror:RemoveOnDeath()		return false end

--------------------------------------------------------------------------------

function modifier_vengefulspirit_horde_wave_of_terror:OnCreated(kv)
	self:SetHasCustomTransmitterData(true)

	local hAbility = self:GetAbility()
	self.nDamageCap = hAbility:GetSpecialValueFor("shard_damage_cap")
	self.nArmorCap = hAbility:GetSpecialValueFor("shard_armor_cap")

	self.nCurrentDamage = 0
	self.nCurrentArmor = 0

	if IsServer() then 
		self.flDuration = hAbility:GetDuration()
	end
end

function modifier_vengefulspirit_horde_wave_of_terror:Update(nDamage, nArmor)
	local nAddedDamage = math.min(self.nDamageCap, nDamage)
	local nAddedArmor = math.min(self.nArmorCap, nArmor)

	self.nCurrentDamage = self.nCurrentDamage + nAddedDamage
	self.nCurrentArmor = self.nCurrentArmor + nAddedArmor

	Timers:CreateTimer(self.flDuration, function()
		self.nCurrentDamage = self.nCurrentDamage - nAddedDamage
		self.nCurrentArmor = self.nCurrentArmor - nAddedArmor

		self:SendBuffRefreshToClients()
	end)

	self:SendBuffRefreshToClients()
end

--------------------------------------------------------------------------------

function modifier_vengefulspirit_horde_wave_of_terror:AddCustomTransmitterData( )
	return
	{
		nCurrentDamage = self.nCurrentDamage,
		nCurrentArmor = self.nCurrentArmor,
	}
end

--------------------------------------------------------------------------------

function modifier_vengefulspirit_horde_wave_of_terror:HandleCustomTransmitterData(hData)
	if IsClient() then
		if hData.nCurrentDamage ~= nil then
			self.nCurrentDamage = tonumber(hData.nCurrentDamage)
		end

		if hData.nCurrentArmor ~= nil then
			self.nCurrentArmor = tonumber(hData.nCurrentArmor)
		end
	end
end

--------------------------------------------------------------------------------

function modifier_vengefulspirit_horde_wave_of_terror:DeclareFunctions()
	local hFunctions = {
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS
	}

	return hFunctions
end

--------------------------------------------------------------------------------

function modifier_vengefulspirit_horde_wave_of_terror:GetModifierPreAttack_BonusDamage()
	return self.nCurrentDamage
end

--------------------------------------------------------------------------------

function modifier_vengefulspirit_horde_wave_of_terror:GetModifierPhysicalArmorBonus()
	return self.nCurrentArmor
end

--------------------------------------------------------------------------------------------------

modifier_vengefulspirit_horde_wave_of_terror_debuff = class({})

function modifier_vengefulspirit_horde_wave_of_terror_debuff:IsPurgable() return true end
--------------------------------------------------------------------------------------------------

function modifier_vengefulspirit_horde_wave_of_terror_debuff:OnCreated(kv)
	local hCaster = self:GetCaster()
	local hParent = self:GetParent()
	local hAbility = self:GetAbility()

	self.nArmorReduction = hAbility:GetSpecialValueFor("armor_reduction")
	self.nShardSteal = hAbility:GetSpecialValueFor("shard_steal")
	self.nBaseDamageSteal = 0
	self.nBaseArmorSteal = 0

	if hCaster:HasTalent("special_bonus_unique_vengeful_spirit_4") then
		self.nArmorReduction = self.nArmorReduction + hCaster:GetTalentValue("special_bonus_unique_vengeful_spirit_4")
	end

	if IsServer() and hCaster:HasShard() then
		self.nBaseDamageSteal = hParent:GetAttackDamage() * self.nShardSteal / 100 * -1
		self.nBaseArmorSteal = hParent:GetPhysicalArmorBaseValue() * self.nShardSteal / 100 * -1

		self:SendBuffRefreshToClients()

		local hIntrinsicModifier = hCaster:FindModifierByName(hAbility:GetIntrinsicModifierName())

		if hIntrinsicModifier then
			hIntrinsicModifier:Update(-self.nBaseDamageSteal, -self.nBaseArmorSteal)
		end
	end
end

--------------------------------------------------------------------------------------------------

function modifier_vengefulspirit_horde_wave_of_terror_debuff:OnRefresh(kv)
	local hCaster = self:GetCaster()
	local hParent = self:GetParent()
	local hAbility = self:GetAbility()

	if hCaster:HasTalent("special_bonus_unique_vengeful_spirit_4") then
		self.nArmorReduction = self.nArmorReduction + hCaster:GetTalentValue("special_bonus_unique_vengeful_spirit_4")
	end

	if IsServer() and hCaster:HasShard() then
		self.nBaseDamageSteal = hParent:GetAttackDamage() * self.nShardSteal / 100 * -1
		self.nBaseArmorSteal = hParent:GetPhysicalArmorBaseValue() * self.nShardSteal / 100 * -1

		self:SendBuffRefreshToClients()

		local hIntrinsicModifier = hCaster:FindModifierByName(hAbility:GetIntrinsicModifierName())

		if hIntrinsicModifier then
			hIntrinsicModifier:Update(-self.nBaseDamageSteal, -self.nBaseArmorSteal)
		end
	end
end

--------------------------------------------------------------------------------

function modifier_vengefulspirit_horde_wave_of_terror_debuff:AddCustomTransmitterData( )
	return
	{
		nBaseDamageSteal = self.nBaseDamageSteal,
		nBaseArmorSteal = self.nBaseArmorSteal,
	}
end

--------------------------------------------------------------------------------

function modifier_vengefulspirit_horde_wave_of_terror_debuff:HandleCustomTransmitterData(hData)
	if IsClient() then
		if hData.nBaseDamageSteal ~= nil then
			self.nBaseDamageSteal = tonumber(hData.nBaseDamageSteal)
		end

		if hData.nBaseArmorSteal ~= nil then
			self.nBaseArmorSteal = tonumber(hData.nBaseArmorSteal)
		end
	end
end

--------------------------------------------------------------------------------

function modifier_vengefulspirit_horde_wave_of_terror_debuff:DeclareFunctions()
	local hFunctions = {
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS
	}

	return hFunctions
end

--------------------------------------------------------------------------------

function modifier_vengefulspirit_horde_wave_of_terror_debuff:GetModifierPreAttack_BonusDamage()
	return self.nBaseDamageSteal
end

--------------------------------------------------------------------------------

function modifier_vengefulspirit_horde_wave_of_terror_debuff:GetModifierPhysicalArmorBonus()
	return self.nArmorReduction + self.nBaseArmorSteal
end

--------------------------------------------------------------------------------

function modifier_vengefulspirit_horde_wave_of_terror_debuff:GetEffectName()
	return "particles/units/heroes/hero_vengeful/vengeful_wave_of_terror_recipient.vpcf"
end

--------------------------------------------------------------------------------

function modifier_vengefulspirit_horde_wave_of_terror_debuff:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end