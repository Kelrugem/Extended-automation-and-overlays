--
-- Please see the license.html file included with this distribution for
-- attribution and copyright information.
--

-- luacheck: globals GameSystem DataCommonKel SpellManagerKel TokenManagerKel
-- luacheck: globals onActorGetHealthStatus setWoundOverlayByStatus
-- luacheck: globals rest
-- luacheck: globals onNoDexTagCheck

local _fnOrigGetHealthStatus;
local _fnOrigRest;

function onInit()
	_fnOrigGetHealthStatus = GameManager.getFunction("onActorGetHealthStatus");
	GameManager.setFunction("onActorGetHealthStatus", onActorGetHealthStatus);
	
	_fnOrigRest = GameManager.getFunction("onActorRest");
	GameManager.setFunction("onActorRest", rest);

	EffectManager.setConditionalCheck("NODEX", onNoDexTagCheck);
end


--
--	HEALTH
--

-- NOTE: We can not use default effect checking in this function;
-- 		as it will cause endless loop with conditionals that check health
function onActorGetHealthStatus(rActor)
	local nPercentNonlethal, sStatus, nPercentLethal = _fnOrigGetHealthStatus(rActor);
	setWoundOverlayByStatus(rActor, sStatus);
	return nPercentNonlethal, sStatus, nPercentLethal;
end
function setWoundOverlayByStatus(rActor, sStatus)
	local nodeCT = ActorManager.getCTNode(rActor);
	if not nodeCT then
		return;
	end

	if sStatus == ActorHealthManager.STATUS_DEAD then
		TokenManagerKel.setWoundOverlay(nodeCT, 1);
	elseif sStatus == ActorHealthManager.STATUS_DYING then
		if EffectManager.hasText(rActor, "Stable", { bSkipConditionals = true, }) then
			TokenManagerKel.setWoundOverlay(nodeCT, 3);
		else
			TokenManagerKel.setWoundOverlay(nodeCT, 2);
		end
	elseif sStatus == ActorHealthManager.STATUS_UNCONSCIOUS then
		TokenManagerKel.setWoundOverlay(nodeCT, 9);
	elseif sStatus == ActorHealthManager.STATUS_DISABLED then
		TokenManagerKel.setWoundOverlay(nodeCT, 8);
	elseif sStatus == ActorHealthManager.STATUS_STAGGERED then
		TokenManagerKel.setWoundOverlay(nodeCT, 10);
	elseif sStatus == ActorHealthManager.STATUS_CRITICAL then
		TokenManagerKel.setWoundOverlay(nodeCT, 4);
	elseif sStatus == ActorHealthManager.STATUS_HEAVY then
		TokenManagerKel.setWoundOverlay(nodeCT, 5);
	elseif sStatus == ActorHealthManager.STATUS_MODERATE then
		TokenManagerKel.setWoundOverlay(nodeCT, 6);
	elseif sStatus == ActorHealthManager.STATUS_LIGHT then
		TokenManagerKel.setWoundOverlay(nodeCT, 7);
	elseif sStatus == ActorHealthManager.STATUS_SIMPLE_HEAVY then
		TokenManagerKel.setWoundOverlay(nodeCT, 5);
	elseif sStatus == ActorHealthManager.STATUS_SIMPLE_WOUNDED then
		TokenManagerKel.setWoundOverlay(nodeCT, 7);
	else
		TokenManagerKel.setWoundOverlay(nodeCT, 0);
	end
end

--
--	REST
--

function rest(rActor, sRestType)
	if not _fnOrigRest(rActor, sRestType) then
		return false;
	end

	if sRestType == "short" then
		SpellManagerKel.resetShortSpells(rActor);
	end
	return true;
end

--
--	MISC
--

function onNoDexTagCheck(rActor, _, tCheckData, tEffectData)
	for _,s in ipairs(DataCommonKel.tnodex) do
		local tData = {
			rTarget = tCheckData and tCheckData.rCondTarget,
			tEffectsIgnore = UtilityManager.copyDeep(tCheckData.tEffectsIgnore) or {};
			bIgnoreExpire = true,
			tParent = tCheckData,
		};
		table.insert(tData.tEffectsIgnore, tEffectData.node);
		if EffectManager.hasText(rActor, s, tData) then
			return true;
		end
	end
	return false;
end