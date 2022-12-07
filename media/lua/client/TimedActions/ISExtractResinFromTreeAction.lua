require ("TimedActions/ISBaseTimedAction");

ExtractResinFromTreeAction = ISBaseTimedAction:derive("ExtractResinFromTreeAction");

function ExtractResinFromTreeAction:isValid()
	return true 
end

function ExtractResinFromTreeAction:update()
	local player = self.character
	local isoTree = self.isoTree
    player:faceLocation(isoTree:getX(), isoTree:getY())
	player:setMetabolicTarget(Metabolics.LightDomestic);
end

function ExtractResinFromTreeAction:start()
	local player = self.character
	local isoTree = self.isoTree
    player:faceLocation(isoTree:getX(), isoTree:getY())
	isoTree:getSquare():playSound("crackwood");
	addSound(player, player:getX(), player:getY(), player:getZ(), 10, 5)
	self:setAnimVariable("FoodType", "");
	self:setActionAnim("fill_container_tap");
	self:setOverrideHandModels(player:getPrimaryHandItem(), player:getSecondaryHandItem());
end

function ExtractResinFromTreeAction:stop()
    ISBaseTimedAction.stop(self);
end

function ExtractResinFromTreeAction:perform()

    ISBaseTimedAction.perform(self);

	local player = self.character
	local isoTree = self.isoTree
	local secondary = player:getSecondaryHandItem();
	if secondary:getFullType() == "BTW.ResinBucket" then
		local currentResin = secondary:getUsedDelta();
		player:getInventory():Remove(secondary);
		local resinBucket = player:getInventory():AddItem("BTW.ResinBucket");
		resinBucket:setUsedDelta(currentResin + resinBucket:getUseDelta());
		if resinBucket:getUsedDelta() > 1 then
			resinBucket:setUsedDelta(1);
		end
		player:setSecondaryHandItem(resinBucket);
	else
		player:getInventory():Remove(secondary);
		local resinBucket = player:getInventory():AddItem("BTW.ResinBucket");
		resinBucket:setUsedDelta(resinBucket:getUseDelta());
		player:setSecondaryHandItem(resinBucket);
	end
	isoTree:getModData().BTWresinExtractedDay = getGametimeTimestamp();
end

function ExtractResinFromTreeAction:new(player, isoTree, time)
	local o = {};
	setmetatable(o, self);
	self.__index = self;
	o.character = player;
	o.isoTree = isoTree;
	o.stopOnWalk = true;
	o.stopOnRun = true;
	o.maxTime = time;
	return o;
end