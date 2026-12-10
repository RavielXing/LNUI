local AF = select(2, ...)

function AF.ConvertToRGB(r, g, b, a, saturation)
    saturation = saturation or 1
    r = AF.RoundToDecimal(r / 255 * saturation, 5)
    g = AF.RoundToDecimal(g / 255 * saturation, 5)
    b = AF.RoundToDecimal(b / 255 * saturation, 5)
    a = a and AF.RoundToDecimal(a / 255, 5)

    return r, g, b, a
end

function AF.ConvertToRGB256(r, g, b, a, saturation)
    saturation = saturation or 1
    r = floor(r * 255 * saturation)
    g = floor(g * 255 * saturation)
    b = floor(b * 255 * saturation)
    a = a and floor(a * 255 * saturation)

    return r, g, b, a
end

function AF.ConvertRGB256ToHEX(r, g, b, a)
    local result = ""
    local t = a and {a, r, g, b} or {r, g, b}

    for key, value in pairs(t) do
        local hex = ""

        while (value > 0) do
            local index = math.fmod(value, 16) + 1
            value = math.floor(value / 16)
            hex = string.sub("0123456789abcdef", index, index) .. hex
        end

        if (string.len(hex) == 0) then
            hex = "00"
        elseif (string.len(hex) == 1) then
            hex = "0" .. hex
        end

        result = result .. hex
    end

    return result
end

function AF.ConvertRGBToHEX(r, g, b, a)
    return AF.ConvertRGB256ToHEX(AF.ConvertToRGB256(r, g, b, a))
end

function AF.ConvertHEXToRGB256(hex)
    hex = hex:gsub("#", "")

    if strlen(hex) == 6 then
        return tonumber("0x" .. hex:sub(1, 2)), tonumber("0x" .. hex:sub(3, 4)), tonumber("0x" .. hex:sub(5, 6))
    else
        return tonumber("0x" .. hex:sub(3, 4)), tonumber("0x" .. hex:sub(5, 6)), tonumber("0x" .. hex:sub(7, 8)), tonumber("0x" .. hex:sub(1, 2))
    end
end

function AF.ConvertHEXToRGB(hex)
    return AF.ConvertToRGB(AF.ConvertHEXToRGB256(hex))
end

function AF.ConvertRGBToHSB(r, g, b)
    local colorMax = max(r, g, b)
    local colorMin = min(r, g, b)
    local delta = colorMax - colorMin
    local H, S, B
    colorMax = tonumber(format("%f", colorMax))
    r = tonumber(format("%f", r))
    g = tonumber(format("%f", g))
    b = tonumber(format("%f", b))

    if delta > 0 then
        if (colorMax == r) then
            H = 60 * (((g - b) / delta) % 6)
        elseif (colorMax == g) then
            H = 60 * (((b - r) / delta) + 2)
        elseif (colorMax == b) then
            H = 60 * (((r - g) / delta) + 4)
        end

        if colorMax > 0 then
            S = delta / colorMax
        else
            S = 0
        end

        B = colorMax
    else
        H = 0
        S = 0
        B = colorMax
    end

    if H < 0 then
        H = H + 360
    end

    return H, S, B
end

function AF.ConvertHSBToRGB(h, s, b)
    local chroma = b * s
    local prime = (h / 60) % 6
    local X = chroma * (1 - abs((prime % 2) - 1))
    local M = b - chroma
    local R, G, B

    if prime < 1 then
        R, G, B = chroma, X, 0
    elseif prime < 2 then
        R, G, B = X, chroma, 0
    elseif prime < 3 then
        R, G, B = 0, chroma, X
    elseif prime < 4 then
        R, G, B = 0, X, chroma
    elseif prime < 5 then
        R, G, B = X, 0, chroma
    elseif prime < 6 then
        R, G, B = chroma, 0, X
    else
        R, G, B = 0, 0, 0
    end

    R = tonumber(format("%.3f", R + M))
    G = tonumber(format("%.3f", G + M))
    B = tonumber(format("%.3f", B + M))

    return R, G, B
end

function AF.ScaleColor(r, g, b, factor)
    factor = factor or 1
    r = AF.Clamp(r * factor, 0, 1)
    g = AF.Clamp(g * factor, 0, 1)
    b = AF.Clamp(b * factor, 0, 1)

    return r, g, b
end

function AF.ScaleColorHex(color, factor, alpha)
    local r, g, b, a = AF.ConvertHEXToRGB(color)
    factor = factor or 1
    alpha = alpha or a or 1

    return AF.ConvertRGBToHEX(r * factor, g * factor, b * factor, alpha)
end

function AF.InvertColor(r, g, b, a)
    return 1 - r, 1 - g, 1 - b, a
end

function AF.InvertColorHex(hex)
    local r, g, b, a = AF.ConvertHEXToRGB(hex)
    local invR, invG, invB = AF.InvertColor(r, g, b)

    return AF.ConvertRGBToHEX(invR, invG, invB, a)
end

function AF.GetComplementColor(r, g, b, a)
    local h, s, v = AF.ConvertRGBToHSB(r, g, b)
    h = (h + 180) % 360
    local cr, cg, cb = AF.ConvertHSBToRGB(h, s, v)

    return cr, cg, cb, a
end

function AF.GetComplementColorHex(hex)
    local r, g, b, a = AF.ConvertHEXToRGB(hex)
    local cr, cg, cb, ca = AF.GetComplementColor(r, g, b, a)

    return AF.ConvertRGBToHEX(cr, cg, cb, ca)
end

function AF.AdjustColorSaturationBrightness(r, g, b, saturation, brightness)
    local _h, _s, _b = AF.ConvertRGBToHSB(r, g, b)
    _s = AF.Clamp(_s * saturation, 0, 1)
    _b = AF.Clamp(_b * brightness, 0, 1)

    return AF.ConvertHSBToRGB(_h, _s, _b)
end

function AF.ConvertToGrayscale(r, g, b, a)
    local v = 0.299 * r + 0.587 * g + 0.114 * b

    return v, v, v, a
end

function AF.ColorGradient(perc, c1, c2, c3, lowBound, highBound)
    local r1, g1, b1 = c1[1], c1[2], c1[3]
    local r2, g2, b2 = c2[1], c2[2], c2[3]
    local r3, g3, b3 = c3[1], c3[2], c3[3]
    lowBound = lowBound or 0
    highBound = highBound or 1
    perc = perc or 1

    if perc >= highBound then
        return r3, g3, b3
    elseif perc <= lowBound then
        return r1, g1, b1
    end

    local segment, relperc = math.modf(perc * 2)

    if segment == 0 then
        return r1 + (r2 - r1) * relperc, g1 + (g2 - g1) * relperc, b1 + (b2 - b1) * relperc
    else
        return r2 + (r3 - r2) * relperc, g2 + (g3 - g2) * relperc, b2 + (b3 - b2) * relperc
    end
end

function AF.ColorThreshold(perc, c1, c2, c3, lowBound, highBound)
    lowBound = lowBound or 0
    highBound = highBound or 1
    perc = perc or 1

    if perc >= highBound then
        return c3[1], c3[2], c3[3]
    elseif perc >= lowBound then
        return c2[1], c2[2], c2[3]
    else
        return c1[1], c1[2], c1[3]
    end
end

function AF.FillColorTable(colorTable, r, g, b, a)
    colorTable[1] = r
    colorTable[2] = g
    colorTable[3] = b
    colorTable[4] = a
end