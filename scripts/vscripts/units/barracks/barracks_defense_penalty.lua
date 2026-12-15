
if barracks_defense_penalty == nil then barracks_defense_penalty = class({}) end
if modifier_barracks_defense_penalty == nil then modifier_barracks_defense_penalty = class({}) end


function barracks_defense_penalty:GetIntrinsicModifierName()
	return "modifier_barracks_defense_penalty" end


function modifier_barracks_defense_penalty:IsHidden()			if self:GetAbility() then return self:GetAbility():GetLevel() < 1 end end
function modifier_barracks_defense_penalty:IsPurgable()			return false end
function modifier_barracks_defense_penalty:IsDebuff()			return true end
function modifier_barracks_defense_penalty:RemoveOnDeath()		return false end
function modifier_barracks_defense_penalty:GetAttributes()		return MODIFIER_ATTRIBUTE_NONE end

function modifier_barracks_defense_penalty:OnCreated()
	if not IsServer() then return end
	self.team = self:GetParent():GetTeamNumber()
	self.enemy_ancient_finder = {}
	self.enemy_ancient_finder[2] = "dota_horde_fort"
	self.enemy_ancient_finder[3] = "dota_defenders_fort"
end

function modifier_barracks_defense_penalty:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_DEATH,
	}
end 

function modifier_barracks_defense_penalty:OnDeath(params)
	if not IsServer() then return end
	if params.unit ~= self:GetParent() then return end
	local enemy_ancient = Entities:FindByName(nil, self.enemy_ancient_finder[self.team])
	if enemy_ancient ~= nil then
		local ability = enemy_ancient:FindAbilityByName("global_armor_buff")
		if ability == nil then
			enemy_ancient:AddAbility("global_armor_buff")
			ability = enemy_ancient:FindAbilityByName("global_armor_buff")
			ability:SetLevel(1)
		else
			ability:SetLevel(ability:GetLevel() + 1)
		end
		self:AnnounceBarracksDeath(self.team)
	end
end

function modifier_barracks_defense_penalty:AnnounceBarracksDeath(team)
	if team == DOTA_TEAM_GOODGUYS then
    	GameRules:SendCustomMessage("#Barracks_Death_Radiant",0,0)
    else
    	GameRules:SendCustomMessage("#Barracks_Death_Dire",0,0)
    end
end


function modifier_barracks_defense_penalty:GetTexture()
    return "global_armor_debuff"
end