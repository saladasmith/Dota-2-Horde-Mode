LinkLuaModifier("modifier_bounty_hunter_horde_big_game_hunter", "heroes/hero_bounty_hunter/bounty_hunter_horde_big_game_hunter", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------

if bounty_hunter_horde_big_game_hunter == nil then
	bounty_hunter_horde_big_game_hunter = class({})
end

--------------------------------------------------------------------------------

function bounty_hunter_horde_big_game_hunter:GetIntrinsicModifierName()
	return "modifier_bounty_hunter_horde_big_game_hunter"
end

--------------------------------------------------------------------------------

modifier_bounty_hunter_horde_big_game_hunter = class({})

function modifier_bounty_hunter_horde_big_game_hunter:IsHidden() 		return true end
function modifier_bounty_hunter_horde_big_game_hunter:IsPurgable() 		return false end

--------------------------------------------------------------------------------

function modifier_bounty_hunter_horde_big_game_hunter:OnCreated(kv)
	local hAbility = self:GetAbility()

	self.nRadius = hAbility:GetSpecialValueFor("range")
	self.nValue = hAbility:GetSpecialValueFor("gold_value")
	self.nChance = hAbility:GetSpecialValueFor("gold_chance")
end

--------------------------------------------------------------------------------

function modifier_bounty_hunter_horde_big_game_hunter:OnRefresh()
	self:OnCreated()
end

--------------------------------------------------------------------------------

function modifier_bounty_hunter_horde_big_game_hunter:DeclareFunctions()
	return {MODIFIER_EVENT_ON_DEATH}
end

--------------------------------------------------------------------------------

function modifier_bounty_hunter_horde_big_game_hunter:OnDeath(params)
	if IsClient()  then return end
	local hUnit = params.unit
	local hAbility = self:GetAbility()
	local hCaster = self:GetCaster()

	if not hUnit or not hAbility or (hUnit:GetAbsOrigin() - hCaster:GetAbsOrigin()):Length2D() > self.nRadius then
		return 0
	end

	if RollPseudoRandomPercentage(self.nChance, DOTA_PSEUDO_RANDOM_CUSTOM_GAME_1, hCaster) then
		local hBag = CreateItem("item_gold_bag_bounty_track", nil, nil)
		local vEndPos = hUnit:GetAbsOrigin() + RandomVector(50)

		hBag:SetCurrentCharges(self.nValue)
		CreateItemOnPositionForLaunch(hUnit:GetAbsOrigin(), hBag)
		hBag:LaunchLoot(false, 200, 0.5, vEndPos, nil)
		
		AddBags({caster = hCaster, max_distance = 1300, max_duration = 0.5})

		EmitSoundOnLocationWithCaster(vEndPos, "Item.DropRingShop", hCaster)
	end
end