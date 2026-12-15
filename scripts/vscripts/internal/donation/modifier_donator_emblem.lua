
if modifier_donator_emblem == nil then modifier_donator_emblem = class({}) end

function modifier_donator_emblem:IsHidden()			return true end
function modifier_donator_emblem:IsPurgable()		return false end
function modifier_donator_emblem:RemoveOnDeath()	return false end
function modifier_donator_emblem:IsPermanent()		return true end
function modifier_donator_emblem:IsDebuff()			return false end
function modifier_donator_emblem:GetAttributes()	return MODIFIER_ATTRIBUTE_NONE end


function modifier_donator_emblem:OnCreated(params)
	if not IsServer() then return end
	local pfx = ParticleManager:CreateParticle(params.effectpath, PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
	self:AddParticle(pfx, false, false, -1, true, false)
end 
