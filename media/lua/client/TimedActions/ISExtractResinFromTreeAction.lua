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
	self:setActionAnim("Loot");
	self:setOverrideHandModels(player:getPrimaryHandItem(), nil);
	player:clearVariable("LootPosition");
	self:setAnimVariable("LootPosition", "Low");
end

function ExtractResinFromTreeAction:stop()
    ISBaseTimedAction.stop(self);
end

function ExtractResinFromTreeAction:perform()

    ISBaseTimedAction.perform(self);

	local player = self.character
	local isoTree = self.isoTree

	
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