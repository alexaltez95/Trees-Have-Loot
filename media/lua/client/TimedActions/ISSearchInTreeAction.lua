require ("TimedActions/ISBaseTimedAction");

SearchInTreeAction = ISBaseTimedAction:derive("SearchInTreeAction");

function SearchInTreeAction:isValid()
	return true 
end

function SearchInTreeAction:update()
	local player = self.character
	local isoTree = self.isoTree
    player:faceLocation(isoTree:getX(), isoTree:getY())
	player:setMetabolicTarget(Metabolics.LightDomestic);
end

function SearchInTreeAction:start()
	local player = self.character
	local isoTree = self.isoTree
    player:faceLocation(isoTree:getX(), isoTree:getY())
	isoTree:getSquare():playSound("RemovePlant");
	addSound(player, player:getX(), player:getY(), player:getZ(), 10, 5)
	self:setActionAnim("Loot");
	self:setOverrideHandModels(nil, nil);
	player:clearVariable("LootPosition");
	self:setAnimVariable("LootPosition", "High");
end

function SearchInTreeAction:stop()
    ISBaseTimedAction.stop(self);
end

function SearchInTreeAction:perform()

    ISBaseTimedAction.perform(self);

	local player = self.character
	local isoTree = self.isoTree
	if ZombRand(7) == 0 then
		-- Big trees
		if isoTree:getSize() >= 4 then
			local randomNumber = ZombRand(1, 11);
			local obtainedItem = BigTreeLoot[randomNumber];
			player:getInventory():AddItems(obtainedItem, 1);
			if ZombRand(10) == 0 then
				local gloves = player:getWornItem("Hands");
				if not gloves then
					if ZombRand(2) == 0 then
						player:getBodyDamage():getBodyPart(BodyPartType.Hand_L):SetScratchedWeapon(true);
					else
						player:getBodyDamage():getBodyPart(BodyPartType.Hand_R):SetScratchedWeapon(true);
					end
				end
			end
			-- Small trees
		elseif isoTree:getSize() > 2 then
			local randomNumber = ZombRand(1, 11);
			local obtainedItem = SmallTreeLoot[randomNumber];
			player:getInventory():AddItems(obtainedItem, 1);
		end
	end

	-- Tire the player
	local currentEndurance = player:getStats():getEndurance();
	player:getStats():setEndurance(currentEndurance - 0.03);
	if player:getStats():getEndurance() < 0 then
		player:getStats():setEndurance(0);
	end
end

function SearchInTreeAction:new(player, isoTree, time)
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