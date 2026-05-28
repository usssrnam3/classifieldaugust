jct = jct or {}
jct.Config = jct.Config or {}
jct.fonts = jct.fonts or {}

local string_Explode = string.Explode
local util_CRC = util.CRC
local math_ceil = math.ceil
local tonumber = tonumber

local function createFont(font, size, parameters, initialSize, postfix)
    local name = string.format( 'jct.%s[%d].%s_%s', font, initialSize or size, tostring( util_CRC( parameters or '' ) ), postfix or '' )

    if jct.fonts[name] then
        return name
    end

    local data = {
        font = font,
        size = size,
        extended = true,
        initialSize = initialSize
    }

    if parameters then
        local tblParameters = string_Explode(';', parameters)
        for _, str in ipairs(tblParameters) do
            local parts = string_Explode(':', str)
            local key, val = parts[1], parts[2]
            if tonumber(val) then
                data[key] = tonumber(val)
            else
                if val == 'true' then
                    data[key] = true
                else
                    data[key] = false
                end
            end
        end
    end

    jct.fonts[name] = data

    surface.CreateFont(name, data)

    return name
end

local fetchFont do
    local aliases = {}

    function fetchFont(family)
        return aliases[family] or family
    end

    local function createAlias(alias, real)
        aliases[alias] = real
    end

    createAlias('Averta', 'AvertaStd-Regular')
    createAlias('Averta Bold', 'AvertaStd-Bold')
    createAlias('Averta Black', 'AvertaStd-Black')
    createAlias('SofiaSC', 'Sofia Sans Condensed')
end

local function parse( family, size )
    if ( jct.Config.FontOverride  ) then
        local data = jct.Config.FontOverride[ family ]
        if ( data ) then
            local newFamily = data[ 1 ]
            local newScale = data[ 2 ]

            return newFamily, math.ceil( size * newScale )
        end
    end

    return family, size
end
jct.ParseFont = parse

function jct.Font(pattern, parameters)
    local parts = string_Explode('@', pattern)
    local family, size = fetchFont(parts[1]), tonumber(parts[2])
    family, size = parse( family, size )

    local scaledSize = math_ceil(size / 900 * ScrH())

    return createFont(family, scaledSize, parameters, size)
end

function jct.FontWithShadow(pattern)
    local fontCommon = jct.Font(pattern)
    local fontBlur = jct.Font(pattern, 'blursize:2')
    return fontCommon, fontBlur
end

function jct.FontNoScale(pattern, size, parameters)
    local family

    if size then
        family = fetchFont(pattern)
    else
        local parts = string_Explode('@', pattern)

        family, size = fetchFont(parts[1]), parts[2]
    end

    family, size = parse( family, size )

    return createFont(family, size, parameters, nil, '_noscale')
end

function jct.FontWithShadowNoScale(pattern)
    local fontCommon = jct.FontNoScale(pattern)
    local fontBlur = jct.FontNoScale(pattern, nil, 'blursize:2')
    return fontCommon, fontBlur
end

hook.Add('OnScreenSizeChanged', 'jct.font.Recreate', function()
    for name, data in pairs(jct.fonts) do
        if data.initialSize then
            data.size = math_ceil(data.initialSize / 900 * ScrH())
            surface.CreateFont(name, data)
        end
    end
end)

vulcan = vulcan or {}
vulcan.util = vulcan.util or {}
vulcan.scale = vulcan.scale or {}
vulcan.scale.cache = vulcan.scale.cache or {}

function vulcan.util.CopyColor(color)
    return Color(color.r, color.g, color.b, color.a)
end

function vulcan.util.OffsetColor(color, amount)
    local data = {r = 0, g = 0, b = 0, a = 0}
    for key in pairs(data) do
        data[key] = math.Clamp(color[key] + amount, 0, 255)
    end
    return Color(data.r, data.g, data.b, color.a)
end

do
    local function process(panel, class, callback)
        for _, child in ipairs(panel:GetChildren()) do
            if child.ClassName == class then
                if IsValid(child) then callback(child) end
                return
            else
                process(child, class, callback)
            end
        end
    end

    function vulcan.util.FindPanel(class, callback)
        process(vgui.GetWorldPanel(), class, callback)
    end
end

function vulcan.util.WrapText(text, maxWidth, font)
    surface.SetFont(font)
    local words = string.Explode("%s", text, true)
    local lines = {}
    local line = ""

    if surface.GetTextSize(text) <= maxWidth then
        return {text}
    end

    for i = 1, #words do
        local word = words[i]
        local wordWidth = surface.GetTextSize(word)

        if wordWidth > maxWidth then
            local newWidth
            for i2 = 1, utf8.len(word) do
                local character = utf8.sub(word, i2, i2)
                newWidth = surface.GetTextSize(line .. character)
                if newWidth > maxWidth then
                    lines[#lines + 1] = line
                    line = ""
                end
                line = line .. character
            end
            goto skip
        end

        local space = (i == 1) and "" or " "
        local newLine = line .. space .. word
        local newWidth = surface.GetTextSize(newLine)

        if newWidth > maxWidth then
            lines[#lines + 1] = line
            line = word
        else
            line = newLine
        end
        ::skip::
    end

    if line ~= "" then
        lines[#lines + 1] = line
    end

    return lines
end

local scale = vulcan.scale

local function processScale(variable, value, reference, relative)
    local key = variable .. value .. "/" .. reference
    local stored = scale.cache[key]

    if stored then
        return stored
    else
        local new = value / reference * relative
        scale.cache[key] = new
        return new
    end
end

function scale.Width(value, reference)
    reference = reference or 1600
    return processScale("w", value, reference, ScrW())
end

function scale.Height(value, reference)
    reference = reference or 900
    return processScale("h", value, reference, ScrH())
end

function scale.Store(key, func)
    if scale.storage[key] then
        return scale.storage[key]
    else
        local object = func()
        scale.storage[key] = object
        return object
    end
end

hook.Add("OnScreenSizeChanged", "vulcan.scale.Reset", function()
    scale.cache = {}
end)

local RenderTarget, RenderTarget2
local load_render_targets = function()
    local w, h = ScrW(), ScrH()
    RenderTarget = GetRenderTarget("vulcan_bshadows_original" .. w .. h, w, h)
    RenderTarget2 = GetRenderTarget("vulcan_bshadows_shadow" .. w .. h,  w, h)
end
load_render_targets()
hook.Add("OnScreenSizeChanged", "vulcan.BShadows", load_render_targets)

local ShadowMaterial = CreateMaterial("vulcan_bshadows", "UnlitGeneric", {
    ["$translucent"] = 1,["$vertexalpha"] = 1,
    ["alpha"] = 1
})

local ShadowMaterialGrayscale = CreateMaterial("vulcan_bshadows_grayscale", "UnlitGeneric", {
    ["$translucent"] = 1,
    ["$vertexalpha"] = 1,
    ["$alpha"] = 1,
    ["$color"] = "0 0 0",
    ["$color2"] = "0 0 0"
})

vulcan.bshadows = {}
function vulcan.bshadows.BeginShadow()
    render.PushRenderTarget(RenderTarget)
    render.OverrideAlphaWriteEnable(true, true)
    render.Clear(0, 0, 0, 0)
    render.OverrideAlphaWriteEnable(false, false)
    cam.Start2D()
end

function vulcan.bshadows.EndShadow(intensity, spread, blur, opacity, direction, distance, _shadowOnly)
    opacity = opacity or 255
    direction = direction or 0
    distance = distance or 0

    render.CopyRenderTargetToTexture(RenderTarget2)

    if blur > 0 then
        render.OverrideAlphaWriteEnable(true, true)
        render.BlurRenderTarget(RenderTarget2, spread, spread, blur)
        render.OverrideAlphaWriteEnable(false, false)
    end

    render.PopRenderTarget()

    ShadowMaterial:SetTexture("$basetexture", RenderTarget)
    ShadowMaterialGrayscale:SetTexture("$basetexture", RenderTarget2)

    local xOffset = math.sin(math.rad(direction)) * distance
    local yOffset = math.cos(math.rad(direction)) * distance

    render.SetMaterial(ShadowMaterialGrayscale)
    for i = 1, math.ceil(intensity) do
        render.DrawScreenQuadEx(xOffset, yOffset, ScrW(), ScrH())
    end

    if not _shadowOnly then
        ShadowMaterial:SetTexture("$basetexture", RenderTarget)
        render.SetMaterial(ShadowMaterial)
        render.DrawScreenQuad()
    end
    cam.End2D()
end

function vulcan.util.WrapText(text, maxWidth, font)
    surface.SetFont(font)
    local words = string.Explode("%s", text, true)
    local lines = {}
    local line = ""

    if surface.GetTextSize(text) <= maxWidth then
        return {text}
    end

    for i = 1, #words do
        local word = words[i]
        local wordWidth = surface.GetTextSize(word)

        if wordWidth > maxWidth then
            local newWidth
            for i2 = 1, utf8.len(word) do
                local character = utf8.sub(word, i2, i2)
                newWidth = surface.GetTextSize(line .. character)

                if newWidth > maxWidth then
                    lines[#lines + 1] = line
                    line = ""
                end

                line = line .. character
            end

            goto skip
        end

        local space = (i == 1) and "" or " "
        local newLine = line .. space .. word
        local newWidth = surface.GetTextSize(newLine)

        if newWidth > maxWidth then
            lines[#lines + 1] = line
            line = word
        else
            line = newLine
        end

        ::skip::
    end

    if line ~= "" then
        lines[#lines + 1] = line
    end

    return lines
end

function vulcan.util.DrawMultiColorText( x, y, ax, ay, ... )
    local ax = ax or 0
    local ay = ay or 0
    local amount = select( '#', ... )
    local previousWidth = 0
    local totalWidth = 0
    local maxHeight = 0

    for index = 1, amount do
        local element = select( index, ... )

        surface.SetFont( element.font )
        element.width, element.height = surface.GetTextSize( element.text )

        totalWidth = totalWidth + element.width
        maxHeight = math.max( maxHeight, element.height )
    end

    if ( ax == TEXT_ALIGN_CENTER ) then
        x = x - math.Round( totalWidth * .5 )
    end

    for index = 1, amount do
        local element = select( index, ... )
        local text = element.text
        local font = element.font
        local color = element.color

        local width = element.width
        local height = element.height
        local textY = y

        if ( ay == TEXT_ALIGN_CENTER or ay == -1 ) then
            if ( ay == -1 ) then
                textY = textY + math.Round( maxHeight * .5 )
            end

            textY = textY - math.Round( height * .5 )
        end

        surface.SetTextPos( x, textY )
        surface.SetTextColor( color )
        surface.SetFont( font )
        surface.DrawText( text )

        x = x + width
    end

    return totalWidth, maxHeight
end

do
    local matGradientToBottom = Material('vgui/gradient-u')
    local matGradientToTop = Material('vgui/gradient-d')
    local matGradientToLeft = Material('vgui/gradient-l')
    local matGradientToRight = Material('vgui/gradient-r')

    local SetMaterial = surface.SetMaterial
    local SetDrawColor = surface.SetDrawColor
    local DrawTexturedRect = surface.DrawTexturedRect

    function vulcan.util.DrawMatGradient(x, y, w, h, dir, color)
        if dir == BOTTOM then
            SetMaterial(matGradientToBottom)
        elseif (dir == LEFT) then
            SetMaterial(matGradientToLeft)
        elseif (dir == RIGHT) then
            SetMaterial(matGradientToRight)
        else
            SetMaterial(matGradientToTop)
        end
        SetDrawColor(color)
        DrawTexturedRect(x, y, w, h)
    end
end

vulcan.webicon = vulcan.webicon or {}
vulcan.webicon.cache = vulcan.webicon.cache or {}
vulcan.webicon.queue = vulcan.webicon.queue or {}
vulcan.webicon.nameCache = vulcan.webicon.nameCache or {}
vulcan.webicon.proxy = ""
-- vulcan.webicon.proxy = "https://proxy.duckduckgo.com/iu/?u="

local webicon = vulcan.webicon
local dirName = "webicons"
local basePath = dirName .. "/"

if not file.Exists(dirName, "DATA") then
    file.CreateDir(dirName)
end

function webicon.GetName(url)
    if (webicon.nameCache[url]) then
        return webicon.nameCache[url]
    else
        local crc = util.CRC(url)
        local format = string.match(url, ".%w+$")
        local name = crc .. format

        webicon.nameCache[url] = name
    
        return name
    end
end

function webicon.FindInQueue(name)
    for index, data in ipairs(webicon.queue) do
        if (data.name == name) then
            return data, index
        end
    end
end

function webicon.Create(url, parameters)
    local name = webicon.GetName(url)
    local successToLoad = webicon.Load(name, parameters)
    local foundInQueue = webicon.FindInQueue(name)

    if not successToLoad and not foundInQueue then
        table.insert(webicon.queue, {
            url = url,
            name = name,
            parameters = parameters
        })
    end

    return name
end

function webicon.Download(url, name, successCallback, failCallback)
    url = webicon.proxy .. url
    http.Fetch(url, function(body, size, headers, code)
        if (code > 200) then
            failCallback('Error during http request, code: ' .. tostring(code))
            return
        end

        file.Write(basePath .. name, body)

        if successCallback then
            successCallback()
        end
    end, function(error)
        if failCallback then
            failCallback(error)
        end
    end)
end

function webicon.Load(name, parameters)
    if webicon.cache[name] then
        return true
    end

    local path = "data/" .. basePath .. name

    if file.Exists(path, "GAME") then
        webicon.cache[name] = Material(path, parameters)

        return true
    end

    return false
end

function webicon.Get(name)
    return webicon.cache[name]
end

function webicon.Draw(name, x, y, w, h, color)
    local material = webicon.Get(name)
    if material then
        surface.SetDrawColor(color or color_white)
        surface.SetMaterial(material)
        surface.DrawTexturedRect(x, y, w, h)
    end
end

function webicon.DrawRotated(name, x, y, w, h, color, rotation)
    local material = webicon.Get(name)
    if material then
        surface.SetDrawColor(color or color_white)
        surface.SetMaterial(material)
        surface.DrawTexturedRectRotated(x, y, w, h, rotation)
    end
end

timer.Create("vulcan.webicon.ProcessQueue", 0.2, 0, function()
    if (#webicon.queue > 0) then
        local data = table.remove(webicon.queue, 1)
        local url = data.url
        local name = data.name

        webicon.Download(url, name, function()
            webicon.Load(name, data.parameters)
        end, function(error)
            print("Failed to load: ", url, "\n", error)
        end)
    end
end)

concommand.Add("vulcan_webicon_clearcache", function()
    vulcan.webicon.cache = {}
    MsgN('Cleared cache')
end)

concommand.Add("vulcan_webicon_clearfull", function()
    -- file.Delete(dirName .. '/')
    for _, f in pairs(file.Find(dirName .. '/*', 'DATA')) do
        file.Delete(dirName .. '/' .. f)
    end
    vulcan.webicon.cache = {}
    MsgN('Fully cleared data folder and cache')
end)

do
    -- Credits to Earu for this function
    -- https://github.com/Earu/EasyChat

    local urlPatterns = {
        "https?://[^%s%\"%>%<]+",
        "ftp://[^%s%\"%>%<]+",
        "steam://[^%s%\"%>%<]+",
        "www%.[^%s%\"]+%.[^%s%\"]+"
    }

    function vulcan.util.IsURL(str)
        for _, pattern in ipairs(urlPatterns) do
            local start_pos, end_pos = str:find(pattern, 1, false)
            if start_pos then
                return start_pos, end_pos
            end
        end

        return false
    end
end