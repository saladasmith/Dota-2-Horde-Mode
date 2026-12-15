LinkLuaModifier("modifier_item_horde_arcane_blink", 		"items/item_horde_arcane_blink.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_horde_arcane_blink_buff", 	"items/item_horde_arcane_blink.lua", LUA_MODIFIER_MOTION_NONE)
-----------------------------------------------------------------------------------------------------------

if item_horde_arcane_blink == nil then item_horde_arcane_blink = class({}) end

-----------------------------------------------------------------------------------------------------------

function item_horde_arcane_blink:GetIntrinsicModifierName()
	return "modifier_item_horde_arcane_blink" 
end

-----------------------------------------------------------------------------------------------------------

function item_horde_arcane_blink:OnSpellStart()
	local hCaster = self:GetCaster()
	local hTarget = self:GetCursorTarget()
	local vPosition = self:GetCursorPosition()
	local flDuration = self:GetSpecialValueFor("duration")
	local vOrigin = hCaster:GetAbsOrigin()

	local pStart = "particles/items_fx/blink_dagger_start.vpcf"
	local pEnd = "particles/items_fx/blink_dagger_end.vpcf"

	if hCaster.blinkStartFx ~= nil then
		pStart = hCaster.blinkStartFx
		pEnd = hCaster.blinkEndFx
	end

	ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle(pStart, PATTACH_ABSORIGIN, hCaster))
	ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/items3_fx/blink_arcane_start.vpcf", PATTACH_ABSORIGIN, hCaster))
	
	EmitSoundOn("DOTA_Item.Arcane_Blink.Activate", hCaster)
	EmitSoundOn("Blink_Layer.Arcane", hCaster)

	hCaster:AddNewModifier(hCaster, self, "modifier_item_horde_arcane_blink_buff", {duration = flDuration})

	--refractor from horde_blink

	Timers:CreateTimer(FrameTime(), function()
		if hTarget then 
			if hTarget == hCaster then
				self:PanicBlink()
			else
				vPosition = hTarget:GetAbsOrigin()
				self:Blink(vPosition, vOrigin)
			end
		else
			self:Blink(vPosition, vOrigin)
		end

		ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle(pEnd, PATTACH_ABSORIGIN, hCaster))
		ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/items3_fx/blink_arcane_end.vpcf", PATTACH_ABSORIGIN, hCaster))
		ProjectileManager:ProjectileDodge(hCaster)
	end)
end

-----------------------------------------------------------------------------------------------------------

function item_horde_arcane_blink:PanicBlink()
	local hCaster = self:GetCaster()
	local nMaxRange = self:GetSpecialValueFor("blink_range")
	local nRangeClamp = self:GetSpecialValueFor("blink_range_clamp")
	local vFountainPosition = Vector(-6868.074219, -6848.320801, 549.840820)
	local nDistance = (hCaster:GetAbsOrigin() - vFountainPosition):Length2D()

	if nDistance <= nMaxRange then
		FindClearSpaceForUnit(hCaster, vFountainPosition, true)
		if nDistance >= nRangeClamp then
			EmitSoundOn("DOTA_Item.BlinkDagger.NailedIt", hCaster)
		end
	else
		self:Blink(vFountainPosition, hCaster:GetAbsOrigin())
	end
end

-----------------------------------------------------------------------------------------------------------

function item_horde_arcane_blink:Blink(vPosition, vOrigin)
	local hCaster = self:GetCaster()
	local nMaxRange = self:GetSpecialValueFor("blink_range")
	local nRangeClamp = self:GetSpecialValueFor("blink_range_clamp")
	local nDistance = (hCaster:GetAbsOrigin() - vPosition):Length2D()
	
	if nDistance <= nMaxRange then
		FindClearSpaceForUnit(hCaster, vPosition, true)
		if nDistance >= nRangeClamp then
			EmitSoundOn("DOTA_Item.BlinkDagger.NailedIt", hCaster)
		end
	else
		local vClampedPosition = (vPosition - vOrigin):Normalized() * nRangeClamp + vOrigin
		FindClearSpaceForUnit(hCaster, vClampedPosition, true)
	end
end

-----------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------

if modifier_item_horde_arcane_blink == nil then modifier_item_horde_arcane_blink = class({}) end

function modifier_item_horde_arcane_blink:IsHidden()		return true end
function modifier_item_horde_arcane_blink:IsPurgable()		return false end
function modifier_item_horde_arcane_blink:RemoveOnDeath()	return false end
function modifier_item_horde_arcane_blink:GetAttributes()	return MODIFIER_ATTRIBUTE_MULTIPLE end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_arcane_blink:OnCreated(kv)
	local hAbility = self:GetAbility()
	self.nBonusIntellect = hAbility:GetSpecialValueFor("bonus_intellect")
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_arcane_blink:DeclareFunctions()
	return {MODIFIER_PROPERTY_STATS_INTELLECT_BONUS}
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_arcane_blink:GetModifierBonusStats_Intellect()
	return self.nBonusIntellect
end

-----------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------

if modifier_item_horde_arcane_blink_buff == nil then modifier_item_horde_arcane_blink_buff = class({}) end

function modifier_item_horde_arcane_blink_buff:IsHidden()		return false end
function modifier_item_horde_arcane_blink_buff:IsPurgable()		return true end
function modifier_item_horde_arcane_blink_buff:GetAttributes()	return MODIFIER_ATTRIBUTE_NONE end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_arcane_blink_buff:OnCreated(kv)
	local hAbility = self:GetAbility()
	self.nCooldownReduction = hAbility:GetSpecialValueFor("base_cooldown")
	self.nCastTimeReduction = hAbility:GetSpecialValueFor("cast_pct_improvement")
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_arcane_blink_buff:DeclareFunctions()
	local hFunctions = {
		MODIFIER_PROPERTY_CASTTIME_PERCENTAGE,
		MODIFIER_PROPERTY_COOLDOWN_PERCENTAGE
	}

	return hFunctions
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_arcane_blink_buff:GetModifierPercentageCooldown()
	return self.nCooldownReduction
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_arcane_blink_buff:GetModifierPercentageCasttime()
	return self.nCastTimeReduction
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_arcane_blink_buff:GetPriority()
	return MODIFIER_PRIORITY_SUPER_ULTRA
end