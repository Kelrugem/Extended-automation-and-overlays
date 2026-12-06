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

-- BMOS's feat search etc., see also CharManager hasFeat and hasTrait
function hasSpecialAbility(rActor, sSearchStringIni, bFeat, bTrait, bSpecialAbility)
	if not rActor or not sSearchStringIni then
		return false;
	end
	local nodeActor = rActor.sCreatureNode;

	local sSearchString = string.lower(sSearchStringIni);
	local sSearchString = string.gsub(sSearchString, '%-', '%%%-');
	-- local sSearchString = StringManager.trim(sSearchStringIni:lower());
	if ActorManager.isPC(nodeActor) then
		if bFeat then
			for _,vNode in ipairs(DB.getChildList(nodeActor .. '.featlist')) do
				local sFeatName = StringManager.trim(DB.getValue(vNode, 'name', ''):lower());
				if sFeatName and string.match(sFeatName, sSearchString) then
					return true;
				end
			end
		end
		if bTrait then
			for _,vNode in ipairs(DB.getChildList(nodeActor .. '.traitlist')) do
				local sTraitName = StringManager.trim(DB.getValue(vNode, 'name', ''):lower());
				if sTraitName and string.match(sTraitName, sSearchString) then
					return true;
				end
			end
		end
		if bSpecialAbility then
			for _,vNode in ipairs(DB.getChildList(nodeActor .. '.specialabilitylist')) do
				local sSpecialAbilityName = StringManager.trim(DB.getValue(vNode, 'name', ''):lower());
				if sSpecialAbilityName and string.match(sSpecialAbilityName, sSearchString) then
					return true;
				end
			end
		end
	else
		local sSpecialQualities = string.lower(DB.getValue(nodeActor .. '.specialqualities', ''));
		local sSpecAtks = string.lower(DB.getValue(nodeActor .. '.specialattacks', ''));
		local sFeats = string.lower(DB.getValue(nodeActor .. '.feats', ''));

		if bFeat and string.find(sFeats, sSearchString) then
			return true;
		elseif bSpecialAbility and (string.find(sSpecAtks, sSearchString) or string.find(sSpecialQualities, sSearchString)) then
			return true;
		end
	end
	
	return false;
end
-- END
