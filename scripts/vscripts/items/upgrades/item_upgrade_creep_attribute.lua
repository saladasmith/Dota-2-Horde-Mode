item_upgrade_creep_attribute = class({})

message = {
	[0] = "#BarracksEnhance0",
	[1] = "#BarracksGeneric1",
	[2] = "#BarracksGeneric2",
	[3] = "#BarracksGeneric3"
}

function item_upgrade_creep_attribute:CastFilterResultTarget(hTarget)
	if not IsServer() then return end
	local blessing =  hTarget:FindAbilityByName("barracks_creep_attributes")
	if not hTarget:IsBarracks() then
		return UF_FAIL_CUSTOM
	elseif hTarget:GetTeamNumber() ~= self:GetCaster():GetTeamNumber() then
		return UF_FAIL_CUSTOM
	elseif blessing == nil then
		return UF_FAIL_CUSTOM
	elseif blessing:GetLevel() > 9 then
		return UF_FAIL_CUSTOM
	else
		return UF_SUCCESS
	end
end

function item_upgrade_creep_attribute:GetCustomCastErrorTarget(hTarget)
	if not IsServer() then return end
	local blessing =  hTarget:FindAbilityByName("barracks_creep_attributes")
	if not hTarget:IsBarracks() then
		return message[1]
	elseif hTarget:GetTeamNumber() ~= self:GetCaster():GetTeamNumber() then
		return message[2]
	elseif blessing == nil then
		return message[3]
	elseif blessing:GetLevel() > 9 then
		return message[0]
	end
end


if IsServer() then
    function item_upgrade_creep_attribute:OnSpellStart()
    	local caster = self:GetCaster()
        local target = self:GetCursorTarget()
        local sound_cast = "ui.crafting_confirm_socket"

        local blessing =  target:FindAbilityByName("barracks_creep_attributes")
        if blessing ~= nil then
        	blessing:SetLevel(blessing:GetLevel()+1)
        end
        EmitSoundOn(sound_cast, target)
        UpgradeGlobalBarracks(GetBarracksLane(target:GetName()), blessing:GetLevel())
        GameRules.BuildingsUpgradeCounter[caster:GetPlayerOwnerID()] = (GameRules.BuildingsUpgradeCounter[caster:GetPlayerOwnerID()] or 0) + nUpgradesCost[self:GetAbilityName()]
        self:SpendCharge(FrameTime())
    end
end


function GetBarracksLane( name )
	if string.find(name, "mid") ~= nil then
		return "mid"
	elseif string.find(name, "top") ~= nil then
		return "top"
	elseif string.find(name, "bot") ~= nil then
		return "bot"
	end
	return nil
end

function UpgradeGlobalBarracks( lane, level )
	if lane == "top" then
		_G.GameMode.BarracksTopRangedLvl=level
	elseif lane == "mid" then
		_G.GameMode.BarracksMidRangedLvl=level
	elseif lane == "bot" then
		_G.GameMode.BarracksBotRangedLvl=level
	end
end