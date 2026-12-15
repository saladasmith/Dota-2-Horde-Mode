LinkLuaModifier("modifier_skywrath_mage_horde_shield_of_the_scion", 	"heroes/hero_skywrath_mage/skywrath_mage_horde_shield_of_the_scion", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_skywrath_mage_horde_shield_barrier", 			"heroes/hero_skywrath_mage/skywrath_mage_horde_shield_of_the_scion", LUA_MODIFIER_MOTION_NONE)
--------------------------------------------------------------------------------

skywrath_mage_horde_shield_of_the_scion = class({})

--------------------------------------------------------------------------------

function skywrath_mage_horde_shield_of_the_scion:Spawn()
	if IsClient() then return end
	self:SetLevel(1)
	Timers:CreateTimer(0.1, function()
		local hPlayerHero = PlayerResource:GetSelectedHeroEntity(self:GetCaster():GetPlayerOwnerID())

		if hPlayerHero.bSwappedAbilities then return end

		hPlayerHero.bSwappedAbilities = true
		
		self:SetHidden(false)
		
		if hPlayerHero:HasAbility("skywrath_mage_shield_of_the_scion") then hPlayerHero:RemoveAbility("skywrath_mage_shield_of_the_scion") end

		if hPlayerHero:HasAbility("skywrath_mage_staff_of_the_scion") then 
			hPlayerHero:AddAbility("skywrath_mage_horde_staff_of_the_scion")
			hPlayerHero:SwapAbilities("skywrath_mage_horde_staff_of_the_scion", "skywrath_mage_horde_shield_of_the_scion", true, false)
			hPlayerHero:RemoveAbility("skywrath_mage_staff_of_the_scion")
			hPlayerHero:RemoveAbilityByHandle(self)
		end
	end)
end

--------------------------------------------------------------------------------

function skywrath_mage_horde_shield_of_the_scion:GetIntrinsicModifierName()
    return "modifier_skywrath_mage_horde_shield_of_the_scion"
end

--------------------------------------------------------------------------------

modifier_skywrath_mage_horde_shield_of_the_scion = class({})

--------------------------------------------------------------------------------

function modifier_skywrath_mage_horde_shield_of_the_scion:IsPurgable()		return false end
function modifier_skywrath_mage_horde_shield_of_the_scion:IsHidden()		return true end

--------------------------------------------------------------------------------

function modifier_skywrath_mage_horde_shield_of_the_scion:OnCreated(kv)
	self.nDuration = self:GetAbility():GetSpecialValueFor("barrier_duration")
end


--------------------------------------------------------------------------------

function modifier_skywrath_mage_horde_shield_of_the_scion:DeclareFunctions()
	return {MODIFIER_EVENT_ON_TAKEDAMAGE}
end

--------------------------------------------------------------------------------

function modifier_skywrath_mage_horde_shield_of_the_scion:OnTakeDamage(event)
	if not IsServer() then return end
	local hAttacker = event.attacker
	local hTarget = event.unit
	local nCategory = event.damage_category 
	local hInflictor = event.inflictor

	if hAttacker ~= self:GetParent() or hAttacker:PassivesDisabled() or nCategory ~= DOTA_DAMAGE_CATEGORY_SPELL or not hInflictor or hInflictor:IsItem() then
		return
	end

	hAttacker:AddNewModifier(hAttacker, self:GetAbility(), "modifier_skywrath_mage_horde_shield_barrier", {duration = self.nDuration})
end

--------------------------------------------------------------------------------

modifier_skywrath_mage_horde_shield_barrier = class({})

--------------------------------------------------------------------------------

function modifier_skywrath_mage_horde_shield_barrier:OnCreated(kv)
	if IsClient() then return end

	local hAbility = self:GetAbility()
	local hParent = self:GetParent()

	self.nShieldValue = hAbility:GetSpecialValueFor("damage_barrier")
	self.nMaxShield = self.nShieldValue

	
	self:SetHasCustomTransmitterData(true)
end

--------------------------------------------------------------------------------

function modifier_skywrath_mage_horde_shield_barrier:OnRefresh(kv)
	if IsClient() then return end
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()
	
	self.nShieldValue = self.nShieldValue + hAbility:GetSpecialValueFor("damage_barrier")
	self.nMaxShield = math.max(self.nShieldValue, self.nMaxShield)

	self:SendBuffRefreshToClients()
end

--------------------------------------------------------------------------------

function modifier_skywrath_mage_horde_shield_barrier:AddCustomTransmitterData()
	return {
		nShieldValue = self.nShieldValue,
		nMaxShield = self.nMaxShield
	}
end

--------------------------------------------------------------------------------

function modifier_skywrath_mage_horde_shield_barrier:HandleCustomTransmitterData(data)
	self.nShieldValue = data.nShieldValue
	self.nMaxShield = data.nMaxShield
end

--------------------------------------------------------------------------------

function modifier_skywrath_mage_horde_shield_barrier:DeclareFunctions()
	return {MODIFIER_PROPERTY_INCOMING_DAMAGE_CONSTANT}
end

--------------------------------------------------------------------------------


function modifier_skywrath_mage_horde_shield_barrier:GetModifierIncomingDamageConstant(event)
	if IsServer() then		
		local nDamage = event.damage
		local nReduction = -self.nShieldValue

		self.nShieldValue = math.max(0, self.nShieldValue - nDamage)

		if self.nShieldValue <= 0 then
			self:Destroy()
		end

		self:SendBuffRefreshToClients()

		return nReduction
	else
		return event.report_max and self.nMaxShield or self.nShieldValue
	end
end