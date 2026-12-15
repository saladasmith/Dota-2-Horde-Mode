
if modifier_donator_hpbar_effect == nil then modifier_donator_hpbar_effect = class({}) end

function modifier_donator_hpbar_effect:IsHidden()			return true end
function modifier_donator_hpbar_effect:IsPurgable()			return false end
function modifier_donator_hpbar_effect:RemoveOnDeath()		return false end
function modifier_donator_hpbar_effect:IsPermanent()		return true end
function modifier_donator_hpbar_effect:GetAttributes()		return MODIFIER_ATTRIBUTE_NONE end


function modifier_donator_hpbar_effect:OnCreated(params)
	if not IsServer() then return end
	local pfx = ParticleManager:CreateParticle(params.effectpath, PATTACH_HEALTHBAR, self:GetParent())
	self:AddParticle(pfx, true, false, -1, true, false)
end 
