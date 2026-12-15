VanillaLifestealAmplifiers = {
	["modifier_item_sange"] = 20,
	["modifier_item_kaya_and_sange"] = 22,
	["modifier_item_sange_and_yasha"] = 22,
	["modifier_item_trident"] = 30,
}


function IsVanillaLifestealAmp(sModifier)
	return VanillaLifestealAmplifiers[sModifier] or 0
end