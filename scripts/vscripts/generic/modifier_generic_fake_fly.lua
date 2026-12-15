modifier_generic_fake_fly = class({})


function modifier_generic_fake_fly:IsDebuff()
	return false
end

function modifier_generic_fake_fly:IsHidden()
	return true
end



function modifier_generic_fake_fly:CheckState()
	local state = {
	[MODIFIER_STATE_FLYING_FOR_PATHING_PURPOSES_ONLY] = true,
	}

	return state
end