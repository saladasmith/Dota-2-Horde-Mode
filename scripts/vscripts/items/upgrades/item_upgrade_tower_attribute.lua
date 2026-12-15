item_upgrade_tower_attribute = class({})

message = {
	[0] = "#TowerEnhance0",
	[1] = "#TowerGeneric1",
	[2] = "#TowerGeneric2",
	[3] = "#TowerGeneric3"
}

function item_upgrade_tower_attribute:CastFilterResultTarget(hTarget)
	if not IsServer() then return end
	local blessing =  hTarget:FindAbilityByName("tower_enhancer")
	if not hTarget:IsTower() then
		return UF_FAIL_CUSTOM
	elseif hTarget:GetTeamNumber() ~= self:GetCaster():GetTeamNumber() then
		return UF_FAIL_CUSTOM
	elseif blessing == nil then
		return UF_FAIL_CUSTOM
	elseif blessing:GetLevel() > 49 then
		return UF_FAIL_CUSTOM
	else
		return UF_SUCCESS
	end
end

function item_upgrade_tower_attribute:GetCustomCastErrorTarget(hTarget)
	if not IsServer() then return end
	local blessing =  hTarget:FindAbilityByName("tower_enhancer")
	if not hTarget:IsTower() then
		return message[1]
	elseif hTarget:GetTeamNumber() ~= self:GetCaster():GetTeamNumber() then
		return message[2]
	elseif blessing == nil then
		return message[3]
	elseif blessing:GetLevel() > 49 then
		return message[0]
	end
end


if IsServer() then
    function item_upgrade_tower_attribute:OnSpellStart()
    	local caster = self:GetCaster()
        local target = self:GetCursorTarget()
        local sound_cast = "ui.crafting_mech"

        local blessing =  target:FindAbilityByName("tower_enhancer")
        if blessing ~= nil then
        	blessing:SetLevel(blessing:GetLevel()+1)
        end
        EmitSoundOn(sound_cast, target)
        GameRules.BuildingsUpgradeCounter[caster:GetPlayerOwnerID()] = (GameRules.BuildingsUpgradeCounter[caster:GetPlayerOwnerID()] or 0) + nUpgradesCost[self:GetAbilityName()]
        self:SpendCharge(FrameTime())
    end
end

