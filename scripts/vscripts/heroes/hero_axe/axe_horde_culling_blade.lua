axe_horde_culling_blade = class({})
LinkLuaModifier("modifier_axe_horde_culling_blade", 			"heroes/hero_axe/axe_horde_culling_blade", LUA_MODIFIER_MOTION_BOTH)
LinkLuaModifier("modifier_axe_horde_culling_blade_buff",		"heroes/hero_axe/axe_horde_culling_blade", LUA_MODIFIER_MOTION_BOTH)
LinkLuaModifier("modifier_axe_horde_culling_blade_permanent", 	"heroes/hero_axe/axe_horde_culling_blade", LUA_MODIFIER_MOTION_BOTH)
--------------------------------------------------------------------------------

function axe_horde_culling_blade:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_axe/axe_culling_blade_kill.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_axe/axe_cullingblade_sprint.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_axe/axe_culling_blade_boost.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_axe/axe_culling_blade_hero_effect.vpcf", context)	
end

-------------------------------------------------------------------------------------------------------------------------

function axe_horde_culling_blade:Spawn()
	if IsServer() then
		self:InitCustomTexture()
		self.pKill = "particles/units/heroes/hero_axe/axe_culling_blade_kill.vpcf"
		self.pSprint = "particles/units/heroes/hero_axe/axe_cullingblade_sprint.vpcf"
		self.pSprintCreep = "particles/units/heroes/hero_axe/axe_cullingblade_sprint_creep.vpcf"
		self.pBoost = "particles/units/heroes/hero_axe/axe_culling_blade_boost.vpcf"
		self.pHeroEffect = "particles/units/heroes/hero_axe/axe_culling_blade_hero_effect.vpcf"
		self.pAxeSprint = "particles/units/heroes/hero_axe/axe_cullingblade_sprint_axe.vpcf"
		self.pKillLayerSound = ""
	end
end

-------------------------------------------------------------------------------------------------------------------------

function axe_horde_culling_blade:GetAbilityTextureName()
	return self:GetCustomTexture()
end

--------------------------------------------------------------------------------

function axe_horde_culling_blade:CosmeticChanged()
	local CustomEffects = CustomNetTables:GetTableValue("player_table", self:GetAbilityName())
	if CustomEffects and CustomEffects.texture then
		self.pKill = sIconToEffectPath[CustomEffects.texture][1]
		self.pSprint = sIconToEffectPath[CustomEffects.texture][2]
		self.pSprintCreep = sIconToEffectPath[CustomEffects.texture][3]
		self.pBoost = sIconToEffectPath[CustomEffects.texture][4]
		self.pHeroEffect = sIconToEffectPath[CustomEffects.texture][5]
		self.pAxeSprint = sIconToEffectPath[CustomEffects.texture][6]
		self.pKillLayerSound = sIconToEffectPath[CustomEffects.texture][7]
	end
end

--------------------------------------------------------------------------------

function axe_horde_culling_blade:GetAOERadius()
	return self:GetSpecialValueFor("leap_radius")
end

--------------------------------------------------------------------------------

function axe_horde_culling_blade:OnSpellStart()
	local hCaster = self:GetCaster()
	local vPosition = self:GetCursorPosition()
	local vOrigin = hCaster:GetAbsOrigin()
	local vDirection = vPosition - vOrigin
	local nDistance = vDirection:Length2D()

	local flDuration = nDistance/(math.max(math.min(nDistance*2,1500), 800))

	hCaster:AddNewModifier(hCaster, self, "modifier_axe_horde_culling_blade", {duration = flDuration, nDistance = nDistance, vDirection = vDirection:Normalized()})

	EmitSoundOn("HordeAxe.CullingBladeJump", hCaster)
end


-----------------------------------------------------------------------------------------------------------------------------------------

modifier_axe_horde_culling_blade = class({})

function modifier_axe_horde_culling_blade:IsHidden()			return true end
function modifier_axe_horde_culling_blade:IsPurgable()			return false end
function modifier_axe_horde_culling_blade:IsPurgeException()	return false end

--------------------------------------------------------------------------------

function modifier_axe_horde_culling_blade:OnCreated(kv)
	if IsServer() then
		local hParent = self:GetParent()
		local hAbility = self:GetAbility()

		self.flDuration = self:GetRemainingTime()
		self.nDistance = kv.nDistance
		self.nSpeed = math.max(math.min(self.nDistance * 2, 1500), 800)
		self.nFinalRadius = hAbility:GetSpecialValueFor("leap_radius")
		self.nDamage = hAbility:GetSpecialValueFor("damage")
		self.nBuffDuration = hAbility:GetSpecialValueFor("speed_duration")
		self.nBuffRadius = hAbility:GetSpecialValueFor("speed_aoe")
		self.nMaxStacks = hAbility:GetSpecialValueFor("max_stacks")

		self.pSprint = hAbility.pSprint
		self.pKillLayerSound = hAbility.pKillLayerSound

		local nSprintFX = ParticleManager:CreateParticle(self.pSprint, PATTACH_ABSORIGIN_FOLLOW, hParent)
		self:AddParticle(nSprintFX, false, false, -1, false, false)

		self.hDamageTable = {
			victim = nil,
			attacker = hParent,
			damage = self.nDamage,
			damage_type = hAbility:GetAbilityDamageType(),
			ability = hAbility
		}
		
		self.vertical_velocity		= 4 * math.min(self.nDistance, 150) / self.flDuration
		self.vertical_acceleration	= -(8 * 150) / (self.flDuration * self.flDuration)
		self.front = String2Vector(kv.vDirection)

		hParent:StartGestureWithPlaybackRate(ACT_DOTA_CAST_ABILITY_4, math.min(1.1, 1 / self.flDuration * 0.4))

		if self:ApplyHorizontalMotionController() == false then 
			self:Destroy()
		end

		if self:ApplyVerticalMotionController() == false then 
			self:Destroy()
		end
	end
end

--------------------------------------------------------------------------------

function modifier_axe_horde_culling_blade:OnDestroy()
	if IsServer() then
		local hParent = self:GetParent()

		hParent:InterruptMotionControllers( true )
		GridNav:DestroyTreesAroundPoint(hParent:GetAbsOrigin(), 100, true)

		self:CullEnemies()
	end
end

--------------------------------------------------------------------------------

function modifier_axe_horde_culling_blade:CullEnemies()
	local hParent = self:GetParent()
	local vOrigin = hParent:GetAbsOrigin()
	local hAbility = self:GetAbility()
	local bSuccess = false

	local hEnemies = FindUnitsInRadius(hParent:GetTeamNumber(), hParent:GetAbsOrigin(), nil, self.nFinalRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false)
	for _, hEnemy in pairs(hEnemies) do
		if hEnemy:GetHealth() <= self.nDamage then
			hEnemy:Kill(hAbility, hParent)
			bSuccess = true

			local nCullFX = ParticleManager:CreateParticle(hAbility.pKill, PATTACH_ABSORIGIN, hEnemy)
			ParticleManager:SetParticleControlForward(nCullFX, 3, (vOrigin - hEnemy:GetAbsOrigin()):Normalized())
			ParticleManager:SetParticleControl(nCullFX, 4, hEnemy:GetAbsOrigin())
			ParticleManager:ReleaseParticleIndex(nCullFX)

			hParent:AddNewModifier(hParent, hAbility, "modifier_axe_horde_culling_blade_permanent", {})
		else
			self.hDamageTable.victim = hEnemy
			ApplyDamage(self.hDamageTable)
		end
	end

	if bSuccess then
		EmitSoundOn("Hero_Axe.Culling_Blade_Success", hParent)
		Timers:CreateTimer(0.33, function()
			EmitSoundOn(self.pKillLayerSound, hParent)
			hParent:StartGesture(ACT_DOTA_TAUNT_SPECIAL)
		end)


		local hAllies = FindUnitsInRadius(hParent:GetTeamNumber(), hParent:GetAbsOrigin(), nil, self.nBuffRadius, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)
		for _, hAlly in pairs(hAllies) do
			hAlly:AddNewModifier(hParent, hAbility, "modifier_axe_horde_culling_blade_buff", {duration = self.nBuffDuration})
		end

		if hParent:GetName() == "npc_dota_hero_axe" then
			EmitSoundOnEntityForPlayer("HordeAxe.CullingBladeKill", hParent, hParent:GetPlayerOwnerID())
		end
	else
		EmitSoundOn("Hero_Axe.Culling_Blade_Fail", hParent)

		if hParent:GetName() == "npc_dota_hero_axe" then
			if #hEnemies > 0 then
				EmitSoundOnEntityForPlayer("HordeAxe.CullingBladeFailDamage", hParent, hParent:GetPlayerOwnerID())
			else
				EmitSoundOnEntityForPlayer("HordeAxe.CullingBladeFailEmpty", hParent, hParent:GetPlayerOwnerID())
			end
		end
	end
end

--------------------------------------------------------------------------------

function modifier_axe_horde_culling_blade:UpdateHorizontalMotion(me, dt)
	me:SetAbsOrigin( me:GetAbsOrigin() + self.nSpeed * self.front * dt )
end

--------------------------------------------------------------------------------


function modifier_axe_horde_culling_blade:UpdateVerticalMotion(me, dt)
	if self.nDistance < 100 then return end

	me:SetAbsOrigin( me:GetAbsOrigin() + Vector(0, 0, self.vertical_velocity) * dt )
	
	self.vertical_velocity = self.vertical_velocity + (self.vertical_acceleration * dt)
end

--------------------------------------------------------------------------------

function modifier_axe_horde_culling_blade:OnHorizontalMotionInterrupted()
	self:Destroy()
end

--------------------------------------------------------------------------------

function modifier_axe_horde_culling_blade:OnVerticalMotionInterrupted()
	self:Destroy()
end

--------------------------------------------------------------------------------

function modifier_axe_horde_culling_blade:CheckState()
	local state = {
		[MODIFIER_STATE_DISARMED] = true
	}
	return state
end

-----------------------------------------------------------------------------------------------------------------------------------------

modifier_axe_horde_culling_blade_buff = class({})

function modifier_axe_horde_culling_blade_buff:IsPurgable()	return true end
--------------------------------------------------------------------------------

function modifier_axe_horde_culling_blade_buff:OnCreated(kv)
	local hParent = self:GetParent()
	local hAbility = self:GetAbility()
	self.nMoveSpeed = hAbility:GetSpecialValueFor("speed_bonus")
	self.nArmor = hAbility:GetSpecialValueFor("armor_bonus")

	if IsServer() then
		if hParent:IsHero() or hParent:IsConsideredHero() then
			self.pSprint = hAbility.pSprint
		else
			self.pSprint = hAbility.pSprintCreep
		end

		self.pBoost = hAbility.pBoost
		self.pHeroEffect = hAbility.pHeroEffect

		local nSprintFX = ParticleManager:CreateParticle(self.pSprint, PATTACH_ABSORIGIN_FOLLOW, hParent)
		self:AddParticle(nSprintFX, false, false, -1, false, false)

		ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle(self.pBoost, PATTACH_ABSORIGIN_FOLLOW, hParent))
		local nHeroFX = ParticleManager:CreateParticle(self.pHeroEffect, PATTACH_ABSORIGIN_FOLLOW, hParent)
		self:AddParticle(nHeroFX, false, false, -1, true, false)

		if hParent == self:GetCaster() then
			local nAxeSprintFX = ParticleManager:CreateParticle(hAbility.pAxeSprint, PATTACH_ABSORIGIN_FOLLOW, hParent)
			self:AddParticle(nAxeSprintFX, false, false, -1, true, false)	
		end

	end
end

--------------------------------------------------------------------------------

function modifier_axe_horde_culling_blade_buff:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS
	}
end

--------------------------------------------------------------------------------

function modifier_axe_horde_culling_blade_buff:GetModifierMoveSpeedBonus_Percentage()
	return self.nMoveSpeed
end

--------------------------------------------------------------------------------

function modifier_axe_horde_culling_blade_buff:GetModifierPhysicalArmorBonus()
	return self.nArmor
end

--------------------------------------------------------------------------------

modifier_axe_horde_culling_blade_permanent = class({})

--------------------------------------------------------------------------------

function modifier_axe_horde_culling_blade_permanent:IsHidden()			return self:GetStackCount() < 1 end
function modifier_axe_horde_culling_blade_permanent:IsPurgable()		return false end
function modifier_axe_horde_culling_blade_permanent:IsPermanent()		return true end
function modifier_axe_horde_culling_blade_permanent:RemoveOnDeath()		return false end

--------------------------------------------------------------------------------

function modifier_axe_horde_culling_blade_permanent:OnCreated(kv)
	local hAbility = self:GetAbility()

	self.nArmorPerStack = hAbility:GetSpecialValueFor("armor_per_kill")
	self.nMaxStacks = hAbility:GetSpecialValueFor("max_stacks")	

	if IsClient() then return end
	self:SetStackCount(1)
end

--------------------------------------------------------------------------------

function modifier_axe_horde_culling_blade_permanent:OnRefresh(kv)
	self.nArmorPerStack = self:GetAbility():GetSpecialValueFor("armor_per_kill")
	if IsClient() or self:GetStackCount() >= self.nMaxStacks then return end
	self:IncrementStackCount()
end

--------------------------------------------------------------------------------

function modifier_axe_horde_culling_blade_permanent:DeclareFunctions()
	return {MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS}
end

--------------------------------------------------------------------------------

function modifier_axe_horde_culling_blade_permanent:GetModifierPhysicalArmorBonus()
	return self.nArmorPerStack * self:GetStackCount()
end