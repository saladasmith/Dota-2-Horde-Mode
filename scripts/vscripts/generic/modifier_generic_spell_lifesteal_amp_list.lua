VanillaSpellLifestealAmplifiers = {
	["modifier_item_kaya"] = 24,
	["modifier_item_kaya_and_sange"] = 30,
	["modifier_item_yasha_and_kaya"] = 30,
	["modifier_item_trident"] = 30,
}


function IsVanillaSpellLifestealAmp(sModifier)
	return VanillaSpellLifestealAmplifiers[sModifier] or 0
end