
meepo_boots_handler = meepo_boots_handler or class({})

bootPrio = {
	["item_boots_of_travel_3"] 	= 1,
	["item_travel_boots_2"] 	= 2,
	["item_travel_boots"]  		= 3,
	["item_pegasus_boots"] 		= 4,
	["item_boots_of_strength"] 	= 5,
	["item_boots_of_agility"] 	= 6,
	["item_boots_of_intellect"] = 7,
	["item_boots_of_power"] 	= 8,
	["item_guardian_greaves"] 	= 9,
	["item_power_treads"]   	= 10,
	["item_arcane_boots"]   	= 11,
	["item_horde_phase_boots"]  = 12,
	["item_tranquil_boots"] 	= 13,
	["item_boots"]          	= 14,
}

function meepo_boots_handler:Spawn()
    if IsServer() then
        self:SetLevel(1)
    end
end

function meepo_boots_handler:OnInventoryContentsChanged()
	local caster = self:GetCaster()

	if not caster then
		return 0
	end

	if not caster:IsRealHero() or caster:IsClone() then
		return 0
	end

	local primeItems = {}
	local clones = FindUnitsInRadius(caster:GetTeam(), caster:GetOrigin(), caster, -1, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NOT_ILLUSIONS+DOTA_UNIT_TARGET_FLAG_INVULNERABLE+DOTA_UNIT_TARGET_FLAG_DEAD+DOTA_UNIT_TARGET_FLAG_OUT_OF_WORLD, 0, false )
	local currentPrio = 14
	local currentBoot = nil
	local foundBoot = false

	for i=DOTA_ITEM_SLOT_1, DOTA_ITEM_SLOT_6 do
		local item = caster:GetItemInSlot(i)
		if item and item:GetPurchaser() == caster then
			table.insert(primeItems, item)
		end
	end

	for _,item in pairs(primeItems) do
		for name,prio in pairs(bootPrio) do
			if item:GetName() == name then
				if currentPrio > prio then
					currentBoot = item
					currentPrio = prio
				end
				foundBoot = true
			end
		end
	end

	if not foundBoot or not currentBoot then return 0 end

	for _,clone in pairs(clones) do
		if clone and clone:IsClone() and clone:GetCloneSource() == caster then
			local item
			for i=DOTA_ITEM_SLOT_1, DOTA_ITEM_SLOT_6 do
				if clone:GetItemInSlot(i) then
					item = clone:GetItemInSlot(i)
					if item:GetName() == currentBoot:GetName() then
						return 0
					else
						item:Destroy()
						item = nil
					end
				end
			end
			if not item then
				local newboot = clone:AddItem(CreateItem(currentBoot:GetName(), clone, clone))
				local source = clone:GetCloneSource()
				local slot1 = GetSlot(source, currentBoot)
				local slot2 = GetSlot(clone, newboot)
				clone:SwapItems(slot1, slot2)
			end
		end
	end
end


function GetSlot(hero, item)
	for i = DOTA_ITEM_SLOT_1,DOTA_ITEM_SLOT_6 do
		local itemInSlot = hero:GetItemInSlot(i)
		if item == itemInSlot then
			return i
		end
	end
	return nil
end