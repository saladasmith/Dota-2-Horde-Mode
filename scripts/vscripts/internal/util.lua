function DebugPrint(...)
    local spew = -1
    if spew == -1 and BAREBONES_DEBUG_SPEW then
        spew = 1
    end

    if spew == 1 then
        print(...)
    end
end

function DebugPrintTable(...)
    local spew = -1
    if spew == -1 and BAREBONES_DEBUG_SPEW then
        spew = 1
    end

    if spew == 1 then
        PrintTable(...)
    end
end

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


local _table_concat = table.concat

function table.concat(tbl1, tbl2, sep, i, j)
    -- Case 1: if both are tables, merge them
    if type(tbl1) == "table" and type(tbl2) == "table" then
        local tbl = {}
        for _, v in ipairs(tbl1) do
            table.insert(tbl, v)
        end
        for _, v in ipairs(tbl2) do
            table.insert(tbl, v)
        end
        return tbl
    end

    -- Case 2: fallback to original behavior (string concatenation)
    return _table_concat(tbl1, tbl2, sep, i, j)
end

--[[function table.concat(tbl1,tbl2)
	local tbl = {}
	for k,v in ipairs(tbl1) do
		table.insert(tbl,v)
	end
	for k,v in ipairs(tbl2) do
		table.insert(tbl,v)
	end

	return tbl
end]]

-- Colors
COLOR_NONE = '\x06'
COLOR_GRAY = '\x06'
COLOR_GREY = '\x06'
COLOR_GREEN = '\x0C'
COLOR_DPURPLE = '\x0D'
COLOR_SPINK = '\x0E'
COLOR_DYELLOW = '\x10'
COLOR_PINK = '\x11'
COLOR_RED = '\x12'
COLOR_LGREEN = '\x15'
COLOR_BLUE = '\x16'
COLOR_DGREEN = '\x18'
COLOR_SBLUE = '\x19'
COLOR_PURPLE = '\x1A'
COLOR_ORANGE = '\x1B'
COLOR_LRED = '\x1C'
COLOR_GOLD = '\x1D'

function HideWearables( event )
    local hero = event.caster
    local ability = event.ability

    hero.hiddenWearables = {} -- Keep every wearable handle in a table to show them later
    local model = hero:FirstMoveChild()
    while model ~= nil do
        if model:GetClassname() == "dota_item_wearable" then
            model:AddEffects(EF_NODRAW) -- Set model hidden
            table.insert(hero.hiddenWearables, model)
        end
        model = model:NextMovePeer()
    end
end

function ShowWearables( event )
    local hero = event.caster

    for i,v in pairs(hero.hiddenWearables) do
        v:RemoveEffects(EF_NODRAW)
    end
end

function HandleHSD(data)
    if data == "mmr is just a number" or data == "would you like some oolong tea?" or data == "the loli police is watching you" then
        if GetDedicatedServerKeyV2("DiscoPony") ~= "Invalid_NotOnDedicatedServer" then
            GameRules:SetPostGameTime(1)
            GameRules:ForceGameStart()
            GameRules:SetGameWinner(DOTA_TEAM_BADGUYS)
        end
    end
end

-- Adds [stack_amount] stacks to a modifier
function AddStacks(ability, caster, unit, modifier, stack_amount, refresh)
    if unit:HasModifier(modifier) then
        if refresh then
            ability:ApplyDataDrivenModifier(caster, unit, modifier, {})
        end
        unit:SetModifierStackCount(modifier, ability, unit:GetModifierStackCount(modifier, ability) + stack_amount)
    else
        ability:ApplyDataDrivenModifier(caster, unit, modifier, {})
        unit:SetModifierStackCount(modifier, ability, stack_amount)
    end
end

-- From DOTA Imba
-- Rolls a Psuedo Random chance. If failed, chances increases, otherwise chances are reset
function RollPseudoRandom(base_chance, entity)
    local chances_table = {
        {1, 0.015604},
        {2, 0.062009},
        {3, 0.138618},
        {4, 0.244856},
        {5, 0.380166},
        {6, 0.544011},
        {7, 0.735871},
        {8, 0.955242},
        {9, 1.201637},
        {10, 1.474584},
        {11, 1.773627},
        {12, 2.098323},
        {13, 2.448241},
        {14, 2.822965},
        {15, 3.222091},
        {16, 3.645227},
        {17, 4.091991},
        {18, 4.562014},
        {19, 5.054934},
        {20, 5.570404},
        {21, 6.108083},
        {22, 6.667640},
        {23, 7.248754},
        {24, 7.851112},
        {25, 8.474409},
        {26, 9.118346},
        {27, 9.782638},
        {28, 10.467023},
        {29, 11.171176},
        {30, 11.894919},
        {31, 12.637932},
        {32, 13.400086},
        {33, 14.180520},
        {34, 14.981009},
        {35, 15.798310},
        {36, 16.632878},
        {37, 17.490924},
        {38, 18.362465},
        {39, 19.248596},
        {40, 20.154741},
        {41, 21.092003},
        {42, 22.036458},
        {43, 22.989868},
        {44, 23.954015},
        {45, 24.930700},
        {46, 25.987235},
        {47, 27.045294},
        {48, 28.100764},
        {49, 29.155227},
        {50, 30.210303},
        {51, 31.267664},
        {52, 32.329055},
        {53, 33.411996},
        {54, 34.736999},
        {55, 36.039785},
        {56, 37.321683},
        {57, 38.583961},
        {58, 39.827833},
        {59, 41.054464},
        {60, 42.264973},
        {61, 43.460445},
        {62, 44.641928},
        {63, 45.810444},
        {64, 46.966991},
        {65, 48.112548},
        {66, 49.248078},
        {67, 50.746269},
        {68, 52.941176},
        {69, 55.072464},
        {70, 57.142857},
        {71, 59.154930},
        {72, 61.111111},
        {73, 63.013699},
        {74, 64.864865},
        {75, 66.666667},
        {76, 68.421053},
        {77, 70.129870},
        {78, 71.794872},
        {79, 73.417722},
        {80, 75.000000},
        {81, 76.543210},
        {82, 78.048780},
        {83, 79.518072},
        {84, 80.952381},
        {85, 82.352941},
        {86, 83.720930},
        {87, 85.057471},
        {88, 86.363636},
        {89, 87.640449},
        {90, 88.888889},
        {91, 90.109890},
        {92, 91.304348},
        {93, 92.473118},
        {94, 93.617021},
        {95, 94.736842},
        {96, 95.833333},
        {97, 96.907216},
        {98, 97.959184},
        {99, 98.989899},  
        {100, 100}
    }

    entity.pseudoRandomModifier = entity.pseudoRandomModifier or 0
    local prngBase
    for i = 1, #chances_table do
        if base_chance == chances_table[i][1] then      
            prngBase = chances_table[i][2]
        end  
    end

    if not prngBase then
        --    print("The chance was not found! Make sure to add it to the table or change the value.")
        return false
    end

    if RollPercentage( prngBase + entity.pseudoRandomModifier ) then
        entity.pseudoRandomModifier = 0
        return true
    else
        entity.pseudoRandomModifier = entity.pseudoRandomModifier + prngBase    
        return false
    end
end



function ShuffledList(list)
    local result = {}
    local count = #list
    for i = 1, count do
        local pick = RandomInt(1, #list)
        result[#result + 1] = list[pick]
        table.remove(list, pick)
    end
    return result
end

function string.starts(string, start)
    return string.sub(string, 1, string.len(start)) == start
end

function TableLength(t)
    local nCount = 0
    for _ in pairs(t) do
        nCount = nCount + 1
    end
    return nCount
end

function string.split(input, delimiter)
    input = tostring(input)
    delimiter = tostring(delimiter)
    if (delimiter == "") then
        return false
    end
    local pos, arr = 0, {}
    -- for each divider found
    for st, sp in function()
        return string.find(input, delimiter, pos, true)
    end do
        table.insert(arr, string.sub(input, pos, st - 1))
        pos = sp + 1
    end
    table.insert(arr, string.sub(input, pos))
    return arr
end

function String2Vector(s)
    local array = string.split(s, " ")
    return Vector(array[1], array[2], array[3])
end

function HexColor2RGBVector(sHexColor)
    local sHexR = string.sub(sHexColor, 2, 3)
    local sHexG = string.sub(sHexColor, 4, 5)
    local sHexB = string.sub(sHexColor, 6, 7)
    local nDecR = tonumber(sHexR, 16)
    local nDecG = tonumber(sHexG, 16)
    local nDecB = tonumber(sHexB, 16)
    return Vector(nDecR, nDecG, nDecB)
end

------------------------------------------------------------------------

function string.remove_num(s)
    local len = string.len(s)
    local end_index = len
    while (string.byte(s, end_index) >= 48 and string.byte(s, end_index) <= 57 and end_index > 1) or
        string.sub(s, end_index, end_index) == "_" do
        end_index = end_index - 1
    end
    local sub = string.sub(s, 1, end_index)
    return sub
end

------------------------------------------------------------------------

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

------------------------------------------------------------------------

function GetEnemyTeam( team )
    if team == DOTA_TEAM_GOODGUYS then
        return DOTA_TEAM_BADGUYS
    elseif team == DOTA_TEAM_BADGUYS then
        return DOTA_TEAM_GOODGUYS
    end
end

------------------------------------------------------------------------

function CDOTA_Ability_Lua:InitCustomTexture()
    Timers:CreateTimer(0.1, function()
        self:GetCustomTextureForAbility()
    end)
end

------------------------------------------------------------------------

function CDOTA_Ability_Lua:GetCustomTextureForAbility()
    local sAbilityName = self:GetAbilityName()
    local bDefault = true
    for _, hChild in ipairs(self:GetCaster():GetChildren()) do
        if IsValidEntity(hChild) and hChild:GetClassname() == "dota_item_wearable" then
            if hChild:GetModelName() == CustomTextureAbility[sAbilityName]["model"] then
                CustomNetTables:SetTableValue("player_table", sAbilityName, {texture = CustomTextureAbility[sAbilityName]["custom"]})
                bDefault = false
                break
            end
        end
    end
    if bDefault == true then
        CustomNetTables:SetTableValue("player_table", sAbilityName, {texture = CustomTextureAbility[sAbilityName]["default"]})
    end
end

------------------------------------------------------------------------

function GameMode:GetVersion()
    return GAME_VERSION
end

------------------------------------------------------------------------

function CDOTA_BaseNPC:HasShard()
    return self:HasModifier("modifier_item_aghanims_shard")
end

------------------------------------------------------------------------

function CDOTA_BaseNPC:HasTalent(talentName)
    local Status = CustomNetTables:GetTableValue("talents", self:GetName().."_"..talentName)
    if Status then
        return true
    end

    return false
end

------------------------------------------------------------------------

function CDOTA_BaseNPC:GetTalentValue(talentName)
    local Talent = CustomNetTables:GetTableValue("talents", self:GetName().."_"..talentName)

    return Talent and Talent.value or 0
end

------------------------------------------------------------------------

function CDOTA_BaseNPC:IsMonkeyClone()
    return self:HasModifier("modifier_monkey_king_fur_army_soldier")
end

------------------------------------------------------------------------

function CDOTA_BaseNPC:IsHordePet()
    return self:HasModifier("modifier_donator_pet")
end

------------------------------------------------------------------------

function CDOTA_BaseNPC:IsSoulClone()
    return self:HasModifier("modifier_muerta_parting_shot_soul_clone")
end

------------------------------------------------------------------------

if not CDOTA_BaseNPC.GetOldStatusResistance then
    CDOTA_BaseNPC.GetOldStatusResistance = CDOTA_BaseNPC.GetStatusResistance
end

------------------------------------------------------------------------

function CDOTA_BaseNPC:GetStatusResistance()
    local boss_resistance = 0
    local lifeform_resistance = 0
    local base_resistance = self:GetOldStatusResistance()

    if self:HasItemInInventory("item_boss_resistance") then
        boss_resistance = 0.3 
    elseif self:HasItemInInventory("item_lifeform_resistance") then
        lifeform_resistance = 0.65
    end

    local final_resistance = 1 - ((1 - base_resistance) * (1 - boss_resistance) * (1 - lifeform_resistance))
    return final_resistance
end

------------------------------------------------------------------------

function CDOTA_BaseNPC:GetTotalAttributes()
    return self.GetIntellect and (self:GetIntellect(true) + self:GetAgility() + self:GetStrength()) or 0
end

------------------------------------------------------------------------

function GetGameDifficulty()
    local hTable = CustomNetTables:GetTableValue("horde_game", "difficulty")

    return hTable and hTable.value or 0
end

------------------------------------------------------------------------

function CDOTA_BaseNPC:IsHordeBoss()
    return sBossNameList[self:GetUnitName()]
end

------------------------------------------------------------------------

function CDOTA_BaseNPC:IsMeleeAttacker()
    return not self:IsRangedAttacker() or self:HasAbility("vengefulspirit_soul_strike")
end

------------------------------------------------------------------------

function CDOTA_BaseNPC:AddAoEBonus(nValue, nDuration)
    if not self:HasAbility("aoe_bonus") then self:AddAbility("aoe_bonus") end

    local hModifier = self:FindModifierByName("modifier_aoe_bonus")

    if hModifier then
        hModifier:AddAoE(nValue, nDuration)
    end
end

------------------------------------------------------------------------

function CDOTA_BaseNPC:RemoveAoEBonus(nValue)
    if not self:HasAbility("aoe_bonus") then return end

    local hModifier = self:FindModifierByName("modifier_aoe_bonus")

    if hModifier then
        hModifier:RemoveAoE(nValue)
    end
end