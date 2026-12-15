LinkLuaModifier("modifier_gyrocopter_horde_rocket_barrage", 			"heroes/hero_gyrocopter/gyrocopter_horde_rocket_barrage", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_gyrocopter_horde_rocket_barrage_movespeed", 	"heroes/hero_gyrocopter/gyrocopter_horde_rocket_barrage", LUA_MODIFIER_MOTION_NONE)
------------------------------------------------------------------------------------------

gyrocopter_horde_rocket_barrage = class({})

------------------------------------------------------------------------------------------

function gyrocopter_horde_rocket_barrage:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_gyrocopter/gyro_rocket_barrage.vpcf", context)
end

------------------------------------------------------------------------------------------

function gyrocopter_horde_rocket_barrage:OnUpgrade()
	if IsServer() then
		local hRocketBarrage = self:GetCaster():FindAbilityByName("gyrocopter_rocket_barrage")

		if hRocketBarrage then
			hRocketBarrage:SetLevel(self:GetLevel())
		end
	end
end

------------------------------------------------------------------------------------------

function gyrocopter_horde_rocket_barrage:GetAOERadius()
	return self:GetSpecialValueFor("radius")
end

------------------------------------------------------------------------------------------

function gyrocopter_horde_rocket_barrage:OnSpellStart()
	local hCaster = self:GetCaster()

	hCaster:AddNewModifier(hCaster, self, "modifier_gyrocopter_horde_rocket_barrage", {duration = self:GetSpecialValueFor("barrage_duration")})

	if hCaster:GetName() == "npc_dota_hero_gyrocopter" and RollPseudoRandomPercentage(75, 0, self) then
		EmitSoundOnEntityForPlayer("HordeGyrocopter.RocketBarrageCast", hCaster, hCaster:GetPlayerOwnerID())
	end

	if hCaster:HasModifier("modifier_gyrocopter_horde_rocket_barrage_movespeed") then
		hCaster:RemoveModifierByName("modifier_gyrocopter_horde_rocket_barrage_movespeed")
	end
end


------------------------------------------------------------------------------------------

modifier_gyrocopter_horde_rocket_barrage = class({})

------------------------------------------------------------------------------------------

function modifier_gyrocopter_horde_rocket_barrage:OnCreated()
	local hParent = self:GetParent()
	local hAbility = self:GetAbility()

	self.iRadius = hAbility:GetSpecialValueFor("radius")
	self.nRocketsPerSecond = hAbility:GetSpecialValueFor("rockets_per_second")
	self.nDamage = hAbility:GetSpecialValueFor("rocket_damage")
	self.nTargets = hAbility:GetSpecialValueFor("target_count")
	self.nMoveSpeed = hAbility:GetSpecialValueFor("bonus_movement_speed")
	self.nSlowResistance = hAbility:GetSpecialValueFor("slow_resistance")

	self.nSpeedDuration = hAbility:GetSpecialValueFor("bonus_movespeed_duration")

	if hParent:HasTalent("special_bonus_unique_gyrocopter_3") then
		self.nDamage = self.nDamage + hParent:GetTalentValue("special_bonus_unique_gyrocopter_3")
	end

	if not IsServer() then return end

	self.sAttachments = 
	{
		"attach_attack1",
		"attach_attack2"
	}	

	hParent:EmitSound("Hero_Gyrocopter.Rocket_Barrage")

	self:StartIntervalThink(1 / self.nRocketsPerSecond)
end

------------------------------------------------------------------------------------------

function modifier_gyrocopter_horde_rocket_barrage:OnRefresh(kv)
	local hParent = self:GetParent()
	local hAbility = self:GetAbility()

	self.iRadius = hAbility:GetSpecialValueFor("radius")
	self.nRocketsPerSecond = hAbility:GetSpecialValueFor("rockets_per_second")
	self.nDamage = hAbility:GetSpecialValueFor("rocket_damage")
	self.nTargets = hAbility:GetSpecialValueFor("target_count")
	self.nMoveSpeed = hAbility:GetSpecialValueFor("bonus_movement_speed")
	self.nSlowResistance = hAbility:GetSpecialValueFor("slow_resistance")

	self.nSpeedDuration = hAbility:GetSpecialValueFor("bonus_movespeed_duration")

	if not IsServer() then return end
	hParent:EmitSound("Hero_Gyrocopter.Rocket_Barrage")
end

------------------------------------------------------------------------------------------

function modifier_gyrocopter_horde_rocket_barrage:OnDestroy()
	if IsServer() then
		if self:GetParent() then
			self:GetParent():StopSound("Hero_Gyrocopter.Rocket_Barrage")
		end
	end
end

------------------------------------------------------------------------------------------

function modifier_gyrocopter_horde_rocket_barrage:OnIntervalThink()
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()
	local vPosition = hParent:GetAbsOrigin()
	local hEnemies = FindUnitsInRadius(hParent:GetTeamNumber(), hParent:GetOrigin(), nil, self.iRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false)
	local nHits = 0
	local hDamageTable = 
	{
		victim = nil,
		attacker = hParent,
		damage = self.nDamage,
		damage_type = DAMAGE_TYPE_MAGICAL,
		ability = hAbility
	}

	for _, hEnemy in pairs(hEnemies) do
		hDamageTable.victim = hEnemy
		ApplyDamage(hDamageTable)
		nHits = nHits + 1

		hParent:EmitSound("Hero_Gyrocopter.Rocket_Barrage.Launch")

		local nRocketFX =  ParticleManager:CreateParticle("particles/units/heroes/hero_gyrocopter/gyro_rocket_barrage.vpcf", PATTACH_ABSORIGIN_FOLLOW, hParent)
		ParticleManager:SetParticleControlEnt(nRocketFX, 0, hParent, PATTACH_ABSORIGIN_FOLLOW, self.sAttachments[RandomInt(1, 2)], hParent:GetAbsOrigin(), true)
		ParticleManager:SetParticleControlEnt(nRocketFX, 1, hEnemy, PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", hEnemy:GetAbsOrigin(), true)
		ParticleManager:ReleaseParticleIndex(nRocketFX)

		EmitSoundOn("Hero_Gyrocopter.Rocket_Barrage.Impact", hEnemy)

		if self.nSpeedDuration > 0 then
			hParent:AddNewModifier(hParent, hAbility, "modifier_gyrocopter_horde_rocket_barrage_movespeed", {duration = self.nSpeedDuration})
		end

		if nHits >= self.nTargets then
			break
		end
	end
end

------------------------------------------------------------------------------------------

modifier_gyrocopter_horde_rocket_barrage_movespeed = class({})

------------------------------------------------------------------------------------------

function modifier_gyrocopter_horde_rocket_barrage_movespeed:OnCreated()
	self.nMoveSpeed = self:GetAbility():GetSpecialValueFor("bonus_movement_speed_per_hit")

	if IsClient() then return end

	self:SetStackCount(1)
end

------------------------------------------------------------------------------------------

function modifier_gyrocopter_horde_rocket_barrage_movespeed:OnRefresh()
	if IsClient() then return end

	self:IncrementStackCount()
end

------------------------------------------------------------------------------------------

function modifier_gyrocopter_horde_rocket_barrage_movespeed:DeclareFunctions()
	return {MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT}
end

------------------------------------------------------------------------------------------

function modifier_gyrocopter_horde_rocket_barrage_movespeed:GetModifierMoveSpeedBonus_Constant()
	return self.nMoveSpeed * self:GetStackCount()
end