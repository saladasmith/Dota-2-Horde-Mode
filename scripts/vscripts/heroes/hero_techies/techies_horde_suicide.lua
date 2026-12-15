LinkLuaModifier("modifier_techies_horde_suicide", 	"heroes/hero_techies/techies_horde_suicide.lua", LUA_MODIFIER_MOTION_BOTH)

--------------------------------------------------------------------------------

techies_horde_suicide = class({})

--------------------------------------------------------------------------------

function techies_horde_suicide:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_techies/techies_blast_off_trail.vpcf", context)
end

--------------------------------------------------------------------------------

function techies_horde_suicide:GetCooldown(iLevel)
	if self:GetCaster():HasTalent("special_bonus_unique_techies_5") then
		return self.BaseClass.GetCooldown(self, iLevel) - self:GetCaster():GetTalentValue("special_bonus_unique_techies_5")
	else
		return self.BaseClass.GetCooldown(self, iLevel)
	end
end

--------------------------------------------------------------------------------

function techies_horde_suicide:GetAOERadius()
	return self:GetSpecialValueFor("radius")
end

--------------------------------------------------------------------------------

function techies_horde_suicide:OnSpellStart()
	local hCaster = self:GetCaster()
	local vPosition = self:GetCursorPosition()
	local flDuration = self:GetSpecialValueFor("duration")

	EmitSoundOn("Hero_Techies.BlastOff.Cast", hCaster)

	hCaster:AddNewModifier(hCaster, self, "modifier_techies_horde_suicide", {duration = flDuration, x = vPosition.x, y = vPosition.y, z = vPosition.z})
end

--------------------------------------------------------------------------------

modifier_techies_horde_suicide = class({})

--------------------------------------------------------------------------------

function modifier_techies_horde_suicide:IsPurgable()			return false end
function modifier_techies_horde_suicide:IsPurgeException()		return false end
function modifier_techies_horde_suicide:RemoveOnDeath()			return true end
function modifier_techies_horde_suicide:IsHidden()				return true end
function modifier_techies_horde_suicide:GetAttributes()			return MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end

--------------------------------------------------------------------------------

function modifier_techies_horde_suicide:OnCreated(kv)
	if IsServer() then
		local hParent = self:GetParent()
		local hAbility = self:GetAbility()
		local flDuration = hAbility:GetSpecialValueFor("duration")
		self.vOriginalPosition = hParent:GetAbsOrigin()
		self.vPosition = Vector(kv.x, kv.y, kv.z)
		self.flMaxHeight = hAbility:GetSpecialValueFor("jump_max_height")

		self.vertical_velocity	= 4 * self.flMaxHeight / flDuration
		self.vertical_acceleration	= -(8 * self.flMaxHeight) / (flDuration * flDuration)

		self.flSpeed = (self.vOriginalPosition - self.vPosition):Length2D() / flDuration
		self.flDistanceToWalk = self.vPosition - self.vOriginalPosition
		self.vDirection = self.flDistanceToWalk:Normalized()
		self.flDistanceToWalk = self.flDistanceToWalk:Length2D()

		self.bAscending = true

		local nSuicideFx = ParticleManager:CreateParticle("particles/units/heroes/hero_techies/techies_blast_off_trail.vpcf", PATTACH_ABSORIGIN_FOLLOW, hParent)
		ParticleManager:SetParticleControl(nSuicideFx, 0, self.vOriginalPosition)
		ParticleManager:SetParticleControl(nSuicideFx, 1, self.vOriginalPosition)
		self:AddParticle(nSuicideFx, false, false, -1, false, false)

		if self:ApplyHorizontalMotionController() == false or self:ApplyVerticalMotionController() == false then 
			self:Destroy()
			return
		end
	end
end

--------------------------------------------------------------------------------

function modifier_techies_horde_suicide:OnDestroy()
	if IsServer() then
		local hParent = self:GetParent()
		local vOrigin = hParent:GetAbsOrigin()
		hParent:RemoveHorizontalMotionController( self )
		hParent:RemoveVerticalMotionController( self )
		
		local nBlastFx = ParticleManager:CreateParticle("particles/units/heroes/hero_techies/techies_blast_off.vpcf", PATTACH_WORLDORIGIN, nil)
		ParticleManager:SetParticleControl(nBlastFx, 0, GetGroundPosition(vOrigin, nil))
		ParticleManager:ReleaseParticleIndex(nBlastFx)
		EmitSoundOn("Hero_Techies.Suicide", hParent)

		self:ApplySuicideDamage()

		GridNav:DestroyTreesAroundPoint(hParent:GetAbsOrigin(), 400, false)
	end
end

--------------------------------------------------------------------------------

function modifier_techies_horde_suicide:OnHorizontalMotionInterrupted()
	if IsServer() then
		self:Destroy()
	end
end

--------------------------------------------------------------------------------

function modifier_techies_horde_suicide:OnVerticalMotionInterrupted()
	if IsServer() then
		self:Destroy()
	end
end

--------------------------------------------------------------------------------


function modifier_techies_horde_suicide:CheckState()
	return {
		[MODIFIER_STATE_STUNNED] = true,
		[MODIFIER_STATE_INVULNERABLE] = true,
		[MODIFIER_STATE_NO_UNIT_COLLISION] = true
	}
end

--------------------------------------------------------------------------------

function modifier_techies_horde_suicide:UpdateHorizontalMotion(hParent, dt)
	if IsServer() then
		hParent:SetAbsOrigin( hParent:GetAbsOrigin() + self.flSpeed * self.vDirection * dt )
		GridNav:DestroyTreesAroundPoint(hParent:GetAbsOrigin(), 200, false)
		if (hParent:GetAbsOrigin() - self.vOriginalPosition):Length2D() >= self.flDistanceToWalk then
			self:Destroy()
		end
	end
end

--------------------------------------------------------------------------------

function modifier_techies_horde_suicide:UpdateVerticalMotion(hParent, dt)
	if IsServer() then
		hParent:SetAbsOrigin( hParent:GetAbsOrigin() + Vector(0, 0, self.vertical_velocity) * dt )
	
		self.vertical_velocity = self.vertical_velocity + (self.vertical_acceleration * dt)
	end
end

--------------------------------------------------------------------------------

function modifier_techies_horde_suicide:ApplySuicideDamage()
	local hParent = self:GetParent()
	local vOrigin = hParent:GetAbsOrigin()
	local hAbility = self:GetAbility()
	local flDamage = hAbility:GetSpecialValueFor("damage")
	local flDuration = hAbility:GetSpecialValueFor("stun_duration")

	local flHealthDamage = hParent:GetMaxHealth() * hAbility:GetSpecialValueFor("hp_cost") / 100

	local hDamageTable = {
		victim = hParent,
		attacker = hParent,
		damage = flHealthDamage,
		damage_type = DAMAGE_TYPE_PURE,
		damage_flags = DOTA_DAMAGE_FLAG_HPLOSS + DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION + DOTA_DAMAGE_FLAG_NO_DAMAGE_MULTIPLIERS + DOTA_DAMAGE_FLAG_NON_LETHAL,
		ability = hAbility
	}

	ApplyDamage(hDamageTable)

	hDamageTable.damage = flHealthDamage + flDamage
	hDamageTable.damage_type = DAMAGE_TYPE_MAGICAL
	hDamageTable.damage_flags = DOTA_DAMAGE_FLAG_NONE

	local hEnemies = FindUnitsInRadius(hParent:GetTeamNumber(), vOrigin, nil, hAbility:GetSpecialValueFor("radius"), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false )
	for _, hEnemy in pairs(hEnemies) do
		hEnemy:AddNewModifier(hParent, hAbility, "modifier_stunned", {duration = flDuration * (1 - hEnemy:GetStatusResistance())})
		hDamageTable.victim = hEnemy
		ApplyDamage(hDamageTable)
	end
end