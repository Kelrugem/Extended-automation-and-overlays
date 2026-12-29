--
-- Please see the license.html file included with this distribution for
-- attribution and copyright information.
--

-- luacheck: globals ActorManager35E TokenManagerKel
-- luacheck: globals getRoll onAttackResolve onPostResolve getMissChanceRoll

local _fnOrigGetRoll;
local _fnOrigOnPostResolve;
local _fnOrigOnPostResolveMiss;
local _fnOrigOnAttackResolve;
local _fnOrigGetMissChanceRoll;

function onInit()
	_fnOrigGetRoll = ActionAttack.getRoll;
	ActionAttack.getRoll = getRoll;
	_fnOrigOnAttackResolve = ActionAttack.onAttackResolve;
	ActionAttack.onAttackResolve = onAttackResolve;
	_fnOrigOnPostResolve = GameManager.getMultiKeyFunction("onActionPostResolve", "attack");
	GameManager.setMultiKeyFunction("onActionPostResolve", "attack", onPostResolve);

	_fnOrigGetMissChanceRoll = ActionAttack.getMissChanceRoll;
	ActionAttack.getMissChanceRoll = getMissChanceRoll;
	_fnOrigOnPostResolveMiss = GameManager.getMultiKeyFunction("onActionPostResolve", "misschance");
	GameManager.setMultiKeyFunction("onActionPostResolve", "misschance", onPostResolveMiss);
end

function getRoll(rActor, rAction)
	local rRoll = _fnOrigGetRoll(rActor, rAction);
	if rRoll then
		if rAction.bSpell then
			rRoll.sDesc = rRoll.sDesc .. " [ACTION]";
		end
	end
	return rRoll;
end
function onAttackResolve(rSource, rTarget, rRoll, rMessage)
	if rRoll.sType == "critconfirm" then
		-- Getting rid of possible (dis)adv message parts
		rMessage.text = rMessage.text:gsub(" %[DROPPED %d+%]", "");
		rMessage.text = rMessage.text:gsub(" %[ADV%]", "");
		rMessage.text = rMessage.text:gsub(" %[DISADV%]", "");
	end

	_fnOrigOnAttackResolve(rSource, rTarget, rRoll, rMessage);
end
function onPostResolve(rSource, rTarget, rRoll)
	if _fnOrigOnPostResolve then
		_fnOrigOnPostResolve(rSource, rTarget, rRoll);
	end

	if rRoll.sType ~= "critconfirm" and rRoll.sDesc:match("%[ACTION%]") then
		if StringManager.contains({ "miss", "fumble", }, rRoll.sResult) then
			TokenManagerKel.setSaveOverlay(rTarget, -3);
		elseif StringManager.contains({ "hit", "crit", }, rRoll.sResult) then
			TokenManagerKel.setSaveOverlay(rTarget, -1);
		end
	end
end

function getMissChanceRoll(rSource, rTarget, rAttackRoll)
	local rRoll = _fnOrigGetMissChanceRoll(rSource, rTarget, rAttackRoll);
	if not rAttackRoll.bEtherealConceal and ActorManager35E.hasRollFeat(rSource, "Blind-Fight") and ((rAttackRoll.sRange or "M") == "M") then
		rRoll.nADV = 1;
		rRoll.sDesc = StringManager.append(rRoll.sDesc, "[BLIND-FIGHT]", "\r");
	end
	
	if rTarget then
		local sTargetName = ActorManager.getDisplayName(rTarget);
		rRoll.sDesc = string.format("%s [at %s]", rRoll.sDesc, sTargetName);
	end
	
	-- KEL For removing target, if RMMT is multi; note: setting a targetinghandler won't work for miss chance rolls because the rolls are initiated separately as succeeding rolls of separate attack rolls. Thus, targeting handlers only see one target at a time.
	rRoll.bRemoveOnMiss = false;
	if rAttackRoll.bRemoveOnMiss then
		rRoll.bRemoveOnMiss = true;
	end
	
	-- KEL Adding informations about Full attack to avoid loosing target on misschance, similar for action type
	if string.match(rAttackRoll.sDesc, "%[FULL%]") then
		rRoll.bFullAttack = true;
	else
		rRoll.bFullAttack = false;
	end
	local bAction = string.match(rAttackRoll.sDesc, "%[ACTION%]");
	if bAction then
		rRoll.bActionStuffForOverlay = true;
	else
		rRoll.bActionStuffForOverlay = false;
	end
	-- END
	
	return rRoll;
end

function onPostResolveMiss(rSource, rTarget, rRoll)
	if _fnOrigOnPostResolveMiss then
		_fnOrigOnPostResolveMiss(rSource, rTarget, rRoll);
	end

	if rRoll.nTarget then
		local nTotal = ActionsManager.total(rRoll);
		if nTotal <= rRoll.nTarget then
			if rTarget then
				-- KEL Adding Save Overlay
				if rRoll.bActionStuffForOverlay then
					TokenManagerKel.setSaveOverlay(rTarget, -3);
				end
				
				-- KEL Remove TARGET
				if not rRoll.bFullAttack then		
					-- REMOVE TARGET ON MISS OPTION
					local bRemoveTarget = false;
					if OptionsManager.isOption("RMMT", "on") then
						bRemoveTarget = true;
					elseif rRoll.bRemoveOnMiss then
						bRemoveTarget = true;
					end
					
					if bRemoveTarget then
						TargetingManager.removeTarget(ActorManager.getCTNodeName(rSource), ActorManager.getCTNodeName(rTarget));
					end
				end
			end
		else
			if rTarget then
				-- KEL Adding Save Overlay
				if rRoll.bActionStuffForOverlay then
					TokenManagerKel.setSaveOverlay(ActorManager.getCTNode(rTarget), -1);
				end
			end
		end
	end
end
