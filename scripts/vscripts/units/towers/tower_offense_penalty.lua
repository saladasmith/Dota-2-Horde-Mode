
tower_offense_penalty = class({})
modifier_tower_offense_penalty = class({})


function tower_offense_penalty:GetIntrinsicModifierName()
	return "modifier_tower_offense_penalty" end


function modifier_tower_offense_penalty:IsHidden()			if self:GetAbility() then return self:GetAbility():GetLevel() < 1 else return false end end
function modifier_tower_offense_penalty:IsPurgable()		return false end
function modifier_tower_offense_penalty:IsDebuff()			return true end
function modifier_tower_offense_penalty:RemoveOnDeath()		return false end
function modifier_tower_offense_penalty:GetAttributes()		return MODIFIER_ATTRIBUTE_NONE end

function modifier_tower_offense_penalty:OnCreated()
	if not IsServer() then return end
	self.team = self:GetParent():GetTeamNumber()
	self.enemy_ancient_finder = {}
	self.enemy_ancient_finder[2] = "dota_horde_fort"
	self.enemy_ancient_finder[3] = "dota_defenders_fort"
end

function modifier_tower_offense_penalty:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_DEATH,
	}
end 

function modifier_tower_offense_penalty:OnDeath(params)
	if IsServer() then
		if params.unit ~= self:GetParent() then return end
		local enemy_ancient = Entities:FindByName(nil, self.enemy_ancient_finder[self.team])
		if enemy_ancient then
			local ability = enemy_ancient:FindAbilityByName("global_offense_buff")
			if ability == nil then
				enemy_ancient:AddAbility("global_offense_buff")
				ability = enemy_ancient:FindAbilityByName("global_offense_buff")
				ability:SetLevel(1)
			else
				ability:SetLevel(ability:GetLevel() + 1)
			end
			self:AnnounceTowerDeath(self.team)
		end
	end
end

function modifier_tower_offense_penalty:AnnounceTowerDeath(team)
	if team == DOTA_TEAM_GOODGUYS then
    	GameRules:SendCustomMessage("#Tower_Death_Radiant",0,0)
    else
    	GameRules:SendCustomMessage("#Tower_Death_Dire",0,0)
    end
end


function modifier_tower_offense_penalty:GetTexture()
    return "global_debuff"
end