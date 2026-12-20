--
-- Please see the license file included with this distribution for
-- attribution and copyright information.
--

-- luacheck: globals initOptions

function onInit()
	initOptions();
end

function initOptions()
	OptionsManager.registerOptionData({	sKey = "SO", sGroupRes = "option_header_overlays", });
	OptionsManager.registerOptionData({	sKey = "WO", sGroupRes = "option_header_overlays", });
	OptionsManager.registerOptionData({
		sKey = "KELBLOOD", sGroupRes = "option_header_overlays",
		tCustom = {
			labelsres = "option_val_blood25|option_val_blood50|option_val_blood75|option_val_blood100",
			values = "25|50|75|100",
			baselabelres = "option_val_off",
			baseval = "off",
			default = "off",
		},
	});
end
