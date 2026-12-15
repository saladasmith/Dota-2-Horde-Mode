modifier_aoe_bonus = class({})

--------------------------------------------------------------------------------

function modifier_aoe_bonus:IsHidden() 		    return true end
function modifier_aoe_bonus:IsPurgable()		return false end
function modifier_aoe_bonus:RemoveOnDeath() 	return false end
function modifier_aoe_bonus:IsPermanent() 		return true end

--------------------------------------------------------------------------------

function modifier_aoe_bonus