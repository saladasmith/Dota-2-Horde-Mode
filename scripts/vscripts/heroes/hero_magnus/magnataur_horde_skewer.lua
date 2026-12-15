LinkLuaModifier("modifier_magnataur_horde_skewer", 					"heroes/hero_magnus/magnataur_horde_skewer.lua", LUA_MODIFIER_MOTION_HORIZONTAL)
LinkLuaModifier("modifier_magnataur_horde_skewer_impact", 			"heroes/hero_magnus/magnataur_horde_skewer.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_magnataur_horde_skewer_bonus_strength", 	"heroes/hero_magnus/magnataur_horde_skewer.lua", LUA_MODIFIER_MOTION_NONE)
--------------------------------------------------------------------------------

magnataur_horde_skewer = class({})

function magnataur_horde_skewer:Precache( context )
    PrecacheResource( "particle", "particles/units/heroes/hero_magnataur/magnataur_skewer.vpcf", context )
	PrecacheResource( "particle", "particles/units/heroes/hero_magnataur/magnataur_skewer_debuff.vpcf", context )
end

--------------------------------------------------------------------------------

function magnataur_horde_skewer:GetIntrinsicModifierName()
	return "modifier_magnataur_horde_skewer_bonus_strength"
end

--------------------------------------------------------------------------------

function magnataur_horde_skewer:OnSpellStart()
	local hCaster = self:GetCaster()
	local vOrigin = hCaster:GetAbsOrigin()
	local vPosition = hCaster:GetCursorPosition()
	local nRange = self:GetEffectiveCastRange(vOrigin, hCaster)


	if (vPosition - vOrigin):Length2D() > nRange then	
		vPosition = vOrigin + (vPosition - vOrigin):Normalized() * nRange
	end

	EmitSoundOn("Hero_Magnataur.Skewer.Cast", hCaster)

	hCaster:AddNewModifier(hCaster, self, "modifier_magnataur_horde_skewer", {duration = -1, vPositionX = vPosition.x, vPositionY = vPosition.y, vPositionZ = vPosition.z})
end

--------------------------------------------------------------------------------


modifier_magnataur_horde_skewer = class({})

--------------------------------------------------------------------------------

function modifier_magnataur_horde_skewer:IsPurgable()			return false end
function modifier_magnataur_horde_skewer:IsPurgeException()		return false end
function modifier_magnataur_horde_skewer:RemoveOnDeath()		return true end
function modifier_magnataur_horde_skewer:IsHidden()				return true end
function modifier_magnataur_horde_skewer:GetAttributes()		return MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end

--------------------------------------------------------------------------------

function modifier_magnataur_horde_skewer:OnCreated(kv)
	if IsServer() then
		local hParent = self:GetParent()
		local hAbility = self:GetAbility()
		self.flSpeed = hAbility:GetSpecialValueFor("skewer_speed")
		self.iSearchRadius = hAbility:GetSpecialValueFor("skewer_radius")
		self.hSkeweredUnits = {}

		self.vOriginalPosition = hParent:GetAbsOrigin()
		self.vPosition = Vector(kv.vPositionX, kv.vPositionY, kv.vPositionZ)
		self.flDistanceToWalk = self.vPosition - self.vOriginalPosition
		self.vDirection = self.flDistanceToWalk:Normalized()
		self.flDistanceToWalk = self.flDistanceToWalk:Length2D()


		local nSkewerFx = ParticleManager:CreateParticle("particles/units/heroes/hero_magnataur/magnataur_skewer.vpcf", PATTACH_ABSORIGIN, hParent)
		ParticleManager:SetParticleControlEnt(nSkewerFx, 0, hParent, PATTACH_ABSORIGIN_FOLLOW, nil, hParent:GetAbsOrigin(), true)
		ParticleManager:SetParticleControlEnt(nSkewerFx, 1, hParent, PATTACH_POINT_FOLLOW, "attach_horn", hParent:GetAbsOrigin(), true)
		self:AddParticle(nSkewerFx, false, false, -1, false, false)

		if self:ApplyHorizontalMotionController() == false then 
			self:Destroy()
			return
		else
			hParent:RemoveGesture(ACT_DOTA_CAST_ABILITY_3)
			hParent:StartGestureWithPlaybackRate(ACT_DOTA_CAST_ABILITY_3, 0.5)
		end
	end
end

--------------------------------------------------------------------------------

function modifier_magnataur_horde_skewer:OnDestroy()
	if IsServer() then
		local hParent = self:GetParent()

		hParent:RemoveHorizontalMotionController( self )

		hParent:FadeGesture(ACT_DOTA_CAST_ABILITY_3)
		hParent:StartGesture(ACT_DOTA_MAGNUS_SKEWER_END)
		self.nDistanceTravelled = (self.vOriginalPosition - hParent:GetAbsOrigin()):Length2D()

		self:ClearEnemyModifiers()

		GridNav:DestroyTreesAroundPoint(hParent:GetAbsOrigin(), 400, false)
	end
end

--------------------------------------------------------------------------------

function modifier_magnataur_horde_skewer:OnHorizontalMotionInterrupted()
	if IsServer() then
		self:Destroy()
	end
end

--------------------------------------------------------------------------------


function modifier_magnataur_horde_skewer:CheckState()
	return {
		[MODIFIER_STATE_STUNNED] = true,
		[MODIFIER_STATE_INVULNERABLE] = true,
		[MODIFIER_STATE_NO_UNIT_COLLISION] = true
	}
end

--------------------------------------------------------------------------------

function modifier_magnataur_horde_skewer:UpdateHorizontalMotion(hParent, dt)
	if IsServer() then
		hParent:SetAbsOrigin( hParent:GetAbsOrigin() + self.flSpeed * self.vDirection * dt )
		GridNav:DestroyTreesAroundPoint(hParent:GetAbsOrigin(), 200, false)
		self:SkewerEnemies()
		if (hParent:GetAbsOrigin() - self.vOriginalPosition):Length2D() >= self.flDistanceToWalk then
			self:Destroy()
		end
	end
end

--------------------------------------------------------------------------------

function modifier_magnataur_horde_skewer:SkewerEnemies()
	local hParent = self:GetParent()
	local hModifier = hParent:FindModifierByName("modifier_magnataur_horde_skewer_bonus_strength")
	local bShard = hParent:HasShard()

	hModifier:ForceRefresh()

	local hEnemies = FindUnitsInRadius(hParent:GetTeamNumber(), hParent:GetAbsOrigin(), nil, self.iSearchRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, FIND_CLOSEST, false)
	for _, hEnemy in pairs(hEnemies) do
		if self.hSkeweredUnits[hEnemy:entindex()] ~= true then
			self.hSkeweredUnits[hEnemy:entindex()] = true
			self:SkewerEnemy(hEnemy)

			if bShard then hModifier:AddStack() end
		end
	end

	self:PositionEnemies()
end

--------------------------------------------------------------------------------

function modifier_magnataur_horde_skewer:SkewerEnemy(hTarget)
	if not hTarget or not hTarget:IsAlive() then
		return 0
	end

	hTarget:AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_magnataur_horde_skewer_impact", {duration = -1})
	EmitSoundOn("Hero_Magnataur.Skewer.Target", hTarget)
end

--------------------------------------------------------------------------------

function modifier_magnataur_horde_skewer:PositionEnemies()
	local hParent = self:GetParent()
	local vFront = hParent:GetAbsOrigin() + hParent:GetForwardVector() * 140
	for _, bSkewered in pairs(self.hSkeweredUnits) do
		local hEnemy = EntIndexToHScript(_)
		if hEnemy and hEnemy:IsAlive() then
			hEnemy:SetOrigin(vFront)
		end
	end
end

--------------------------------------------------------------------------------

function modifier_magnataur_horde_skewer:ClearEnemyModifiers()
	for _, bSkewered in pairs(self.hSkeweredUnits) do
		local hEnemy = EntIndexToHScript(_)
		if hEnemy and hEnemy:HasModifier("modifier_magnataur_horde_skewer_impact") then
			local hModifier = hEnemy:FindModifierByName("modifier_magnataur_horde_skewer_impact")
			hModifier.nDistanceTravelled = self.nDistanceTravelled
			hModifier:Destroy()
		end
	end
end


--------------------------------------------------------------------------------

modifier_magnataur_horde_skewer_impact = class({})

function modifier_magnataur_horde_skewer_impact:IsPurgable()		return false end
function modifier_magnataur_horde_skewer_impact:IsPurgeException()	return false end
function modifier_magnataur_horde_skewer_impact:RemoveOnDeath()		return true end
function modifier_magnataur_horde_skewer_impact:IsHidden()			return false end
function modifier_magnataur_horde_skewer_impact:GetAttributes()		return MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end

--------------------------------------------------------------------------------

function modifier_magnataur_horde_skewer_impact:OnCreated(kv)
	if IsServer() then
		local hCaster = self:GetCaster()
		local hParent = self:GetParent()
		local hAbility = self:GetAbility()

		hParent:FaceTowards(hCaster:GetAbsOrigin())
		hParent:SetForwardVector((hCaster:GetAbsOrigin() - hParent:GetAbsOrigin()):Normalized())

		self.nDistanceToDamagePct = hAbility:GetSpecialValueFor("damage_distance_pct") / 100
		self.nDistanceTravelled = 0

		self.hDamageTable = 
		{
			victim = hParent,
			attacker = hCaster,
			ability = hAbility,
			damage = hAbility:GetSpecialValueFor("skewer_damage"),
			damage_type = hAbility:GetAbilityDamageType()
		}
	end
end

--------------------------------------------------------------------------------

function modifier_magnataur_horde_skewer_impact:OnDestroy()
	if IsServer() then
		local hParent = self:GetParent()

		self.hDamageTable.damage = self.hDamageTable.damage + self.nDistanceTravelled * self.nDistanceToDamagePct
		ApplyDamage(self.hDamageTable)

		hParent:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_magnataur_skewer_slow", {duration = self:GetAbility():GetSpecialValueFor("slow_duration") * (1 - self:GetParent():GetStatusResistance())})
	end
end

--------------------------------------------------------------------------------

function modifier_magnataur_horde_skewer_impact:DeclareFunctions()
	return {MODIFIER_PROPERTY_OVERRIDE_ANIMATION}
end

--------------------------------------------------------------------------------

function modifier_magnataur_horde_skewer_impact:GetOverrideAnimation()
	return ACT_DOTA_FLAIL
end

--------------------------------------------------------------------------------

function modifier_magnataur_horde_skewer_impact:CheckState()
	return {
		[MODIFIER_STATE_STUNNED] = true,
		[MODIFIER_STATE_NO_UNIT_COLLISION] = true
	}
end


--------------------------------------------------------------------------------

modifier_magnataur_horde_skewer_bonus_strength = class({})

--------------------------------------------------------------------------------

function modifier_magnataur_horde_skewer_bonus_strength:IsPurgable()		return false end
function modifier_magnataur_horde_skewer_bonus_strength:IsPurgeException()	return false end
function modifier_magnataur_horde_skewer_bonus_strength:RemoveOnDeath()		return false end
function modifier_magnataur_horde_skewer_bonus_strength:IsHidden()			return self:GetStackCount() == 0 end
function modifier_magnataur_horde_skewer_bonus_strength:GetAttributes()		return MODIFIER_ATTRIBUTE_NONE end

--------------------------------------------------------------------------------

function modifier_magnataur_horde_skewer_bonus_strength:OnCreated(kv)
	local hAbility = self:GetAbility()
	self.flDuration = hAbility:GetSpecialValueFor("stack_duration")
	self.flStackStrength = hAbility:GetSpecialValueFor("strength_per_stack")
end

--------------------------------------------------------------------------------

function modifier_magnataur_horde_skewer_bonus_strength:OnRefresh(kv)
	local hAbility = self:GetAbility()
	self.flDuration = hAbility:GetSpecialValueFor("stack_duration")
	self.flStackStrength = hAbility:GetSpecialValueFor("strength_per_stack")
end

--------------------------------------------------------------------------------

function modifier_magnataur_horde_skewer_bonus_strength:AddStack()
	self:IncrementStackCount()

	Timers:CreateTimer(self.flDuration, function()
		if self and not self:IsNull() then
			self:DecrementStackCount()
			self:GetParent():CalculateStatBonus(true)
		end
	end)
end

--------------------------------------------------------------------------------

function modifier_magnataur_horde_skewer_bonus_strength:DeclareFunctions()
	return {MODIFIER_PROPERTY_STATS_STRENGTH_BONUS}
end

--------------------------------------------------------------------------------

function modifier_magnataur_horde_skewer_bonus_strength:GetModifierBonusStats_Strength()
	return self:GetStackCount() * self.flStackStrength
end