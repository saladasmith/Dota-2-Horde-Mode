modifier_wearable = modifier_wearable or class({})

---------------------------------------------------------------------------

function modifier_wearable:IsPurgable() 		return false end
function modifier_wearable:IsStunDebuff() 		return false end
function modifier_wearable:IsPurgeException() 	return false end
function modifier_wearable:IsHidden() 			return true end

---------------------------------------------------------------------------

function modifier_wearable:OnCreated()
	if not IsServer() then return end
	self:StartIntervalThink(0.1)

	Timers:CreateTimer(0.5, function()
		if self and 
		not self:IsNull() and
		self:GetParent() and
		not self:GetParent():IsNull() and
		self:GetParent():GetOwnerEntity() and
		not self:GetParent():GetOwnerEntity():IsNull() and
		self:GetParent():GetOwnerEntity():HasModifier("modifier_donator_pet") then
			self:StartIntervalThink(-1)
			self:GetParent():RemoveNoDraw()
		end
	end)
end

---------------------------------------------------------------------------

function modifier_wearable:OnIntervalThink()
	local hParent = self:GetParent()
	local hHero = hParent:GetOwnerEntity()

	if not hHero then return end

	if hHero:IsOutOfGame() or hHero:IsHexed() then
		hParent:AddNoDraw()
	else
		hParent:RemoveNoDraw()
	end
end

---------------------------------------------------------------------------

function modifier_wearable:CheckState() 
	return { 
		[MODIFIER_STATE_STUNNED] = true,
		[MODIFIER_STATE_NO_HEALTH_BAR] = true,
		[MODIFIER_STATE_NO_UNIT_COLLISION] = true,
		[MODIFIER_STATE_NOT_ON_MINIMAP] = true,
		[MODIFIER_STATE_INVULNERABLE] = true,
		[MODIFIER_STATE_UNSELECTABLE] = true
	} 
end