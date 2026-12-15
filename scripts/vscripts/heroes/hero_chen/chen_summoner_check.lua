
LinkLuaModifier("modifier_chen_summoner_check", "heroes/hero_chen/chen_summoner_check", LUA_MODIFIER_MOTION_NONE)

chen_summoner_check	= chen_summoner_check or class({})

function chen_summoner_check:Spawn()
    if IsServer() then
        self:SetLevel(1)
    end
end

function chen_summoner_check:GetIntrinsicModifierName()
	return "modifier_chen_summoner_check"
end



modifier_chen_summoner_check = modifier_chen_summoner_check or class({})

function modifier_chen_summoner_check:IsHidden()	
	return true 
end

function modifier_chen_summoner_check:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_ABILITY_FULLY_CAST
	}
end


function modifier_chen_summoner_check:OnAbilityFullyCast(keys)
	if keys.unit == self:GetParent() then
        if keys.ability:GetName() == "chen_holy_persuasion" and keys.ability:GetCursorTarget() then
            local target = keys.ability:GetCursorTarget()

            if target == keys.unit then
                return
            end

            local data = target
            data.entindex = target:entindex()
            Summon:OnNPCSpawned(data)
            
            if target:IsRangedAttacker() then
                if not target:HasAbility("chen_splash") then
                    target:AddAbility("chen_splash")
                    target:FindAbilityByName("chen_splash"):SetLevel(1)
                end
            else
                if not target:HasAbility("chen_cleave") then
                    target:AddAbility("chen_cleave")
                    target:FindAbilityByName("chen_cleave"):SetLevel(1)
                end
            end
        elseif keys.ability:GetName() == "chen_summon_convert" then
            Timers:CreateTimer(0.1, function()
                local hAllies = FindUnitsInRadius(keys.unit:GetTeamNumber(), keys.unit:GetAbsOrigin(), nil, 500, DOTA_UNIT_TARGET_TEAM_FRIENDLY,  DOTA_UNIT_TARGET_BASIC, 0, FIND_CLOSEST, false)
                for _, hAlly in pairs(hAllies) do
                    if hAlly:HasModifier("modifier_chen_holy_persuasion") then
                        if hAlly:IsRangedAttacker() then
                            if not hAlly:HasAbility("chen_splash") then
                                hAlly:AddAbility("chen_splash")
                                hAlly:FindAbilityByName("chen_splash"):SetLevel(1)
                            end
                        else
                            if not hAlly:HasAbility("chen_cleave") then
                                hAlly:AddAbility("chen_cleave")
                                hAlly:FindAbilityByName("chen_cleave"):SetLevel(1)
                            end
                        end
                    end
                end
            end)
        end
	end
end