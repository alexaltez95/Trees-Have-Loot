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
	local spriteName = isoTree:getSprite():getName();
	local currentEndurance = player:getStats():getEndurance();
	-- If roll is success the player finds an item based on tree size
	if ZombRand(5) == 0 then
		-- Big trees
		if isoTree:getSize() >= 4 then
			local randomNumber = ZombRand(1, #BigTreeLoot);
			local obtainedItem = BigTreeLoot[randomNumber];
			--print("Item: " .. obtainedItem);
			player:getInventory():AddItem(obtainedItem);

			-- If no gloves the player may hurt its hands when looting big trees
			local gloves = player:getWornItem("Hands");
			if not gloves then
				if ZombRand(10) == 0 then
					if ZombRand(2) == 0 then
						player:getBodyDamage():getBodyPart(BodyPartType.Hand_L):SetScratchedWeapon(true);
					else
						player:getBodyDamage():getBodyPart(BodyPartType.Hand_R):SetScratchedWeapon(true);
					end
				end
			end

			-- Tire the player when a branch or twigs were found (The player has to pluck the branch or twig from the tree)
			if obtainedItem == "Base.TreeBranch" then
				player:getStats():setEndurance(currentEndurance - 0.05);
			elseif obtainedItem == "Base.Twigs" then
				player:getStats():setEndurance(currentEndurance - 0.03);
			end

			-- Small trees
		elseif isoTree:getSize() > 2 then
			local randomNumber = ZombRand(1, #SmallTreeLoot);
			local obtainedItem = SmallTreeLoot[randomNumber];
			--print("Item: " .. obtainedItem);
			player:getInventory():AddItem(obtainedItem);

			-- Tire the player when a branch or twigs were found (The player has to pluck the branch or twig from the tree)
			if obtainedItem == "Base.TreeBranch" then
				player:getStats():setEndurance(currentEndurance - 0.05);
			elseif obtainedItem == "Base.Twigs" then
				player:getStats():setEndurance(currentEndurance - 0.03);
			end

		end
	end
	if player:getStats():getEndurance() < 0 then
		player:getStats():setEndurance(0);
	end

	-- If tree is a pine tree there are chances of pine cones to fall to the floor
	if table.concat(PineTreesDefinitions, ","):find(spriteName) then
		local treeSquare = isoTree:getSquare()
		for i=0, isoTree:getSize(), 1 do
			if ZombRand(30 - player:getPerkLevel(Perks.Strength)) == 0 then
				treeSquare:AddWorldInventoryItem("Base.Pinecone", treeSquare:getX() + ZombRand(0, 10)/10, treeSquare:getY() + ZombRand(0, 10)/10, treeSquare:getZ());
				--print("Spawned a Pine cone")
			end
		end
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