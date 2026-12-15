-- todo: follow owner's front when moving instead of random
--------------------------------------------------------------------------------
if modifier_donator_pet == nil then modifier_donator_pet = class({}) end

function modifier_donator_pet:IsHidden()		return true end
function modifier_donator_pet:IsPurgable()		return false end
function modifier_donator_pet:RemoveOnDeath()	return false end
function modifier_donator_pet:IsPermanent()		return true end
function modifier_donator_pet:GetAttributes()	return MODIFIER_ATTRIBUTE_NONE end
--------------------------------------------------------------------------------

function modifier_donator_pet:OnCreated()
	if not IsServer() then return end
	if not self:GetParent():IsAlive() then self:Destroy() end

	self.vBrokenHeroes = {
		["npc_dota_hero_terrorblade"] = true,
		["npc_dota_hero_crystal_maiden"] = true,
		["npc_dota_hero_lina"] = true,
		["npc_dota_hero_pudge"] = true
	}

	self.runningDelay = 8
	self.idleDelay = 37

	self.parent = self:GetParent()
	self.owner = self.parent:GetOwner()
	self.move = self.runningDelay
	self.idle = 0

	Timers:CreateTimer(self.idleDelay, function()
		if self and not self:IsNull() then
			self.idleDelay = math.random(20, 37)
			return self.idleDelay
		end
	end)

	self:StartIntervalThink(0.2)
	self:OnIntervalThink()
end

--------------------------------------------------------------------------------

function modifier_donator_pet:OnIntervalThink()
	if not IsServer() then return end
	local distance = CalcDistanceBetweenEntityOBB(self.owner, self.parent) * 1.4
	self.parent:SetBaseMoveSpeed(math.max(distance,175))

	if distance > 1500 then
		self:Call()
		self:Move()
	elseif distance > 600 then
		self.parent:MoveToNPC(self.owner)
	else
		if not self.owner:IsMoving() then 
			if self.move ~= self.runningDelay then 
				self.move = self.runningDelay 
			end
			if self.idle < self.idleDelay then self.idle = self.idle +1 return end
				self:Move()
				self.idle = 0	
		else
			if self.move < self.runningDelay then self.move = self.move +1 return end
			self:Move()
			self.move = 0
		end
	end
end

--------------------------------------------------------------------------------

function modifier_donator_pet:Move()
	if not self.parent:IsAlive() then self:Destroy() end
	ExecuteOrderFromTable({
		OrderType = DOTA_UNIT_ORDER_MOVE_TO_POSITION,
		UnitIndex = self.parent:entindex(),
		Position = self.owner:GetOrigin() + self:TrueRandomVector(120, 225)
	})
end

--------------------------------------------------------------------------------

function modifier_donator_pet:Call()
	self:AppearEffect(self.parent:GetOrigin(), PATTACH_ABSORIGIN, "particles/patreon/pets/pet_blink_start.vpcf")
	Timers:CreateTimer(FrameTime(), function()
		FindClearSpaceForUnit(self.parent, self.owner:GetOrigin() + self:TrueRandomVector(120, 300), true)
		self:AppearEffect(self.parent:GetOrigin(), PATTACH_ABSORIGIN_FOLLOW, "particles/patreon/pets/pet_blink_end.vpcf")
	end)
end

--------------------------------------------------------------------------------

function modifier_donator_pet:AppearEffect(position, attach, pfx)
	ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle(pfx, attach, self.parent))
end

--------------------------------------------------------------------------------

function modifier_donator_pet:TrueRandomVector(min, max)
	return RandomVector(RandomInt(min, max))
end

--------------------------------------------------------------------------------

function modifier_donator_pet:DeclareFunctions()
	local funcs = {
		MODIFIER_EVENT_ON_DEATH,
		MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_PHYSICAL,
		MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_MAGICAL,
		MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_PURE,
	}

	return funcs
end

--------------------------------------------------------------------------------

function modifier_donator_pet:OnDeath(params)
	if IsServer() then
		local hUnit = params.unit
		local hParent = self:GetParent()

		if hUnit == hParent and string.find(hParent:GetUnitName(), "hero") then
			UTIL_Remove(hParent)
		end
	end
end

--------------------------------------------------------------------------------

function modifier_donator_pet:CheckState()
	local state = {
		[MODIFIER_STATE_OUT_OF_GAME] = true,
		[MODIFIER_STATE_INVULNERABLE] = true,
		[MODIFIER_STATE_UNSELECTABLE] = true,
		[MODIFIER_STATE_NOT_ON_MINIMAP] = true,
		[MODIFIER_STATE_NO_UNIT_COLLISION] = true,
		[MODIFIER_STATE_NO_HEALTH_BAR] = true,
		[MODIFIER_STATE_SILENCED] = true,
		[MODIFIER_STATE_MUTED] = true,
		[MODIFIER_STATE_DISARMED] = true,
		[MODIFIER_STATE_ATTACK_IMMUNE] = true,
		[MODIFIER_STATE_PASSIVES_DISABLED] = true,
		[MODIFIER_STATE_UNTARGETABLE] = true,
		[MODIFIER_STATE_UNSLOWABLE] = true,
		[MODIFIER_STATE_CANNOT_BE_MOTION_CONTROLLED] = true,
	}

	if self.vBrokenHeroes[self:GetParent():GetUnitName()] then
		state[MODIFIER_STATE_OUT_OF_GAME] = false  --this is removing some particles
	end

	return state
end

--------------------------------------------------------------------------------

function modifier_donator_pet:GetAbsoluteNoDamagePhysical()
	return 1
end

--------------------------------------------------------------------------------

function modifier_donator_pet:GetAbsoluteNoDamageMagical()
	return 1
end

--------------------------------------------------------------------------------

function modifier_donator_pet:GetAbsoluteNoDamagePure()
	return 1
end