local AF = select(2, ...)
local LibDeflate = AF.Libs.LibDeflate
local deflateConfig = {level = 9}
local LibSerialize = AF.Libs.LibSerialize

function AF.Serialize(data, isForAddonChannel)
    local serialized = LibSerialize:Serialize(data)
    local compressed = LibDeflate:CompressDeflate(serialized, deflateConfig)

    if isForAddonChannel then
        return LibDeflate:EncodeForWoWAddonChannel(compressed)
    else
        return LibDeflate:EncodeForPrint(compressed)
    end
end

function AF.Deserialize(encoded, isForAddonChannel)
    local decoded

    if isForAddonChannel then
        decoded = LibDeflate:DecodeForWoWAddonChannel(encoded)
    else
        decoded = LibDeflate:DecodeForPrint(encoded)
    end

    local success, decompressed, data
    success, decompressed = pcall(LibDeflate.DecompressDeflate, LibDeflate, decoded)

    if not success or not decompressed then
        AF.Debug("Error decompressing")

        return
    end

    success, data = LibSerialize:Deserialize(decompressed)

    if not success then
        AF.Debug("Error deserializing")

        return
    end

    return data
end