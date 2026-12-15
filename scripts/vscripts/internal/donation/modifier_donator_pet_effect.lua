require("internal/donation/pet_list")
require("internal/donation/effect_list")


if modifier_donator_pet_effect == nil then modifier_donator_pet_effect = class({}) end

function modifier_donator_pet_effect:IsHidden()		return true end


function modifier_donator_pet_effect:IsPurgable()		return false end
function modifier_donator_pet_effect:RemoveOnDeath()	return false end
function modifier_donator_pet_effect:IsPermanent()		return true end
function modifier_donator_pet_effect:GetAttributes()	return MODIFIER_ATTRIBUTE_NONE end


function modifier_donator_pet_effect:OnCreated(params)
	if not IsServer() then return end
	if not self:GetParent():IsAlive() then self:Destroy() end
	local petName = params.petname
	local wasFlying = params.fly
	if wasFlying == nil then wasFlying = 0 end
	local pet = self:GetParent()
	local effect = GetPetEffect(petName)
	local effectAttach = GetPetEffectAttach(petName)
	local extraAttach = GetPetEffectAttachExtra(petName)

	if effect[1] == nil or effect[1] == "" then effect = {"particles/econ/items/pets/pet_frondillo/almond_ambient_gold.vpcf"} end

	local pfx = ParticleManager:CreateParticle(effect[1], PATTACH_ABSORIGIN_FOLLOW, pet)
	if effectAttach[1] ~= nil then
		ParticleManager:SetParticleControlEnt(pfx, 0, pet, PATTACH_POINT_FOLLOW, effectAttach[1], pet:GetAbsOrigin(), true)
	end

	if extraAttach then
		for nCP, sPoint in pairs(extraAttach) do
			ParticleManager:SetParticleControlEnt(pfx, nCP, pet, PATTACH_POINT_FOLLOW, sPoint, pet:GetAbsOrigin(), true)
		end
	end	

	self:AddParticle(pfx, true, false, -1, false, false)

	if ShouldRemoveInitialFx(petName) then pet.effect = pfx end -- destroy? or add to all
	if wasFlying == 1 and effect[2] ~= nil then
		if ShouldRemoveInitialFx(petName) then ParticleManager:DestroyParticle(pfx, true) end
		local pfx2 = ParticleManager:CreateParticle(effect[2], PATTACH_ABSORIGIN_FOLLOW, pet)
		if effectAttach[2] ~= nil then
			ParticleManager:SetParticleControlEnt(pfx2, 0, pet, PATTACH_POINT_FOLLOW, effectAttach[2], pet:GetAbsOrigin(), true)
		end
		self:AddParticle(pfx2, true, false, -1, false, false)
	end

	if wasFlying and effect[3] ~= nil then
		local pfx3 = ParticleManager:CreateParticle(effect[3], PATTACH_ABSORIGIN_FOLLOW, pet)
		if effectAttach[3] ~= nil then
			ParticleManager:SetParticleControlEnt(pfx3, 0, pet, PATTACH_POINT_FOLLOW, effectAttach[3], pet:GetAbsOrigin(), true)
		end
		self:AddParticle(pfx3, true, false, -1, false, false)
	end
	
end 

