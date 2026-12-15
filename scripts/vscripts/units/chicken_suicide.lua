LinkLuaModifier("modifier_chicken_suicide", 	"units/chicken_suicide", LUA_MODIFIER_MOTION_BOTH)

--------------------------------------------------------------------------------

chicken_suicide = class({})

--------------------------------------------------------------------------------

function chicken_suicide:Precache( context )
	PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_techies.vsndevts", context)
	PrecacheResource("particle", "particles/units/heroes/hero_techies/techies_blast_off_trail.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_techies/techies_blast_off.vpcf", context)
	PrecacheResource("model", "models/items/courier/mighty_chicken/mighty_chicken_flying.vmdl", context)
end

--------------------------------------------------------------------------------

function chicken_suicide:GetAOERadius()
	return self:GetSpecialValueFor("radius")
end

--------------------------------------------------------------------------------

function chicken_suicide:OnSpellStart()
	local hCaster = self:GetCaster()
	local vPosition = self:GetCursorPosition()
	local flDuration = self:GetSpecialValueFor("duration")

	hCaster:EmitSound("Hero_Techies.BlastOff.Cast")

	hCaster:SetOriginalModel("models/items/courier/mighty_chicken/mighty_chicken_flying.vmdl")
	hCaster:SetModel("models/items/courier/mighty_chicken/mighty_chicken_flying.vmdl")

	hCaster:StartGesture(ACT_DOTA_RUN)



	hCaster:AddNewModifier(hCaster, self, "modifier_chicken_suicide", {duration = flDuration, x = vPosition.x, y = vPosition.y, z = vPosition.z})
end

--------------------------------------------------------------------------------

modifier_chicken_suicide = class({})

--------------------------------------------------------------------------------

function modifier_chicken_suicide:IsPurgable()				return false end
function modifier_chicken_suicide:IsPurgeException()		return false end
function modifier_chicken_suicide:IsHidden()				return true end
function modifier_chicken_suicide:GetAttributes()			return MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end

--------------------------------------------------------------------------------

function modifier_chicken_suicide:OnCreated(kv)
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

function modifier_chicken_suicide:OnDestroy()
	if IsClient() then return end
	local hParent = self:GetParent()
	local vOrigin = hParent:GetAbsOrigin()
	hParent:RemoveHorizontalMotionController( self )
	hParent:RemoveVerticalMotionController( self )

	if not hParent:IsAlive() then return end
	
	local nBlastFx = ParticleManager:CreateParticle("particles/units/heroes/hero_techies/techies_blast_off.vpcf", PATTACH_WORLDORIGIN, nil)
	ParticleManager:SetParticleControl(nBlastFx, 0, GetGroundPosition(vOrigin, nil))
	ParticleManager:ReleaseParticleIndex(nBlastFx)
	hParent:EmitSound("Hero_Techies.Suicide")

	self:ApplySuicideDamage()

	GridNav:DestroyTreesAroundPoint(hParent:GetAbsOrigin(), 400, false)
end

--------------------------------------------------------------------------------

function modifier_chicken_suicide:OnHorizontalMotionInterrupted()
	if IsServer() then self:Destroy() end
end

--------------------------------------------------------------------------------

function modifier_chicken_suicide:OnVerticalMotionInterrupted()
	if IsServer() then self:Destroy() end
end

--------------------------------------------------------------------------------


function modifier_chicken_suicide:CheckState()
	return {
		[MODIFIER_STATE_STUNNED] = true,
		[MODIFIER_STATE_NO_UNIT_COLLISION] = true
	}
end

--------------------------------------------------------------------------------

function modifier_chicken_suicide:UpdateHorizontalMotion(hParent, dt)
	if IsServer() then
		hParent:SetAbsOrigin( hParent:GetAbsOrigin() + self.flSpeed * self.vDirection * dt )
		GridNav:DestroyTreesAroundPoint(hParent:GetAbsOrigin(), 200, false)
		if (hParent:GetAbsOrigin() - self.vOriginalPosition):Length2D() >= self.flDistanceToWalk then
			self:Destroy()
		end
	end
end

--------------------------------------------------------------------------------

function modifier_chicken_suicide:UpdateVerticalMotion(hParent, dt)
	if IsClient() then return end
	hParent:SetAbsOrigin( hParent:GetAbsOrigin() + Vector(0, 0, self.vertical_velocity) * dt )

	self.vertical_velocity = self.vertical_velocity + (self.vertical_acceleration * dt)
end

--------------------------------------------------------------------------------

function modifier_chicken_suicide:ApplySuicideDamage()
	local hParent = self:GetParent()
	local vOrigin = hParent:GetAbsOrigin()
	local hAbility = self:GetAbility()
	local flDuration = hAbility:GetSpecialValueFor("stun_duration")


	local hDamageTable = {
		victim = hParent,
		attacker = hParent,
		damage = hAbility:GetSpecialValueFor("damage"),
		damage_type = DAMAGE_TYPE_PURE,
		ability = hAbility
	}

	local hEnemies = FindUnitsInRadius(hParent:GetTeamNumber(), vOrigin, nil, hAbility:GetSpecialValueFor("radius"), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false )
	for _, hEnemy in pairs(hEnemies) do
		hEnemy:AddNewModifier(hParent, hAbility, "modifier_stunned", {duration = flDuration * (1 - hEnemy:GetStatusResistance())})

		hDamageTable.victim = hEnemy
		ApplyDamage(hDamageTable)
	end

	
	local nFeathersFX =	ParticleManager:CreateParticle("particles/econ/courier/courier_cluckles/courier_cluckles_ambient_death.vpcf", PATTACH_WORLDORIGIN, nil)
	ParticleManager:SetParticleControl(nFeathersFX, 0, hParent:GetOrigin())
	ParticleManager:ReleaseParticleIndex(nFeathersFX)
	

	hParent:ForceKill(false)
end

--------------------------------------------------------------------------------

function modifier_chicken_suicide:GetEffectName()
	return "particles/econ/courier/courier_cluckles/courier_cluckles_ambient_flying.vpcf"
end