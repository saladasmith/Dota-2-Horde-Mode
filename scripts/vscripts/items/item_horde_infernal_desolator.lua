LinkLuaModifier("modifier_item_horde_infernal_desolator", 			"items/item_horde_infernal_desolator.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_horde_infernal_desolator_debuff", 	"items/item_horde_infernal_desolator.lua", LUA_MODIFIER_MOTION_NONE)
--------------------------------------------------------------------------------------------------------

if item_horde_infernal_desolator == nil then item_horde_infernal_desolator = class({}) end

if GameRules.DesoChargeKeeper == nil then
    GameRules.DesoChargeKeeper = {}
end

------------------------------------------------------------------------------------------

function item_horde_infernal_desolator:Spawn()
	if IsServer() then
		self.nExtraStacks = 0
	end
end

------------------------------------------------------------------------------------------

function item_horde_infernal_desolator:GetIntrinsicModifierName()
	return "modifier_item_horde_infernal_desolator" 
end

----------------------------------------------------------------------------------------------------

if modifier_item_horde_infernal_desolator == nil then modifier_item_horde_infernal_desolator = class({}) end

------------------------------------------------------------------------------------------

function modifier_item_horde_infernal_desolator:IsHidden()		return self:GetStackCount() == 0 end
function modifier_item_horde_infernal_desolator:IsPurgable()	return false end
function modifier_item_horde_infernal_desolator:RemoveOnDeath()	return false end
function modifier_item_horde_infernal_desolator:GetAttributes()	return MODIFIER_ATTRIBUTE_MULTIPLE end

------------------------------------------------------------------------------------------

function modifier_item_horde_infernal_desolator:AllowIllusionDuplicate()
	return false
end

------------------------------------------------------------------------------------------

function modifier_item_horde_infernal_desolator:OnCreated()
	local hParent = self:GetParent()
	local hAbility = self:GetAbility()

	self.corruption_duration = hAbility:GetSpecialValueFor("corruption_duration")
	self.duration = hAbility:GetSpecialValueFor("stack_duration")
	self.nMaxStacks = hAbility:GetSpecialValueFor("max_stacks")
	self.nDamage = hAbility:GetSpecialValueFor("bonus_damage")
	self.nKillBonus = hAbility:GetSpecialValueFor("bonus_damage_per_kill")
	self.nRequiredKills = hAbility:GetSpecialValueFor("kills_per_step")
	self.nMaxDamage = hAbility:GetSpecialValueFor("max_damage")

	if IsServer() then
		if hParent:IsIllusion() then
			self:Destroy()
			return
		end

		if hParent:GetUnitName() == "npc_dota_witch_doctor_death_ward_horde" then
			self.hWD = PlayerResource:GetSelectedHeroEntity(hParent:GetPlayerOwnerID())
		end

		if hAbility.nExtraStacks > 0 then
			self:SetStackCount(hAbility.nExtraStacks)
		end

		if hParent:IsRealHero() and not hParent:IsTempestDouble() and not GameRules.DesoChargeKeeper[hParent:GetPlayerOwnerID()] then
			GameRules.DesoChargeKeeper[hParent:GetPlayerOwnerID()] = 0
		end

		if hParent:IsRealHero() and (self.hWD or hAbility:GetCurrentCharges() == 0) then
			hAbility:SetCurrentCharges(math.min(self.nMaxDamage, GameRules.DesoChargeKeeper[hParent:GetPlayerOwnerID()]))
			
			if self.hWD then
				self:SetStackCount(self.hWD:FindModifierByName(self:GetName()):GetStackCount())
			end
		end

		self.nStreak = 0
	end
end

------------------------------------------------------------------------------------------

function modifier_item_horde_infernal_desolator:OnDestroy()
	if IsServer() then
		local hAbility = self:GetAbility()

		if hAbility then
			hAbility.nExtraStacks = self:GetStackCount()
		end
	end
end

------------------------------------------------------------------------------------------

function modifier_item_horde_infernal_desolator:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_PROJECTILE_NAME,
		MODIFIER_EVENT_ON_ATTACK_LANDED,
		MODIFIER_EVENT_ON_DEATH,
		MODIFIER_PROPERTY_TOOLTIP,
		MODIFIER_PROPERTY_TOOLTIP2
	}
end

------------------------------------------------------------------------------------------

function modifier_item_horde_infernal_desolator:OnTooltip()
	if self:GetAbility() then
		return self:GetStackCount() * self:GetAbility():GetSpecialValueFor("stack_reduction")
	end
end

------------------------------------------------------------------------------------------

function modifier_item_horde_infernal_desolator:OnTooltip2()
	if self:GetAbility() then
		return self:GetAbility():GetSecondaryCharges()
	end
end

------------------------------------------------------------------------------------------

function modifier_item_horde_infernal_desolator:GetModifierProjectileName()
	if self:CanUseProjectile() then
		return "particles/items_fx/desolator_projectile.vpcf"
	end
end

------------------------------------------------------------------------------------------

function modifier_item_horde_infernal_desolator:CanUseProjectile()
	local hAttacker = self:GetParent()

	if hAttacker:HasModifier("modifier_item_horde_lance") then
		local lance_mod = hAttacker:FindModifierByName("modifier_item_horde_lance")
		if lance_mod.split_shot_target == true and lance_mod.global_apply_modifiers == false then 
			return false
		end
	end

	return true
end

------------------------------------------------------------------------------------------

function modifier_item_horde_infernal_desolator:GetModifierPreAttack_BonusDamage()
	return self.nDamage + self:GetAbility():GetCurrentCharges()
end 

------------------------------------------------------------------------------------------

function modifier_item_horde_infernal_desolator:OnAttackLanded(params)
	if IsServer() then
		local hAbility = self:GetAbility()
		local hAttacker = params.attacker
		local hTarget = params.target

		if hAbility and hAttacker == self:GetParent() and hTarget then
			hTarget:AddNewModifier(hAttacker, hAbility, "modifier_item_horde_infernal_desolator_debuff", {duration = self.corruption_duration * (1 - hTarget:GetStatusResistance())})
			EmitSoundOn("Item_Desolator.Target", hTarget)
		end
	end
end

------------------------------------------------------------------------------------------

function modifier_item_horde_infernal_desolator:OnDeath(params)
	if IsServer() then
		local hAttacker = params.attacker
		local hTarget = params.unit
		local hAbility = self:GetAbility()

		if hAttacker == nil or hTarget == nil or hAbility == nil then
			return 0
		end

		if hTarget == self:GetParent() then
			Timers:CreateTimer(0.07, function()
				if self and not self:IsNull() and not hTarget:IsReincarnating() then
					local nCurrentStacks = self:GetStackCount()
					local nNewStacks = nCurrentStacks - (nCurrentStacks * hAbility:GetSpecialValueFor("stack_death_loss") / 100)
					self:SetStackCount(nNewStacks)
				end
			end)

			return 0
		end

		if hTarget:IsBuilding() or hTarget:IsOther() or hTarget:GetTeamNumber() == hAttacker:GetTeamNumber() then
			return 0
		end


		if hAttacker == self:GetParent() then
			local nCharges = hAbility:GetCurrentCharges()
			self.nStreak = self.nStreak + 1
			
			if nCharges < self.nMaxDamage and self.nStreak == self.nRequiredKills then
				self.nStreak = 0
				hAbility:SetCurrentCharges(math.min(nCharges + self.nKillBonus, self.nMaxDamage))

				if self.hWD then
					self.hWD:FindModifierByName(self:GetName()):GetAbility():SetCurrentCharges(hAbility:GetCurrentCharges())
				end

				if hAttacker:IsRealHero() then
					GameRules.DesoChargeKeeper[hAttacker:GetPlayerOwnerID()] = hAbility:GetCurrentCharges()
				end
			end

			if self:GetStackCount() < self.nMaxStacks then
				self:IncrementStackCount()

				if self.hWD then
					self.hWD:FindModifierByName(self:GetName()):IncrementStackCount()
				end
			end
		end
	end
end

------------------------------------------------------------------------------------------

function modifier_item_horde_infernal_desolator:GetTexture()	
	return "item_infernal_desolator"
end

----------------------------------------------------------------------------------------------------

if modifier_item_horde_infernal_desolator_debuff == nil then modifier_item_horde_infernal_desolator_debuff = class({}) end

------------------------------------------------------------------------------------------

function modifier_item_horde_infernal_desolator_debuff:IsHidden()		return false end
function modifier_item_horde_infernal_desolator_debuff:IsDebuff()		return true end
function modifier_item_horde_infernal_desolator_debuff:IsPurgable()		return false end
function modifier_item_horde_infernal_desolator_debuff:RemoveOnDeath()	return false end
function modifier_item_horde_infernal_desolator_debuff:GetAttributes()	return MODIFIER_ATTRIBUTE_NONE end

------------------------------------------------------------------------------------------

function modifier_item_horde_infernal_desolator_debuff:OnCreated()
	if IsServer() then
		self.reduction = self:GetAbility():GetSpecialValueFor("corruption_armor")
		self.stack_reduction = self:GetAbility():GetSpecialValueFor("stack_reduction")
		self.extra = self:GetCaster():FindModifierByName("modifier_item_horde_infernal_desolator")
		if self.extra ~= nil then 
			self.extra = self.extra:GetStackCount()
		end
		self.total = (self.reduction + (self.stack_reduction * self.extra)) * -1
		self:SetHasCustomTransmitterData(true)
	end
end

------------------------------------------------------------------------------------------

function modifier_item_horde_infernal_desolator_debuff:OnRefresh()
	if not IsServer() then return end
	self.extra = self:GetCaster():FindModifierByName("modifier_item_horde_infernal_desolator")
	if self.extra ~= nil then
		self.extra = self.extra:GetStackCount()
	end
	self.total = (self.reduction + (self.stack_reduction * self.extra)) * -1
	self:SetHasCustomTransmitterData(true)
end

------------------------------------------------------------------------------------------

function modifier_item_horde_infernal_desolator_debuff:AddCustomTransmitterData( )
    return {total = self.total}
end

------------------------------------------------------------------------------------------

function modifier_item_horde_infernal_desolator_debuff:HandleCustomTransmitterData( data )
    self.total = data.total
end

------------------------------------------------------------------------------------------

function modifier_item_horde_infernal_desolator_debuff:DeclareFunctions()
	return {MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS}
end

------------------------------------------------------------------------------------------

function modifier_item_horde_infernal_desolator_debuff:GetModifierPhysicalArmorBonus()
	return self.total
end

------------------------------------------------------------------------------------------

function modifier_item_horde_infernal_desolator_debuff:GetTexture()	
	return "item_infernal_desolator"
end