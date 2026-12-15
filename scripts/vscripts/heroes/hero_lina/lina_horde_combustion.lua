LinkLuaModifier("modifier_lina_horde_combustion", 	"heroes/hero_lina/lina_horde_combustion", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_lina_horde_overheat", 	"heroes/hero_lina/lina_horde_combustion", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------

if lina_horde_combustion == nil then
	lina_horde_combustion = class({})
end

--------------------------------------------------------------------------------

function lina_horde_combustion:GetIntrinsicModifierName()
	return "modifier_lina_horde_combustion"
end

--------------------------------------------------------------------------------

if modifier_lina_horde_combustion == nil then
	modifier_lina_horde_combustion = class({})
end

--------------------------------------------------------------------------------

function modifier_lina_horde_combustion:IsHidden()	return true end

--------------------------------------------------------------------------------

function modifier_lina_horde_combustion:OnCreated()
	if IsClient() then return end
	local hAbility = self:GetAbility()

	self.nDuration = hAbility:GetSpecialValueFor("duration")
end

--------------------------------------------------------------------------------

function modifier_lina_horde_combustion:DeclareFunctions()
	return {MODIFIER_EVENT_ON_TAKEDAMAGE}
end

--------------------------------------------------------------------------------

function modifier_lina_horde_combustion:OnTakeDamage(event)
	if not IsServer() then return end
	local hAttacker = event.attacker
	local hTarget = event.unit
	local hInflictor = event.inflictor
	local hAbility = self:GetAbility()
	local nType = event.damage_type
	local nCategory = event.damage_category
	
	if hAttacker ~= self:GetParent() or not hAbility or not hInflictor or hInflictor:IsItem() or hInflictor == hAbility then return end
	if nCategory ~= DOTA_DAMAGE_CATEGORY_SPELL or nType ~= DAMAGE_TYPE_MAGICAL then return end
	if bit.band(event.damage_flags, DOTA_DAMAGE_FLAG_NO_DIRECTOR_EVENT) == DOTA_DAMAGE_FLAG_NO_DIRECTOR_EVENT or bit.band(event.damage_flags, DOTA_DAMAGE_FLAG_REFLECTION) == DOTA_DAMAGE_FLAG_REFLECTION or bit.band(event.damage_flags, DOTA_DAMAGE_FLAG_HPLOSS) == DOTA_DAMAGE_FLAG_HPLOSS then return end

	hTarget:AddNewModifier(hAttacker, hAbility, "modifier_lina_horde_overheat", {duration = self.nDuration * (1 - hTarget:GetStatusResistance()), damage = event.damage})
end

--------------------------------------------------------------------------------

if modifier_lina_horde_overheat == nil then
	modifier_lina_horde_overheat = class({})
end

--------------------------------------------------------------------------------

function modifier_lina_horde_overheat:OnCreated(kv)
	if IsClient() then return end
	local hAbility = self:GetAbility()

	self.nDamageCounter = kv.damage
	self.nThreshold = hAbility:GetSpecialValueFor("damage_threshold")
	self.nRadius = hAbility:GetSpecialValueFor("damage_aoe")

	self.tDamageTable = {
		attacker = self:GetCaster(),
		victim = nil,
		damage = hAbility:GetSpecialValueFor("damage"),
		damage_type = DAMAGE_TYPE_MAGICAL,
		ability = hAbility
	}

	while self.nDamageCounter >= self.nThreshold do
		self.nDamageCounter = math.max(0, self.nDamageCounter - self.nThreshold)
		self:Combust()
	end
end

--------------------------------------------------------------------------------

function modifier_lina_horde_overheat:OnRefresh(kv)
	if IsClient() then return end
	self.nDamageCounter = self.nDamageCounter + kv.damage

	while self.nDamageCounter >= self.nThreshold do
		self.nDamageCounter = math.max(0, self.nDamageCounter - self.nThreshold)
		self:Combust()
	end
end

--------------------------------------------------------------------------------

function modifier_lina_horde_overheat:Combust()
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()

	local hEnemies = FindUnitsInRadius(hParent:GetTeamNumber(), hParent:GetOrigin(), hParent, self.nRadius, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, true)

	for _, hEnemy in pairs(hEnemies) do
		if hEnemy ~= hParent then
			self.tDamageTable.victim = hEnemy
			ApplyDamage(self.tDamageTable)
			hEnemy:EmitSound("Hero_Lina.Overheat.Explosion")
		end
	end	
end