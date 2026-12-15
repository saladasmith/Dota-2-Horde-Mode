LinkLuaModifier( "modifier_item_horde_orb_of_venom", "items/item_horde_orb_of_venom.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_item_horde_orb_of_venom_poison", "items/item_horde_orb_of_venom.lua", LUA_MODIFIER_MOTION_NONE )


item_horde_orb_of_venom = class({})

function item_horde_orb_of_venom:GetIntrinsicModifierName()
	return "modifier_item_horde_orb_of_venom" 
end



modifier_item_horde_orb_of_venom = class({})

function modifier_item_horde_orb_of_venom:IsHidden()		return true end
function modifier_item_horde_orb_of_venom:IsPurgable()		return false end
function modifier_item_horde_orb_of_venom:RemoveOnDeath()	return false end
function modifier_item_horde_orb_of_venom:GetAttributes()	return MODIFIER_ATTRIBUTE_NONE end

function modifier_item_horde_orb_of_venom:OnCreated(kv)
	if not IsServer() then return end
    if not self:GetAbility() then return end
	self.max_stacks = self:GetAbility():GetSpecialValueFor("max_stacks")
	self.aoe = self:GetAbility():GetSpecialValueFor("poison_radius")
	self.duration = self:GetAbility():GetSpecialValueFor("poison_duration")
	self:SetHasCustomTransmitterData(true)
end

function modifier_item_horde_orb_of_venom:AddCustomTransmitterData( )
    return
    {
        max_stacks = self.max_stacks,
        aoe = self.aoe
    }
end

function modifier_item_horde_orb_of_venom:HandleCustomTransmitterData( data )
    self.max_stacks = data.max_stacks
    self.aoe = data.aoe
end

function modifier_item_horde_orb_of_venom:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_ATTACK_LANDED,
	}
end 


function modifier_item_horde_orb_of_venom:OnAttackLanded(params)
	if IsServer() then
		local hAttacker = params.attacker
		local hTarget = params.target
		local hAbility = self:GetAbility()

		if not hAbility or hAttacker ~= self:GetParent() or not hTarget or hTarget:IsBuilding() or hTarget:IsOther() then
			return 0
		end

		local enemies = FindUnitsInRadius( self:GetCaster():GetTeam(), hTarget:GetOrigin(), hTarget, self.aoe, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false )
		for _,enemy in pairs(enemies) do
			enemy:AddNewModifier(self:GetParent(), hAbility, "modifier_item_horde_orb_of_venom_poison", {duration = self.duration})
		end
	end
end



----------------------------------------------------------------------------------------------------
if modifier_item_horde_orb_of_venom_poison == nil then modifier_item_horde_orb_of_venom_poison = class({}) end


function modifier_item_horde_orb_of_venom_poison:IsHidden()		return false end
function modifier_item_horde_orb_of_venom_poison:IsDebuff()		return true end
function modifier_item_horde_orb_of_venom_poison:IsPurgable()		return true end
function modifier_item_horde_orb_of_venom_poison:RemoveOnDeath()	return true end
function modifier_item_horde_orb_of_venom_poison:GetAttributes()	return MODIFIER_ATTRIBUTE_NONE end

function modifier_item_horde_orb_of_venom_poison:GetTexture()	
	return "item_orb_of_venom"
end

function modifier_item_horde_orb_of_venom_poison:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
		MODIFIER_PROPERTY_TOOLTIP
	}
end

function modifier_item_horde_orb_of_venom_poison:OnCreated(kv)
	if not IsServer() then return end
    if not self:GetAbility() then return end
	self.dps = self:GetAbility():GetSpecialValueFor("poison_damage")
	self.slow = self:GetAbility():GetSpecialValueFor("poison_slow")
	self.duration = self:GetAbility():GetSpecialValueFor("poison_duration")
	self.max_stacks = self:GetAbility():GetSpecialValueFor("max_stacks")
	self:SetHasCustomTransmitterData(true)
	self.damageTable = {
		victim 			= self:GetParent(),
		damage 			= self.dps * self:GetStackCount(),
		damage_type		= DAMAGE_TYPE_MAGICAL,
		damage_flags 	= DOTA_DAMAGE_FLAG_NONE,
		attacker 		= self:GetCaster(),
		ability 		= self:GetAbility()
	}
	self:SetStackCount(1)
	self.current_stacks = self:GetStackCount()
	self:StartIntervalThink(1)
end

function modifier_item_horde_orb_of_venom_poison:OnRefresh(kv)
	if IsServer() then
		self.current_stacks = self.current_stacks + 1
		self:SetStackCount(math.min(self.max_stacks, self.current_stacks))
		Timers:CreateTimer(self.duration, function()
			if self and not self:IsNull() then
				self.current_stacks = self.current_stacks - 1
				self:SetStackCount(math.min(self.max_stacks, self.current_stacks))
			end
		end)
	end
end

function modifier_item_horde_orb_of_venom_poison:AddCustomTransmitterData( )
    return
    {
        dps = self.dps,
        slow = self.slow,
    }
end

function modifier_item_horde_orb_of_venom_poison:HandleCustomTransmitterData( data )
    self.dps = data.dps
    self.slow = data.slow
end

function modifier_item_horde_orb_of_venom_poison:OnIntervalThink()
	if not self:GetParent() or self:GetParent():IsNull() then
		self:Destroy()
		return
	end
	
	self.damageTable.damage = self.dps * self:GetStackCount()
	ApplyDamage(self.damageTable)
end

function modifier_item_horde_orb_of_venom_poison:OnTooltip()
	return self.dps * self:GetStackCount()
end

function modifier_item_horde_orb_of_venom_poison:GetModifierMoveSpeedBonus_Percentage()
	return -self.slow
end

function modifier_item_horde_orb_of_venom_poison:GetEffectName()
	return "particles/items2_fx/orb_of_venom.vpcf"
end

function modifier_item_horde_orb_of_venom_poison:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end