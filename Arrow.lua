-------------- Original Author: Strawberry --------------
----------------- Discord: exec_noir --------------------
-- Modified: Arrow points direction when target off-screen,
-- moves above target and points down when target on-screen
-- Fixed: Now properly handles UI scale factor
---------------------------------------------------------
if API_TYPE == nil then
    ADDON:ImportAPI(8)
    X2Chat:DispatchChatMessage(CMF_SYSTEM, "Globals folder not found. Please install it at https://github.com/Schiz-n/ArcheRage-addons/tree/master/globals")
    return
end
ADDON:ImportObject(OBJECT_TYPE.WINDOW)
ADDON:ImportObject(OBJECT_TYPE.BUTTON)
ADDON:ImportObject(OBJECT_TYPE.LABEL)
ADDON:ImportObject(OBJECT_TYPE.COLOR_DRAWABLE)
ADDON:ImportObject(OBJECT_TYPE.IMAGE_DRAWABLE)
ADDON:ImportObject(OBJECT_TYPE.EFFECT_DRAWABLE)
ADDON:ImportAPI(API_TYPE.CHAT.id)
ADDON:ImportAPI(API_TYPE.UNIT.id)

local function GetUIScaleFactor() 
    return UIParent:GetUIScale() or 1 
end

local ARROW_STYLE_DATA = {
    {
        key = "chevron",
        label = "Chevron",
        coreTexture = "Addon/Arrow/textures/target_arrow_chevron_core.dds",
        outlineTexture = "Addon/Arrow/textures/target_arrow_chevron_outline.dds",
        detailTexture = "Addon/Arrow/textures/target_arrow_chevron_detail.dds",
        glowTexture = "Addon/Arrow/textures/target_arrow_chevron_glow.dds",
        previewTexture = "Addon/Arrow/textures/target_arrow_chevron.dds",
    },
    {
        key = "pointer",
        label = "Pointer",
        coreTexture = "Addon/Arrow/textures/target_arrow_pointer_core.dds",
        outlineTexture = "Addon/Arrow/textures/target_arrow_pointer_outline.dds",
        detailTexture = "Addon/Arrow/textures/target_arrow_pointer_detail.dds",
        glowTexture = "Addon/Arrow/textures/target_arrow_pointer_glow.dds",
        previewTexture = "Addon/Arrow/textures/target_arrow_pointer.dds",
    },
    {
        key = "caret",
        label = "Caret",
        coreTexture = "Addon/Arrow/textures/target_arrow_caret_core.dds",
        outlineTexture = "Addon/Arrow/textures/target_arrow_caret_outline.dds",
        detailTexture = "Addon/Arrow/textures/target_arrow_caret_detail.dds",
        glowTexture = "Addon/Arrow/textures/target_arrow_caret_glow.dds",
        previewTexture = "Addon/Arrow/textures/target_arrow_caret.dds",
    },
    {
        key = "spear",
        label = "Spear",
        coreTexture = "Addon/Arrow/textures/target_arrow_spear_core.dds",
        outlineTexture = "Addon/Arrow/textures/target_arrow_spear_outline.dds",
        detailTexture = "Addon/Arrow/textures/target_arrow_spear_detail.dds",
        glowTexture = "Addon/Arrow/textures/target_arrow_spear_glow.dds",
        previewTexture = "Addon/Arrow/textures/target_arrow_spear.dds",
    },
    {
        key = "compass",
        label = "Compass",
        coreTexture = "Addon/Arrow/textures/target_arrow_compass_core.dds",
        outlineTexture = "Addon/Arrow/textures/target_arrow_compass_outline.dds",
        detailTexture = "Addon/Arrow/textures/target_arrow_compass_detail.dds",
        glowTexture = "Addon/Arrow/textures/target_arrow_compass_glow.dds",
        previewTexture = "Addon/Arrow/textures/target_arrow_compass.dds",
    },
    {
        key = "twin",
        label = "Twin",
        coreTexture = "Addon/Arrow/textures/target_arrow_twin_core.dds",
        outlineTexture = "Addon/Arrow/textures/target_arrow_twin_outline.dds",
        detailTexture = "Addon/Arrow/textures/target_arrow_twin_detail.dds",
        glowTexture = "Addon/Arrow/textures/target_arrow_twin_glow.dds",
        previewTexture = "Addon/Arrow/textures/target_arrow_twin.dds",
    },
    {
        key = "crosshair",
        label = "Crosshair",
        coreTexture = "Addon/Arrow/textures/target_arrow_crosshair_core.dds",
        outlineTexture = "Addon/Arrow/textures/target_arrow_crosshair_outline.dds",
        detailTexture = "Addon/Arrow/textures/target_arrow_crosshair_detail.dds",
        glowTexture = "Addon/Arrow/textures/target_arrow_crosshair_glow.dds",
        previewTexture = "Addon/Arrow/textures/target_arrow_crosshair.dds",
    },
    {
        key = "diamond",
        label = "Diamond",
        coreTexture = "Addon/Arrow/textures/target_arrow_diamond_core.dds",
        outlineTexture = "Addon/Arrow/textures/target_arrow_diamond_outline.dds",
        detailTexture = "Addon/Arrow/textures/target_arrow_diamond_detail.dds",
        glowTexture = "Addon/Arrow/textures/target_arrow_diamond_glow.dds",
        previewTexture = "Addon/Arrow/textures/target_arrow_diamond.dds",
    },
}

local ARROW_STYLE_BY_KEY = {}
for _, style in ipairs(ARROW_STYLE_DATA) do
    ARROW_STYLE_BY_KEY[style.key] = style
end

local function IsValidArrowStyle(styleKey)
    return styleKey ~= nil and ARROW_STYLE_BY_KEY[styleKey] ~= nil
end

local ARROW_COLOR_DATA = {
    { key = "white", label = "White", r = 1, g = 1, b = 1, a = 1 },
    { key = "cyan", label = "Cyan", r = 0.2, g = 0.9, b = 1, a = 1 },
    { key = "blue", label = "Blue", r = 0.35, g = 0.55, b = 1, a = 1 },
    { key = "green", label = "Green", r = 0.35, g = 1, b = 0.45, a = 1 },
    { key = "amber", label = "Amber", r = 1, g = 0.62, b = 0.12, a = 1 },
    { key = "red", label = "Red", r = 1, g = 0.25, b = 0.25, a = 1 },
    { key = "purple", label = "Purple", r = 0.85, g = 0.4, b = 1, a = 1 },
    { key = "gold", label = "Gold", r = 1, g = 0.82, b = 0.25, a = 1 },
    { key = "orange", label = "Orange", r = 1, g = 0.42, b = 0.08, a = 1 },
    { key = "pink", label = "Pink", r = 1, g = 0.28, b = 0.72, a = 1 },
    { key = "lime", label = "Lime", r = 0.68, g = 1, b = 0.18, a = 1 },
    { key = "black", label = "Black", r = 0, g = 0, b = 0, a = 1 },
}

local ARROW_COLOR_BY_KEY = {}
for _, color in ipairs(ARROW_COLOR_DATA) do
    ARROW_COLOR_BY_KEY[color.key] = color
end

local function IsValidArrowColor(colorKey)
    return colorKey ~= nil and ARROW_COLOR_BY_KEY[colorKey] ~= nil
end

local ARROW_GLOW_COLOR_DATA = {
    { key = "red",   label = "Red",   r = 1,    g = 0.1,  b = 0.1,  a = 1 },
    { key = "green", label = "Green", r = 0.1,  g = 1,    b = 0.1,  a = 1 },
    { key = "blue",  label = "Blue",  r = 0.1,  g = 0.4,  b = 1,    a = 1 },
}

local ARROW_GLOW_COLOR_BY_KEY = {}
for _, color in ipairs(ARROW_GLOW_COLOR_DATA) do
    ARROW_GLOW_COLOR_BY_KEY[color.key] = color
end

local function IsValidArrowGlowColor(colorKey)
    return colorKey ~= nil and ARROW_GLOW_COLOR_BY_KEY[colorKey] ~= nil
end

local ARROW_STYLE_DATA_KEY = "arrow_selected_style"
local ARROW_SETTINGS_DATA_KEY = "arrow_settings"
local ARROW_BUTTON_POSITION_DATA_KEY = "arrow_button_position"

local DEFAULT_ARROW_SIZE = 52
local MIN_ARROW_SIZE = 28
local MAX_ARROW_SIZE = 144
local ARROW_SIZE_STEP = 4

local DEFAULT_ARROW_OFFSET = 110
local MIN_ARROW_OFFSET = 60
local MAX_ARROW_OFFSET = 260
local ARROW_OFFSET_STEP = 5
local DEFAULT_ARROW_GLOW = 100
local MIN_ARROW_GLOW = 0
local MAX_ARROW_GLOW = 200
local ARROW_GLOW_STEP = 10
local DEFAULT_GLOW_RADIUS = 130
local MIN_GLOW_RADIUS = 100
local MAX_GLOW_RADIUS = 300
local GLOW_RADIUS_STEP = 10
local ARROW_DIRECTION_OFFSET = 270

local function Clamp(value, minValue, maxValue)
    if value < minValue then
        return minValue
    end
    if value > maxValue then
        return maxValue
    end
    return value
end

local function NumberOrDefault(value, defaultValue)
    local numberValue = tonumber(value)
    if numberValue == nil then
        return defaultValue
    end
    return numberValue
end

local function LoadArrowSettings()
    local savedSettings = nil
    if ADDON ~= nil then
        savedSettings = ADDON:LoadData(ARROW_SETTINGS_DATA_KEY)
    end
    if type(savedSettings) ~= "table" then
        savedSettings = {}
    end
    if savedSettings.colorKey == "yellow" then
        savedSettings.colorKey = "amber"
    end

    return {
        size = Clamp(NumberOrDefault(savedSettings.size, DEFAULT_ARROW_SIZE), MIN_ARROW_SIZE, MAX_ARROW_SIZE),
        offset = Clamp(NumberOrDefault(savedSettings.offset, DEFAULT_ARROW_OFFSET), MIN_ARROW_OFFSET, MAX_ARROW_OFFSET),
        glow = Clamp(NumberOrDefault(savedSettings.glow, DEFAULT_ARROW_GLOW), MIN_ARROW_GLOW, MAX_ARROW_GLOW),
        colorKey = IsValidArrowColor(savedSettings.colorKey) and savedSettings.colorKey or "white",
        glowColorKey = IsValidArrowGlowColor(savedSettings.glowColorKey) and savedSettings.glowColorKey or "red",
        glowRadius = Clamp(NumberOrDefault(savedSettings.glowRadius, DEFAULT_GLOW_RADIUS), MIN_GLOW_RADIUS, MAX_GLOW_RADIUS),
    }
end

local selectedArrowStyle = "chevron"
local selectedOffScreenStyle = "chevron"
if ADDON ~= nil then
    local savedStyle = ADDON:LoadData(ARROW_STYLE_DATA_KEY)
    if type(savedStyle) == "table" then
        if IsValidArrowStyle(savedStyle.styleKey) then
            selectedArrowStyle = savedStyle.styleKey
        end
        if IsValidArrowStyle(savedStyle.offScreenStyleKey) then
            selectedOffScreenStyle = savedStyle.offScreenStyleKey
        end
    end
end

local arrowSettings = LoadArrowSettings()
local arrowSize = arrowSettings.size
local arrowOffset = arrowSettings.offset
local arrowGlow = arrowSettings.glow
local glowRadius = arrowSettings.glowRadius
local selectedArrowColor = arrowSettings.colorKey
local selectedGlowColor = arrowSettings.glowColorKey

local function GetOffScreenYOffset()
    return math.max(0, arrowOffset - 20)
end

local function GetOffScreenArrowSize()
    return Clamp(math.floor((arrowSize * 0.63) + 0.5), 18, 80)
end

local function GetArrowFrameSize()
    return math.max(90, arrowSize + 38)
end

local function GetOnScreenFrameXOffset()
    return math.floor((GetArrowFrameSize() / 2) + 5)
end

local frame = CreateEmptyWindow("refreshForcer", "UIParent")
frame:SetExtent(GetArrowFrameSize(), GetArrowFrameSize())
frame:Show(true)
frame:EnablePick(false)
frame:AddAnchor("CENTER", "UIParent", 0, -GetOffScreenYOffset())
local frameAnchorType = nil
local frameAnchorX = nil
local frameAnchorY = nil

local arrowDrawables = {}
local arrow = nil
local glowArrow = nil
local RefreshArrowSelector

local function GetSelectedArrowColor()
    return ARROW_COLOR_BY_KEY[selectedArrowColor] or ARROW_COLOR_BY_KEY.white
end

local function GetSelectedGlowColor()
    return ARROW_GLOW_COLOR_BY_KEY[selectedGlowColor] or ARROW_GLOW_COLOR_BY_KEY.red
end

local function ApplyArrowColorToDrawable(drawable, alphaScale)
    if drawable == nil then
        return
    end

    local color = GetSelectedArrowColor()
    local alpha = color.a * alphaScale
    drawable:SetEffectInitialColor(1, color.r, color.g, color.b, alpha)
    drawable:SetEffectFinalColor(1, color.r, color.g, color.b, alpha)
end

local function ApplyGlowColorToDrawable(drawable, alphaScale)
    if drawable == nil then
        return
    end

    local color = GetSelectedGlowColor()
    local alpha = color.a * alphaScale
    drawable:SetEffectInitialColor(1, color.r, color.g, color.b, alpha)
    drawable:SetEffectFinalColor(1, color.r, color.g, color.b, alpha)
end

local function ApplyFixedColorToDrawable(drawable, r, g, b, a)
    if drawable == nil then
        return
    end

    drawable:SetEffectInitialColor(1, r, g, b, a)
    drawable:SetEffectFinalColor(1, r, g, b, a)
end

local function ApplyArrowColorToGroup(drawables)
    if drawables == nil then
        return
    end

    ApplyArrowColorToDrawable(drawables.core, 1)
    ApplyFixedColorToDrawable(drawables.outline, 0.02, 0.16, 0.20, 0.95)
    ApplyFixedColorToDrawable(drawables.detail, 0.82, 1.0, 1.0, 0.86)
    ApplyGlowColorToDrawable(drawables.glow, arrowGlow / 100)
end

local function ConfigureArrowDrawable(drawable)
    if drawable == nil then
        return nil
    end

    drawable:SetVisible(false)
    drawable:SetExtent(GetOffScreenArrowSize(), GetOffScreenArrowSize())
    drawable:AddAnchor("CENTER", frame, 0, 0)
    drawable:SetEffectPriority(1, "alpha", 0.5, 0.0)
    drawable:SetMoveEffectType(1, "circle", 0, 0, 0, 0)
    drawable:SetMoveEffectCircle(1, 0, 360)
    drawable:SetStartEffect(true)
    return drawable
end

local function CreateArrowDrawable(texture)
    return ConfigureArrowDrawable(frame:CreateEffectDrawable(texture, "overlay"))
end

local function CreateArrowDrawables(style)
    if style == nil then
        return nil
    end

    local drawables = {
        glow = CreateArrowDrawable(style.glowTexture),
        outline = CreateArrowDrawable(style.outlineTexture),
        core = CreateArrowDrawable(style.coreTexture),
        detail = CreateArrowDrawable(style.detailTexture),
    }

    if drawables.core == nil and drawables.outline == nil and drawables.detail == nil and drawables.glow == nil then
        return nil
    end

    ApplyArrowColorToGroup(drawables)
    return drawables
end

local function EnsureArrowDrawables(styleKey)
    local drawables = arrowDrawables[styleKey]
    if drawables ~= nil then
        return drawables
    end

    drawables = CreateArrowDrawables(ARROW_STYLE_BY_KEY[styleKey])
    if drawables ~= nil then
        arrowDrawables[styleKey] = drawables
    end
    return drawables
end

local function SetArrowGroupVisible(drawables, visible)
    if drawables == nil then
        return
    end
    if drawables.isVisible == visible then
        return
    end
    drawables.isVisible = visible

    if drawables.glow ~= nil then
        drawables.glow:SetVisible(visible)
    end
    if drawables.outline ~= nil then
        drawables.outline:SetVisible(visible)
    end
    if drawables.core ~= nil then
        drawables.core:SetVisible(visible)
    end
    if drawables.detail ~= nil then
        drawables.detail:SetVisible(visible)
    end
end

local function SetArrowGroupExtent(drawables, width, height)
    if drawables == nil then
        return
    end
    local glowScale = glowRadius / 100
    local glowWidth = math.floor(width * glowScale + 0.5)
    local glowHeight = math.floor(height * glowScale + 0.5)
    if drawables.width == width and drawables.height == height and drawables.glowWidth == glowWidth then
        return
    end
    drawables.width = width
    drawables.height = height
    drawables.glowWidth = glowWidth

    if drawables.core ~= nil then
        drawables.core:SetExtent(width, height)
    end
    if drawables.outline ~= nil then
        drawables.outline:SetExtent(width, height)
    end
    if drawables.detail ~= nil then
        drawables.detail:SetExtent(width, height)
    end
    if drawables.glow ~= nil then
        drawables.glow:SetExtent(glowWidth, glowHeight)
    end
end

local function SetArrowGroupRotation(drawables, fromAngle, toAngle)
    if drawables == nil then
        return
    end
    if drawables.rotationFrom == fromAngle and drawables.rotationTo == toAngle then
        return
    end
    drawables.rotationFrom = fromAngle
    drawables.rotationTo = toAngle

    if drawables.glow ~= nil then
        drawables.glow:SetMoveEffectCircle(1, fromAngle, toAngle)
        drawables.glow:SetStartEffect(true)
    end
    if drawables.outline ~= nil then
        drawables.outline:SetMoveEffectCircle(1, fromAngle, toAngle)
        drawables.outline:SetStartEffect(true)
    end
    if drawables.core ~= nil then
        drawables.core:SetMoveEffectCircle(1, fromAngle, toAngle)
        drawables.core:SetStartEffect(true)
    end
    if drawables.detail ~= nil then
        drawables.detail:SetMoveEffectCircle(1, fromAngle, toAngle)
        drawables.detail:SetStartEffect(true)
    end
end

local function SetFrameAnchor(anchorType, x, y)
    if frameAnchorType == anchorType and frameAnchorX == x and frameAnchorY == y then
        return
    end

    frameAnchorType = anchorType
    frameAnchorX = x
    frameAnchorY = y

    frame:RemoveAllAnchors()
    frame:AddAnchor(anchorType, "UIParent", x, y)
end

local function SaveArrowStyle()
    if ADDON == nil then
        return
    end

    ADDON:ClearData(ARROW_STYLE_DATA_KEY)
    ADDON:SaveData(ARROW_STYLE_DATA_KEY, {
        styleKey = selectedArrowStyle,
        offScreenStyleKey = selectedOffScreenStyle,
    })
end

local function SelectArrowStyle(styleKey, shouldSave)
    if not IsValidArrowStyle(styleKey) then
        styleKey = "chevron"
    end

    selectedArrowStyle = styleKey
    for _, drawables in pairs(arrowDrawables) do
        SetArrowGroupVisible(drawables, false)
    end

    local selectedDrawables = EnsureArrowDrawables(selectedArrowStyle) or EnsureArrowDrawables("chevron")
    if selectedDrawables ~= nil then
        arrow = selectedDrawables.core
        glowArrow = selectedDrawables.glow
    else
        arrow = nil
        glowArrow = nil
    end
    if shouldSave == true then
        SaveArrowStyle()
    end
    if RefreshArrowSelector ~= nil then
        RefreshArrowSelector()
    end
end

SelectArrowStyle(selectedArrowStyle, false)

local function SelectOffScreenArrowStyle(styleKey, shouldSave)
    if not IsValidArrowStyle(styleKey) then
        styleKey = "chevron"
    end
    selectedOffScreenStyle = styleKey
    for _, drawables in pairs(arrowDrawables) do
        SetArrowGroupVisible(drawables, false)
    end
    if shouldSave == true then
        SaveArrowStyle()
    end
    if RefreshArrowSelector ~= nil then
        RefreshArrowSelector()
    end
end

local selectorWindow = nil
local selectorButton = nil
local selectorButtons = {}
local offScreenSelectorButtons = {}
local colorButtons = {}
local glowColorButtons = {}
local sizeValueLabel = nil
local offsetValueLabel = nil
local glowValueLabel = nil
local glowRadiusValueLabel = nil

local function SaveArrowSettings()
    if ADDON == nil then
        return
    end

    ADDON:ClearData(ARROW_SETTINGS_DATA_KEY)
    ADDON:SaveData(ARROW_SETTINGS_DATA_KEY, {
        size = arrowSize,
        offset = arrowOffset,
        glow = arrowGlow,
        glowRadius = glowRadius,
        colorKey = selectedArrowColor,
        glowColorKey = selectedGlowColor,
    })
end

local function SetArrowSize(value, shouldSave)
    arrowSize = Clamp(NumberOrDefault(value, DEFAULT_ARROW_SIZE), MIN_ARROW_SIZE, MAX_ARROW_SIZE)
    frame:SetExtent(GetArrowFrameSize(), GetArrowFrameSize())

    if shouldSave == true then
        SaveArrowSettings()
    end
    if RefreshArrowSelector ~= nil then
        RefreshArrowSelector()
    end
end

local function SetArrowOffset(value, shouldSave)
    arrowOffset = Clamp(NumberOrDefault(value, DEFAULT_ARROW_OFFSET), MIN_ARROW_OFFSET, MAX_ARROW_OFFSET)

    if shouldSave == true then
        SaveArrowSettings()
    end
    if RefreshArrowSelector ~= nil then
        RefreshArrowSelector()
    end
end

local function SetArrowGlow(value, shouldSave)
    arrowGlow = Clamp(NumberOrDefault(value, DEFAULT_ARROW_GLOW), MIN_ARROW_GLOW, MAX_ARROW_GLOW)
    for _, drawables in pairs(arrowDrawables) do
        ApplyArrowColorToGroup(drawables)
    end
    SelectArrowStyle(selectedArrowStyle, false)
    if glowArrow ~= nil then
        glowArrow:SetStartEffect(true)
    end

    if shouldSave == true then
        SaveArrowSettings()
    end
    if RefreshArrowSelector ~= nil then
        RefreshArrowSelector()
    end
end

local function SetArrowColor(colorKey, shouldSave)
    if not IsValidArrowColor(colorKey) then
        colorKey = "white"
    end

    selectedArrowColor = colorKey
    for _, drawables in pairs(arrowDrawables) do
        ApplyArrowColorToGroup(drawables)
    end
    SelectArrowStyle(selectedArrowStyle, false)
    if arrow ~= nil then
        arrow:SetStartEffect(true)
    end

    if shouldSave == true then
        SaveArrowSettings()
    end
    if RefreshArrowSelector ~= nil then
        RefreshArrowSelector()
    end
end

local function SetArrowGlowColor(colorKey, shouldSave)
    if not IsValidArrowGlowColor(colorKey) then
        colorKey = "red"
    end

    selectedGlowColor = colorKey
    for _, drawables in pairs(arrowDrawables) do
        ApplyArrowColorToGroup(drawables)
    end
    SelectArrowStyle(selectedArrowStyle, false)
    if glowArrow ~= nil then
        glowArrow:SetStartEffect(true)
    end

    if shouldSave == true then
        SaveArrowSettings()
    end
    if RefreshArrowSelector ~= nil then
        RefreshArrowSelector()
    end
end

local function SetArrowGlowRadius(value, shouldSave)
    glowRadius = Clamp(NumberOrDefault(value, DEFAULT_GLOW_RADIUS), MIN_GLOW_RADIUS, MAX_GLOW_RADIUS)
    for _, drawables in pairs(arrowDrawables) do
        drawables.glowWidth = nil
    end

    if shouldSave == true then
        SaveArrowSettings()
    end
    if RefreshArrowSelector ~= nil then
        RefreshArrowSelector()
    end
end

local function LoadArrowButtonPosition()
    if ADDON == nil then
        return nil, nil
    end

    local savedPosition = ADDON:LoadData(ARROW_BUTTON_POSITION_DATA_KEY)
    if type(savedPosition) ~= "table" then
        return nil, nil
    end

    local x = tonumber(savedPosition.x)
    local y = tonumber(savedPosition.y)
    if x == nil or y == nil then
        return nil, nil
    end

    return x, y
end

local function SaveArrowButtonPosition(button)
    if ADDON == nil or button == nil then
        return
    end

    local offsetX, offsetY = button:GetOffset()
    local uiScale = GetUIScaleFactor()
    ADDON:ClearData(ARROW_BUTTON_POSITION_DATA_KEY)
    ADDON:SaveData(ARROW_BUTTON_POSITION_DATA_KEY, {
        x = offsetX * uiScale,
        y = offsetY * uiScale,
    })
end

local function ApplyTextButtonStyle(button)
    if button.SetStyle ~= nil then
        button:SetStyle("text_default")
    end
    if button.style ~= nil and button.style.SetAlign ~= nil then
        button.style:SetAlign(ALIGN_CENTER)
    end
end

local function ApplyLabelStyle(label, fontSize)
    if label == nil or label.style == nil then
        return
    end
    label.style:SetFontSize(fontSize)
    label.style:SetOutline(true)
    label.style:SetAlign(ALIGN_LEFT)
    label.style:SetColor(1, 1, 1, 1)
end

RefreshArrowSelector = function()
    for _, style in ipairs(ARROW_STYLE_DATA) do
        local button = selectorButtons[style.key]
        if button ~= nil then
            local prefix = selectedArrowStyle == style.key and "> " or ""
            button:SetText(prefix .. style.label)
        end
    end
    for _, style in ipairs(ARROW_STYLE_DATA) do
        local button = offScreenSelectorButtons[style.key]
        if button ~= nil then
            local prefix = selectedOffScreenStyle == style.key and "> " or ""
            button:SetText(prefix .. style.label)
        end
    end
    for _, color in ipairs(ARROW_COLOR_DATA) do
        local button = colorButtons[color.key]
        if button ~= nil then
            local prefix = selectedArrowColor == color.key and "> " or ""
            button:SetText(prefix .. color.label)
        end
    end
    for _, color in ipairs(ARROW_GLOW_COLOR_DATA) do
        local button = glowColorButtons[color.key]
        if button ~= nil then
            local prefix = selectedGlowColor == color.key and "> " or ""
            button:SetText(prefix .. color.label)
        end
    end
    if sizeValueLabel ~= nil then
        sizeValueLabel:SetText(tostring(arrowSize))
    end
    if offsetValueLabel ~= nil then
        offsetValueLabel:SetText(tostring(arrowOffset))
    end
    if glowValueLabel ~= nil then
        glowValueLabel:SetText(tostring(arrowGlow))
    end
    if glowRadiusValueLabel ~= nil then
        glowRadiusValueLabel:SetText(tostring(glowRadius))
    end
end

local function CreateArrowSelectorWindow()
    local styleColumns = 2
    local styleRowHeight = 36
    local styleRows = math.ceil(#ARROW_STYLE_DATA / styleColumns)
    local onScreenLabelTop = 40
    local styleTop = onScreenLabelTop + 24
    local offScreenLabelTop = styleTop + (styleRows * styleRowHeight) + 8
    local offScreenStyleTop = offScreenLabelTop + 24
    local controlsTop = offScreenStyleTop + (styleRows * styleRowHeight) + 16
    local controlRowHeight = 36
    local colorColumns = 2
    local colorRowHeight = 30
    local colorLabelTop = controlsTop + (controlRowHeight * 4) + 12
    local colorTop = colorLabelTop + 28
    local colorRows = math.ceil(#ARROW_COLOR_DATA / colorColumns)
    local glowColorLabelTop = colorTop + (colorRows * colorRowHeight) + 12
    local glowColorTop = glowColorLabelTop + 28
    local glowColorRows = math.ceil(#ARROW_GLOW_COLOR_DATA / colorColumns)
    local windowHeight = glowColorTop + (glowColorRows * colorRowHeight) + 18

    selectorWindow = CreateEmptyWindow("arrowStyleSelectorWindow", "UIParent")
    selectorWindow:SetExtent(320, windowHeight)
    selectorWindow:AddAnchor("CENTER", "UIParent", 0, 0)
    selectorWindow:Show(false)
    if selectorWindow.SetCloseOnEscape ~= nil then
        selectorWindow:SetCloseOnEscape(true)
    end

    local background = selectorWindow:CreateColorDrawable(0.05, 0.07, 0.08, 0.92, "background")
    background:AddAnchor("TOPLEFT", selectorWindow, 0, 0)
    background:AddAnchor("BOTTOMRIGHT", selectorWindow, 0, 0)

    local title = selectorWindow:CreateChildWidget("label", "title", 0, true)
    title:AddAnchor("TOPLEFT", selectorWindow, 16, 12)
    title:SetExtent(180, 22)
    title:SetText("Arrow Settings")
    ApplyLabelStyle(title, 17)

    local closeButton = selectorWindow:CreateChildWidget("button", "closeButton", 0, true)
    closeButton:SetExtent(28, 22)
    closeButton:AddAnchor("TOPRIGHT", selectorWindow, -12, 10)
    closeButton:SetText("X")
    ApplyTextButtonStyle(closeButton)
    closeButton:SetHandler("OnClick", function()
        selectorWindow:Show(false)
    end)

    local onScreenLabel = selectorWindow:CreateChildWidget("label", "onScreenLabel", 0, true)
    onScreenLabel:AddAnchor("TOPLEFT", selectorWindow, 18, onScreenLabelTop)
    onScreenLabel:SetExtent(200, 20)
    onScreenLabel:SetText("On-screen Shape")
    ApplyLabelStyle(onScreenLabel, 13)

    for index, style in ipairs(ARROW_STYLE_DATA) do
        local styleKey = style.key
        local styleColumn = (index - 1) % styleColumns
        local styleRow = math.floor((index - 1) / styleColumns)
        local x = 18 + (styleColumn * 142)
        local y = styleTop + (styleRow * styleRowHeight)
        local preview = selectorWindow:CreateImageDrawable(style.previewTexture or style.texture, "artwork")
        if preview ~= nil then
            preview:SetExtent(28, 28)
            preview:AddAnchor("TOPLEFT", selectorWindow, x, y)
        end

        local button = selectorWindow:CreateChildWidget("button", "styleButton", index, true)
        button:SetExtent(106, 30)
        button:AddAnchor("TOPLEFT", selectorWindow, x + 34, y)
        ApplyTextButtonStyle(button)
        button:SetHandler("OnClick", function()
            SelectArrowStyle(styleKey, true)
        end)
        selectorButtons[styleKey] = button
    end

    local offScreenLabel = selectorWindow:CreateChildWidget("label", "offScreenLabel", 0, true)
    offScreenLabel:AddAnchor("TOPLEFT", selectorWindow, 18, offScreenLabelTop)
    offScreenLabel:SetExtent(200, 20)
    offScreenLabel:SetText("Off-screen Shape")
    ApplyLabelStyle(offScreenLabel, 13)

    for index, style in ipairs(ARROW_STYLE_DATA) do
        local styleKey = style.key
        local styleColumn = (index - 1) % styleColumns
        local styleRow = math.floor((index - 1) / styleColumns)
        local x = 18 + (styleColumn * 142)
        local y = offScreenStyleTop + (styleRow * styleRowHeight)
        local preview = selectorWindow:CreateImageDrawable(style.previewTexture or style.texture, "artwork")
        if preview ~= nil then
            preview:SetExtent(28, 28)
            preview:AddAnchor("TOPLEFT", selectorWindow, x, y)
        end

        local button = selectorWindow:CreateChildWidget("button", "offScreenStyleButton", index, true)
        button:SetExtent(106, 30)
        button:AddAnchor("TOPLEFT", selectorWindow, x + 34, y)
        ApplyTextButtonStyle(button)
        button:SetHandler("OnClick", function()
            SelectOffScreenArrowStyle(styleKey, true)
        end)
        offScreenSelectorButtons[styleKey] = button
    end

    local sizeTop = controlsTop
    local sizeLabel = selectorWindow:CreateChildWidget("label", "sizeLabel", 0, true)
    sizeLabel:AddAnchor("TOPLEFT", selectorWindow, 18, sizeTop + 2)
    sizeLabel:SetExtent(90, 24)
    sizeLabel:SetText("Size")
    ApplyLabelStyle(sizeLabel, 15)

    local sizeMinusButton = selectorWindow:CreateChildWidget("button", "sizeMinusButton", 0, true)
    sizeMinusButton:SetExtent(34, 26)
    sizeMinusButton:AddAnchor("TOPLEFT", selectorWindow, 112, sizeTop)
    sizeMinusButton:SetText("-")
    ApplyTextButtonStyle(sizeMinusButton)
    sizeMinusButton:SetHandler("OnClick", function()
        SetArrowSize(arrowSize - ARROW_SIZE_STEP, true)
    end)

    sizeValueLabel = selectorWindow:CreateChildWidget("label", "sizeValueLabel", 0, true)
    sizeValueLabel:AddAnchor("TOPLEFT", selectorWindow, 152, sizeTop + 2)
    sizeValueLabel:SetExtent(44, 24)
    ApplyLabelStyle(sizeValueLabel, 15)
    if sizeValueLabel.style ~= nil then
        sizeValueLabel.style:SetAlign(ALIGN_CENTER)
    end

    local sizePlusButton = selectorWindow:CreateChildWidget("button", "sizePlusButton", 0, true)
    sizePlusButton:SetExtent(34, 26)
    sizePlusButton:AddAnchor("TOPLEFT", selectorWindow, 202, sizeTop)
    sizePlusButton:SetText("+")
    ApplyTextButtonStyle(sizePlusButton)
    sizePlusButton:SetHandler("OnClick", function()
        SetArrowSize(arrowSize + ARROW_SIZE_STEP, true)
    end)

    local offsetTop = controlsTop + controlRowHeight
    local offsetLabel = selectorWindow:CreateChildWidget("label", "offsetLabel", 0, true)
    offsetLabel:AddAnchor("TOPLEFT", selectorWindow, 18, offsetTop + 2)
    offsetLabel:SetExtent(90, 24)
    offsetLabel:SetText("Offset")
    ApplyLabelStyle(offsetLabel, 15)

    local offsetMinusButton = selectorWindow:CreateChildWidget("button", "offsetMinusButton", 0, true)
    offsetMinusButton:SetExtent(34, 26)
    offsetMinusButton:AddAnchor("TOPLEFT", selectorWindow, 112, offsetTop)
    offsetMinusButton:SetText("-")
    ApplyTextButtonStyle(offsetMinusButton)
    offsetMinusButton:SetHandler("OnClick", function()
        SetArrowOffset(arrowOffset - ARROW_OFFSET_STEP, true)
    end)

    offsetValueLabel = selectorWindow:CreateChildWidget("label", "offsetValueLabel", 0, true)
    offsetValueLabel:AddAnchor("TOPLEFT", selectorWindow, 152, offsetTop + 2)
    offsetValueLabel:SetExtent(44, 24)
    ApplyLabelStyle(offsetValueLabel, 15)
    if offsetValueLabel.style ~= nil then
        offsetValueLabel.style:SetAlign(ALIGN_CENTER)
    end

    local offsetPlusButton = selectorWindow:CreateChildWidget("button", "offsetPlusButton", 0, true)
    offsetPlusButton:SetExtent(34, 26)
    offsetPlusButton:AddAnchor("TOPLEFT", selectorWindow, 202, offsetTop)
    offsetPlusButton:SetText("+")
    ApplyTextButtonStyle(offsetPlusButton)
    offsetPlusButton:SetHandler("OnClick", function()
        SetArrowOffset(arrowOffset + ARROW_OFFSET_STEP, true)
    end)

    local glowTop = controlsTop + (controlRowHeight * 2)
    local glowLabel = selectorWindow:CreateChildWidget("label", "glowLabel", 0, true)
    glowLabel:AddAnchor("TOPLEFT", selectorWindow, 18, glowTop + 2)
    glowLabel:SetExtent(90, 24)
    glowLabel:SetText("Glow")
    ApplyLabelStyle(glowLabel, 15)

    local glowMinusButton = selectorWindow:CreateChildWidget("button", "glowMinusButton", 0, true)
    glowMinusButton:SetExtent(34, 26)
    glowMinusButton:AddAnchor("TOPLEFT", selectorWindow, 112, glowTop)
    glowMinusButton:SetText("-")
    ApplyTextButtonStyle(glowMinusButton)
    glowMinusButton:SetHandler("OnClick", function()
        SetArrowGlow(arrowGlow - ARROW_GLOW_STEP, true)
    end)

    glowValueLabel = selectorWindow:CreateChildWidget("label", "glowValueLabel", 0, true)
    glowValueLabel:AddAnchor("TOPLEFT", selectorWindow, 152, glowTop + 2)
    glowValueLabel:SetExtent(44, 24)
    ApplyLabelStyle(glowValueLabel, 15)
    if glowValueLabel.style ~= nil then
        glowValueLabel.style:SetAlign(ALIGN_CENTER)
    end

    local glowPlusButton = selectorWindow:CreateChildWidget("button", "glowPlusButton", 0, true)
    glowPlusButton:SetExtent(34, 26)
    glowPlusButton:AddAnchor("TOPLEFT", selectorWindow, 202, glowTop)
    glowPlusButton:SetText("+")
    ApplyTextButtonStyle(glowPlusButton)
    glowPlusButton:SetHandler("OnClick", function()
        SetArrowGlow(arrowGlow + ARROW_GLOW_STEP, true)
    end)

    local glowRadiusTop = controlsTop + (controlRowHeight * 3)
    local glowRadiusLabel = selectorWindow:CreateChildWidget("label", "glowRadiusLabel", 0, true)
    glowRadiusLabel:AddAnchor("TOPLEFT", selectorWindow, 18, glowRadiusTop + 2)
    glowRadiusLabel:SetExtent(90, 24)
    glowRadiusLabel:SetText("Glow Size")
    ApplyLabelStyle(glowRadiusLabel, 15)

    local glowRadiusMinusButton = selectorWindow:CreateChildWidget("button", "glowRadiusMinusButton", 0, true)
    glowRadiusMinusButton:SetExtent(34, 26)
    glowRadiusMinusButton:AddAnchor("TOPLEFT", selectorWindow, 112, glowRadiusTop)
    glowRadiusMinusButton:SetText("-")
    ApplyTextButtonStyle(glowRadiusMinusButton)
    glowRadiusMinusButton:SetHandler("OnClick", function()
        SetArrowGlowRadius(glowRadius - GLOW_RADIUS_STEP, true)
    end)

    glowRadiusValueLabel = selectorWindow:CreateChildWidget("label", "glowRadiusValueLabel", 0, true)
    glowRadiusValueLabel:AddAnchor("TOPLEFT", selectorWindow, 152, glowRadiusTop + 2)
    glowRadiusValueLabel:SetExtent(44, 24)
    ApplyLabelStyle(glowRadiusValueLabel, 15)
    if glowRadiusValueLabel.style ~= nil then
        glowRadiusValueLabel.style:SetAlign(ALIGN_CENTER)
    end

    local glowRadiusPlusButton = selectorWindow:CreateChildWidget("button", "glowRadiusPlusButton", 0, true)
    glowRadiusPlusButton:SetExtent(34, 26)
    glowRadiusPlusButton:AddAnchor("TOPLEFT", selectorWindow, 202, glowRadiusTop)
    glowRadiusPlusButton:SetText("+")
    ApplyTextButtonStyle(glowRadiusPlusButton)
    glowRadiusPlusButton:SetHandler("OnClick", function()
        SetArrowGlowRadius(glowRadius + GLOW_RADIUS_STEP, true)
    end)

    local colorLabel = selectorWindow:CreateChildWidget("label", "colorLabel", 0, true)
    colorLabel:AddAnchor("TOPLEFT", selectorWindow, 18, colorLabelTop)
    colorLabel:SetExtent(70, 24)
    colorLabel:SetText("Color")
    ApplyLabelStyle(colorLabel, 15)

    for index, color in ipairs(ARROW_COLOR_DATA) do
        local colorKey = color.key
        local column = (index - 1) % colorColumns
        local row = math.floor((index - 1) / colorColumns)
        local colorButton = selectorWindow:CreateChildWidget("button", "colorButton", index, true)
        colorButton:SetExtent(120, 28)
        colorButton:AddAnchor("TOPLEFT", selectorWindow, 20 + (column * 138), colorTop + (row * colorRowHeight))
        colorButton:SetText(color.label)
        ApplyTextButtonStyle(colorButton)
        colorButton:SetHandler("OnClick", function()
            SetArrowColor(colorKey, true)
        end)
        colorButtons[colorKey] = colorButton
    end

    local glowColorLabel = selectorWindow:CreateChildWidget("label", "glowColorLabel", 0, true)
    glowColorLabel:AddAnchor("TOPLEFT", selectorWindow, 18, glowColorLabelTop)
    glowColorLabel:SetExtent(120, 24)
    glowColorLabel:SetText("Glow Color")
    ApplyLabelStyle(glowColorLabel, 15)

    for index, color in ipairs(ARROW_GLOW_COLOR_DATA) do
        local colorKey = color.key
        local column = (index - 1) % colorColumns
        local row = math.floor((index - 1) / colorColumns)
        local colorButton = selectorWindow:CreateChildWidget("button", "glowColorButton", index, true)
        colorButton:SetExtent(120, 28)
        colorButton:AddAnchor("TOPLEFT", selectorWindow, 20 + (column * 138), glowColorTop + (row * colorRowHeight))
        colorButton:SetText(color.label)
        ApplyTextButtonStyle(colorButton)
        colorButton:SetHandler("OnClick", function()
            SetArrowGlowColor(colorKey, true)
        end)
        glowColorButtons[colorKey] = colorButton
    end

    selectorWindow:EnableDrag(true)
    selectorWindow:SetHandler("OnDragStart", function(self)
        self:StartMoving()
        return true
    end)
    selectorWindow:SetHandler("OnDragStop", function(self)
        self:StopMovingOrSizing()
    end)

    RefreshArrowSelector()
end

local function CreateArrowSelectorButton()
    selectorButton = UIParent:CreateWidget("button", "arrowStyleSelectorButton", "UIParent", "")
    selectorButton:SetExtent(72, 24)
    selectorButton:SetText("Arrow")
    local savedX, savedY = LoadArrowButtonPosition()
    if savedX ~= nil and savedY ~= nil then
        selectorButton:AddAnchor("TOPLEFT", "UIParent", savedX, savedY)
    else
        selectorButton:AddAnchor("BOTTOM", "UIParent", 560, -250)
    end
    selectorButton:Show(true)
    selectorButton:EnableDrag(true)
    ApplyTextButtonStyle(selectorButton)

    selectorButton:SetHandler("OnClick", function()
        if selectorWindow == nil then
            CreateArrowSelectorWindow()
        end
        if selectorWindow ~= nil then
            selectorWindow:Show(not selectorWindow:IsVisible())
        end
    end)
    selectorButton:SetHandler("OnDragStart", function(self)
        self:StartMoving()
        return true
    end)
    selectorButton:SetHandler("OnDragStop", function(self)
        self:StopMovingOrSizing()
        SaveArrowButtonPosition(self)
    end)
end

CreateArrowSelectorButton()

local prevAngle = 0
local screenMargin = 50

local function ShortestArc(from, to)
    local diff = (to - from + 540) % 360 - 180
    return from + diff
end

local function IsTargetOnScreen(x, y)
    local scaleFactor = GetUIScaleFactor()
    local screenWidth = UIParent:GetScreenWidth() / scaleFactor
    local screenHeight = UIParent:GetScreenHeight() / scaleFactor
    local margin = screenMargin / scaleFactor
    
    return x >= margin and x <= screenWidth - margin and 
           y >= margin and y <= screenHeight - margin
end

local function GetEdgePosition(targetX, targetY)
    local scaleFactor = GetUIScaleFactor()
    local screenWidth = UIParent:GetScreenWidth() / scaleFactor
    local screenHeight = UIParent:GetScreenHeight() / scaleFactor
    local centerX = screenWidth / 2
    local centerY = (screenHeight / 2) - (GetOffScreenYOffset() / scaleFactor)
    
    local dx = targetX - centerX
    local dy = targetY - centerY
    
    local length = math.sqrt(dx * dx + dy * dy)
    if length == 0 then return centerX, centerY end
    
    dx = dx / length
    dy = dy / length
    
    local edgeX, edgeY
    local margin = 100 / scaleFactor
    
    if dx > 0 then
        local t = (screenWidth - margin - centerX) / dx
        edgeX = centerX + t * dx
        edgeY = centerY + t * dy
        if edgeY >= margin and edgeY <= screenHeight - margin then
            return edgeX, edgeY
        end
    end
    
    if dx < 0 then
        local t = (margin - centerX) / dx
        edgeX = centerX + t * dx
        edgeY = centerY + t * dy
        if edgeY >= margin and edgeY <= screenHeight - margin then
            return edgeX, edgeY
        end
    end
    
    if dy > 0 then
        local t = (screenHeight - margin - centerY) / dy
        edgeX = centerX + t * dx
        edgeY = centerY + t * dy
        if edgeX >= margin and edgeX <= screenWidth - margin then
            return edgeX, edgeY
        end
    end
    
    if dy < 0 then
        local t = (margin - centerY) / dy
        edgeX = centerX + t * dx
        edgeY = centerY + t * dy
        if edgeX >= margin and edgeX <= screenWidth - margin then
            return edgeX, edgeY
        end
    end
    
    return centerX, centerY
end

frame:SetHandler("OnUpdate",
    function()
        local nScrX_Tar, nScrY_Tar, nScrZ_Tar = X2Unit:GetUnitScreenPosition("target")
        if nScrX_Tar ~= nil and nScrY_Tar ~= nil and nScrZ_Tar ~= nil then
            local targetOnScreen = IsTargetOnScreen(nScrX_Tar, nScrY_Tar) and nScrZ_Tar > 0

            if targetOnScreen then
                local onDrawables = EnsureArrowDrawables(selectedArrowStyle) or EnsureArrowDrawables("chevron")
                for _, drawables in pairs(arrowDrawables) do
                    if drawables ~= onDrawables then
                        SetArrowGroupVisible(drawables, false)
                    end
                end
                SetArrowGroupVisible(onDrawables, true)

                local x = math.floor(0.5 + nScrX_Tar)
                local y = math.floor(0.5 + nScrY_Tar)

                SetFrameAnchor("TOPLEFT", x - GetOnScreenFrameXOffset(), y - arrowOffset)
                SetArrowGroupExtent(onDrawables, arrowSize, arrowSize)

                local corrected = ShortestArc(prevAngle, 0)
                SetArrowGroupRotation(onDrawables, prevAngle, corrected)
                prevAngle = corrected % 360
            else
                local offDrawables = EnsureArrowDrawables(selectedOffScreenStyle) or EnsureArrowDrawables("chevron")
                for _, drawables in pairs(arrowDrawables) do
                    if drawables ~= offDrawables then
                        SetArrowGroupVisible(drawables, false)
                    end
                end
                SetArrowGroupVisible(offDrawables, true)

                local scaleFactor = GetUIScaleFactor()
                local screenWidth = UIParent:GetScreenWidth() / scaleFactor
                local screenHeight = UIParent:GetScreenHeight() / scaleFactor
                local centerX = screenWidth / 2
                local centerY = (screenHeight / 2) - (GetOffScreenYOffset() / scaleFactor)

                SetFrameAnchor("CENTER", 0, -GetOffScreenYOffset())

                local offScreenArrowSize = GetOffScreenArrowSize()
                SetArrowGroupExtent(offDrawables, offScreenArrowSize, offScreenArrowSize)

                local dx = nScrX_Tar - centerX
                local dy = nScrY_Tar - centerY
                local angle = math.atan2(dy, dx)
                local deg = (math.deg(angle) + ARROW_DIRECTION_OFFSET) % 360

                if nScrZ_Tar <= 0 then
                    deg = (deg + 180) % 360
                end

                local corrected = ShortestArc(prevAngle, deg)
                SetArrowGroupRotation(offDrawables, prevAngle, corrected)
                prevAngle = corrected % 360
            end
        else
            for _, drawables in pairs(arrowDrawables) do
                SetArrowGroupVisible(drawables, false)
            end
        end
    end
)
