LinkLuaModifier("modifier_item_horde_wind_waker_passive", 	"items/item_horde_wind_waker.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_horde_wind_waker_active", 	"items/item_horde_wind_waker.lua", LUA_MODIFIER_MOTION_BOTH)
-----------------------------------------------------------------------------------------------------------

if item_horde_wind_waker == nil then item_horde_wind_waker = class({}) end

-----------------------------------------------------------------------------------------------------------

function item_horde_wind_waker:GetIntrinsicModifierName()
	return "modifier_item_horde_wind_waker_passive" 
end

-----------------------------------------------------------------------------------------------------------

function item_horde_wind_waker:OnSpellStart()
	local hCaster = self:GetCaster()
	local hTarget = self:GetCursorTarget()
	local flDuration = self:GetSpecialValueFor("cyclone_duration")

	hTarget:AddNewModifier(hCaster, self, "modifier_item_horde_wind_waker_active", {duration = flDuration})
	EmitSoundOn("DOTA_Item.Cyclone.Activate", hTarget)
end

-----------------------------------------------------------------------------------------------------------

if modifier_item_horde_wind_waker_passive == nil then modifier_item_horde_wind_waker_passive = class({}) end

function modifier_item_horde_wind_waker_passive:IsHidden()		return true end
function modifier_item_horde_wind_waker_passive:IsPurgable()	return false end
function modifier_item_horde_wind_waker_passive:RemoveOnDeath()	return false end
function modifier_item_horde_wind_waker_passive:GetAttributes()	return MODIFIER_ATTRIBUTE_MULTIPLE end
-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_wind_waker_passive:OnCreated()
	local hAbility = self:GetAbility()
	self.nMoveSpeed = hAbility:GetSpecialValueFor("bonus_movement_speed")
	self.flManaRegen = hAbility:GetSpecialValueFor("bonus_mana_regen")
	self.nIntellect = hAbility:GetSpecialValueFor("bonus_intellect")
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_wind_waker_passive:DeclareFunctions()
	local hFunctions = {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_MANA_REGEN_CONSTANT,
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS
	}

	return hFunctions
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_wind_waker_passive:GetModifierBonusStats_Intellect()
	return self.nIntellect
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_wind_waker_passive:GetModifierConstantManaRegen()
	return self.flManaRegen
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_wind_waker_passive:GetModifierMoveSpeedBonus_Constant()
	return self.nMoveSpeed
end

-----------------------------------------------------------------------------------------------------------

modifier_item_horde_wind_waker_active = class({})

function modifier_item_horde_wind_waker_active:IsPurgable() return true end
-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_wind_waker_active:OnCreated()
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()

	self.nDropDamage = hAbility:GetSpecialValueFor("tooltip_drop_damage")
	self.nSpeed = hAbility:GetSpecialValueFor("tornado_speed")
	self.nTicks = 0
	self.nVerticalStep = 0
	self.bDown = false
	self.bIsEnemy = hParent:GetTeamNumber() ~= self:GetCaster():GetTeamNumber()

	if IsServer() then
		self.QAngle = hParent:GetAngles()
		self.vOrigin = hParent:GetAbsOrigin()
		self.vFront = self.vOrigin + (hParent:GetForwardVector() * 100)
		self.vCycloneOrigin = self.vOrigin

		self.nCycloneFX = ParticleManager:CreateParticle("particles/items_fx/cyclone.vpcf", PATTACH_CUSTOMORIGIN, hParent)
		ParticleManager:SetParticleControl(self.nCycloneFX, 0, self.vOrigin)

		self.nDirectionalOrders = {
			[DOTA_UNIT_ORDER_MOVE_TO_POSITION] = true,
			[DOTA_UNIT_ORDER_MOVE_TO_DIRECTION] = true,
			[DOTA_UNIT_ORDER_ATTACK_MOVE] = true
		}

		self.nTargetOrders = {
			[DOTA_UNIT_ORDER_MOVE_TO_TARGET] = true,
			[DOTA_UNIT_ORDER_ATTACK_TARGET] = true
		}

		self.nStopOrders = {
			[DOTA_UNIT_ORDER_HOLD_POSITION] = true,
			[DOTA_UNIT_ORDER_STOP] = true
		}

		self.vCurrentDirection = nil

		if not self:ApplyVerticalMotionController() or not self:ApplyHorizontalMotionController() then 
			self:Destroy()
			return
		end
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_wind_waker_active:OnDestroy()
	if IsServer() then
		local hParent = self:GetParent()

		ParticleManager:DestroyParticle(self.nCycloneFX, false)
		ParticleManager:ReleaseParticleIndex(self.nCycloneFX)

		FindClearSpaceForUnit(hParent, hParent:GetAbsOrigin(), true)
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_wind_waker_active:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_ORDER,
		MODIFIER_PROPERTY_OVERRIDE_ANIMATION,
	}
end

--------------------------------------------------------------------------------

function modifier_item_horde_wind_waker_active:GetOverrideAnimation(params)
	return ACT_DOTA_FLAIL
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_wind_waker_active:SetDirection(vPosition)
	if not vPosition then
		self.vCurrentDirection = nil
		return 0
	end

	self.vTargetPosition = vPosition
	self.vCurrentDirection = (vPosition - self:GetParent():GetAbsOrigin()):Normalized()
	self.bHasMoved = true
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_wind_waker_active:UpdateHorizontalMotion(hParent, dt)
	if IsServer() then
		if self.vCurrentDirection and (self.vTargetPosition - hParent:GetAbsOrigin()):Length2D() > 10 then
			hParent:SetAbsOrigin(hParent:GetAbsOrigin() + self.nSpeed * self.vCurrentDirection * dt)
			ParticleManager:SetParticleControl(self.nCycloneFX, 0, GetGroundPosition(hParent:GetAbsOrigin(), nil))
		elseif self:GetElapsedTime() > 0.20 and self:GetDuration() - self:GetElapsedTime() > 0.25  and self.nTicks * 20 < 1080 and not self.bHasMoved then
			local vNewTarget = RotatePosition(self.vOrigin, QAngle(0, self.nTicks * 20, 0), self.vFront)
			self.nTicks = self.nTicks + 1
			hParent:FaceTowards(vNewTarget)
		end
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_wind_waker_active:UpdateVerticalMotion(hParent, dt)
	if IsServer() then
		if self:GetElapsedTime() <= 0.5 then
			self.vCycloneOrigin.z = self.vCycloneOrigin.z + 30
			hParent:SetAbsOrigin(self.vCycloneOrigin)
		elseif self:GetDuration() - self:GetElapsedTime() < 0.4 then
			local vGroundPosition = GetGroundPosition(hParent:GetAbsOrigin(), hParent)
			local z = 0 
			if self.vCycloneOrigin.z - 27 < z then
				z = vGroundPosition
			else
				z = self.vCycloneOrigin.z - 27
			end

			self.vCycloneOrigin.z = z
			hParent:SetAbsOrigin(self.vCycloneOrigin)
		else
			self.nVerticalStep = self.nVerticalStep + 1

			if self.bDown then
				self.vCycloneOrigin.z = self.vCycloneOrigin.z + 1 * self.nVerticalStep / 0.75
				hParent:SetAbsOrigin(self.vCycloneOrigin)
			else
				self.vCycloneOrigin.z = self.vCycloneOrigin.z - 1 * self.nVerticalStep / 0.75
				hParent:SetAbsOrigin(self.vCycloneOrigin)
			end

			if self.nVerticalStep == 15 then
				self.nVerticalStep = 0
				self.bDown = not self.bDown
			end
		end
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_wind_waker_active:OnVerticalMotionInterrupted()
	if IsServer() then
		self:Destroy()
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_wind_waker_active:OnOrder(params)
	if IsServer() then
		local hUnit = params.unit
		local nOrder = params.order_type
		local vNewPosition = params.new_pos

		if hUnit ~= self:GetParent() or self.bIsEnemy then
			return 0
		end

		if self.nDirectionalOrders[nOrder] then
			self:SetDirection(vNewPosition)
		elseif self.nTargetOrders[nOrder] then
			self:SetDirection(params.target:GetOrigin())
		elseif self.nStopOrders[nOrder] then
			self:SetDirection()
		end
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_wind_waker_active:CheckState()
	if self.bIsEnemy then
		return
		{
			[MODIFIER_STATE_DISARMED] = true,
			[MODIFIER_STATE_SILENCED] = true,
			[MODIFIER_STATE_MUTED] = true,
			[MODIFIER_STATE_INVULNERABLE] = true,
			[MODIFIER_STATE_NO_HEALTH_BAR] = true,
			[MODIFIER_STATE_COMMAND_RESTRICTED] = true,
		}
	else
		return
		{
			[MODIFIER_STATE_SILENCED] = true,
			[MODIFIER_STATE_MUTED] = true,
			[MODIFIER_STATE_INVULNERABLE] = true,
			[MODIFIER_STATE_NO_HEALTH_BAR] = true,
		}
	end
end
