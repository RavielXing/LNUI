local _,rematch = ...
local L = rematch.localization
local C = rematch.constants
local settings = rematch.settings
rematch.petTags = {}


local tagInfo = {} 

function rematch.petTags:Create(petID,...)
   local petInfo = rematch.petInfo:Fetch(petID)
   if petInfo.speciesID and petInfo.isValid then
      wipe(tagInfo)
      if select(1,...)=="Q" then 
         tinsert(tagInfo,"Q")
         tinsert(tagInfo,rematch.utils:ToBase32(petInfo.level or 0))
         tinsert(tagInfo,rematch.utils:ToBase32(petInfo.rarity or 0))
      else 
         for i=1,3 do
            local abilityID = floor(select(i,...) or 0)
            if abilityID>=0 and abilityID<3 then 
               tinsert(tagInfo,abilityID)
            else 
               if abilityID==petInfo.abilityList[i] then 
                  tinsert(tagInfo,1)
               elseif abilityID==petInfo.abilityList[i+3] then 
                  tinsert(tagInfo,2)
               else 
                  tinsert(tagInfo,0)
               end
            end
         end
      end
      tinsert(tagInfo,rematch.utils:ToBase32(petInfo.breedID or 0))
      tinsert(tagInfo,rematch.utils:ToBase32(petInfo.speciesID))
      return table.concat(tagInfo,"")
   elseif petInfo.idType=="leveling" then
      return "ZL" 
   elseif petInfo.idType=="ignored" then
      return "ZI" 
   elseif petInfo.idType=="random" then
      return "ZR"..(rematch.utils:ToBase32(petInfo.petType or 0)) 
   elseif petInfo.idType=="unnotable" then
      return "ZN"..(rematch.utils:ToBase32(petInfo.npcID or 0)) 
   end
   return "ZU" 
end

function rematch.petTags:GetAbilities(tag)
   local speciesID = rematch.petTags:GetSpecies(tag)
   if speciesID then
      wipe(tagInfo)
      local petInfo = rematch.altInfo:Fetch(speciesID)
      for i=1,3 do
         local abilityOffset = tonumber(tag:sub(i,i),32)
         if abilityOffset==1 or abilityOffset==2 then
            tinsert(tagInfo,petInfo.abilityList[i+(abilityOffset-1)*3] or 0)
         else
            tinsert(tagInfo,0)
         end
      end
      return tagInfo[1],tagInfo[2],tagInfo[3]
   end
end

function rematch.petTags:GetSpecies(tag)
   if type(tag)=="string" then
      return tonumber(tag:sub(5,-1),32)
   end
end

function rematch.petTags:FindPetID(tag,excludePetIDs)

   if type(tag)~="string" then
      return 
   elseif tag=="ZL" then
      return 0 
   elseif tag=="ZI" then
      return "ignored" 
   elseif tag:match("^ZR%w") then
      return "random:"..tonumber(tag:match("^ZR(%w+)"),32)
   else 
      local speciesID = rematch.petTags:GetSpecies(tag)
      if not speciesID then
         return
      end
      local petInfo = rematch.petInfo:Fetch(speciesID)
      if not petInfo.isValid then
         return 
      elseif petInfo.count==0 then
         return speciesID 
      elseif petInfo.count==1 then
         local speciesPetIDs = rematch.roster:GetSpeciesPetIDs(speciesID)
         local petID = speciesPetIDs and speciesPetIDs[1]
         if petID and (petID~=noPetID1 and petID~=noPetID1 and petID~=noPetID1) then
            return petID 
         else
            return speciesID 
         end
      end
      local minLevel = 0
      local minRarity = 0
      local maxLevel = 25
      local forQueue = false
      if tag:sub(1,1)=="Q" then 
         minLevel = tonumber(tag:sub(2,2),32) or 0
         minRarity = tonumber(tag:sub(3,3),32) or 0
         maxLevel = 24
         forQueue = true
      end
      local breedID = tonumber(tag:sub(4,4),32) or 0
      local bestPetID
      local bestWeight = 0
      for _,petID in ipairs(rematch.roster:GetSpeciesPetIDs(speciesID)) do
         if not excludePetIDs or not excludePetIDs[petID] then
            local petInfo = rematch.petInfo:Fetch(petID)
            if petInfo.level and petInfo.level>=minLevel and petInfo.level<=maxLevel and petInfo.rarity and petInfo.rarity>=minRarity and petInfo.canBattle then

               local breedWeight = (breedID~=0 and petInfo.breedID==breedID) and 1 or 0
               local levelWeight = forQueue and (25-petInfo.level) or petInfo.level
               local rarityWeight = petInfo.rarity or 0

               local weight
               if forQueue or settings.PrioritizeBreedOnImport then 
                  weight = breedWeight*1000 + levelWeight*10 + rarityWeight
               else 
                  weight = levelWeight*100 + breedWeight*10 + rarityWeight
               end

               if weight>bestWeight then
                  bestPetID = petID
                  bestWeight = weight
               end
            end
         end
      end
      return bestPetID or speciesID
   end

end
