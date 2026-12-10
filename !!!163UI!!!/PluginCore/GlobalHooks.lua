local InterfaceOptions_AddCategory_ORIGIN = InterfaceOptions_AddCategory

function InterfaceOptions_AddCategory(frame, addOn, position)
    if ( not type(frame) == "table" or not frame.name ) then return end
    frame.name = frame.name:gsub("%|cff880303%[網易有愛%]%|r ", ""):gsub("%|cff880303%[有愛%]%|r ", ""):gsub("%|cff880303%[愛不易%]%|r ", "")
    frame.parent = frame.parent and frame.parent:gsub("%|cff880303%[網易有愛%]%|r ", ""):gsub("%|cff880303%[有愛%]%|r ", ""):gsub("%|cff880303%[愛不易%]%|r ", "")

    return InterfaceOptions_AddCategory_ORIGIN(frame, addOn, position)
end