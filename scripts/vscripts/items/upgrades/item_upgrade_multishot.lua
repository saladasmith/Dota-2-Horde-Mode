item_upgrade_multishot = class({})

message = {
	[0] = "#TowerMultishot0",
	[1] = "#TowerGeneric1",
	[2] = "#TowerGeneric2",
	[3] = "#TowerGeneric3"
}

function item_upgrade_multishot:CastFilterResultTarget(hTarget)
	if not IsServer() then return end
	local blessing =  hTarget:FindAbilityByName("tower_radiant_multi_shot")
	if not hTarget:IsTower() then
		return UF_FAIL_CUSTOM
	elseif hTarget:GetTeamNumber() ~= self:GetCaster():GetTeamNumber() then
		return UF_FAIL_CUSTOM
	elseif blessing == nil then
		return UF_FAIL_CUSTOM
	elseif blessing:GetLevel() > 3 then
		return UF_FAIL_CUSTOM
	else
		return UF_SUCCESS
	end
end

function item_upgrade_multishot:GetCustomCastErrorTarget(hTarget)
	if not IsServer() then return end
	local blessing =  hTarget:FindAbilityByName("tower_radiant_multi_shot")
	if not hTarget:IsTower() then
		return message[1]
	elseif hTarget:GetTeamNumber() ~= self:GetCaster():GetTeamNumber() then
		return message[2]
	elseif blessing == nil then
		return message[3]
	elseif blessing:GetLevel() > 3 then
		return message[0]
	end
end


if IsServer() then
    function item_upgrade_multishot:OnSpellStart()
    	local caster = self:GetCaster()
        local target = self:GetCursorTarget()
        local sound_cast = "ui.crafting_mech"

        local blessing =  target:FindAbilityByName("tower_radiant_multi_shot")
        if blessing ~= nil then
        	blessing:SetLevel(blessing:GetLevel()+1)
        end
        EmitSoundOn(sound_cast, target)
        GameRules.BuildingsUpgradeCounter[caster:GetPlayerOwnerID()] = (GameRules.BuildingsUpgradeCounter[caster:GetPlayerOwnerID()] or 0) + nUpgradesCost[self:GetAbilityName()]
        self:SpendCharge(FrameTime())
    end
end

