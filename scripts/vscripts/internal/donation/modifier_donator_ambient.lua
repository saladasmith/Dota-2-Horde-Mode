
if modifier_donator_ambient == nil then modifier_donator_ambient = class({}) end

function modifier_donator_ambient:IsHidden()		return true end
function modifier_donator_ambient:IsPurgable()		return false end
function modifier_donator_ambient:RemoveOnDeath()	return false end
function modifier_donator_ambient:IsPermanent()		return true end
function modifier_donator_ambient:IsDebuff()		return false end
function modifier_donator_ambient:GetAttributes()	return MODIFIER_ATTRIBUTE_NONE end


function modifier_donator_ambient:OnCreated(params)
	if not IsServer() then return end
	local pfx = ParticleManager:CreateParticle(params.effectpath, PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
	if string.find(params.effectpath, "ethereal_flame") then
		ParticleManager:SetParticleControl(pfx, 15, Vector(208,61,51))
		ParticleManager:SetParticleControl(pfx, 16, Vector(1,0,0))
	end
	self:AddParticle(pfx, false, false, -1, true, false)
end 
