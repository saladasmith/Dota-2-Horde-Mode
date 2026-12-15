modifier_generic_fly = class({})


function modifier_generic_fly:IsDebuff()
	return false
end

function modifier_generic_fly:IsHidden()
	return true
end



function modifier_generic_fly:CheckState()
	local state = {
		[MODIFIER_STATE_FLYING] = true,
	}

	return state
end