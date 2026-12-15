LinkLuaModifier("modifier_item_cursed_rapier", 					"items/item_cursed_rapier", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_cursed_rapier_curse", 			"items/item_cursed_rapier", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_cursed_rapier_curse_active", 	"items/item_cursed_rapier", LUA_MODIFIER_MOTION_NONE)
-----------------------------------------------------------------------------------------------------------

if item_cursed_rapier == nil then item_cursed_rapier = class({}) end

-----------------------------------------------------------------------------------------------------------

function item_cursed_rapier:Precache( context )
	PrecacheResource("particle", "particles/items/cursed_rapier_curse.vpcf", context)
	PrecacheResource("particle", "particles/items_fx/cursed_projectile.vpcf", context)
end

-----------------------------------------------------------------------------------------------------------

function item_cursed_rapier:GetIntrinsicModifierName()
	return "modifier_item_cursed_rapier" 
end

-----------------------------------------------------------------------------------------------------------

function item_cursed_rapier:OnToggle()
	local hCaster = self:GetCaster()
	local sModifier = "modifier_item_cursed_rapier_curse"

	if hCaster:HasModifier(sModifier) then
		hCaster:RemoveModifierByName(sModifier)
		EmitSoundOn("CursedRapier.DeActivate", hCaster)
		self:UseResources(false, false, false, true)
	else
		hCaster:AddNewModifier(hCaster, self, sModifier, {duration = -1})
		EmitSoundOn("CursedRapier.Activate", hCaster)
		self:UseResources(false, false, false, true)
	end

	Timers:CreateTimer(1, function() 
		if RollPseudoRandom(15, self) then
			self:ToggleAbility()
			EmitSoundOn("CursedRapier.Haunt", hCaster)
		end
	end)
end

-----------------------------------------------------------------------------------------------------------

if modifier_item_cursed_rapier == nil then modifier_item_cursed_rapier = class({}) end

-----------------------------------------------------------------------------------------------------------

function modifier_item_cursed_rapier:IsHidden()			return true end
function modifier_item_cursed_rapier:IsPurgable()		return false end
function modifier_item_cursed_rapier:RemoveOnDeath()	return false end
function modifier_item_cursed_rapier:GetAttributes()	return MODIFIER_ATTRIBUTE_MULTIPLE end

-----------------------------------------------------------------------------------------------------------

function modifier_item_cursed_rapier:OnCreated()
	local hAbility = self:GetAbility()
	self.nBonusDamage = hAbility:GetSpecialValueFor("bonus_damage")

	if IsServer() then
		self.nChance = 9
		self:StartIntervalThink(4)
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_cursed_rapier:OnIntervalThink()
	if RollPseudoRandom(self.nChance, self:GetAbility()) then
		local hParent = self:GetParent()

		if hParent:IsAlive() then
			EmitSoundOn("CursedRapier.Haunt", hParent)
			local func = math.random(1,4)
			if func == 1 then
				self:CursedDrop()
			elseif func == 2 then 
				self:CursedMove()
			elseif func == 3 then 
				self:CursedTeleport()
			elseif not hParent:HasModifier("modifier_item_cursed_rapier_curse") then
				self:CursedToggle()
			end
		elseif hParent:IsRealHero() and not hParent:IsClone() and not hParent:IsTempestDouble() and not hParent:IsMonkeyClone() then
			if hParent:GetBuybackCost(false) < hParent:GetGold() then
				self:CursedBuyback()
				EmitSoundOn("CursedRapier.Haunt", hParent)
			end
		end
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_cursed_rapier:DeclareFunctions()
	return {MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE}
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_cursed_rapier:GetModifierPreAttack_BonusDamage()
	return self.nBonusDamage
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_cursed_rapier:CursedDrop()
	local hParent = self:GetParent()
    local hItem = hParent:GetItemInSlot(RandomInt(DOTA_ITEM_SLOT_1, DOTA_ITEM_SLOT_6))
    local nAttempts = 0

    while not hItem and nAttempts < 10 do
    	nAttempts = nAttempts + 1
    	hItem = hParent:GetItemInSlot(RandomInt(DOTA_ITEM_SLOT_1, DOTA_ITEM_SLOT_6))
    end

    local hOrder = {
		UnitIndex = hParent:entindex(),
		OrderType = DOTA_UNIT_ORDER_DROP_ITEM,
		Position = hParent:GetOrigin(),
		AbilityIndex = hItem:entindex(),
	}

	ExecuteOrderFromTable(hOrder)
	hParent:AddNewModifier(hParent, self:GetAbility(), "modifier_item_cursed_rapier_curse_active", {duration = 1})
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_cursed_rapier:CursedMove()
	local hParent = self:GetParent()

    local hOrder = {
		OrderType = DOTA_UNIT_ORDER_MOVE_TO_POSITION,
		UnitIndex = hParent:entindex(),
		Position = hParent:GetOrigin() + RandomVector(2000)
	}

	ExecuteOrderFromTable(hOrder)
	hParent:AddNewModifier(hParent, self:GetAbility(), "modifier_item_cursed_rapier_curse_active", {duration = 1})
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_cursed_rapier:CursedTeleport()
	local hParent = self:GetParent()

	hParent:AddItemByName("item_horde_tpscroll")
	local hScroll = hParent:FindItemInInventory("item_horde_tpscroll")

	if hScroll then
		if not hScroll:IsCooldownReady() then hScroll:EndCooldown() end
	end

	local hOrder = {
		UnitIndex = hParent:entindex(),
		OrderType = DOTA_UNIT_ORDER_CAST_POSITION,
		Position = hParent:GetOrigin() + RandomVector(10000),
		AbilityIndex = hScroll:entindex(),
	}

	ExecuteOrderFromTable(hOrder)
	hParent:AddNewModifier(hParent, self:GetAbility(), "modifier_item_cursed_rapier_curse_active", {duration = 1})
	
	if hParent:HasModifier("modifier_item_boots_of_travel") or hParent:HasModifier("modifier_item_boots_of_travel_2") then
		hParent:FindItemInInventory("item_horde_tpscroll"):SpendCharge(FrameTime())
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_cursed_rapier:CursedToggle()
    self:GetAbility():ToggleAbility()
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_cursed_rapier:CursedBuyback()
	local hParent = self:GetParent()

    local hOrder = {
		UnitIndex = hParent:entindex(),
		OrderType = DOTA_UNIT_ORDER_BUYBACK,
	}

	ExecuteOrderFromTable(hOrder)
	hParent:AddNewModifier(hParent, self:GetAbility(), "modifier_item_cursed_rapier_curse_active", {duration = 1})
end

-----------------------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------------------------------------------------------

if modifier_item_cursed_rapier_curse == nil then modifier_item_cursed_rapier_curse = class({}) end

-----------------------------------------------------------------------------------------------------------

function modifier_item_cursed_rapier_curse:IsHidden()		return false end
function modifier_item_cursed_rapier_curse:IsPurgable()		return false end
function modifier_item_cursed_rapier_curse:RemoveOnDeath()	return true end
function modifier_item_cursed_rapier_curse:GetAttributes()	return MODIFIER_ATTRIBUTE_NONE end

-----------------------------------------------------------------------------------------------------------

function modifier_item_cursed_rapier_curse:OnCreated()
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()

	self.nHealthReductionPct = -hAbility:GetSpecialValueFor("health_reduction_pct")
	self.nOutgoingDamagePct = hAbility:GetSpecialValueFor("outgoing_damage_pct_melee")

	if not hParent:IsMeleeAttacker() then
		self.nOutgoingDamagePct = hAbility:GetSpecialValueFor("outgoing_damage_pct_ranged")
	end

	if IsServer() then
		self:StartIntervalThink(FrameTime())
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_cursed_rapier_curse:OnIntervalThink()
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()

	if hParent == nil or hAbility == nil or hAbility:GetItemState() ~= 1 or not hParent:HasItemInInventory("item_cursed_rapier") or not hParent:IsAlive() then
		self:Destroy()
		return
	end

	self:GetParent():CalculateStatBonus(true)
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_cursed_rapier_curse:OnDestroy()
	if IsServer() then
		self:GetParent():CalculateStatBonus(true)
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_cursed_rapier_curse:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE,
    	MODIFIER_PROPERTY_PROJECTILE_NAME,
		MODIFIER_PROPERTY_EXTRA_HEALTH_PERCENTAGE
	}
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_cursed_rapier_curse:GetModifierTotalDamageOutgoing_Percentage()
	return self.nOutgoingDamagePct
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_cursed_rapier_curse:GetModifierExtraHealthPercentage()
	return self.nHealthReductionPct
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_cursed_rapier_curse:GetModifierProjectileName()
	if self:CanUseProjectile() then
		return "particles/items_fx/cursed_projectile.vpcf"
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_cursed_rapier_curse:CanUseProjectile()
	local hAttacker = self:GetParent()

	if hAttacker:HasModifier("modifier_item_horde_lance") then
		local hLanceModifier = hAttacker:FindModifierByName("modifier_item_horde_lance")
		if hLanceModifier.split_shot_target == true and hLanceModifier.global_apply_modifiers == false then 
			return false
		end
	end

	return true
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_cursed_rapier_curse:GetEffectName()
	return "particles/items/cursed_rapier_curse.vpcf"
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_cursed_rapier_curse:GetTexture()
	return "item_cursed_rapier"
end

-----------------------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------------------------------------------------------

if modifier_item_cursed_rapier_curse_active == nil then modifier_item_cursed_rapier_curse_active = class({}) end

-----------------------------------------------------------------------------------------------------------

function modifier_item_cursed_rapier_curse_active:IsHidden()		return false end
function modifier_item_cursed_rapier_curse_active:IsPurgable()		return true end
function modifier_item_cursed_rapier_curse_active:RemoveOnDeath()	return true end
function modifier_item_cursed_rapier_curse_active:GetAttributes()	return MODIFIER_ATTRIBUTE_NONE end

-----------------------------------------------------------------------------------------------------------

function modifier_item_cursed_rapier_curse_active:CheckState()	
	return {
		[MODIFIER_STATE_COMMAND_RESTRICTED] = true,
		[MODIFIER_STATE_FEARED] = true
	}
end