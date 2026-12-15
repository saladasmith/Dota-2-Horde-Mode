if ClientChatWheel == nil then ClientChatWheel = class({}) end

function ClientChatWheel:Start()
	ListenToGameEvent("horde_wheel", Dynamic_Wrap(ClientChatWheel, 'HandleWheel'), self)
	ListenToGameEvent("horde_wheel_alt", Dynamic_Wrap(ClientChatWheel, 'HandleWheelAlt'), self)
	ListenToGameEvent("update_cosmetic_icon", Dynamic_Wrap(ClientChatWheel, 'UpdateCosmeticIcon'), self)
    ListenToGameEvent("force_wheel_update", Dynamic_Wrap(ClientChatWheel, 'ForceWheelOpen'), self)
    ListenToGameEvent("force_wheel_update_2", Dynamic_Wrap(ClientChatWheel, 'ForceWheelClose'), self)
end

function ClientChatWheel:ForceWheelOpen(params)
    SendToConsole("+chatwheel")
end

function ClientChatWheel:ForceWheelClose(params)
    SendToConsole("-chatwheel")
end

function ClientChatWheel:HandleWheel(params)
	if params.type == 1 then
		SendToConsole("+herochatwheel")
	else
		SendToConsole("-herochatwheel")
	end
end

function ClientChatWheel:HandleWheelAlt(params)
	if params.type == 1 then
		SendToConsole("+chatwheel2")
	else
		SendToConsole("-chatwheel2")
	end
end


function ClientChatWheel:UpdateCosmeticIcon(params)
	local hHero = EntIndexToHScript(params.hero_id)

	local sName = params.ability
	if sName then
		if type(sName) == "table" then
			for _, sAbility in pairs(sName) do
				local hAbility = hHero:FindAbilityByName(sAbility)
				if hAbility then
					hAbility.UpdateIcon = true
				end
			end
		else
			local hAbility = hHero:FindAbilityByName(sName)
			if hAbility then
				hAbility.UpdateIcon = true
			end
		end
	end
end

ClientChatWheel:Start()

--------------------------------------------------------------------------------

function C_DOTA_BaseNPC:HasShard()
    return self:HasModifier("modifier_item_aghanims_shard")
end

--------------------------------------------------------------------------------

function C_DOTA_BaseNPC:IsMonkeyClone()
    return self:HasModifier("modifier_monkey_king_fur_army_soldier")
end

--------------------------------------------------------------------------------

function C_DOTA_BaseNPC:IsTempestDouble()
    return self:HasModifier("modifier_arc_warden_tempest_double")
end

--------------------------------------------------------------------------------

function C_DOTA_BaseNPC:IsHordePet()
	return self:HasModifier("modifier_donator_pet")
end

------------------------------------------------------------------------

function C_DOTA_BaseNPC:IsSoulClone()
    return self:HasModifier("modifier_muerta_parting_shot_soul_clone")
end

--------------------------------------------------------------------------------

function C_DOTA_Ability_Lua:GetCustomTexture()
    if self.AbilityTexture and not self.UpdateIcon then
		return self.AbilityTexture
	end

	self.AbilityTexture = CustomNetTables:GetTableValue("player_table", self:GetAbilityName())
	if self.AbilityTexture then
		self.AbilityTexture = self.AbilityTexture.texture
	end
	self.UpdateIcon = false

	return self.AbilityTexture
end

--------------------------------------------------------------------------------

function C_DOTA_BaseNPC:HasTalent(talentName)
    local Status = CustomNetTables:GetTableValue("talents", self:GetName().."_"..talentName)
    if Status then
        return true
    end
    return false
end

--------------------------------------------------------------------------------

function C_DOTA_BaseNPC:GetTalentValue(talentName)
    local Talent = CustomNetTables:GetTableValue("talents", self:GetName().."_"..talentName)
    return Talent and Talent.value or 0
end

------------------------------------------------------------------------

function C_DOTA_BaseNPC:GetTotalAttributes()
    return self.GetIntellect and (self:GetIntellect(true) + self:GetAgility() + self:GetStrength()) or 0
end

------------------------------------------------------------------------

function C_DOTA_BaseNPC:IsMeleeAttacker()
    return not self:IsRangedAttacker() or self:FindAbilityByName("vengefulspirit_soul_strike")
end

--------------------------------------------------------------------------------

function PrintTable(t, indent, done)
    --print ( string.format ('PrintTable type %s', type(keys)) )
    if type(t) ~= "table" then return end

    done = done or {}
    done[t] = true
    indent = indent or 0

    local l = {}
    for k, v in pairs(t) do
        table.insert(l, k)
    end

    table.sort(l)
    for k, v in ipairs(l) do
        -- Ignore FDesc
        if v ~= 'FDesc' then
            local value = t[v]

            if type(value) == "table" and not done[value] then
                done [value] = true
                print(string.rep ("\t", indent)..tostring(v)..":")
                PrintTable (value, indent + 2, done)
            elseif type(value) == "userdata" and not done[value] then
                done [value] = true
                print(string.rep ("\t", indent)..tostring(v)..": "..tostring(value))
                PrintTable ((getmetatable(value) and getmetatable(value).__index) or getmetatable(value), indent + 2, done)
            else
                if t.FDesc and t.FDesc[v] then
                    print(string.rep ("\t", indent)..tostring(t.FDesc[v]))
                else
                    print(string.rep ("\t", indent)..tostring(v)..": "..tostring(value))
                end
            end
        end
    end
end

--------------------------------------------------------------------------------

function ParseBool( value )
    if value == true then
        return true
    elseif value == 0 or value == "0" then
        return false
    elseif value == false or value == nil then
        return false
    else 
        return true
    end
end

--------------------------------------------------------------------------------

AttributeFuncWrap = {
	[DOTA_ATTRIBUTE_STRENGTH] = 		function(hHero) return hHero:GetStrength() 		end,
	[DOTA_ATTRIBUTE_AGILITY] = 			function(hHero) return hHero:GetAgility() 		end,
	[DOTA_ATTRIBUTE_INTELLECT] = 		function(hHero) return hHero:GetIntellect(true) 	end,
}



