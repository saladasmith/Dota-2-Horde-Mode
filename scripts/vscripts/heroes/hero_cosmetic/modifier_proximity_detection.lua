modifier_proximity_detection = class({})

--------------------------------------------------------------------------------

function modifier_proximity_detection:IsPurgable()			return false end
function modifier_proximity_detection:IsPurgeException()	return false end
function modifier_proximity_detection:RemoveOnDeath()		return false end
function modifier_proximity_detection:GetAttributes()		return MODIFIER_ATTRIBUTE_NONE end
function modifier_proximity_detection:IsHidden()			return self:GetStackCount() < 3 end

--------------------------------------------------------------------------------

function modifier_proximity_detection:OnCreated(kv)
	self.nRange = 1300
	self.vReduction = {
		[1] = 0,
		[2] = 0,
		[3] = 30,
		[4] = 60,
		[5] = 90,
	}

	if IsServer() then
		self.bReduced = false
		self:StartIntervalThink(0.5)
	end
end

--------------------------------------------------------------------------------

function modifier_proximity_detection:OnIntervalThink()
	local hParent = self:GetParent()
	local nCount = 0

	local hAllies = FindUnitsInRadius(hParent:GetTeamNumber(), hParent:GetAbsOrigin(),	nil, self.nRange, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NOT_ILLUSIONS + DOTA_UNIT_TARGET_FLAG_INVULNERABLE + DOTA_UNIT_TARGET_FLAG_OUT_OF_WORLD, 0, false)
	for _, hAlly in pairs(hAllies) do
		if hAlly:IsRealHero() and not hAlly:IsTempestDouble() and not hAlly:IsMonkeyClone() and not hAlly:IsClone() and not hAlly:HasModifier("modifier_donator_pet") and not string.find(hAlly:GetUnitName(), "death_ward") and not string.find(hAlly:GetUnitName(), "npc_dota_lone_druid_bear") then
			nCount = nCount + 1
		end
	end

	self:SetStackCount(nCount)

	if (math.floor(GameRules:GetDOTATime(false, false) / 60) > 19) then
		self:Destroy()
	end
end

--------------------------------------------------------------------------------

function modifier_proximity_detection:DeclareFunctions()
	return {MODIFIER_PROPERTY_TOOLTIP}
end

--------------------------------------------------------------------------------

function modifier_proximity_detection:OnTooltip()
	return self.vReduction[self:GetStackCount()]
end

function modifier_proximity_detection:GetTexture()
	return "item_Gold_coin_icon"
end
