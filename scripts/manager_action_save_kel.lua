--
-- Please see the license.html file included with this distribution for
-- attribution and copyright information.
--

-- luacheck: globals TokenManagerKel
-- luacheck: globals onSavePostResolve

function onInit()
	GameManager.addEventFunction("onSavePostResolve", onSavePostResolve);
end

function onSavePostResolve(rSource, rTarget, rRoll)
	if StringManager.contains({ "critsuccess", "success", "none", }, rRoll.sResult) then
		TokenManagerKel.setSaveOverlay(rSource, -3);
	elseif StringManager.contains({ "half_success", "half_failure", }, rRoll.sResult) then
		TokenManagerKel.setSaveOverlay(rSource, -2);
	elseif StringManager.contains({ "critfailure", "failure", }, rRoll.sResult) then
		TokenManagerKel.setSaveOverlay(rSource, -1);
	else
		TokenManagerKel.setSaveOverlay(rSource, 0);
	end
end
