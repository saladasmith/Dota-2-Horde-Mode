item_horde_trusty_shovel = class({})

------------------------------------------------------------------------------------------

LinkLuaModifier( "modifier_item_horde_trusty_shovel", "items/item_horde_trusty_shovel.lua", LUA_MODIFIER_MOTION_NONE )

------------------------------------------------------------------------------------------

function item_horde_trusty_shovel:GetIntrinsicModifierName()
	return "modifier_item_horde_trusty_shovel" 
end

------------------------------------------------------------------------------------------

function item_horde_trusty_shovel:OnSpellStart()
	local hCaster = self:GetCaster()
	local vPosition = hCaster:GetCursorPosition()

	if self.sLastResult == nil then
		self.sLastResult = ""
	end

	self.digFx = ParticleManager:CreateParticle("particles/econ/events/ti9/shovel_dig.vpcf", PATTACH_WORLDORIGIN, hCaster)
	ParticleManager:SetParticleControl(self.digFx, 0, vPosition)

	EmitSoundOnLocationWithCaster(vPosition, "SeasonalConsumable.TI9.Shovel.Dig", hCaster)
end

------------------------------------------------------------------------------------------

function item_horde_trusty_shovel:OnChannelFinish(bInterrupted)
	local vPosition = self:GetCaster():GetCursorPosition()

	if bInterrupted == false then
		self:RollLootChance(vPosition)
	end

	if self.digFx ~= nil then
		ParticleManager:DestroyParticle(self.digFx, false)
		ParticleManager:ReleaseParticleIndex(self.digFx)
		self.digFx = nil
	end
end

------------------------------------------------------------------------------------------

function item_horde_trusty_shovel:RollLootChance(vPosition)
	local nRolledNumber = RandomInt(1, 100)
	local nRuneChance = self:GetSpecialValueFor("chance_bounty_rune")
	local nOtherItemChance = self:GetSpecialValueFor("chance_other_item")

	if nRolledNumber <= nRuneChance then
		if self.sLastResult == "Bounty" then
			self:RollLootChance(vPosition)
			return
		end
		self:SpawnBountyRune(vPosition)
		self.sLastResult = "Bounty"

	elseif nRolledNumber <= nRuneChance + nOtherItemChance then
		if self.sLastResult == "Salve" then
			self:RollLootChance(vPosition)
			return
		end
		self:SpawnShovelItem(vPosition, "item_flask")
		self.sLastResult = "Salve"

	elseif nRolledNumber <= nRuneChance + nOtherItemChance * 2 then
		if self.sLastResult == "Scroll" then
			self:RollLootChance(vPosition)
			return
		end
		self:SpawnShovelItem(vPosition, "item_enchanted_mango")
		self.sLastResult = "Scroll"

	else
		if self.sLastResult == "Kobold" then
			self:RollLootChance(vPosition)
			return
		end
		self:SpawnKobold(vPosition)
		self.sLastResult = "Kobold"
	end
end

------------------------------------------------------------------------------------------

function item_horde_trusty_shovel:SpawnBountyRune(vPosition)
	CreateRune(vPosition, DOTA_RUNE_BOUNTY)
	self:RevealEffect(vPosition)
end

------------------------------------------------------------------------------------------

function item_horde_trusty_shovel:SpawnShovelItem(vPosition, sName)
	local hItem = CreateItem(sName, nil, nil)
	hItem:SetSellable(false)
	hItem:SetShareability(ITEM_FULLY_SHAREABLE)
	CreateItemOnPositionSync(vPosition, hItem)

	self:RevealEffect(vPosition)
end

------------------------------------------------------------------------------------------

function item_horde_trusty_shovel:SpawnKobold(vPosition)
	local hCaster = self:GetCaster()
	local hKobold = CreateUnitByName("npc_dota_neutral_kobold", vPosition, true, hCaster, hCaster, hCaster:GetTeamNumber())
	hKobold:SetOwner(hCaster)
	hKobold:SetControllableByPlayer(hCaster:GetPlayerOwnerID(), true)

	hKobold:AddNewModifier(hCaster, self, "modifier_kill", {duration = self:GetSpecialValueFor("kobold_duration")})

	self:RevealEffect(vPosition)
end

------------------------------------------------------------------------------------------

function item_horde_trusty_shovel:RevealEffect(vPosition)
	local nShovelFX = ParticleManager:CreateParticle("particles/econ/events/ti9/shovel_smoke_cloud.vpcf", PATTACH_WORLDORIGIN, self:GetCaster())
	ParticleManager:SetParticleControl(nShovelFX, 0, vPosition)
	ParticleManager:ReleaseParticleIndex(nShovelFX)
end

------------------------------------------------------------------------------------------

if modifier_item_horde_trusty_shovel == nil then modifier_item_horde_trusty_shovel = class({}) end

------------------------------------------------------------------------------------------

function modifier_item_horde_trusty_shovel:IsHidden()		return true end
function modifier_item_horde_trusty_shovel:IsPurgable()		return false end
function modifier_item_horde_trusty_shovel:RemoveOnDeath()	return false end

------------------------------------------------------------------------------------------

function modifier_item_horde_trusty_shovel:OnCreated()
	self.nBonusHealth = self:GetAbility():GetSpecialValueFor("bonus_health")
end

------------------------------------------------------------------------------------------

function modifier_item_horde_trusty_shovel:DeclareFunctions()
	return {MODIFIER_PROPERTY_HEALTH_BONUS}
end

------------------------------------------------------------------------------------------

function modifier_item_horde_trusty_shovel:GetModifierHealthBonus()
	return self.nBonusHealth
end