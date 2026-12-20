--
-- Please see the license.html file included with this distribution for
-- attribution and copyright information.
--

-- luacheck: globals TokenManagerKel
-- luacheck: globals onPostResolve checkImmune

local _fnOrigOnPostResolve;
local _fnOrigOnPostResolveCLC;
local _fnOrigOnPostResolveSpellSave;

function onInit()
	_fnOrigOnPostResolve = GameManager.getMultiKeyFunction("onActionPostResolve", "cast");
	GameManager.setMultiKeyFunction("onActionPostResolve", "cast", onPostResolve);

	_fnOrigOnPostResolveCLC = GameManager.getMultiKeyFunction("onActionPostResolve", "clc");
	GameManager.setMultiKeyFunction("onActionPostResolve", "clc", onPostResolveCLC);
	_fnOrigOnPostResolveSpellSave = GameManager.getMultiKeyFunction("onActionPostResolve", "spellsave");
	GameManager.setMultiKeyFunction("onActionPostResolve", "spellsave", onPostResolveSpellSave);
	-- ActionsManager.registerResultHandler("clc", onCLC);
end


function onPostResolve(rSource, rTarget, rRoll)
	if _fnOrigOnPostResolve then
		_fnOrigOnPostResolve(rSource, rTarget, rRoll);
	end

	checkImmune(rSource, rTarget, rRoll);
end
function onPostResolveCLC(rSource, rTarget, rRoll)
	if _fnOrigOnPostResolveCLC then
		_fnOrigOnPostResolveCLC(rSource, rTarget, rRoll);
	end
	
	checkImmune(rSource, rTarget, rRoll);
end
function onPostResolveSpellSave(rSource, rTarget, rRoll)
	if _fnOrigOnPostResolveSpellSave then
		_fnOrigOnPostResolveSpellSave(rSource, rTarget, rRoll);
	end

	checkImmune(rSource, rTarget, rRoll);
end

function checkImmune(rSource, rTarget, rRoll)
	local bSpellImmunity = EffectManager.hasTag(rTarget, "IMMUNE", { rTarget = rSource, bFilterAllDesc = true, tFilter = { "spell" }, tActionTags = rRoll.tActionTags, });
	if not bSpellImmunity then
		TokenManagerKel.setSaveOverlay(rTarget, -1);
		return;
	end

	ChatManager.sendMessage("[IMMUNE TO SPELLS]", { bSecret = rRoll.bSecret, rActor = rTarget, sIcon = "action_save_success_crit", });
	TokenManagerKel.setSaveOverlay(rTarget, -3);

	if rSource then
		local bRemoveTarget = false;
		if OptionsManager.isOption("RMMT", "on") then
			bRemoveTarget = true;
		elseif rRoll.bRemoveOnMiss then
			bRemoveTarget = true;
		end

		if bRemoveTarget then
			TargetingManager.removeTarget(ActorManager.getCTNode(rSource), ActorManager.getCTNode(rTarget));
		end
	end
end

-- function onCLC(rSource, rTarget, rRoll)
	-- local rMessage = ActionsManager.createActionMessage(rSource, rRoll);

	-- local nTotal = ActionsManager.total(rRoll);
	-- local bSRAllowed = not string.match(rRoll.sDesc, "%[SR NOT ALLOWED%]");
	
	-- if rTarget then
		-- -- KEL adding SR and overlays etc
		-- -- Effect called again, but no problem for [ROLL] etc. because of bSRAllowed check. Maybe change later for performance and aesthetics?
		-- local nSRMod, nSRCount = EffectManager35E.getEffectsBonus(rTarget, {"SR"}, true, nil, rSource, false, rRoll.tags);
		-- rMessage.text = rMessage.text .. " [at " .. ActorManager.getDisplayName(rTarget) .. "]";
		
		-- if bSRAllowed then
			-- local nSR = math.max(ActorManager35E.getSpellDefense(rTarget),nSRMod);
			-- if nSR > 0 then
				-- if nTotal >= nSR then
					-- rMessage.text = rMessage.text .. " [SUCCESS]";
					-- TokenManagerKel.setSaveOverlay(ActorManager.getCTNode(rTarget), -1);
				-- else
					-- rMessage.text = rMessage.text .. " [FAILURE]";
					-- TokenManagerKel.setSaveOverlay(ActorManager.getCTNode(rTarget), -3);
					-- if rSource then
						-- local bRemoveTarget = false;
						-- if OptionsManager.isOption("RMMT", "on") then
							-- bRemoveTarget = true;
						-- elseif rRoll.bRemoveOnMiss then
							-- bRemoveTarget = true;
						-- end
						
						-- if bRemoveTarget then
							-- TargetingManager.removeTarget(ActorManager.getCTNodeName(rSource), ActorManager.getCTNodeName(rTarget));
						-- end
					-- end
				-- end
			-- else
				-- rMessage.text = rMessage.text .. " [TARGET HAS NO SR]";
			-- end
		-- end
	-- end
	
	-- Comm.deliverChatMessage(rMessage);
-- end

