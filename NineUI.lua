-- NineUI 0.6.72 | Client ModuleScript
local Input = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Players=game:GetService("Players")
local Tween=game:GetService("TweenService")
local JSON=game:GetService("HttpService")
local TextService=game:GetService("TextService")
local UI = {
    Version="0.6.72",
    ReleaseNotes="0.6.72\nSplit the source into ordered development parts with a deterministic single-file release build.\n\n0.6.71\nAdded type-specific animated notification icons. They become static exclamation marks when animations are disabled.\n\n0.6.70\nCentered the bottom toolbar buttons vertically in the full footer strip.\n\n0.6.69\nImproved subtle outlines on config actions so their edges remain visible against the panel.\n\n0.6.68\nAligned config rows and empty-state text, applied neon styling to the selected config name, and outlined all primary config actions.\n\n0.6.67\nFixed config search alignment and refined the recessed list and primary load action to match the intended layout.\n\n0.6.66\nRefined the config manager with outlined search and add controls, a recessed config list and an accent-colored load action.\n\n0.6.65\nMatched the config manager to the split-list and preview design, with compact new-config and restore actions.\n\n0.6.64\nRedesigned the config manager with search, a saved-config list, selected-config details and clear actions.\n\n0.6.63\nCalculated resize grip placement from the full scaled section position and size.\n\n0.6.62\nKept section resize grips outside card content layout and synchronized them to card bounds.\n\n0.6.61\nWrapped long toggle labels and kept section resize grips attached during drag.\n\n0.6.60\nFixed home page surface colors, margins and background grid bounds; switched picker icons to verified Roblox assets.\n\n0.6.59\nAdded a one-time release notice for each new library version and refined compact picker icons.\n\n0.6.58\nAdded richer reusable controls, player pickers, dashboard cards and local icon assets.\n\n0.6.57\nAdded overflow scrolling for tab navigation.\n\n0.6.56\nSynchronized resize grips with rendered section bounds.\n\n0.6.55\nAdded section-sized drag landing outlines and synchronized resize grips.\n\n0.6.54\nAdded optional footer hiding and custom close actions for fixed utility windows.\n\n0.6.53\nAdded configurable preview backgrounds, health styling and Chams texture preservation.\n\n0.6.52\nIsolated preview construction errors from window startup.\n\n0.6.51\nAdded solid avatar preview materials and layout-only exports.\n\n0.6.50\nSimplified the avatar preview background.\n\n0.6.49\nAdded native preview sections and a grid background for avatar previews.\n\n0.6.48\nAdded full-height tab previews and configurable avatar highlights.\n\n0.6.46\nStabilized the local avatar preview across respawns.\n\n0.6.45\nRestored visible background patterns and expanded local avatar previews.\n\n0.6.42\nAdded static tinted patterns, a top-center drag handle and tab previews.\n\n0.6.41\nFixed title dragging scope and edge-to-edge diagonal backgrounds.\n\n0.6.40\nFixed title-bar dragging and centered overlay editor controls.\n\n0.6.39\nFixed overlay style selector visibility in the editor.\n\n0.6.38\nRefined overlay editing with grouped movement and a centered style selector.\n\n0.6.37\nAdded responsive overlay scaling, safe zones and threshold colors.\n\n0.6.36\nAdded optional overlay groups and an interactive layout editor.\n\n0.6.35\nAdded a compact menu launcher and improved picker and close icons.\n\n0.6.34\nAdded HEX entry, color copy and paste, and Lucide-inspired picker icons.\n\n0.6.33\nRestored visibility of section color swatches.\n\n0.6.32\nSimplified the shared color picker with an integrated palette and explicit close button.\n\n0.6.31\nFixed paragraph height feedback, section placement and drag previews.\n\n0.6.28\nAdded optional card culling, lazy tabs, cached fuzzy search, graph throttling and color swatches."
}
UI.ReleaseNotesRU="0.6.72\nИсходный код разделён на упорядоченные части; сборщик создаёт единый файл для запуска.\n\n0.6.71\nДобавлены разные анимированные значки уведомлений. При отключённых анимациях они заменяются статичным восклицательным знаком.\n\n0.6.70\nКнопки нижней панели выровнены по вертикальному центру всей полосы footer.\n\n0.6.69\nКонтуры элементов менеджера конфигураций стали немного заметнее на фоне, сохранив спокойный вид.\n\n0.6.68\nСтроки конфигов и пустое состояние выровнены, выбранное имя получило неоновый стиль, основные элементы управления обведены.\n\n0.6.67\nИсправлено выравнивание поиска и уточнены фон списка и основная кнопка загрузки в менеджере конфигураций.\n\n0.6.66\nВ менеджере конфигураций добавлены контуры поиска и кнопки добавления, затемнён список и выделена кнопка загрузки.\n\n0.6.65\nМенеджер конфигураций приведён к макету со списком, предпросмотром и компактными действиями сохранения и сброса.\n\n0.6.64\nМенеджер конфигураций получил поиск, список сохранений, сведения о выбранном конфиге и отдельные действия.\n\n0.6.63\nПозиция ручки рассчитывается с учётом масштаба, положения и размера секции.\n\n0.6.62\nРучка изменения размера вынесена из раскладки содержимого и синхронизируется с границами карточки.\n\n0.6.61\nДлинные подписи переключателей переносятся и увеличивают высоту строки. Ручки изменения размера остаются привязаны к карточке при перемещении.\n\n0.6.60\nИсправлены цвета и отступы фона главной страницы. Иконки color picker переведены на проверенные Roblox assets.\n\n0.6.59\nДобавлено окно последних изменений, которое появляется один раз для каждой новой версии. Улучшены маленькие иконки выбора цвета.\n\n0.6.58\nДобавлены описания контролов, RichText, уведомления, список игроков, локальные иконки и карточки главной страницы."
local function sharedEnvironment()
    if type(getgenv)~="function" then return nil end
    local ok,env=pcall(getgenv)
    if ok and type(env)=="table" then return env end
end
function UI.IsDynamic()
    return script==nil or sharedEnvironment()~=nil
end
function UI.GetCapabilities()
    local ok,httpGet=pcall(function() return game.HttpGet end)
    return {
        http=ok and type(httpGet)=="function",
        dynamicCode=type(loadstring)=="function",
        sharedEnvironment=sharedEnvironment()~=nil,
        fileRead=type(readfile)=="function",
        fileWrite=type(writefile)=="function",
        drawing=type(Drawing)=="table" and type(Drawing.new)=="function",
        fpsCap=type(setfpscap)=="function",
    }
end
function UI.Load(url)
    assert(type(url)=="string" and url~="","Expected a NineUI URL")
    local env=sharedEnvironment()
    local cache
    if env then
        if type(env.NineUI_Cache)~="table" then env.NineUI_Cache={} end
        cache=env.NineUI_Cache
        if cache[url] then return cache[url] end
    end
    assert(type(loadstring)=="function","NineUI.Load requires loadstring in this runtime")
    local chunk,reason=loadstring(game:HttpGet(url),url)
    assert(chunk,reason)
    if cache and cache[url] then return cache[url] end
    local module=chunk()
    assert(type(module)=="table" and type(module.CreateWindow)=="function","URL did not return a NineUI module")
    if cache then cache[url]=cache[url] or module return cache[url] end
    return module
end
local px, rect, rgb = UDim2.fromOffset, UDim2.new, Color3.fromRGB
local base, panel, field = rgb(17,18,23), rgb(28,30,37), rgb(42,45,55)
local ink, muted = rgb(238,240,249), rgb(171,177,196)
local function make(class,parent,props): any
    local obj = Instance.new(class)
    for k,v in pairs(props) do obj[k]=v end
    obj.Parent=parent
    return obj
end
local function block(class,parent,size,pos,color,radius)
    local obj=make(class,parent,{Size=size,Position=pos or px(0,0),BorderSizePixel=0,
        BackgroundColor3=color or base,BackgroundTransparency=color and 0 or 1})
    if radius then make("UICorner",obj,{CornerRadius=UDim.new(0,radius)}) end
    if class=="TextBox" then obj.Selectable=true end
    return obj
end
local function caption(parent,title,size,pos,color,fn)
    local obj=block(fn and "TextButton" or "TextLabel",parent,size,pos,color,color and 6)
    obj.Text=title
    obj.TextColor3=ink
    obj.Font=Enum.Font.GothamMedium
    obj.TextSize=title=="×" and 24 or 13
    if title=="×" then obj.TextXAlignment=Enum.TextXAlignment.Center end
    obj.TextTruncate=Enum.TextTruncate.AtEnd
    if fn then
        obj.Selectable=true
        obj.Activated:Connect(fn)
    else
        obj.TextXAlignment=Enum.TextXAlignment.Left
    end
    return obj
end
local function boldCross(button)
    button.Text=""
    for _,angle in ipairs({45,-45}) do
        local bar=block("Frame",button,px(15,3),rect(.5,0,.5,0),button.TextColor3,2)
        bar.AnchorPoint=Vector2.new(.5,.5)
        bar.Rotation=angle
        bar.ZIndex=(button.ZIndex or 1)+1
    end
end
local function stack(parent,horizontal,gap)
    return make("UIListLayout",parent,{Padding=UDim.new(0,gap),SortOrder=Enum.SortOrder.LayoutOrder,
        FillDirection=horizontal and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical})
end
local function scroll(parent,size,pos,horizontal)
    return make("ScrollingFrame",parent,{Size=size,Position=pos,BorderSizePixel=0,BackgroundTransparency=1,
        CanvasSize=px(0,0),AutomaticCanvasSize=horizontal and Enum.AutomaticSize.X or Enum.AutomaticSize.Y,
        ScrollingDirection=horizontal and Enum.ScrollingDirection.X or Enum.ScrollingDirection.Y,
        ScrollBarThickness=5,ScrollBarImageColor3=muted})
end

-- Brand glyphs derived from Simple Icons 14.0.0, CC0-1.0.
local brandRects={
    github={{14,0,4,1},{10,1,12,1},{8,2,16,1},{7,3,18,1},{5,4,22,1},{4,5,24,1},{3,6,26,1},{3,7,5,1},{10,7,12,1},{24,7,5,1},{2,8,5,2},{12,8,1,1},{19,8,1,1},{25,8,5,2},{1,10,6,2},{25,10,6,2},{0,12,7,1},{25,12,7,1},{0,13,6,6},{26,13,6,6},{0,19,7,2},{25,19,7,2},{1,21,7,1},{24,21,7,1},{1,22,9,1},{22,22,9,1},{2,23,3,1},{7,23,6,1},{19,23,11,1},{2,24,4,1},{7,24,5,1},{20,24,10,1},{3,25,3,1},{8,25,4,1},{20,25,9,1},{4,26,3,1},{20,26,8,1},{4,27,4,1},{20,27,7,1},{6,28,6,1},{20,28,6,1},{7,29,5,1},{20,29,5,1},{8,30,4,1},{20,30,4,1},{11,31,1,1},{20,31,1,1}},
    discord={{8,4,4,1},{20,4,4,1},{6,5,20,1},{4,6,24,2},{3,8,26,2},{2,10,28,2},{1,12,30,2},{1,14,8,1},{12,14,8,1},{23,14,8,1},{1,15,7,1},{13,15,6,5},{24,15,7,1},{0,16,8,3},{24,16,8,3},{0,19,9,1},{23,19,9,1},{0,20,32,4},{1,24,7,1},{10,24,12,1},{24,24,7,1},{2,25,8,1},{22,25,8,1},{4,26,5,1},{23,26,5,1},{6,27,3,1},{23,27,3,1}},
}
local colorClipboard=nil
UI.Icons={"copy","clipboard-paste","rotate-ccw","home","user","settings","search","star","info","folder","sliders","chart","eye","close","github","discord","config","users","server","globe","heart","clock","shield","bell","check","plus","minus","refresh","download","upload","play","pause","stop","external-link","target","sparkles"}
function UI.CreateIcon(parent,name,color,size)
    assert(typeof(parent)=="Instance","Expected icon parent")
    assert(type(name)=="string","Expected icon name")
    name=string.lower(name)
    assert(table.find(UI.Icons,name),"Unknown icon: "..name)
    assert(color==nil or typeof(color)=="Color3","Expected icon color")
    size=math.clamp(tonumber(size) or 16,10,64)
    color=color or ink
    local icon=make("Frame",parent,{Name="NineUIIcon",Size=px(size,size),BackgroundTransparency=1,BorderSizePixel=0})
    local function fill(x,y,w,h,round)
        local part=make("Frame",icon,{Position=px(x*size,y*size),Size=px(w*size,h*size),BackgroundColor3=color,BorderSizePixel=0})
        part:SetAttribute("NineUIIconFill",true)
        if round then make("UICorner",part,{CornerRadius=UDim.new(1,0)}) end
        return part
    end
    local function line(x1,y1,x2,y2)
        local dx,dy=(x2-x1)*size,(y2-y1)*size
        local part=fill((x1+x2)/2,(y1+y2)/2,math.sqrt(dx*dx+dy*dy)/size,.09,true)
        part.AnchorPoint=Vector2.new(.5,.5)
        part.Rotation=math.deg(math.atan2(dy,dx))
        return part
    end
    local function outline(x,y,w,h,round)
        local part=make("Frame",icon,{Position=px(x*size,y*size),Size=px(w*size,h*size),BackgroundTransparency=1,BorderSizePixel=0})
        if round then make("UICorner",part,{CornerRadius=UDim.new(1,0)}) end
        local stroke=make("UIStroke",part,{Color=color,Thickness=math.max(1,size*.08)})
        stroke:SetAttribute("NineUIIconStroke",true)
        return part
    end
    local function roundedRect(x,y,w,h,r)
        local part=make("Frame",icon,{Position=rect(x,0,y,0),Size=rect(w,0,h,0),BackgroundTransparency=1,BorderSizePixel=0})
        make("UICorner",part,{CornerRadius=UDim.new(r,0)})
        local stroke=make("UIStroke",part,{Color=color,Thickness=math.max(1,size*.08)})
        stroke:SetAttribute("NineUIIconStroke",true)
    end
    -- Native UI adaptations of Lucide copy, clipboard-paste and rotate-ccw.
    -- Source SVGs and ISC license are in assets/lucide.
    if name=="copy" then
        roundedRect(.34,.34,.50,.50,.09)
        roundedRect(.15,.15,.50,.50,.09)
    elseif name=="clipboard-paste" then
        roundedRect(.18,.16,.64,.68,.08)
        line(.38,.13,.62,.13); line(.62,.13,.62,.28); line(.62,.28,.38,.28); line(.38,.28,.38,.13)
        line(.50,.40,.50,.70); line(.50,.70,.34,.55); line(.50,.70,.66,.55)
    elseif name=="rotate-ccw" then
        local lastX,lastY
        for i=0,20 do
            local angle=math.rad(35+i*14)
            local x,y=.5+.33*math.cos(angle),.5+.33*math.sin(angle)
            if lastX then line(lastX,lastY,x,y) end
            lastX,lastY=x,y
        end
        line(.68,.21,.83,.16); line(.83,.16,.83,.34)
    elseif name=="home" then
        line(.12,.47,.5,.13); line(.5,.13,.88,.47); line(.23,.41,.23,.84)
        line(.23,.84,.77,.84); line(.77,.84,.77,.41)
        line(.43,.84,.43,.61); line(.43,.61,.58,.61); line(.58,.61,.58,.84)
    elseif name=="user" then
        outline(.34,.10,.32,.32,true)
        line(.18,.84,.22,.68); line(.22,.68,.36,.56); line(.36,.56,.64,.56)
        line(.64,.56,.78,.68); line(.78,.68,.82,.84)
    elseif name=="users" then
        outline(.15,.16,.27,.27,true); outline(.58,.16,.27,.27,true)
        line(.05,.84,.09,.67); line(.09,.67,.22,.55); line(.22,.55,.39,.55); line(.39,.55,.47,.64)
        line(.53,.64,.61,.55); line(.61,.55,.78,.55); line(.78,.55,.91,.67); line(.91,.67,.95,.84)
    elseif name=="server" then
        for _,y in ipairs({.13,.40,.67}) do roundedRect(.16,y,.68,.20,.12); fill(.25,y+.075,.07,.07,true); fill(.39,y+.075,.31,.05,true) end
    elseif name=="globe" then
        outline(.12,.12,.76,.76,true); line(.5,.13,.5,.87); line(.13,.5,.87,.5)
        line(.34,.18,.27,.32); line(.27,.32,.25,.5); line(.25,.5,.30,.68); line(.30,.68,.38,.82)
        line(.66,.18,.73,.32); line(.73,.32,.75,.5); line(.75,.5,.70,.68); line(.70,.68,.62,.82)
    elseif name=="heart" then
        line(.5,.83,.16,.49); line(.16,.49,.14,.34); line(.14,.34,.22,.21); line(.22,.21,.36,.19)
        line(.36,.19,.5,.34); line(.5,.34,.64,.19); line(.64,.19,.78,.21); line(.78,.21,.86,.34)
        line(.86,.34,.84,.49); line(.84,.49,.5,.83)
    elseif name=="clock" then
        outline(.12,.12,.76,.76,true); line(.5,.25,.5,.52); line(.5,.52,.69,.63)
    elseif name=="bell" then
        line(.25,.67,.25,.43); line(.25,.43,.31,.27); line(.31,.27,.42,.19); line(.42,.19,.58,.19)
        line(.58,.19,.69,.27); line(.69,.27,.75,.43); line(.75,.43,.75,.67); line(.18,.70,.82,.70)
        line(.41,.78,.46,.84); line(.46,.84,.54,.84); line(.54,.84,.59,.78)
    elseif name=="check" then line(.18,.51,.39,.72); line(.39,.72,.83,.27)
    elseif name=="plus" then line(.5,.18,.5,.82); line(.18,.5,.82,.5)
    elseif name=="minus" then line(.18,.5,.82,.5)
    elseif name=="refresh" then
        line(.78,.36,.78,.17); line(.78,.17,.59,.17); line(.78,.19,.68,.30); line(.68,.30,.50,.23)
        line(.50,.23,.31,.29); line(.31,.29,.21,.46); line(.21,.46,.23,.64); line(.23,.64,.38,.77)
        line(.38,.77,.57,.79); line(.57,.79,.74,.66); line(.74,.66,.80,.52)
    elseif name=="download" then
        line(.5,.14,.5,.61); line(.5,.61,.30,.42); line(.5,.61,.70,.42)
        line(.19,.67,.19,.83); line(.19,.83,.81,.83); line(.81,.83,.81,.67)
    elseif name=="upload" then
        line(.5,.67,.5,.20); line(.5,.20,.30,.39); line(.5,.20,.70,.39)
        line(.19,.59,.19,.81); line(.19,.81,.81,.81); line(.81,.81,.81,.59)
    elseif name=="play" then line(.30,.17,.30,.83); line(.30,.17,.78,.50); line(.78,.50,.30,.83)
    elseif name=="pause" then line(.35,.20,.35,.80); line(.65,.20,.65,.80)
    elseif name=="stop" then roundedRect(.23,.23,.54,.54,.12)
    elseif name=="external-link" then
        line(.48,.20,.80,.20); line(.80,.20,.80,.52); line(.80,.20,.48,.52)
        line(.66,.48,.66,.80); line(.66,.80,.20,.80); line(.20,.80,.20,.34); line(.20,.34,.52,.34)
    elseif name=="target" then
        outline(.10,.10,.80,.80,true); outline(.28,.28,.44,.44,true); fill(.46,.46,.08,.08,true)
    elseif name=="sparkles" then
        line(.48,.12,.48,.55); line(.27,.33,.69,.33); line(.34,.19,.62,.47); line(.62,.19,.34,.47)
        line(.79,.60,.79,.86); line(.66,.73,.92,.73)
    elseif name=="shield" then
        line(.50,.12,.82,.24); line(.82,.24,.78,.62); line(.78,.62,.50,.86); line(.50,.86,.22,.62)
        line(.22,.62,.18,.24); line(.18,.24,.50,.12); line(.35,.48,.46,.59); line(.46,.59,.67,.37)
    elseif name=="settings" then
        -- Adapted from Lucide Settings (ISC), assets/lucide/settings.svg.
        local pixels={{10,1,4,1},{9,2,6,1},{9,3,2,1},{13,3,2,1},{8,4,3,1},{13,4,3,1},{3,5,7,1},{14,5,7,1},{3,6,6,1},{14,6,7,1},{2,7,2,1},{20,7,2,1},{2,8,2,1},{10,8,4,1},{20,8,2,1},{2,9,3,1},{9,9,6,1},{19,9,3,1},{3,10,3,1},{8,10,3,1},{13,10,3,1},{18,10,3,1},{4,11,2,1},{8,11,2,1},{14,11,2,1},{18,11,2,1},{4,12,2,1},{8,12,2,1},{14,12,2,1},{18,12,2,1},{3,13,3,1},{8,13,3,1},{13,13,3,1},{18,13,3,1},{2,14,3,1},{9,14,6,1},{19,14,3,1},{2,15,2,1},{10,15,4,1},{20,15,2,1},{2,16,2,1},{20,16,2,1},{3,17,7,1},{14,17,7,1},{3,18,7,1},{14,18,6,1},{8,19,3,1},{13,19,3,1},{9,20,2,1},{13,20,2,1},{9,21,6,1},{10,22,3,1}}
        for _,r in ipairs(pixels) do
            local part=make("Frame",icon,{Position=rect(r[1]/24,0,r[2]/24,0),
                Size=rect(r[3]/24,0,r[4]/24,0),BackgroundColor3=color,BorderSizePixel=0})
            part:SetAttribute("NineUIIconFill",true)
        end
    elseif name=="search" then
        outline(.16,.16,.52,.52,true); line(.62,.62,.86,.86)
    elseif name=="star" then
        local points={{.5,.1},{.61,.38},{.91,.39},{.68,.58},{.76,.88},{.5,.71},{.24,.88},{.32,.58},{.09,.39},{.39,.38},{.5,.1}}
        for i=1,#points-1 do line(points[i][1],points[i][2],points[i+1][1],points[i+1][2]) end
    elseif name=="info" then
        outline(.1,.1,.8,.8,true); fill(.46,.25,.08,.08,true); line(.5,.45,.5,.72)
    elseif name=="config" then
        local label=make("TextLabel",icon,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,
            Text="C",TextColor3=color,Font=Enum.Font.GothamBold,TextSize=size})
        label:SetAttribute("NineUIIconText",true)
    elseif name=="folder" then
        line(.12,.3,.38,.3); line(.38,.3,.46,.4); line(.46,.4,.88,.4)
        line(.88,.4,.82,.82); line(.82,.82,.12,.82); line(.12,.82,.12,.3)
    elseif name=="sliders" then
        line(.18,.25,.82,.25); line(.18,.5,.82,.5); line(.18,.75,.82,.75)
        fill(.35,.17,.1,.16,true); fill(.62,.42,.1,.16,true); fill(.42,.67,.1,.16,true)
    elseif name=="chart" then
        line(.15,.14,.15,.85); line(.15,.85,.88,.85)
        fill(.26,.55,.12,.23); fill(.45,.39,.12,.39); fill(.64,.20,.12,.58)
    elseif name=="eye" then
        line(.08,.5,.25,.30); line(.25,.30,.5,.22); line(.5,.22,.75,.30)
        line(.75,.30,.92,.5); line(.92,.5,.75,.70); line(.75,.70,.5,.78)
        line(.5,.78,.25,.70); line(.25,.70,.08,.5); outline(.39,.39,.22,.22,true)
    elseif brandRects[name] then
        for _,r in ipairs(brandRects[name]) do
            local part=make("Frame",icon,{Position=rect(r[1]/32,0,r[2]/32,0),
                Size=rect(r[3]/32,0,r[4]/32,0),BackgroundColor3=color,BorderSizePixel=0})
            part:SetAttribute("NineUIIconFill",true)
        end
    else
        line(.2,.2,.8,.8); line(.8,.2,.2,.8)
    end
    return icon
end
function UI.SetIconColor(icon,color)
    assert(typeof(icon)=="Instance" and typeof(color)=="Color3","Expected icon and color")
    if icon:GetAttribute("NineUIAssetId") then icon.ImageColor3=color end
    for _,part in ipairs(icon:GetDescendants()) do
        if part:GetAttribute("NineUIIconText") then part.TextColor3=color end
        if part:GetAttribute("NineUIAssetId") then part.ImageColor3=color end
        if part:GetAttribute("NineUIIconFill") then part.BackgroundColor3=color end
        if part:GetAttribute("NineUIIconStroke") then part.Color=color end
    end
end
-- User supplied Roblox image IDs are rendered locally by ImageLabel. This API
-- never downloads executable code or makes an HTTP request from the script.
function UI.CreateAssetIcon(parent,assetId,color,size)
    assert(typeof(parent)=="Instance","Expected icon parent")
    assert(color==nil or typeof(color)=="Color3","Expected icon color")
    local raw=tostring(assetId or "")
    local numeric=raw:match("^(%d+)$")
    local source=numeric and ("rbxassetid://"..numeric) or raw
    assert(source:match("^rbxassetid://%d+$"),"Expected a Roblox asset ID")
    local icon=make("ImageLabel",parent,{Name="NineUIAssetIcon",Size=px(math.clamp(tonumber(size) or 18,10,96),math.clamp(tonumber(size) or 18,10,96)),BackgroundTransparency=1,BorderSizePixel=0,Image=source,ImageColor3=color or ink,ScaleType=Enum.ScaleType.Fit})
    icon:SetAttribute("NineUIAssetId",numeric or source:match("rbxassetid://(%d+)"))
    return icon
end

local themes={
    Crimson={"150E11","26171B","40242C","FF526B"},
    Midnight={"0B0B14","171727","29293B","886BFF"},
    Sakura={"181216","291F26","42313C","FFB6D5"},
    Toxic={"10140D","1C2717","324326","ADFF57"},
    Gold={"16140E","272417","403821","F5C45A"},
    OLED={"000000","0D0D0D","212121","FFFFFF"},
    Ocean={"08131D","112437","20394D","36BFFF"},
    Snow={"F4F5F8","FFFFFF","DFE3EB","5865F2"},
    Espresso={"191410","2C221B","433429","D5AA82"},
    Amethyst={"130F1C","251934","3E2956","CB91FF"},
    Iris={"111217","1C1E25","2A2D37","B5A3FF"},
    Carbon={"151719","1D1F21","292B2D","DEDEDE"},
    Graphite={"101318","1B2028","29313B","9CC4E8"},
    Lagoon={"071718","11292A","203F40","68E5CC"},
    Ember={"1A1213","291E20","403034","FFAC84"},
    Arctic={"0C1523","14253A","243B57","8FCBFF"},
    ContrastDark={"000000","111111","262626","FFFF00"},
    ContrastLight={"FFFFFF","F5F5F5","DEDEDE","003B99"}
}
local function luminance(v)
    local function linear(n) return n<=.04045 and n/12.92 or ((n+.055)/1.055)^2.4 end
    return .2126*linear(v.R)+.7152*linear(v.G)+.0722*linear(v.B)
end
function UI.ContrastRatio(a,b)
    local x,y=luminance(a),luminance(b)
    return (math.max(x,y)+.05)/(math.min(x,y)+.05)
end
local darkInk=rgb(15,16,20)
local darkLum,lightLum=luminance(darkInk),luminance(ink)
local function foreground(v)
    local l=luminance(v)+.05
    local dark=(l/(darkLum+.05))
    local light=(lightLum+.05)/l
    return dark>light and darkInk or ink
end
UI.Themes={"Iris","Lagoon","Ember","Arctic","Carbon","Crimson","Midnight","Sakura","Toxic","Gold","OLED","Ocean","Snow","Espresso","Amethyst","Graphite","ContrastDark","ContrastLight"}
local instances={}
function UI.CreateWindow(opts)
    opts=opts or {}
    local initialTheme=opts.Theme or "Carbon"
    assert(themes[initialTheme],"Unknown theme")
    local id=opts.ID
    local parent=opts.Parent
    if not parent then
        local player=assert(Players.LocalPlayer,"NineUI requires a local player or opts.Parent")
        parent=player:WaitForChild("PlayerGui")
    end
    local guiName=id and ("NineUI_"..id) or "NineUI"
    if id and instances[id] then instances[id]:Destroy() end
    if opts.AutoCleanup==true or (id and opts.AutoCleanup~=false) then
        for _,previous in ipairs(parent:GetChildren()) do
            if previous.Name==guiName and previous:IsA("ScreenGui") then previous:Destroy() end
        end
    end
    local menuKey=opts.Key or Enum.KeyCode.K
    local lang=opts.Language or "ru"
    local words=table.clone(opts.Translations or {})
    local function tr(k)
        return lang=="ru" and words[k] or k
    end
    local fonts,scale,history,profiles={},1,{},{}
    local face=Enum.Font.GothamMedium
    local theme="Iris"
    local palette={base,panel,field}
    local surfaceOpacity={1,1,1}
    local textOverride
    local customTextSize
    local function surfaceTextColor(index)
        return textOverride or foreground(palette[index])
    end
    local border,updateChrome,patternLayer,rebuildPattern
    local surfaces={}
    local componentBorders=setmetatable({},{__mode="k"})
    local function remember(obj,color)
        for i,col in ipairs({base,panel,field}) do
            if color==col or color==palette[i] then
                surfaces[obj]=i
                obj.BackgroundColor3=palette[i]
                obj.BackgroundTransparency=1-surfaceOpacity[i]
                local stroke=make("UIStroke",obj,{Color=border.Color,Thickness=border.Thickness,
                    Transparency=.68,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
                componentBorders[stroke]=true
                break
            end
        end
        return obj
    end
    local createBlock,createCaption=block,caption
    local block=function(kind,parent,size,pos,color,r)
        return remember(createBlock(kind,parent,size,pos,color,r),color)
    end
    local keyActions=setmetatable({},{__mode="k"})
    local caption=function(parent,title,size,pos,color,fn)
        local obj=remember(createCaption(parent,title,size,pos,color,fn),color)
        if fn then
            keyActions[obj]=fn
        end
        fonts[obj]=true
        obj.Font=face
        if customTextSize then obj.TextSize=customTextSize end
        obj.TextColor3=surfaceTextColor(surfaces[obj] or 2)
        return obj
    end
    local shortcuts,capture={},nil
    local heldShortcuts={}
    local motion=opts.Animations~=false
    local compact=opts.Compact~=false
    local capacity=math.clamp(math.floor(opts.Columns or 3),1,3)
    local gui=make("ScreenGui",parent,
        {Name=guiName,ResetOnSpawn=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
    local root=block("Frame",gui,UDim2.fromScale(1,1))
    gui.DisplayOrder=20
    local win=createBlock("Frame",root,px(640,420),nil,base,12)
    border=make("UIStroke",win,{Color=opts.BorderColor or rgb(90,96,102),Thickness=opts.BorderWidth or 1})
    surfaces[win]=1
    win.Visible=opts.DeferOpen~=true
    local api={Gui=gui,Version=UI.Version}
    if id then instances[id]=api end
    local zoom=make("UIScale",win,{Scale=1})
    local tip=caption(root,"",px(282,48),nil,field)
    tip.Visible=false
    tip.TextWrapped=true
    tip.ZIndex=20
    tip.TextXAlignment=Enum.TextXAlignment.Center
    local mark=caption(root,"NineUI   /   "..UI.Version,px(248,28),rect(1,-258,1,-36),panel)
    mark.TextXAlignment=Enum.TextXAlignment.Center
    mark.Visible=false
    mark.ZIndex=6
    local pages,sections,controls,connections={},{},{},{}
    local active,drag,pointer,dead,finishPointer
    local state={undo={},redo={},hooks={},logs={},errors={},changes={},recent={},saved={},started=os.clock(),style="Modern",performance="Balanced",geometry={},customThemes={},themeTransitions=opts.ThemeTransitions==true}
    state.speed=math.clamp(opts.AnimationSpeed or 1,.5,2)
    local activeAnimations={}
    local notificationIconStates
    local function animate(obj,duration,props)
        if motion then
            local tween=Tween:Create(obj,TweenInfo.new(duration/state.speed,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),props)
            activeAnimations[tween]={object=obj,properties=props}
            tween.Completed:Once(function() activeAnimations[tween]=nil end)
            tween:Play()
        else
            for k,v in pairs(props) do obj[k]=v end
        end
    end
    function api:SetAnimationSpeed(v) state.speed=math.clamp(v,.5,2) end
    function api:SetBorder(color,width)
        border.Color=color
        if width then
            border.Thickness=math.clamp(width,0,5)
            state.geometry.border=nil
        end
        for stroke in pairs(componentBorders) do
            if stroke.Parent then stroke.Color=border.Color; stroke.Thickness=border.Thickness
            else componentBorders[stroke]=nil end
        end
        if updateChrome then updateChrome() end
        if rebuildPattern then rebuildPattern() end
    end
    local function bounded(t,v)
        table.insert(t,v)
        if #t>80 then table.remove(t,1) end
    end
    local function safe(fn,...)
        local ok,err=pcall(fn,...)
        if not ok then bounded(state.errors,tostring(err)) warn(err) end
    end
    local function closeFloat()
        local last=state.close
        if state.activeToolbar then
            local entry=state.activeToolbar
            state.activeToolbar=nil
            entry.Button.BackgroundColor3=palette[2]
            UI.SetIconColor(entry.Icon,surfaceTextColor(2))
        end
        local layer=state.popupLayer
        if layer and GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(layer) then
            GuiService.SelectedObject=nil
        end
        state.close,state.modal,state.nav,state.popupLayer,state.closeOnly=nil,nil,nil,nil,nil
        if last then last() end
        tip.Visible=false
    end
    local accent=opts.Accent or rgb(181,163,255)
    local w,h=opts.Width or 1280,opts.Height or 720
    local x,y
    local collapsed,stars=false,false
    local mini,miniClose
    patternLayer=createBlock("Frame",win,rect(1,0,1,-166),px(0,100))
    patternLayer.Name="BackgroundPattern"
    patternLayer.ClipsDescendants=true
    local patternName="None"
    local patternLines={}
    local backgroundAsset,backgroundOpacity="",.08
    local backgroundImage=createBlock("ImageLabel",patternLayer,UDim2.fromScale(1,1))
    backgroundImage.BackgroundTransparency=1
    backgroundImage.ScaleType=Enum.ScaleType.Crop
    backgroundImage.Visible=false
    function api:SetBackgroundImage(asset,opacity)
        assert(type(asset)=="string","Expected a Roblox asset ID")
        local id=asset:match("^rbxassetid://(%d+)$") or asset:match("^(%d+)$")
        assert(asset=="" or id,"Invalid Roblox asset ID")
        assert(opacity==nil or (type(opacity)=="number" and opacity>=0 and opacity<=1),"Invalid image opacity")
        backgroundAsset=id and ("rbxassetid://"..id) or ""
        backgroundOpacity=opacity or backgroundOpacity
        backgroundImage.Image=backgroundAsset
        backgroundImage.ImageTransparency=1-backgroundOpacity
        backgroundImage.Visible=backgroundAsset~=""
        patternLayer.Visible=(patternName~="None" or backgroundAsset~="") and not collapsed
    end
    rebuildPattern=function()
        for _,obj in ipairs(patternLines) do obj:Destroy() end
        table.clear(patternLines)
        patternLayer.Visible=(patternName~="None" or backgroundAsset~="") and not collapsed
        if patternName=="None" then return end
        local size=patternLayer.AbsoluteSize
        local width=math.max(1,size.X/math.max(.01,scale))
        local height=math.max(1,size.Y/math.max(.01,scale))
        if width<2 or height<2 then return end
        local function line(w,h,x,y,rotation)
            local obj=createBlock("Frame",patternLayer,px(w,h),px(x,y),Color3.new(1,1,1))
            obj.AnchorPoint=Vector2.new(.5,.5)
            obj.Rotation=rotation or 0
            obj.BackgroundTransparency=.72
            local slate=patternName=="Grid" or patternName=="Vertical"
            local c1=border.Color:Lerp(slate and rgb(85,115,130) or rgb(105,110,125),.65)
            local c2=border.Color:Lerp(slate and rgb(105,125,140) or rgb(120,113,138),.70)
            make("UIGradient",obj,{Rotation=h>w and 90 or 0,Color=ColorSequence.new({
                ColorSequenceKeypoint.new(0,c1),ColorSequenceKeypoint.new(.52,c2),ColorSequenceKeypoint.new(1,c1)
            })})
            table.insert(patternLines,obj)
        end
        if patternName=="Grid" or patternName=="Vertical" or patternName=="Horizontal" then
            if patternName~="Horizontal" then
                for x=0,width,32 do line(1,height,x,height/2) end
            end
            if patternName~="Vertical" then
                for y=0,height,32 do line(width,1,width/2,y) end
            end
        elseif patternName=="Diagonal" then
            -- Clip each y = intercept - x segment to the actual rectangle.
            for intercept=0,width+height,32 do
                local x1=math.max(0,intercept-height)
                local x2=math.min(width,intercept)
                local length=(x2-x1)*math.sqrt(2)
                if length>0 then
                    local mid=(x1+x2)/2
                    line(length+2,1,mid,intercept-mid,-45)
                end
            end
        end
    end
    function api:SetBackgroundPattern(name)
        assert(name=="None" or name=="Grid" or name=="Diagonal" or name=="Vertical" or name=="Horizontal","Unknown background pattern")
        patternName=name
        rebuildPattern()
    end
    patternLayer:GetPropertyChangedSignal("AbsoluteSize"):Connect(rebuildPattern)
    -- Window chrome sits behind the controls and shares the active palette.
    local header=createBlock("Frame",win,rect(1,0,0,88),nil,nil,12)
    local headerFill=createBlock("Frame",header,rect(1,0,0,44),px(0,44))
    local headerRule=createBlock("Frame",header,rect(1,-2,0,1),rect(0,1,1,-1))
    local footer=createBlock("Frame",win,rect(1,0,0,52),rect(0,0,1,-52),nil,12)
    local footerFill=createBlock("Frame",footer,rect(1,0,0,26),px(0,0))
    local footerRule=createBlock("Frame",footer,rect(1,-2,0,1),px(1,0))
    local dividers={}
    updateChrome=function()
        local a,b=palette[2],palette[3]
        local shade=Color3.new(a.R*.3+b.R*.7,a.G*.3+b.G*.7,a.B*.3+b.B*.7)
        for _,obj in ipairs({header,headerFill,footer,footerFill}) do
            obj.BackgroundColor3=shade
            obj.BackgroundTransparency=win.BackgroundTransparency
        end
        for _,obj in ipairs({headerRule,footerRule}) do
            obj.BackgroundColor3=border.Color
            obj.BackgroundTransparency=.72
        end
        for _,obj in ipairs(dividers) do
            obj.BackgroundColor3=border.Color
            obj.BackgroundTransparency=.88
        end
    end
    updateChrome()
    local bar=caption(win,opts.Title or "NineUI",rect(1,-196,0,44),px(16,0),nil,function() end)
    bar.TextXAlignment=Enum.TextXAlignment.Left
    bar.TextSize=23
    bar.Font=Enum.Font.GothamBold
    bar.Active=not opts.FixedWindow
    local neonLabels={}
    local function neonMotion(enabled)
        for label,entry in pairs(neonLabels) do
            if entry.Tween then entry.Tween:Cancel(); entry.Tween=nil end
            if label.Parent then
                entry.Gradient.Enabled=enabled
                label.TextColor3=Color3.new(1,1,1)
                label.TextStrokeTransparency=enabled and (entry.Subtle and .92 or .78) or 1
                if enabled then
                    entry.Gradient.Offset=Vector2.new(-1,0)
                    entry.Tween=Tween:Create(entry.Gradient,TweenInfo.new(2.8,Enum.EasingStyle.Linear,Enum.EasingDirection.InOut,-1,false),{Offset=Vector2.new(1,0)})
                    entry.Tween:Play()
                end
            end
        end
    end
    function api:StyleNeonText(label,subtle)
        assert(label:IsA("TextLabel") or label:IsA("TextButton"),"Expected text control")
        if neonLabels[label] then return label end
        label.TextStrokeColor3=rgb(125,201,255)
        label.TextStrokeTransparency=.78
        local gradient=make("UIGradient",label,{Color=ColorSequence.new({
            ColorSequenceKeypoint.new(0,Color3.fromRGB(235,240,249)),
            ColorSequenceKeypoint.new(.32,Color3.fromRGB(219,232,248)),
            ColorSequenceKeypoint.new(.48,Color3.fromRGB(130,232,255)),
            ColorSequenceKeypoint.new(.56,Color3.fromRGB(255,255,255)),
            ColorSequenceKeypoint.new(.67,Color3.fromRGB(193,175,255)),
            ColorSequenceKeypoint.new(1,Color3.fromRGB(235,240,249))})})
        neonLabels[label]={Gradient=gradient,Subtle=subtle==true}
        label.Destroying:Once(function()
            local entry=neonLabels[label]
            if entry and entry.Tween then entry.Tween:Cancel() end
            neonLabels[label]=nil
        end)
        neonMotion(motion)
        return label
    end
    if opts.TitleNeon~=false then api:StyleNeonText(bar) end
    local titleDragged=false
    local titleHoverTween
    local function titleHover(hovered)
        local titleScale=state.homeTitleScale
        if not titleScale then return end
        if titleHoverTween then titleHoverTween:Cancel(); titleHoverTween=nil end
        local target=hovered and 1.07 or 1
        if motion then
            titleHoverTween=Tween:Create(titleScale,TweenInfo.new(.22/state.speed,Enum.EasingStyle.Sine,Enum.EasingDirection.Out),{Scale=target})
            titleHoverTween:Play()
        else
            titleScale.Scale=1
        end
    end
    bar.InputBegan:Connect(function() titleDragged=false end)
    bar.Activated:Connect(function()
        if state.homeOptions and not titleDragged then api:ShowHome() end
    end)
    bar.MouseEnter:Connect(function()
        if state.homeOptions then titleHover(true) end
    end)
    bar.MouseLeave:Connect(function()
        if state.homeOptions then titleHover(false) end
    end)
    local body=block("Frame",win,rect(1,-24,1,-54),px(12,44))
    body.ZIndex=2
    local sidePane=block("Frame",win,px(0,0),px(12,100),panel,10)
    sidePane.Visible=false
    local sidePaneWidth,paneWidth=0,0
    local tabPreviewHost=block("Frame",win,px(0,0),px(0,0),panel,10)
    tabPreviewHost.Visible=false
    local previewWidth=0
    local hideTabs=opts.HideTabs==true
    local hideToolbar=opts.HideToolbarControls==true
    local tabPosition=opts.TabPosition or "Top"
    assert(tabPosition=="Top" or tabPosition=="Left","Invalid tab position")
    local tabs=scroll(body,rect(0.58,-6,0,36),px(0,0),true)
    local tabStack=stack(tabs,true,8)
    make("UIPadding",tabs,{PaddingLeft=UDim.new(0,4),PaddingRight=UDim.new(0,4),
        PaddingTop=UDim.new(0,4),PaddingBottom=UDim.new(0,4)})
    tabs.ScrollBarThickness=4
    tabs.ScrollBarImageColor3=muted
    tabs.VerticalScrollBarInset=Enum.ScrollBarInset.None
    tabs.HorizontalScrollBarInset=Enum.ScrollBarInset.None
    tabs.ClipsDescendants=true
    tabs.AutomaticCanvasSize=Enum.AutomaticSize.None
    local function syncTabCanvas()
        local extent=tabStack.AbsoluteContentSize/scale
        if tabPosition=="Left" then
            tabs.CanvasSize=px(0,math.ceil(extent.Y+8))
        else
            tabs.CanvasSize=px(math.ceil(extent.X+8),0)
        end
    end
    tabStack:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(syncTabCanvas)
    tabs:GetPropertyChangedSignal("AbsoluteSize"):Connect(syncTabCanvas)
    tabs.InputChanged:Connect(function(e)
        if tabPosition=="Top" and e.UserInputType==Enum.UserInputType.MouseWheel then
            local limit=math.max(0,tabs.AbsoluteCanvasSize.X-tabs.AbsoluteWindowSize.X)
            tabs.CanvasPosition=Vector2.new(math.clamp(tabs.CanvasPosition.X-e.Position.Z*48,0,limit),0)
        end
    end)
    tabs.Visible=not hideTabs
    local toolbar=block("Frame",body,rect(1,0,0,52),rect(0,0,1,-42))
    local toolbarButtons={}
    local leftToolbarCount,plainRightCount=0,0
    toolbar.Name="BottomToolbar"
    toolbar.ZIndex=15
    local search=block("TextBox",toolbar,px(0,31),px(90,10.5),panel,8)
    search.PlaceholderText="Search all tabs"
    search.ClearTextOnFocus=false
    search.Text=""
    search.TextColor3=ink
    search.TextSize=13
    search.Font=Enum.Font.Gotham
    search.Visible=false
    local searchOpen=false
    local searchTween
    local layout
    search.ClipsDescendants=true
    local function setSearchOpen(open)
        if hideToolbar then return end
        if open and state.homeVisible then api:HideHome() end
        if searchTween then searchTween:Cancel(); searchTween=nil end
        searchOpen=open
        if state.searchButton and state.searchIcon then
            state.searchButton.BackgroundColor3=open and Color3.new(1,1,1) or palette[2]
            UI.SetIconColor(state.searchIcon,open and rgb(20,22,25) or surfaceTextColor(2))
        end
        if not open then search.Text=""; search:ReleaseFocus() end
        search.Visible=true
        local width=math.min(230,math.floor(win.AbsoluteSize.X/scale*.36),math.max(0,toolbar.AbsoluteSize.X/scale-100-#toolbarButtons*42))
        local target=px(open and width or 0,31)
        if motion then
            local tween=Tween:Create(search,TweenInfo.new(.2/state.speed,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{Size=target})
            searchTween=tween
            tween.Completed:Once(function(playback)
                if searchTween~=tween then return end
                searchTween=nil
                if playback==Enum.PlaybackState.Completed and not searchOpen then search.Visible=false end
            end)
            tween:Play()
        else
            search.Size=target
            search.Visible=open
        end
        if open then search:CaptureFocus() end
    end
    local searchButton=caption(toolbar,"",px(34,31),px(46,10.5),panel,function()
        setSearchOpen(not searchOpen)
    end)
    searchButton.ZIndex=20
    search.ZIndex=20
    local searchIcon=UI.CreateIcon(searchButton,"search",surfaceTextColor(2),20)
    searchIcon.AnchorPoint=Vector2.new(.5,.5)
    searchIcon.Position=UDim2.fromScale(.5,.5)
    state.searchButton,state.searchIcon=searchButton,searchIcon
    searchButton.Visible=not hideToolbar
    local content=scroll(body,rect(1,0,1,-92),px(0,46))
    content.AutomaticCanvasSize=Enum.AutomaticSize.None
    content.ScrollBarThickness=0
    local scrollRail=block("Frame",body,rect(0,8,1,-92),rect(1,-8,0,46))
    local scrollHandle=block("Frame",scrollRail,px(12,30),px(-2,0))
    local scrollThumb=block("Frame",scrollHandle,rect(0,5,1,0),rect(.5,0,0,0),muted,4)
    scrollThumb.AnchorPoint=Vector2.new(.5,0)
    local function updateScrollbar()
        local view=math.max(1,content.AbsoluteSize.Y/scale)
        local total=math.max(view,content.CanvasSize.Y.Offset)
        local range=total-view
        scrollRail.Visible=range>1 and not state.homeVisible
        local thumb=math.clamp(view*view/total,math.min(24,view),view)
        local fraction=range>0 and math.clamp(content.CanvasPosition.Y/range,0,1) or 0
        scrollHandle.Size=px(12,thumb)
        scrollHandle.Position=px(-2,(view-thumb)*fraction)
    end
    content:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
        local position=content.CanvasPosition
        if position.X~=0 then content.CanvasPosition=Vector2.new(0,position.Y) end
        updateScrollbar()
    end)
    content:GetPropertyChangedSignal("CanvasSize"):Connect(updateScrollbar)
    content:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateScrollbar)
    local cols={}
    local count=1
    local layoutQueued=false
    local updateVirtualCards
    local function layoutSections()
        if dead or content.AbsoluteSize.X<1 then return end
        local width=math.max(1,content.AbsoluteSize.X/scale-24)
        local gap=math.max(12,state.geometry.gap or 10)
        local columnWidth=math.max(1,(width-gap*(count-1))/count)
        local heights={0,0,0}
        local ordered={}
        for index,section in ipairs(sections) do
            if section.Frame.Visible and not section.InPreview and not section.ParentSection and not section.Floating then
                table.insert(ordered,{section=section,index=index})
            end
        end
        table.sort(ordered,function(a,b)
            local aPinned,bPinned=a.section.Pinned==true,b.section.Pinned==true
            if aPinned~=bPinned then return aPinned end
            if a.section.Frame.LayoutOrder~=b.section.Frame.LayoutOrder then
                return a.section.Frame.LayoutOrder<b.section.Frame.LayoutOrder
            end
            return a.index<b.index
        end)
        local ordinal=0
        local pinnedBand=true
        for index=1,#ordered do
            local entry=ordered[index]
            local section=entry.section
            if pinnedBand and not section.Pinned then
                local bottom=0
                for i=1,count do bottom=math.max(bottom,heights[i]) end
                for i=1,count do heights[i]=bottom end
                pinnedBand=false
                ordinal=0
            end
            -- Fill an empty column before placing a wide card, when order is automatic.
            if count>1 and (section.FullWidth or (section.Span or 1)>1) and not section.Column then
                local occupied,emptyColumn=false,false
                for i=1,count do
                    if heights[i]>0 then occupied=true else emptyColumn=true end
                end
                if occupied and emptyColumn then
                    for j=index+1,#ordered do
                        local candidate=ordered[j].section
                        if (candidate.Pinned==true)~=(section.Pinned==true) then break end
                        if not candidate.Column and not candidate.FullWidth and (candidate.Span or 1)==1 then
                            entry=table.remove(ordered,j)
                            table.insert(ordered,index,entry)
                            section=entry.section
                            break
                        end
                    end
                end
            end
            local span=section.FullWidth and count or math.min(count,section.Span or 1)
            local column
            ordinal=ordinal+1
            if section.Column then
                column=math.clamp(section.Column,1,count-span+1)
            else
                local best=math.huge
                for candidate=1,count-span+1 do
                    local level=0
                    for i=candidate,candidate+span-1 do level=math.max(level,heights[i]) end
                    if level<best then best=level; column=candidate end
                end
            end
            local top=0
            for i=column,column+span-1 do top=math.max(top,heights[i]) end
            local baseWidth=columnWidth*span+gap*(span-1)
            local cardWidth=math.max(1,math.floor(math.min(baseWidth*(section.WidthFactor or 1),baseWidth)+.5))
            local card=section.Frame
            local oldWidth=card.Size.X.Offset
            local minHeight=section.MinHeight or 0
            section.BaseWidth=baseWidth
            if oldWidth~=cardWidth or card.Size.Y.Offset~=minHeight or card.Size.X.Scale~=0 or card.Size.Y.Scale~=0 then
                section.LayoutWriting=true
                section.LayoutWidth,section.LayoutHeight=cardWidth,minHeight
                card.Size=UDim2.fromOffset(cardWidth,minHeight)
                section.LayoutWriting=false
            end
            card.Position=UDim2.fromOffset(12+(column-1)*(columnWidth+gap),top+14)
            section.LayoutColumn=column
            local cardHeight=math.max(minHeight,section.ParkedHeight or card.AbsoluteSize.Y/scale)
            if section.ResizeGrip then
                if section.SyncResizeGrip then section.SyncResizeGrip() end
                section.ResizeGrip.Visible=not state.lock and not section.Moving
            end
            for i=column,column+span-1 do heights[i]=top+cardHeight+gap end
        end
        local height=0
        for i=1,count do height=math.max(height,heights[i]) end
        content.CanvasSize=px(0,height+8)
        updateScrollbar()
        for i,col in ipairs(cols) do
            col.Visible=i<=count
            col.Size=px(columnWidth,math.max(height,content.AbsoluteSize.Y/scale))
            col.Position=px(12+(i-1)*(columnWidth+gap),0)
        end
        for i,line in ipairs(dividers) do
            line.Visible=i<count
            line.Position=px(12+i*columnWidth+(i-.5)*gap,0)
            line.Size=px(1,math.max(height,content.AbsoluteSize.Y/scale))
        end
        if updateVirtualCards then updateVirtualCards() end
    end
    local parking=block("Frame",body,content.Size,content.Position)
    parking.Visible=false
    local virtualQueued=false
    updateVirtualCards=function()
        if not state.virtualCards and not state.virtualParked then return end
        if virtualQueued or dead then return end
        virtualQueued=true
        task.defer(function()
            virtualQueued=false
            if dead then return end
            local enabled=state.virtualCards==true
            local view=content.AbsoluteSize.Y/scale
            local top=content.CanvasPosition.Y
            local margin=state.virtualOverscan or 180
            local focused=enabled and Input:GetFocusedTextBox() or nil
            local parked=false
            parking.Size=content.Size
            for _,section in ipairs(sections or {}) do
                if not section.ParentSection and not section.Floating then
                    local frame=section.Frame
                    local y=frame.Position.Y.Offset
                    local height=section.ParkedHeight or frame.AbsoluteSize.Y/scale
                    local editing=focused and focused:IsDescendantOf(frame)
                    local outside=enabled and view>1 and height>0 and frame.Visible and not editing and not section.Moving
                        and (y+height<top-margin or y>top+view+margin)
                    if outside and frame.Parent==content then
                        section.ParkedHeight=height
                        frame.Parent=parking
                        parked=true
                    elseif outside and frame.Parent==parking then
                        parked=true
                    elseif not outside and frame.Parent==parking then
                        frame.Parent=content
                        section.ParkedHeight=nil
                    end
                end
            end
            state.virtualParked=parked
        end)
    end
    content:GetPropertyChangedSignal("CanvasPosition"):Connect(updateVirtualCards)
    function api:SetCardVirtualization(enabled,overscan)
        state.virtualCards=enabled==true
        state.virtualOverscan=math.max(0,tonumber(overscan) or 180)
        updateVirtualCards()
    end
    local function requestSectionLayout()
        if (state.batchDepth or 0)>0 then state.batchDirty=true; return end
        if layoutQueued or dead then return end
        layoutQueued=true
        task.defer(function()
            layoutQueued=false
            if not dead then layoutSections() end
        end)
    end
    for i=1,3 do cols[i]=block("Frame",content,px(0,0)) end
    for i=1,2 do
        local line=block("Frame",content,px(1,0))
        line.BackgroundColor3=border.Color
        line.BackgroundTransparency=.88
        dividers[i]=line
    end
    content:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
        if state.virtualParked then
            for _,section in ipairs(sections) do
                if section.ParkedHeight then
                    section.Frame.Parent=content
                    section.ParkedHeight=nil
                end
            end
            state.virtualParked=false
        end
        requestSectionLayout()
    end)
    local empty=caption(body,"No matches",rect(1,0,0,36),px(8,50))
    empty.Visible=false
    local favorite,favoriteIcon
    local function fold(text)
        local result={}
        for _,n in utf8.codes(string.lower(text)) do
            if n>=1040 and n<=1071 then n=n+32 elseif n==1025 then n=1105 end
            result[#result+1]=utf8.char(n)
        end
        return table.concat(result)
    end
    local searchAliases={
        settings={"preferences","options","настройки"}, columns={"колонки","столбцы"},
        color={"colour","цвет"}, notifications={"alerts","уведомления"}, search={"find","поиск"},
    }
    local function closeWord(a,b)
        local x,y={},{}
        for _,n in utf8.codes(a) do x[#x+1]=n end
        for _,n in utf8.codes(b) do y[#y+1]=n end
        if #x<4 or #y<4 or #x>32 or #y>32 or math.abs(#x-#y)>2 then return false end
        local row={}
        for j=0,#y do row[j]=j end
        for i=1,#x do
            local nextRow={[0]=i}
            for j=1,#y do
                nextRow[j]=math.min(nextRow[j-1]+1,row[j]+1,row[j-1]+(x[i]==y[j] and 0 or 1))
            end
            row=nextRow
        end
        return row[#y]<=(math.max(#x,#y)>7 and 2 or 1)
    end
    local function matchesSearch(c,q,swapped)
        if q=="" then return true end
        if state.searchQuery~=q then state.searchQuery=q; state.searchCache={} end
        local cached=state.searchCache[c]
        if cached~=nil then return cached end
        local fields={c.Index,c.LocalIndex,c.RU,c.Hint or "",c.AliasIndex or ""}
        local matched=false
        for _,field in ipairs(fields) do
            if field:find(q,1,true) or field:find(swapped,1,true) then matched=true; break end
        end
        if not matched then
            local wordsToFind={}
            for word in q:gmatch("%S+") do wordsToFind[#wordsToFind+1]=word end
            matched=#wordsToFind>0
            for _,word in ipairs(wordsToFind) do
                local found=false
                for _,field in ipairs(fields) do
                    for candidate in field:gmatch("%S+") do
                        if candidate:find(word,1,true) or closeWord(word,candidate) then found=true; break end
                        for _,alias in ipairs(searchAliases[candidate] or {}) do
                            if fold(alias):find(word,1,true) then found=true; break end
                        end
                        if found then break end
                    end
                    if found then break end
                end
                if not found then matched=false; break end
            end
        end
        state.searchCache[c]=matched
        return matched
    end
    local function translate()
        state.searchQuery=nil
        bar.Text=tr(opts.Title or "NineUI")
        search.PlaceholderText=lang=="ru" and "Поиск   Ctrl+K" or "Search   Ctrl+K"
        for _,p in ipairs(pages) do
            if p.IconLabel then
                p.Button.Text=""
                p.IconLabel.Text=tr(p.Name)
            else
                p.Button.Text=tr(p.Name)
            end
            if tabPosition=="Left" then
                p.Button.Size=rect(1,-6,0,31)
            else
                p.Button.Size=px(math.max(76,(utf8.len(tr(p.Name)) or 10)*9+(p.Icon and 46 or 24)),31)
            end
        end
        for _,c in ipairs(controls) do
            c.LocalIndex=fold(tr(c.Group.Page.Name).." "..tr(c.Group.Name).." "..tr(c.Name))
            if c.Caption then c.Caption.Text=tr(c.Name) end
            if c.Translate then c.Translate() end
        end
    end
    local map={}
    local eng="qwertyuiop[]asdfghjkl;'zxcvbnm,."
    local letterIndex=0
    for _,code in utf8.codes("йцукенгшщзхъфывапролджэячсмитьбю") do
        letterIndex=letterIndex+1
        map[utf8.char(code)]=eng:sub(letterIndex,letterIndex)
        map[eng:sub(letterIndex,letterIndex)]=utf8.char(code)
    end
    function state.swap(q)
        local out={}
        for _,code in utf8.codes(q) do
            local ch=utf8.char(code)
            out[#out+1]=map[ch] or ch
        end
        return table.concat(out)
    end
    local indicator=block("Frame",body,px(0,0),nil,accent,2)
    indicator.ZIndex=8
    indicator.Visible=false
    local indicatorTween
    local function updateTabIndicator(smooth)
        if not state.tabIndicator or not active or state.homeVisible or stars or search.Text~="" or state.filter then
            indicator.Visible=false
            return
        end
        local button=active.Button
        if not button or button.AbsoluteSize.X<1 then indicator.Visible=false; return end
        local pos=(button.AbsolutePosition-body.AbsolutePosition)/scale
        local size=button.AbsoluteSize/scale
        local targetPos,targetSize
        if tabPosition=="Left" then
            targetPos=px(pos.X+size.X-3,pos.Y+3); targetSize=px(3,math.max(1,size.Y-6))
        else
            targetPos=px(pos.X+4,pos.Y+size.Y-3); targetSize=px(math.max(1,size.X-8),3)
        end
        if indicatorTween then indicatorTween:Cancel(); indicatorTween=nil end
        local wasVisible=indicator.Visible
        indicator.Visible=true
        if motion and smooth and wasVisible then
            indicatorTween=Tween:Create(indicator,TweenInfo.new(.18/state.speed,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),
                {Position=targetPos,Size=targetSize})
            indicatorTween:Play()
        else indicator.Position=targetPos; indicator.Size=targetSize end
    end
    function api:SetTabIndicator(enabled)
        state.tabIndicator=enabled==true
        updateTabIndicator(false)
    end
    state.tabIndicator=opts.TabIndicator==true
    tabs:GetPropertyChangedSignal("CanvasPosition"):Connect(function() updateTabIndicator(false) end)
    local function refresh()
        if (state.batchDepth or 0)>0 then state.batchDirty=true; return end
        local q=fold(search.Text)
        local swapped=state.swap(q)
        local global=stars or q~="" or state.filter~=nil
            favorite.BackgroundColor3=stars and Color3.new(1,1,1) or palette[2]
        UI.SetIconColor(favoriteIcon,stars and rgb(20,22,25) or surfaceTextColor(2))
        if state.searchButton then
            state.searchButton.BackgroundColor3=searchOpen and Color3.new(1,1,1) or palette[2]
            UI.SetIconColor(searchIcon,searchOpen and rgb(20,22,25) or surfaceTextColor(2))
        end
        for _,entry in ipairs(toolbarButtons) do
            local selected=state.activeToolbar==entry
            entry.Button.BackgroundColor3=selected and Color3.new(1,1,1) or palette[2]
            UI.SetIconColor(entry.Icon,selected and rgb(20,22,25) or surfaceTextColor(2))
        end
        for _,p in ipairs(pages) do
            local selected=p==active and not global and not state.homeVisible
            p.Button.BackgroundColor3=selected and accent or palette[2]
            p.Button.TextColor3=selected and foreground(accent) or surfaceTextColor(2)
            if p.Icon then
                p.IconLabel.TextColor3=p.Button.TextColor3
                UI.SetIconColor(p.Icon,p.Button.TextColor3)
            end
        end
        updateTabIndicator(true)
        local n,columnCount=0,0
        for _,s in ipairs(sections) do
            local found=false
            for _,c in ipairs(s.Items) do
                local show=(not s.ParentRow or not s.ParentRow.Condition or s.ParentRow.Condition())
                    and (not state.focus or state.focus==s) and (not state.filter or state.filter(c))
                    and (s.Floating or not state.localOnly or s.Page==active) and (not c.Condition or c.Condition())
                    and (s.Floating or global or active==s.Page) and (not stars or s.Favorite)
                    and matchesSearch(c,q,swapped)
                c.Row.Visible=show and (global or not s.Closed)
                if c.Icon then
                    c.IconLabel.TextColor3=surfaceTextColor(3)
                    UI.SetIconColor(c.Icon,surfaceTextColor(3))
                end
                found=found or show
            end
            s.Frame.Visible=found and not s.Moving
            if s.StarButton then
                s.StarButton.BackgroundColor3=s.Favorite and Color3.new(1,1,1) or palette[3]
                s.StarButton.BackgroundTransparency=s.Favorite and 0 or (1-surfaceOpacity[3])
                UI.SetIconColor(s.StarIcon,s.Favorite and rgb(20,22,25) or muted)
            end
            if s.ResizeGrip then s.ResizeGrip.Visible=found and not s.InPreview and not s.Moving and not state.lock and not s.ParentSection and not s.Floating end
            if s.GripButton then s.GripButton.Visible=not s.InPreview and not state.lock and not s.ParentSection and not s.Floating end
            if found then
                n=n+1
                if s.Disclosure then
                    s.Disclosure.Text=s.Closed and not global and ">" or "v"
                    s.Disclosure.TextColor3=accent
                end
                s.Header.Text=(s.ParentSection and "        " or (s.Closed and not global and "    +  " or "    "))..
                    (global and tr(s.Page.Name).." / " or "")..tr(s.Name)
                s.Header.TextColor3=surfaceTextColor(2)
                s.Header.TextSize=state.titleSize or 16
                s.Header.Font=Enum.Font.GothamBold
            end
        end
        -- A matching nested section must keep its ancestors visible during search.
        for i=#sections,1,-1 do
            local child=sections[i]
            if child.ParentSection and child.Frame.Visible then
                child.ParentSection.Frame.Visible=true
                if global or not child.ParentSection.Closed then child.ParentRow.Row.Visible=true end
            end
        end
        requestSectionLayout()
        empty.Visible=n==0
        empty.Text=lang=="ru" and (stars and "Нет избранного" or "Нет совпадений") or (stars and "No favorites found" or "No matches")
    end
    local queued=false
    local function schedule()
        if queued then return end
        queued=true
        task.defer(function()
            queued=false
            if not dead then refresh() end
        end)
    end
    favorite=caption(toolbar,"",px(34,31),px(4,10.5),panel,function()
        if state.homeVisible then api:HideHome() end
        api:BuildAll()
        stars=not stars
        refresh()
    end)
    favoriteIcon=UI.CreateIcon(favorite,"star",surfaceTextColor(2),22)
    favoriteIcon.AnchorPoint=Vector2.new(.5,.5)
    favoriteIcon.Position=UDim2.fromScale(.5,.5)
    favorite.Visible=not hideToolbar
    favorite.ZIndex=20
    search:GetPropertyChangedSignal("Text"):Connect(function() if search.Text~="" then api:BuildAll() end schedule() end)
    layout=function()
        local v=root.AbsoluteSize / scale
        if v.X<1 or v.Y<1 then return end
        local a,b=math.min(w,math.max(1,v.X-12)),math.min(h,math.max(1,v.Y-12))
        paneWidth=sidePaneWidth>0 and math.min(sidePaneWidth,math.floor(a*.38)) or 0
        local inset=paneWidth>0 and paneWidth+12 or 0
        previewWidth=(active and active.Preview and not state.homeVisible and a>=680)
            and math.min(active.PreviewWidth or 180,math.floor(a*.28)) or 0
        local rightInset=previewWidth>0 and previewWidth+16 or 0
        tabPreviewHost.Visible=previewWidth>0 and not collapsed
        local previewTop=44+((hideTabs or tabPosition=="Left") and (hideTabs and 5 or 0) or 59)+14
        tabPreviewHost.Position=rect(1,-12-previewWidth,0,previewTop)
        local availableHeight=math.max(1,b-previewTop-54)
        tabPreviewHost.Size=px(previewWidth,active and active.PreviewFullHeight and availableHeight or math.min(340,availableHeight))
        tabPreviewHost.BackgroundTransparency=active and active.PreviewFullHeight and 1 or 0
        tabPreviewHost.ZIndex=3
        for _,child in ipairs(tabPreviewHost:GetChildren()) do
            if child:IsA("GuiObject") then child.Visible=active and child==active.Preview or false end
        end
        sidePane.Visible=paneWidth>0 and not collapsed
        sidePane.Position=px(12,(hideTabs or tabPosition=="Left") and 52 or 100)
        sidePane.Size=rect(0,paneWidth,1,((hideTabs or tabPosition=="Left") and -110 or -158)+(opts.HideFooter and 42 or 0))
        body.Position=px(12+inset,44)
        body.Size=rect(1,-24-inset-rightInset,1,-54)
        local sw=math.min(230,math.floor(a*.36))
        local sidebarWidth=tabPosition=="Left" and math.min(150,math.floor(a*.3)) or 0
        local left=sidebarWidth>0 and sidebarWidth+10 or 0
        if hideTabs then
            content.Position=px(0,5)
            content.Size=rect(1,previewWidth>0 and -8 or 0,1,-51)
            scrollRail.Position=rect(1,-8,0,5)
            scrollRail.Size=rect(0,8,1,-51)
        elseif tabPosition=="Left" then
            tabs.Position=px(0,0)
            tabs.Size=rect(0,sidebarWidth,1,0)
            content.Position=px(left,0)
            content.Size=rect(1,-left-(previewWidth>0 and 8 or 0),1,-46)
            scrollRail.Position=rect(1,-8,0,0)
            scrollRail.Size=rect(0,8,1,-46)
        else
            tabs.Position=px(0,0)
            tabs.Size=rect(1,0,0,44)
            content.Position=px(0,59)
            content.Size=rect(1,previewWidth>0 and -8 or 0,1,opts.HideFooter and -63 or -105)
            scrollRail.Position=rect(1,-8,0,59)
            scrollRail.Size=rect(0,8,1,opts.HideFooter and -63 or -105)
        end
        local headerHeight=(collapsed or hideTabs or tabPosition=="Left") and 44 or 94
        header.Size=rect(1,0,0,headerHeight)
        headerFill.Position=px(0,headerHeight==94 and 44 or 22)
        headerFill.Size=rect(1,0,0,headerHeight==94 and 50 or 22)
        footer.Visible=not collapsed and not opts.HideFooter
        patternLayer.Visible=(patternName~="None" or backgroundAsset~="") and not collapsed
        toolbar.Position=rect(0,left,1,-42)
        toolbar.Size=rect(1,-left,0,52)
        empty.Position=px(left+8,tabPosition=="Left" and 4 or 50)
        if not searchTween then search.Size=px(searchOpen and math.min(sw,math.max(0,a-left-inset-100-#toolbarButtons*42)) or 0,31) end
        search.Position=px(90+leftToolbarCount*42,10.5)
        if collapsed then b=44 end
        x=math.clamp(x or (v.X-a)/2,0,v.X-a)
        y=math.clamp(y or (v.Y-b)/2,0,math.max(0,v.Y-b))
        win.Position,win.Size=px(x,y),px(a,b)
        local k=math.clamp(math.floor((a-left-inset-rightInset-14)/342),1,capacity)
        local changed=count~=k
        count=k
        layoutSections()
        if changed then schedule() end
    end
    function api:SetTabPosition(position)
        assert(position=="Top" or position=="Left","Invalid tab position")
        tabPosition=position
        local left=position=="Left"
        tabStack.FillDirection=left and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal
        tabs.ScrollingDirection=left and Enum.ScrollingDirection.Y or Enum.ScrollingDirection.X
        tabs.AutomaticCanvasSize=Enum.AutomaticSize.None
        syncTabCanvas()
        tabs.CanvasPosition=Vector2.zero
        translate()
        layout()
    end
    function api:SetSidePane(width)
        assert(type(width)=="number" and width>=0 and width<=800,"Invalid side pane width")
        sidePaneWidth=width
        layout()
        return sidePane
    end
    function api:AddToolbarButton(name,icon,callback,options)
        assert(type(callback)=="function","Expected toolbar callback")
        assert(table.find(UI.Icons,icon),"Unknown toolbar icon")
        options=options or {}
        local index=#toolbarButtons+1
        local size,position,color=px(34,31),rect(1,-24-index*42,0,10.5),panel
        if options.Side=="Left" then
            leftToolbarCount=leftToolbarCount+1
            position=px(4+(leftToolbarCount-1)*42,10.5)
            favorite.Position=px(4+leftToolbarCount*42,10.5)
            searchButton.Position=px(46+leftToolbarCount*42,10.5)
            search.Position=px(90+leftToolbarCount*42,10.5)
        elseif options.Plain then
            plainRightCount=plainRightCount+1
            size=px(24,31); position=rect(1,-30-plainRightCount*28,0,10.5); color=nil
        end
        local entry
        local button=caption(toolbar,"",size,position,color,function()
            safe(callback)
            if state.close and entry then
                state.activeToolbar=entry
                entry.Button.BackgroundColor3=Color3.new(1,1,1)
                UI.SetIconColor(entry.Icon,rgb(20,22,25))
            end
        end)
        button.Name=name
        button.ZIndex=20
        local image=UI.CreateIcon(button,icon,surfaceTextColor(2),options.Plain and 22 or 18)
            image.AnchorPoint=Vector2.new(.5,.5)
            image.Position=UDim2.fromScale(.5,.5)
        entry={Button=button,Icon=image,Kind=icon}
        table.insert(toolbarButtons,entry)
        return button
    end
    function api:AddStandardButtons(options)
        options=options or {}
        local buttons={}
        if options.About~=false then
            buttons.About=caption(win,"About",px(58,30),rect(1,-184,0,7),panel,function()
                if type(options.About)=="function" then options.About()
                else self:ShowAbout(type(options.About)=="table" and options.About or {}) end
            end)
            self:StyleNeonText(buttons.About,true)
        end
        if options.Settings~=false then
            buttons.Settings=caption(win,"",px(34,30),rect(1,-120,0,7),panel,function()
                if type(options.Settings)=="function" then options.Settings(); return end
                if not state.standardSettings then
                    for _,page in ipairs(pages) do
                        if page.Name=="Settings" then state.standardSettings=page; break end
                    end
                    state.standardSettings=state.standardSettings or self:AddSettingsPage()
                end
                state.standardSettings:Select()
            end)
            local icon=UI.CreateIcon(buttons.Settings,"settings",surfaceTextColor(2),18)
            icon.AnchorPoint=Vector2.new(.5,.5); icon.Position=UDim2.fromScale(.5,.5)
        end
        if options.Configs~=false then
            buttons.Configs=self:AddToolbarButton("Configs","config",function()
                if type(options.Configs)=="function" then options.Configs()
                else self:ShowConfigManager(type(options.Configs)=="table" and options.Configs or {}) end
            end,{Side="Left"})
        end
        return buttons
    end
    root:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
    api:SetTabPosition(tabPosition)
    task.defer(function() if not dead then layout() end end)
    local function listen(signal,fn)
        table.insert(connections,signal:Connect(fn))
    end
    local function handle(obj,start,finish)
        obj.Active=true
        obj.InputBegan:Connect(function(e)
            if pointer or (e.UserInputType~=Enum.UserInputType.MouseButton1 and
                e.UserInputType~=Enum.UserInputType.Touch) then return end
            pointer=e
            finishPointer=finish
            drag=start(e.Position)
            drag(e.Position)
        end)
    end
    handle(scrollHandle,function(p)
        animate(scrollThumb,.12,{Size=rect(0,9,1,0)})
        local initial=content.CanvasPosition.Y
        local view=math.max(1,content.AbsoluteSize.Y/scale)
        local range=math.max(0,content.CanvasSize.Y.Offset-view)
        local travel=math.max(1,view-scrollHandle.Size.Y.Offset)
        return function(q)
            content.CanvasPosition=Vector2.new(0,math.clamp(initial+(q.Y-p.Y)/scale*range/travel,0,range))
        end
    end,function() animate(scrollThumb,.16,{Size=rect(0,5,1,0)}) end)
    local dragStrip=block("TextButton",win,px(76,10),rect(.5,0,0,0),nil)
    dragStrip.AnchorPoint=Vector2.new(.5,0)
    dragStrip.Text=""; dragStrip.Visible=not opts.FixedWindow; dragStrip.ZIndex=24
    local dragMark=block("Frame",dragStrip,px(34,3),rect(.5,0,.5,0),border.Color,2)
    dragMark.AnchorPoint=Vector2.new(.5,.5)
    dragMark.BackgroundTransparency=.35
    local windowDrag
    if not opts.FixedWindow then
        local function startWindowDrag(e)
            if windowDrag or (e.UserInputType~=Enum.UserInputType.MouseButton1 and e.UserInputType~=Enum.UserInputType.Touch) then return end
            local p=e.UserInputType==Enum.UserInputType.Touch and Vector2.new(e.Position.X,e.Position.Y) or Input:GetMouseLocation()
            windowDrag={Pointer=e,Start=p,X=x or 0,Y=y or 0}
            titleDragged=false
        end
        listen(dragStrip.InputBegan,startWindowDrag)
        -- Global fallback also works when window chrome covers the title button.
        listen(Input.InputBegan,function(e)
            if not win.Visible or state.close or state.modal or state.drop then return end
            if e.UserInputType~=Enum.UserInputType.MouseButton1 then return end
            local p=Input:GetMouseLocation()
            local inset=GuiService:GetGuiInset()
            local a,z=dragStrip.AbsolutePosition,dragStrip.AbsoluteSize
            local function inside(v)
                return v.X>=a.X and v.X<a.X+z.X and v.Y>=a.Y and v.Y<a.Y+z.Y
            end
            if inside(p) or inside(p-inset) then startWindowDrag(e) end
        end)
        listen(Input.InputChanged,function(e)
            local d=windowDrag
            if not d then return end
            local touch=d.Pointer.UserInputType==Enum.UserInputType.Touch
            if (touch and e~=d.Pointer) or (not touch and e.UserInputType~=Enum.UserInputType.MouseMovement) then return end
            local p=touch and Vector2.new(e.Position.X,e.Position.Y) or Input:GetMouseLocation()
            local delta=p-d.Start
            if math.abs(delta.X)+math.abs(delta.Y)>5 then titleDragged=true end
            x,y=d.X+delta.X/scale,d.Y+delta.Y/scale
            if opts.Snap~=false then
                local edge=(root.AbsoluteSize-win.AbsoluteSize)/scale
                if x<9 then x=0 elseif x>edge.X-9 then x=edge.X end
                if y<9 then y=0 elseif y>edge.Y-9 then y=edge.Y end
            end
            layout()
        end)
        listen(Input.InputEnded,function(e)
            if windowDrag and (e==windowDrag.Pointer or
                (e.UserInputType==Enum.UserInputType.MouseButton1 and windowDrag.Pointer.UserInputType==e.UserInputType)) then windowDrag=nil end
        end)
    end
    local grip=block("Frame",win,px(28,28),rect(1,-28,1,-28))
    grip.ZIndex=6
    local edgeX=block("Frame",grip,px(13,2),px(16,19),accent,2)
    local edgeY=block("Frame",grip,px(7,2),px(21,22),accent,2)
    edgeX.AnchorPoint=Vector2.new(.5,.5)
    edgeY.AnchorPoint=Vector2.new(.5,.5)
    edgeX.Rotation=-45; edgeY.Rotation=-45
    local function edgeHover(on)
        for _,obj in ipairs({edgeX,edgeY}) do
            animate(obj,.13,{BackgroundColor3=on and accent or surfaceTextColor(2)})
        end
    end
    grip.MouseEnter:Connect(function() edgeHover(true) end)
    grip.MouseLeave:Connect(function() edgeHover(false) end)
    grip.Visible=not opts.FixedWindow
    if not opts.FixedWindow then handle(grip,function(p)
        local size=win.AbsoluteSize / scale
        return function(t)
            w=math.max(320,size.X+(t.X-p.X)/scale)
            h=math.max(240,size.Y+(t.Y-p.Y)/scale)
            layout()
        end
    end) end
    local lastTextInput=-math.huge
    local focusedTextBox
    listen(Input.TextBoxFocused,function(box) focusedTextBox=box end)
    listen(Input.TextBoxFocusReleased,function(box)
        if focusedTextBox==box then focusedTextBox=nil end
    end)
    local function textFocus()
        return Input:GetFocusedTextBox() or (focusedTextBox and focusedTextBox.Parent and focusedTextBox)
    end
    local function recentTextInput()
        return os.clock()-lastTextInput<.2
    end
    listen(Input.InputChanged,function(e,used)
        if e.UserInputType==Enum.UserInputType.Keyboard and (used or textFocus()) then
            lastTextInput=os.clock()
        end
        if drag and (e==pointer or (pointer.UserInputType==Enum.UserInputType.MouseButton1
            and e.UserInputType==Enum.UserInputType.MouseMovement)) then drag(e.Position) end
    end)
    local function release(commit)
        windowDrag=nil
        local drop=state.drop
        local finish=finishPointer
        finishPointer=nil
        state.drop,pointer,drag=nil,nil,nil
        if finish then finish() end
        if drop then drop(commit==true and not dead) end
    end
    -- Keep model order unchanged throughout the gesture. Only a drop commits it.
    local function arrange(subject,isTab,start)
        if state.lock or (not isTab and (stars or search.Text~="" or state.filter)) then
            return function() end
        end
        local obj=isTab and subject.Button or subject.Frame
        local origin,size=obj.AbsolutePosition,obj.AbsoluteSize
        local ghost,slot,landing,sequence,idx
        local function update(pos)
            if not ghost then
                if math.abs(pos.X-start.X)+math.abs(pos.Y-start.Y)<6 then return end
                tip.Visible=false
                subject.Moving=true
                ghost=obj:Clone()
                ghost.AutomaticSize=Enum.AutomaticSize.None
                ghost.Size=px(size.X/scale,size.Y/scale)
                ghost.ZIndex=42
                ghost.BackgroundTransparency=.08
                make("UIScale",ghost,{Scale=scale})
                ghost.Parent=root
                local rim=ghost:FindFirstChildOfClass("UIStroke") or make("UIStroke",ghost,{})
                rim.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
                rim.Color=accent
                rim.Thickness=2
                rim.Transparency=0
                slot=createBlock("Frame",obj.Parent,px(size.X/scale,size.Y/scale),nil,accent,5)
                slot.BackgroundTransparency=.94
                slot.LayoutOrder=obj.LayoutOrder
                local slotRim=make("UIStroke",slot,{Color=accent,Thickness=1,Transparency=.28})
                if not isTab and subject.ResizeGrip then
                    subject.ResizeGrip.Visible=false
                end
                obj.Visible=false
            end
            ghost.Position=px(origin.X-root.AbsolutePosition.X+pos.X-start.X,origin.Y-root.AbsolutePosition.Y+pos.Y-start.Y-3)
            landing=nil
            for i=1,(isTab and 1 or count) do
                local target=isTab and tabs or cols[i]
                local a,b=target.AbsolutePosition,target.AbsoluteSize
                if pos.X>=a.X-4 and pos.X<=a.X+b.X+4 and pos.Y>=a.Y-8 and pos.Y<=a.Y+b.Y+8 then
                    landing=i
                    sequence={}
                    for _,v in ipairs(isTab and pages or sections) do
                        local node=isTab and v.Button or v.Frame
                        if v~=subject and node.Visible and ((isTab and node.Parent==target) or (not isTab and v.LayoutColumn==i)) then table.insert(sequence,v) end
                    end
                    local function order(v) return (isTab and v.Button or v.Frame).LayoutOrder end
                    table.sort(sequence,function(l,r) return order(l)<order(r) end)
                    idx=#sequence+1
                    for j,v in ipairs(sequence) do
                        local node=isTab and v.Button or v.Frame
                        local p,d=node.AbsolutePosition,node.AbsoluteSize
                        if (isTab and tabPosition=="Top" and pos.X<p.X+d.X/2)
                            or (isTab and tabPosition=="Left" and pos.Y<p.Y+d.Y/2)
                            or (not isTab and pos.Y<p.Y+d.Y/2) then idx=j break end
                    end
                    local rank=sequence[idx] and order(sequence[idx])-1 or (#sequence>0 and order(sequence[#sequence])+1 or 1)
                    if isTab then
                        if slot.Parent~=target or rank~=slot.LayoutOrder then
                            slot.Parent=target
                            slot.LayoutOrder=rank
                            slot.BackgroundTransparency=.65
                            animate(slot,.16,{BackgroundTransparency=.87})
                        end
                    else
                        slot.Parent=content
                        local reference=sequence[idx] and sequence[idx].Frame
                        local last=sequence[#sequence] and sequence[#sequence].Frame
                        local slotY=reference and reference.Position.Y.Offset
                            or (last and last.Position.Y.Offset+last.AbsoluteSize.Y/scale+math.max(12,state.geometry.gap or 10) or 14)
                        local landingSize=px(size.X/scale,size.Y/scale)
                        local landingPosition=px(target.Position.X.Offset,math.max(0,slotY))
                        if slot.Size~=landingSize or slot.Position~=landingPosition then
                            if motion then
                                animate(slot,.16,{Size=landingSize,Position=landingPosition,BackgroundTransparency=.94})
                            else
                                slot.Size=landingSize
                                slot.Position=landingPosition
                            end
                        end
                        slot.BackgroundTransparency=.94
                        local snap=slot.AbsolutePosition-root.AbsolutePosition
                        local current=Vector2.new(ghost.Position.X.Offset,ghost.Position.Y.Offset)
                        if math.abs(current.X-snap.X)<=12*scale then current=Vector2.new(snap.X,current.Y) end
                        if math.abs(current.Y-snap.Y)<=12*scale then current=Vector2.new(current.X,snap.Y) end
                        ghost.Position=px(current.X,current.Y)
                    end
                    break
                end
            end
            slot.Visible=landing~=nil
        end
        state.drop=function(commit)
            if not ghost then return end
            slot:Destroy()
            subject.Moving=nil
            subject.IgnoreUntil=os.clock()+.18
            obj.Visible=true
            if not isTab and subject.ResizeGrip then
                subject.ResizeGrip.Visible=not state.lock
            end
            if commit and landing then
                if isTab then
                    table.insert(sequence,idx,subject)
                    for j,v in ipairs(sequence) do v.Button.LayoutOrder=2*j end
                else
                    local ordered=table.clone(sections)
                    table.sort(ordered,function(a,b)
                        if a.Frame.LayoutOrder==b.Frame.LayoutOrder then
                            return table.find(sections,a)<table.find(sections,b)
                        end
                        return a.Frame.LayoutOrder<b.Frame.LayoutOrder
                    end)
                    local oldIndex=table.find(ordered,subject)
                    if oldIndex then table.remove(ordered,oldIndex) end
                    local reference=sequence[idx] or sequence[#sequence]
                    local insertAt=reference and table.find(ordered,reference) or (#ordered+1)
                    if reference and not sequence[idx] then insertAt=insertAt+1 end
                    table.insert(ordered,insertAt,subject)
                    subject.Column=landing
                    for j,v in ipairs(ordered) do v.Frame.LayoutOrder=2*j end
                end
                refresh()
                if motion then
                    obj.Visible=true
                    task.defer(function()
                        if dead or not ghost.Parent then return end
                        local p=obj.AbsolutePosition
                        animate(ghost,.14,{Position=px(p.X-root.AbsolutePosition.X,p.Y-root.AbsolutePosition.Y),BackgroundTransparency=.48})
                        task.delay(.16/state.speed,function() ghost:Destroy() end)
                    end)
                    return
                end
            end
            ghost:Destroy()
        end
        return update
    end

    local function releaseHeldKeybinds(key)
        for _,control in ipairs(shortcuts) do
            if control.Pressed and (not key or control.Pressed==key) then
                local released=control.Pressed
                control.Pressed=nil
                if control.Action then task.spawn(safe,control.Action,false,released) end
            end
        end
    end
    listen(Input.InputEnded,function(e)
        if e==pointer or (pointer and e.UserInputType==Enum.UserInputType.MouseButton1 and pointer.UserInputType==e.UserInputType) then release(true) end
        releaseHeldKeybinds(e.KeyCode)
    end)
    listen(Input.WindowFocusReleased,function()
        release()
        releaseHeldKeybinds()
    end)
    function api:SetVisible(value)
        if mini then mini.Visible=false end
        if miniClose then miniClose.Visible=false end
        release()
        if capture then capture.Paint() capture=nil end
        closeFloat()
        win.Visible=value
        if not value and GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(win) then
            GuiService.SelectedObject=nil
        end
        tip.Visible=false
    end
    local function selectNextControl(backward,container,direction)
        container=container or win
        local choices={}
        for _,object in ipairs(container:GetDescendants()) do
            if (object:IsA("GuiButton") or object:IsA("TextBox")) and object.Selectable then
                local visible=true
                local node=object
                while node and node~=container do
                    if node:IsA("GuiObject") and not node.Visible then visible=false; break end
                    node=node.Parent
                end
                if visible and node==container then table.insert(choices,object) end
            end
        end
        if #choices==0 then return end
        local current=table.find(choices,GuiService.SelectedObject)
        local index
        if current and direction then
            local origin=choices[current].AbsolutePosition+choices[current].AbsoluteSize/2
            local best=math.huge
            for i,obj in ipairs(choices) do
                if i~=current then
                    local delta=obj.AbsolutePosition+obj.AbsoluteSize/2-origin
                    local along=direction=="Up" and -delta.Y or direction=="Down" and delta.Y
                        or direction=="Left" and -delta.X or direction=="Right" and delta.X or 0
                    local across=(direction=="Up" or direction=="Down") and math.abs(delta.X) or math.abs(delta.Y)
                    local score=along+across*2
                    if along>1 and score<best then best=score; index=i end
                end
            end
            if not index then return end
        elseif current then
            index=((current-1+(backward and -1 or 1)) % #choices)+1
        else
            index=backward and #choices or 1
        end
        local selected=choices[index]
        GuiService.SelectedObject=selected
        if selected:IsDescendantOf(content) then
            local top=selected.AbsolutePosition.Y-content.AbsolutePosition.Y
            local bottom=top+selected.AbsoluteSize.Y
            local delta=top<0 and top or (bottom>content.AbsoluteSize.Y and bottom-content.AbsoluteSize.Y or 0)
            if delta~=0 then
                content.CanvasPosition=Vector2.new(content.CanvasPosition.X,math.max(0,content.CanvasPosition.Y+delta))
            end
        end
    end
    listen(Input.InputBegan,function(e,used)
        if dead or gui.Parent==nil then return end
        if state.loading or e.UserInputType~=Enum.UserInputType.Keyboard then return end
        if not used and not Input:GetFocusedTextBox() and
            (e.KeyCode==Enum.KeyCode.Return or e.KeyCode==Enum.KeyCode.KeypadEnter) then
                local action=keyActions[GuiService.SelectedObject]
            if action then safe(action); return end
        end
        if state.drop then
            if e.KeyCode==Enum.KeyCode.Escape then release(false) end
            return
        end
        if state.close then
            if e.KeyCode==Enum.KeyCode.Escape and not state.closeOnly then
                closeFloat()
            elseif not used and e.KeyCode==Enum.KeyCode.Tab and state.popupLayer then
                local focused=Input:GetFocusedTextBox()
                if focused and focused:IsDescendantOf(state.popupLayer) then focused:ReleaseFocus() end
                local backward=Input:IsKeyDown(Enum.KeyCode.LeftShift) or Input:IsKeyDown(Enum.KeyCode.RightShift)
                selectNextControl(backward,state.popupLayer)
            elseif not used and state.popupLayer and
                (e.KeyCode==Enum.KeyCode.Up or e.KeyCode==Enum.KeyCode.Down or e.KeyCode==Enum.KeyCode.Left or e.KeyCode==Enum.KeyCode.Right)
                and not Input:GetFocusedTextBox() then
                selectNextControl(false,state.popupLayer,e.KeyCode.Name)
            elseif state.nav then
                state.nav(e.KeyCode)
            end
            return
        end
        local focused=textFocus()
        if not focused and not used and win.Visible and not collapsed and
            (e.KeyCode==Enum.KeyCode.Up or e.KeyCode==Enum.KeyCode.Down or e.KeyCode==Enum.KeyCode.Left or e.KeyCode==Enum.KeyCode.Right) then
            selectNextControl(false,win,e.KeyCode.Name)
            return
        end
        if not used and e.KeyCode==Enum.KeyCode.Tab and win.Visible and not collapsed and not state.close then
            if focused then focused:ReleaseFocus() end
            local backward=Input:IsKeyDown(Enum.KeyCode.LeftShift) or Input:IsKeyDown(Enum.KeyCode.RightShift)
            selectNextControl(backward)
            return
        end
        if focused then
            if focused==search and e.KeyCode==Enum.KeyCode.Escape then search.Text="" search:ReleaseFocus() end
            return
        end
        local key=e.KeyCode
        if used or recentTextInput() then return end
        if capture then
            local c=capture
            capture=nil
            if key==menuKey then
                api:Notify((lang=="ru" and "Клавиша меню: " or "Menu key: ")..menuKey.Name,2,"Warning")
            elseif key==Enum.KeyCode.Backspace then
                c:Set("None")
            elseif key~=Enum.KeyCode.Escape and key~=Enum.KeyCode.Unknown then
                for _,other in ipairs(shortcuts) do
                    if other~=c and other:Get()==key.Name then
                        api:Notify(lang=="ru" and "Клавиша уже занята" or "Key in use",2,"Warning")
                        c.Paint()
                        return
                    end
                end
                c:Set(key.Name)
            end
            c.Paint()
            return
        end
        if Input:IsKeyDown(Enum.KeyCode.LeftControl) or Input:IsKeyDown(Enum.KeyCode.RightControl) then
            if key==Enum.KeyCode.K or key==Enum.KeyCode.F then api:Palette(key==Enum.KeyCode.F)
            elseif win.Visible and (key==Enum.KeyCode.PageUp or key==Enum.KeyCode.PageDown) and #pages>0 then
                local current=table.find(pages,active) or 1
                local direction=key==Enum.KeyCode.PageUp and -1 or 1
                pages[((current-1+direction)%#pages)+1]:Select()
            elseif win.Visible and key==Enum.KeyCode.Z then api:Undo()
            elseif win.Visible and key==Enum.KeyCode.Y then api:Redo()
            elseif win.Visible and key==Enum.KeyCode.S then api:SaveProfile(state.profile or "01") end
            return
        end
        if key==Enum.KeyCode.Escape and win.Visible then
            search.Text=""
            state.filter,state.focus,state.localOnly=nil,nil,nil
            stars=false
            refresh()
            return
        end
        if key==Enum.KeyCode.F1 and win.Visible then
            for _,p in ipairs(pages) do if p.Name=="Help" then p:Select() return end end
        end
        if key==menuKey then
            api:SetVisible(not win.Visible)
            return
        end
        for _,c in ipairs(shortcuts) do
            if c.Action and key.Name==c:Get() then
                if c.Hold then
                    if not c.Pressed then
                        c.Pressed=key
                        task.spawn(safe,c.Action,true,key)
                    end
                else
                    task.spawn(safe,c.Action,key)
                end
            end
        end
    end)
    -- A separate launcher keeps the game HUD untouched when the window is hidden.
    mini=block("TextButton",root,px(48,48),rect(1,-68,1,-68),panel,10)
    mini.Name="MenuLauncher"; mini.Text=""; mini.Visible=false; mini.ZIndex=30
    make("UIStroke",mini,{Color=accent,Thickness=1,Transparency=.35})
    local miniLabel=block("TextLabel",mini,UDim2.fromScale(1,1))
    miniLabel.Text=string.upper(string.sub(opts.Title or "N",1,1))
    miniLabel.TextColor3=surfaceTextColor(2); miniLabel.Font=Enum.Font.GothamBold
    miniLabel.TextSize=22; miniLabel.ZIndex=31
    miniClose=block("TextButton",root,px(20,20),rect(1,-34,1,-76),field,6)
    miniClose.Text="×"; miniClose.Font=Enum.Font.GothamBold; miniClose.TextSize=21
    miniClose.TextColor3=surfaceTextColor(3); miniClose.Visible=false; miniClose.ZIndex=32
    mini.MouseEnter:Connect(function() miniClose.Visible=true end)
    mini.MouseLeave:Connect(function()
        task.delay(.18,function()
            if mini.Parent and not mini:GetAttribute("CloseHover") then miniClose.Visible=false end
        end)
    end)
    miniClose.MouseEnter:Connect(function() mini:SetAttribute("CloseHover",true) end)
    miniClose.MouseLeave:Connect(function()
        mini:SetAttribute("CloseHover",false); miniClose.Visible=false
    end)
    mini.Activated:Connect(function() api:SetVisible(true) end)
    miniClose.Activated:Connect(function()
        api:SetVisible(false)
        api:Notify((lang=="ru" and "Меню скрыто. Открыть: " or "Menu hidden. Open with: ")..menuKey.Name,4,"Info")
    end)
    local minimize=caption(win,"−",px(34,30),rect(1,-82,0,7),panel,function()
        api:SetVisible(false)
        mini.Visible=true
        api:Notify((lang=="ru" and "Меню свёрнуто. Нажми на значок или " or "Menu minimized. Click the icon or press ")..menuKey.Name,4,"Info")
    end)
    minimize.TextSize=36; minimize.Font=Enum.Font.GothamBold
    minimize.Visible=not opts.FixedWindow
    local windowClose=caption(win,"×",px(34,30),rect(1,-42,0,7),panel,function()
        if type(opts.OnClose)=="function" then opts.OnClose(api) else api:RequestUnload() end
    end)
    windowClose.TextSize=36
    windowClose.Font=Enum.Font.GothamBold
    boldCross(windowClose)
    local integrations,integrationOrder={},{}
    local function detachIntegration(entry)
        entry.active=false
        integrations[entry.id]=nil
        local index=table.find(integrationOrder,entry)
        if index then table.remove(integrationOrder,index) end
        for _,connection in ipairs(entry.connections) do safe(connection.Disconnect,connection) end
        local current=coroutine.running()
        for thread in pairs(entry.tasks) do
            -- A task may unload its own window. Let that call finish.
            if thread~=current and coroutine.status(thread)~="dead" then safe(task.cancel,thread) end
        end
        table.clear(entry.connections)
        table.clear(entry.tasks)
    end
    local function runIntegrationCleanups(entry)
        for i=#entry.cleanups,1,-1 do safe(entry.cleanups[i]) end
        table.clear(entry.cleanups)
    end
    function api:Mount(integrationId,init)
        assert(not dead,"Window unavailable")
        assert(type(integrationId)=="string" and integrationId~="","Expected an integration ID")
        assert(type(init)=="function","Expected an integration initializer")
        assert(not integrations[integrationId],"Integration already mounted: "..integrationId)
        local entry={id=integrationId,active=true,connections={},tasks={},cleanups={}}
        local scope={}
        function scope:IsMounted()
            return entry.active and not dead and gui.Parent~=nil
        end
        local function newTask(fn)
            assert(scope:IsMounted(),"Integration is unmounted: "..integrationId)
            assert(type(fn)=="function","Expected a task callback")
            local thread=coroutine.create(function(...)
                if scope:IsMounted() then safe(fn,...) end
                entry.tasks[coroutine.running()]=nil
            end)
            entry.tasks[thread]=true
            return thread
        end
        function scope:Spawn(fn,...)
            return task.spawn(newTask(fn),...)
        end
        function scope:Delay(seconds,fn,...)
            assert(type(seconds)=="number","Expected a delay in seconds")
            return task.delay(seconds,newTask(fn),...)
        end
        function scope:Connect(signal,fn)
            assert(scope:IsMounted(),"Integration is unmounted: "..integrationId)
            assert(type(fn)=="function","Expected a signal callback")
            local connection=signal:Connect(function(...)
                if scope:IsMounted() then scope:Spawn(fn,...) end
            end)
            table.insert(entry.connections,connection)
            return connection
        end
        function scope:OnCleanup(fn)
            assert(scope:IsMounted(),"Integration is unmounted: "..integrationId)
            assert(type(fn)=="function","Expected a cleanup callback")
            table.insert(entry.cleanups,fn)
        end
        integrations[integrationId]=entry
        table.insert(integrationOrder,entry)
        local ok,reason=pcall(init,scope,self)
        if not ok then
            if entry.active then
                detachIntegration(entry)
                runIntegrationCleanups(entry)
            end
            error(reason,0)
        end
        if not scope:IsMounted() then return nil,"Integration was unmounted during initialization" end
        return scope
    end
    function api:Unmount(integrationId)
        local entry=integrations[integrationId]
        if not entry then return false end
        detachIntegration(entry)
        runIntegrationCleanups(entry)
        return true
    end
    local function cleanup(guiDestroying)
        if dead then return end
        dead=true
        neonMotion(false)
        if state.borderTween then safe(state.borderTween.Cancel,state.borderTween) end
        releaseHeldKeybinds()
        for _,releaseShortcut in ipairs(heldShortcuts) do safe(releaseShortcut) end
        table.clear(heldShortcuts)
        safe(closeFloat)
        if id and instances[id]==api then instances[id]=nil end
        for _,c in ipairs(controls) do if c.Tween then safe(c.Tween.Cancel,c.Tween) end end
        for tween in pairs(table.clone(activeAnimations)) do safe(tween.Cancel,tween) end
        table.clear(activeAnimations)
        safe(release)
        for _,conn in ipairs(connections) do safe(conn.Disconnect,conn) end
        if not guiDestroying then gui:Destroy() end
        local mounted=table.clone(integrationOrder)
        for i=#mounted,1,-1 do detachIntegration(mounted[i]) end
        for i=#mounted,1,-1 do runIntegrationCleanups(mounted[i]) end
        for i=#state.hooks,1,-1 do safe(state.hooks[i]) end
        table.clear(state.hooks)
    end
    gui.Destroying:Once(function() cleanup(true) end)
    function api:Destroy()
        if dead then return end
        cleanup()
    end
    function api:OnUnload(fn)
        assert(not dead,"Window unavailable")
        assert(type(fn)=="function","Expected an unload callback")
        table.insert(state.hooks,fn)
    end
    function api:IsDestroyed() return dead==true end
    local function popup(anchor,width,height,onClose,closeOnly)
        closeFloat()
        local layer=createBlock("TextButton",root,UDim2.fromScale(1,1),nil,base)
        state.popupLayer=layer
        layer.Text=""
        layer.AutoButtonColor=false
        layer.BackgroundTransparency=anchor and 1 or .35
        layer.ZIndex=50
        local bounds=root.AbsoluteSize
        width=math.min(width,bounds.X-12)
        height=math.min(height,bounds.Y-12)
        local left,top=(bounds.X-width)/2,(bounds.Y-height)/2
        if anchor then
            local pos,size=anchor.AbsolutePosition,anchor.AbsoluteSize
            left=pos.X-root.AbsolutePosition.X+size.X-width
            top=pos.Y-root.AbsolutePosition.Y+size.Y+4
            if top+height>bounds.Y then top=top-size.Y-height-8 end
        end
        local box=createBlock("Frame",layer,px(width,height),px(math.clamp(left,0,math.max(0,bounds.X-width)),math.clamp(top,0,math.max(0,bounds.Y-height))),palette[2],9)
        box.Active=true
        if motion then
            local dest=box.Position
            box.Position=px(dest.X.Offset,dest.Y.Offset+5)
            animate(box,.14,{Position=dest})
        end
        make("UIStroke",box,{Color=accent,Thickness=1,Transparency=.45})
        state.closeOnly=closeOnly==true
        if not closeOnly then layer.Activated:Connect(closeFloat) end
        state.close=function()
            if onClose then onClose() end
            layer:Destroy()
        end
        return box
    end
    -- Shared color editor. Only the close button dismisses it.
    function api:PickColor(initial,onChanged,options)
        assert(typeof(initial)=="Color3","Expected Color3")
        options=options or {}
        local box=popup(nil,380,386,options.OnClose,true)
        state.modal=true
        local h,s,v=initial:ToHSV()
        local current=initial
        local title=createCaption(box,options.Title or (lang=="ru" and "Выбор цвета" or "Color picker"),px(220,32),px(14,8))
        title.Font=Enum.Font.GothamBold; title.TextSize=17
        local close=createCaption(box,"×",px(32,30),rect(1,-44,0,9),palette[3],closeFloat)
        close.Font=Enum.Font.GothamBold; close.TextSize=30
        boldCross(close)
        local plane=block("Frame",box,rect(1,-28,0,122),px(14,48),Color3.fromHSV(h,1,1))
        make("UIGradient",plane,{Color=ColorSequence.new(Color3.new(1,1,1),Color3.fromHSV(h,1,1))})
        local shade=block("Frame",plane,UDim2.fromScale(1,1),nil,Color3.new(0,0,0))
        make("UIGradient",shade,{Rotation=90,Transparency=NumberSequence.new(1,0)})
        local cursor=block("Frame",shade,px(10,10),nil,Color3.new(1,1,1),5)
        cursor.AnchorPoint=Vector2.new(.5,.5)
        make("UIStroke",cursor,{Color=Color3.new(0,0,0),Thickness=1})
        local hue=block("Frame",box,rect(1,-28,0,15),px(14,178),Color3.new(1,1,1),4)
        local keys={}
        for i=0,6 do keys[i+1]=ColorSequenceKeypoint.new(i/6,Color3.fromHSV(i/6,1,1)) end
        make("UIGradient",hue,{Color=ColorSequence.new(keys)})
        local tick=block("Frame",hue,px(5,19),nil,Color3.new(1,1,1),2)
        tick.AnchorPoint=Vector2.new(.5,.5)
        local swatches={}
        local colors=options.Palette or {
            Color3.fromRGB(255,255,255),Color3.fromRGB(185,190,199),Color3.fromRGB(100,109,119),Color3.fromRGB(32,35,41),
            Color3.fromRGB(255,80,92),Color3.fromRGB(255,141,168),Color3.fromRGB(255,174,87),
            Color3.fromRGB(244,218,88),Color3.fromRGB(76,222,134),Color3.fromRGB(53,216,192),
            Color3.fromRGB(54,201,245),Color3.fromRGB(64,139,255),Color3.fromRGB(152,101,255),Color3.fromRGB(210,138,255)}
        assert(type(colors)=="table" and #colors>0 and #colors<=14,"Expected 1–14 colors")
        local function paint(notify)
            current=Color3.fromHSV(h,s,v)
            plane.BackgroundColor3=Color3.fromHSV(h,1,1)
            local gradient=plane:FindFirstChildOfClass("UIGradient")
            gradient.Color=ColorSequence.new(Color3.new(1,1,1),Color3.fromHSV(h,1,1))
            cursor.Position=UDim2.fromScale(s,1-v)
            tick.Position=UDim2.fromScale(h,.5)
            for i,sw in ipairs(swatches) do
                local selected=colors[i]==current
                sw.Thickness=selected and 2 or 1
                sw.Transparency=selected and 0 or .65
            end
            if notify and onChanged then safe(onChanged,current) end
        end
        local function setColor(color)
            h,s,v=color:ToHSV()
            paint(true)
        end
        local swWidth=(box.Size.X.Offset-28-6*8)/7
        for i,color in ipairs(colors) do
            local index=i
            local col,row=(i-1)%7,math.floor((i-1)/7)
            local sw=createCaption(box,"",px(swWidth,25),px(14+col*(swWidth+8),203+row*32),color,function()
                setColor(colors[index])
            end)
            sw.AutoButtonColor=false
            swatches[i]=make("UIStroke",sw,{Color=surfaceTextColor(2)})
        end
        local hexLabel=createCaption(box,"HEX",px(42,30),px(14,273))
        hexLabel.TextColor3=surfaceTextColor(2)
        local hex=block("TextBox",box,rect(1,-114,0,30),px(62,273),palette[3],5)
        hex.ClearTextOnFocus=false
        hex.Font=Enum.Font.Code; hex.TextSize=14; hex.TextColor3=surfaceTextColor(3)
        hex.Text="#"..initial:ToHex():upper()
        local preview=block("Frame",box,px(24,24),rect(1,-38,0,276),initial,4)
        local oldPaint=paint
        paint=function(notify)
            oldPaint(notify)
            hex.Text="#"..current:ToHex():upper()
            preview.BackgroundColor3=current
        end
        hex.FocusLost:Connect(function()
            local value=hex.Text:match("^#?(%x%x%x%x%x%x)$")
            if value then setColor(Color3.fromHex(value))
            else hex.Text="#"..current:ToHex():upper() end
        end)
        local function action(label,assetId,index,fn)
            local width=(box.Size.X.Offset-28-12)/3
            local btn=createCaption(box,"",px(width,34),px(14+(index-1)*(width+6),321),palette[3],fn)
            local glyph=UI.CreateAssetIcon(btn,assetId,surfaceTextColor(3),18)
            glyph.Position=px(7,8)
            local text=createCaption(btn,label,rect(1,-27,1,0),px(27,0))
            text.TextSize=11; text.TextColor3=surfaceTextColor(3)
        end
        action("Copy Color",6035053278,1,function()
            colorClipboard=current
            if type(setclipboard)=="function" then pcall(setclipboard,"#"..current:ToHex():upper()) end
        end)
        action("Paste Color",6035053285,2,function()
            local value
            local reader=type(getclipboard)=="function" and getclipboard or nil
            if reader then
                local ok,text=pcall(reader)
                if ok and type(text)=="string" then value=text:match("^#?(%x%x%x%x%x%x)$") end
            end
            if value then setColor(Color3.fromHex(value))
            elseif colorClipboard then setColor(colorClipboard) end
        end)
        action("Reset",6031097226,3,function() setColor(initial) end)
        local function planeInput(obj,isHue)
            handle(obj,function()
                return function(point)
                    local pos,size=obj.AbsolutePosition,obj.AbsoluteSize
                    local x=math.clamp((point.X-pos.X)/math.max(1,size.X),0,1)
                    if isHue then h=x else
                        s=x
                        v=1-math.clamp((point.Y-pos.Y)/math.max(1,size.Y),0,1)
                    end
                    paint(true)
                end
            end)
        end
        planeInput(shade,false)
        planeInput(hue,true)
        paint(false)
        return current
    end
    function api:ShowAbout(options)
        options=options or {}
        local box=popup(nil,790,590,nil,true)
        state.modal=true
        local width=box.Size.X.Offset
        local function text(parent,value,size,pos,font,fontsize)
            local label=createCaption(parent,value,size,pos)
            label.Font=font or Enum.Font.GothamMedium
            label.TextSize=fontsize or 14
            label.TextColor3=surfaceTextColor(2)
            return label
        end
        local heading=text(box,"Nine UI",px(math.max(80,width-280),32),
            rect(.5,0,0,5),Enum.Font.GothamBold,width<520 and 18 or 25)
        heading.AnchorPoint=Vector2.new(.5,0)
        heading.TextXAlignment=Enum.TextXAlignment.Center
        heading.TextTruncate=Enum.TextTruncate.AtEnd
        api:StyleNeonText(heading)
        local subtitle=text(box,"Roblox Interface Library",px(math.max(80,width-280),20),
            rect(.5,0,0,38),Enum.Font.GothamMedium,12)
        subtitle.AnchorPoint=Vector2.new(.5,0)
        subtitle.TextXAlignment=Enum.TextXAlignment.Center
        local version=text(box,UI.Version,px(68,30),rect(1,-132,0,18),Enum.Font.GothamBold,13)
        version.TextXAlignment=Enum.TextXAlignment.Center
        local close=createCaption(box,"×",px(34,30),rect(1,-46,0,16),palette[3],closeFloat)
        close.TextSize=30
        close.Font=Enum.Font.GothamBold
        close.TextXAlignment=Enum.TextXAlignment.Center
        local info=createBlock("Frame",box,rect(1,-32,0,126),px(16,66),palette[3],8)
        text(info,"ABOUT NINEUI",rect(1,-24,0,22),px(12,7),Enum.Font.GothamBold,12)
        local desc=text(info,"A customizable Roblox UI library for windows, controls, themes and configuration panels.",
            rect(1,-24,0,36),px(12,30))
        desc.TextWrapped=true
        desc.TextYAlignment=Enum.TextYAlignment.Top
        text(info,"Created by  /  "..(options.Creator or "NineUI contributors"),rect(1,-24,0,22),px(12,70),nil,13)
        text(info,"Repository  /  "..(options.Repository or "eye-9 / nineeyes"),rect(1,-24,0,22),px(12,94),nil,13)
        local changes=createBlock("Frame",box,rect(1,-32,1,-264),px(16,204),palette[3],8)
        text(changes,"LATEST CHANGES",rect(1,-24,0,26),px(12,7),Enum.Font.GothamBold,13)
        local body=scroll(changes,rect(1,-24,1,-42),px(12,36),false)
        body.ScrollBarThickness=4
        local notes=text(body,lang=="ru" and UI.ReleaseNotesRU or UI.ReleaseNotes or "Release notes unavailable.",rect(1,-10,0,0),px(0,0),nil,15)
        notes.AutomaticSize=Enum.AutomaticSize.Y
        notes.TextWrapped=true
        notes.TextYAlignment=Enum.TextYAlignment.Top
        local function link(name,icon,x,callback)
            local button=createCaption(box,"",px(126,34),rect(0,x,1,-46),palette[3],function()
                if callback then safe(callback) end
            end)
            local image=UI.CreateIcon(button,icon,surfaceTextColor(2),18)
            image.AnchorPoint=Vector2.new(.5,.5)
            image.Position=UDim2.fromScale(.17,.5)
            local label=text(button,name,px(78,34),px(40,0),Enum.Font.GothamBold,14)
            api:StyleNeonText(label)
        end
        link("GitHub","github",16,options.OnGitHub)
        link("Discord","discord",150,options.OnDiscord)
        return box
    end
    local function releaseNoticeSeen()
        local path="NineUI_release_seen.txt"
        if type(readfile)=="function" then
            local ok,value=pcall(readfile,path)
            if ok and value==UI.Version then return true end
        end
        local env=sharedEnvironment()
        return env~=nil and env.__NINEUI_RELEASE_NOTICE_VERSION==UI.Version
    end
    local function rememberReleaseNotice()
        local env=sharedEnvironment()
        if env then env.__NINEUI_RELEASE_NOTICE_VERSION=UI.Version end
        if type(writefile)=="function" then pcall(writefile,"NineUI_release_seen.txt",UI.Version) end
    end
    function api:ShowReleaseNotes()
        if state.close or dead then return false end
        local box=popup(nil,520,390,nil,true)
        state.modal=true
        local heading=createCaption(box,lang=="ru" and "Обновление NineUI" or "NineUI update",
            rect(1,-76,0,34),px(18,12))
        heading.Font=Enum.Font.GothamBold
        heading.TextSize=20
        api:StyleNeonText(heading)
        local version=createCaption(box,UI.Version,px(68,28),rect(1,-86,0,16),palette[3])
        version.TextXAlignment=Enum.TextXAlignment.Center
        version.TextColor3=surfaceTextColor(3)
        local description=createCaption(box,lang=="ru" and "Последние изменения библиотеки" or "Latest library changes",
            rect(1,-36,0,22),px(18,50))
        description.TextColor3=muted
        local body=scroll(box,rect(1,-36,1,-128),px(18,82))
        body.ScrollBarThickness=4
        local recent={}
        local releaseText=lang=="ru" and UI.ReleaseNotesRU or UI.ReleaseNotes or ""
        for _,entry in ipairs(string.split(releaseText, "\n\n")) do
            if #recent>=3 then break end
            if entry~="" then table.insert(recent,entry) end
        end
        local notes=createCaption(body,table.concat(recent,"\n\n"),rect(1,-12,0,0),px(2,2))
        notes.TextWrapped=true
        notes.TextYAlignment=Enum.TextYAlignment.Top
        notes.TextSize=14
        notes.AutomaticSize=Enum.AutomaticSize.Y
        notes.TextColor3=surfaceTextColor(2)
        local close=createCaption(box,lang=="ru" and "Понятно" or "Got it",
            rect(1,-36,0,34),rect(0,18,1,-50),accent,closeFloat)
        close.TextColor3=foreground(accent)
        rememberReleaseNotice()
        return box
    end
    function api:Confirm(title,description,fn,yes)
        local box=popup(nil,424,202)
        state.modal=true
        local header=createCaption(box,title,rect(1,-36,0,32),px(18,12))
        header.TextSize=17
        local info=createCaption(box,description,rect(1,-36,0,92),px(18,45))
        info.TextWrapped=true
        info.TextTruncate=Enum.TextTruncate.None
        header.TextColor3=surfaceTextColor(2)
        info.TextColor3=header.TextColor3
        createCaption(box,lang=="ru" and "Отмена" or "Cancel",rect(.5,-24,0,34),px(16,151),field,closeFloat)
        createCaption(box,yes or "OK",rect(.5,-24,0,34),rect(.5,8,0,151),rgb(170,53,71),function()
            closeFloat()
            fn()
        end)
    end
    function api:ShowConfigManager(options)
        options=options or {}
        local ru=lang=="ru"
        local box=popup(nil,680,430,nil,true)
        state.modal=true
        local function t(en,other) return ru and other or en end
        local function outlineControl(control)
            return make("UIStroke",control,{Color=palette[3]:Lerp(surfaceTextColor(2),.16),Thickness=1,Transparency=.24,
                ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
        end
        local title=createCaption(box,t("Configurations","Конфигурации"),px(250,34),px(16,8))
        title.TextSize=21; title.Font=Enum.Font.GothamBold
        api:StyleNeonText(title)
        local close=createCaption(box,"×",px(32,30),rect(1,-44,0,10),field,closeFloat)
        close.TextSize=28; close.Font=Enum.Font.GothamBold
        local boxWidth=box.AbsoluteSize.X/scale
        local leftWidth=math.clamp(boxWidth*.36,150,248)
        local rightX=leftWidth+28
        local rightWidth=math.max(160,boxWidth-rightX-16)
        local leftPane=createBlock("Frame",box,px(leftWidth,316),px(16,52),palette[3],8)
        local detail=createBlock("Frame",box,px(rightWidth,316),px(rightX,52),palette[3],8)
        local leftStroke=make("UIStroke",leftPane,{Color=border.Color,Thickness=1,Transparency=.58})
        local detailStroke=make("UIStroke",detail,{Color=border.Color,Thickness=1,Transparency=.58})
        local selected,editing,mode
        local newMode=false
        local populate,saveNew,commitEdit
        local addButton,newSaveButton,cancelNewButton,editInput
        local search=createBlock("TextBox",leftPane,px(leftWidth-64,32),px(12,12),field,6)
        search.PlaceholderText=t("Search configurations","Поиск конфигураций")
        search.Text=""; search.TextColor3=surfaceTextColor(3); search.ClearTextOnFocus=false
        search.TextXAlignment=Enum.TextXAlignment.Left
        make("UIPadding",search,{PaddingLeft=UDim.new(0,10),PaddingRight=UDim.new(0,6)})
        outlineControl(search)
        local name=createBlock("TextBox",leftPane,px(120,32),px(12,12),field,6)
        name.PlaceholderText=t("New config name","Имя нового конфига")
        name.Text=""; name.TextColor3=surfaceTextColor(3); name.ClearTextOnFocus=false; name.Visible=false
        addButton=createCaption(leftPane,"+",px(32,32),px(leftWidth-44,12),field,function()
            search.Text=""
            newMode=true; search.Visible=false; addButton.Visible=false; name.Visible=true
            newSaveButton.Visible=true; cancelNewButton.Visible=true
            name:CaptureFocus()
        end)
        addButton.TextSize=20; addButton.TextXAlignment=Enum.TextXAlignment.Center
        outlineControl(addButton)
        newSaveButton=createCaption(leftPane,t("Save","Сохранить"),px(54,32),px(140,12),accent,function()
            if saveNew then saveNew() end
        end)
        newSaveButton.TextColor3=foreground(accent); newSaveButton.Visible=false
        cancelNewButton=createCaption(leftPane,"×",px(30,32),px(198,12),field,function()
            newMode=false; name.Text=""; name.Visible=false; newSaveButton.Visible=false
            cancelNewButton.Visible=false; search.Visible=true; addButton.Visible=true
        end)
        cancelNewButton.TextSize=20; cancelNewButton.Visible=false
        local list=scroll(leftPane,px(leftWidth-24,248),px(12,54))
        list.ScrollBarThickness=4
        list.ClipsDescendants=true
        list.BackgroundTransparency=0
        list.BackgroundColor3=palette[2]:Lerp(palette[1],.58)
        make("UICorner",list,{CornerRadius=UDim.new(0,7)})
        make("UIStroke",list,{Color=border.Color,Thickness=1,Transparency=.58})
        local listNames=options.List or function() return self:Profiles() end
        local save=options.Save or function(n) self:SaveProfile(n) end
        local load=options.Load or function(n) self:LoadProfile(n) end
        local remove=options.Delete or function(n) self:DeleteProfile(n) end
        local rename=options.Rename or function(a,b) self:CopyProfile(a,b,true) end
        local duplicate=options.Duplicate or function(a,b) self:CopyProfile(a,b,false) end
        local function execute(fn,...)
            local ok,result,reason=pcall(fn,...)
            if not ok or result==false then
                self:Notify(tostring(ok and reason or result),4,"Error")
                return false
            end
            return true
        end
        local function valid(value)
            if type(value)=="string" and value:match("%S") then return true end
            self:Notify(t("Enter a config name","Введите имя"),3,"Warning")
            return false
        end
        local detailName=createCaption(detail,t("Select a configuration","Выбери конфигурацию"),rect(1,-62,0,32),px(14,16))
        detailName.TextSize=20; detailName.Font=Enum.Font.GothamBold
        local detailHint=createCaption(detail,t("Choose a saved configuration to view its details.","Выбери сохранённый конфиг, чтобы посмотреть сведения."),
            rect(1,-28,0,22),px(14,51))
        detailHint.TextWrapped=true; detailHint.TextSize=12; detailHint.TextColor3=surfaceTextColor(2)
        local renameMenu
        local renameButton=createCaption(detail,"⋯",px(34,30),rect(1,-48,0,12),field,function()
            if selected and renameMenu then renameMenu.Visible=not renameMenu.Visible end
        end)
        renameButton.TextSize=20; renameButton.TextXAlignment=Enum.TextXAlignment.Center
        outlineControl(renameButton)
        local preview=createBlock("Frame",detail,rect(1,-28,0,130),px(14,80),palette[2],7)
        make("UIStroke",preview,{Color=border.Color,Thickness=1,Transparency=.62})
        local previewTitle=createCaption(preview,t("Preview","Предпросмотр"),rect(1,-24,0,24),px(12,8))
        previewTitle.Font=Enum.Font.GothamBold; previewTitle.TextSize=14
        local function previewRow(label,y)
            local key=createCaption(preview,label,rect(.32,0,0,22),px(12,y))
            key.TextSize=12; key.TextColor3=surfaceTextColor(2)
            local value=createCaption(preview,"—",rect(.68,-24,0,22),rect(.32,12,0,y))
            value.TextSize=12; value.TextXAlignment=Enum.TextXAlignment.Right
            value.TextTruncate=Enum.TextTruncate.AtEnd
            return value
        end
        local previewName=previewRow(t("Name","Имя"),38)
        local previewCreated=previewRow(t("Created","Создан"),66)
        local previewModified=previewRow(t("Modified","Изменён"),94)
        renameMenu=createBlock("Frame",detail,px(132,36),rect(1,-146,0,46),palette[2],6)
        renameMenu.ZIndex=5; renameMenu.Visible=false
        local renameAction=createCaption(renameMenu,t("Rename","Переименовать"),rect(1,0,1,0),px(0,0),field,function()
            renameMenu.Visible=false
            if selected then editing=true; mode="rename"; populate(); editInput:CaptureFocus() end
        end)
        renameAction.ZIndex=6
        editInput=createBlock("TextBox",detail,rect(1,-28,0,36),px(14,92),palette[2],6)
        editInput.TextColor3=surfaceTextColor(1); editInput.ClearTextOnFocus=false; editInput.Visible=false
        local editSave=createCaption(detail,t("Save","Сохранить"),rect(.5,-20,0,34),px(14,144),accent,function()
            if commitEdit then commitEdit() end
        end)
        editSave.TextColor3=foreground(accent); editSave.Visible=false
        local editCancel=createCaption(detail,t("Cancel","Отмена"),rect(.5,-20,0,34),rect(.5,6,0,144),field,function()
            editing=nil; mode=nil; populate()
        end)
        editCancel.Visible=false
        local actionY=246
        local actionGap=8
        local actionWidth=(rightWidth-28-actionGap*2)/3
        local loadButton=createCaption(detail,t("Load","Загрузить"),px(actionWidth,36),px(14,actionY),accent,function()
            if selected and execute(load,selected) then closeFloat() end
        end)
        loadButton.TextColor3=foreground(accent)
        outlineControl(loadButton)
        local duplicateButton=createCaption(detail,t("Duplicate","Дублировать"),px(actionWidth,36),px(14+actionWidth+actionGap,actionY),field,function()
            if selected then editing=true; mode="duplicate"; populate(); editInput:CaptureFocus() end
        end)
        outlineControl(duplicateButton)
        local deleteButton=createCaption(detail,t("Delete","Удалить"),px(actionWidth,36),px(14+(actionWidth+actionGap)*2,actionY),field,function()
            if not selected then return end
            local removing=selected
            self:Confirm(t("Delete configuration?","Удалить конфигурацию?"),removing,function()
                if execute(remove,removing) then self:ShowConfigManager(options) end
            end,t("Delete","Удалить"))
        end)
        deleteButton.BackgroundColor3=field:Lerp(rgb(155,57,65),.23)
        outlineControl(deleteButton)
        local function date(value)
            if type(value)~="number" then return t("Unknown","Неизвестно") end
            return os.date(ru and "%d.%m.%Y %H:%M" or "%Y-%m-%d %H:%M",value)
        end
        populate=function()
            local ok,names=pcall(listNames)
            if not ok or type(names)~="table" then names={} end
            local query=string.lower(search.Text or "")
            local visible={}
            for _,n in ipairs(names) do
                if type(n)=="string" and (query=="" or string.find(string.lower(n),query,1,true)) then
                    table.insert(visible,n)
                end
            end
            local found=false
            for _,n in ipairs(visible) do if n==selected then found=true; break end end
            if not found then selected=visible[1] end
            for _,child in ipairs(list:GetChildren()) do
                if child:IsA("GuiObject") or child:IsA("UIListLayout") then child:Destroy() end
            end
            stack(list,false,4)
            for i,n in ipairs(visible) do
                local row=createCaption(list,n,rect(1,0,0,34),nil,selected==n and palette[3]:Lerp(accent,.2) or field,function()
                    selected=n; editing=nil; mode=nil; renameMenu.Visible=false
                    newMode=false; name.Text=""; name.Visible=false; newSaveButton.Visible=false
                    cancelNewButton.Visible=false; search.Visible=true; addButton.Visible=true
                    populate()
                end)
                row.LayoutOrder=i
                row.TextXAlignment=Enum.TextXAlignment.Left
                row.TextTruncate=Enum.TextTruncate.AtEnd
                row.Font=selected==n and Enum.Font.GothamBold or Enum.Font.GothamMedium
                make("UIPadding",row,{PaddingLeft=UDim.new(0,12),PaddingRight=UDim.new(0,8)})
                if selected==n then
                    row.BackgroundColor3=accent
                    row.TextColor3=foreground(accent)
                end
            end
            if #visible==0 then
                local empty=createCaption(list,query=="" and t("No saved configurations yet.","Сохранённых конфигураций пока нет.") or t("No matching configurations.","Совпадений нет."),
                    rect(1,0,0,46),nil)
                empty.TextWrapped=true; empty.TextColor3=surfaceTextColor(2); empty.TextSize=12
                empty.TextXAlignment=Enum.TextXAlignment.Center
            end
            local hasSelection=selected~=nil
            detailName.Text=hasSelection and selected or t("Select a configuration","Выбери конфигурацию")
            if hasSelection then api:StyleNeonText(detailName) end
            detailHint.Text=hasSelection and t("Saved configuration","Сохранённая конфигурация") or
                t("Choose a saved configuration to view its details.","Выбери сохранённый конфиг, чтобы посмотреть сведения.")
            preview.Visible=hasSelection and not editing
            loadButton.Visible=hasSelection and not editing
            duplicateButton.Visible=hasSelection and not editing
            deleteButton.Visible=hasSelection and not editing
            renameButton.Visible=hasSelection and not editing
            if not hasSelection or editing then renameMenu.Visible=false end
            editInput.Visible=hasSelection and editing==true
            editSave.Visible=hasSelection and editing==true
            editCancel.Visible=hasSelection and editing==true
            if hasSelection then
                local metadata
                if options.Metadata then
                    local metaOk,result=pcall(options.Metadata,selected)
                    if metaOk and type(result)=="table" then metadata=result end
                elseif not options.List then metadata=self:GetProfileMetadata(selected) end
                previewName.Text=selected
                previewCreated.Text=date(type(metadata)=="table" and metadata.createdAt)
                previewModified.Text=date(type(metadata)=="table" and metadata.modifiedAt)
                if editing then
                    detailHint.Text=mode=="rename" and t("Enter a new name","Введи новое имя") or
                        t("Enter a name for the copy","Введи имя для копии")
                    editInput.Text=mode=="duplicate" and (selected..t(" copy"," копия")) or selected
                    editInput.PlaceholderText=t("New name","Новое имя")
                end
            end
        end
        saveNew=function()
            if valid(name.Text) and execute(save,name.Text) then
                selected=name.Text; name.Text=""; newMode=false; name.Visible=false; addButton.Visible=true; newSaveButton.Visible=false
                cancelNewButton.Visible=false; search.Visible=true; editing=nil; mode=nil; populate()
            end
        end
        commitEdit=function()
            local value=editInput.Text
            if valid(value) and value~=selected and execute(mode=="rename" and rename or duplicate,selected,value) then
                selected=value; editing=nil; mode=nil; populate()
            elseif value==selected then
                self:Notify(t("Choose a different name","Укажи другое имя"),3,"Warning")
            end
        end
        local restore=createCaption(box,t("Restore defaults","Восстановить по умолчанию"),rect(1,-32,0,32),rect(0,16,1,-54),field,function()
            if not options.Restore then
                self:Notify(t("No defaults callback provided","Сброс не подключён"),4,"Warning"); return
            end
            self:Confirm(t("Restore defaults?","Восстановить настройки?"),
                t("Current settings will be reset. Saved configs stay intact.","Текущие настройки будут сброшены. Сохранённые конфиги останутся."),function()
                    if execute(options.Restore) then self:ShowConfigManager(options) end
                end,t("Restore","Восстановить"))
        end)
        restore.TextSize=12
        outlineControl(restore)
        search:GetPropertyChangedSignal("Text"):Connect(populate)
        populate()
        for _,entry in ipairs(toolbarButtons) do
            if entry.Kind=="config" then
                state.activeToolbar=entry
                entry.Button.BackgroundColor3=Color3.new(1,1,1)
                UI.SetIconColor(entry.Icon,rgb(20,22,25))
                break
            end
        end
    end
    function api:RequestUnload()
        local ru=lang=="ru"
        api:Confirm(ru and "Выгрузить NineUI?" or "Unload NineUI?",
            ru and "Меню и горячие клавиши отключатся. Профили в памяти будут потеряны. Для повторного открытия потребуется заново запустить скрипт."
            or "The menu and hotkeys will be removed. In-memory profiles will be lost. Run the script again to reopen the menu.",
            function() api:Destroy() end,ru and "Выгрузить" or "Unload")
    end
    function api:ContextMenu(anchor,items)
        local box=popup(anchor,212,12+32*#items)
        for i,v in ipairs(items) do
            createCaption(box,v[1],rect(1,-12,0,29),px(6,6+(i-1)*32),field,function()
                closeFloat()
                v[2]()
            end)
        end
    end

    function api:SetAccent(value)
        accent=value
        if state.borderGradient then
            state.borderGradient.Color=ColorSequence.new({
                ColorSequenceKeypoint.new(0,border.Color),ColorSequenceKeypoint.new(.5,accent),
                ColorSequenceKeypoint.new(1,border.Color)})
        end
        edgeHover(false)
        if stars then UI.SetIconColor(favoriteIcon,rgb(20,22,25)) end
        if active and not stars and search.Text=="" then
            active.Button.BackgroundColor3=accent
            active.Button.TextColor3=foreground(accent)
        end
        for _,s in ipairs(sections) do s.Header.TextColor3=surfaceTextColor(2) s.Rail.BackgroundColor3=accent end
        for _,s in ipairs(sections) do
            if s.StarIcon and s.Favorite then UI.SetIconColor(s.StarIcon,rgb(20,22,25)) end
        end
        for _,c in ipairs(controls) do
            if c.Tinted then c.Paint() end
        end
    end
    function api:SetAnimatedBorders(enabled)
        state.borderEnabled=enabled==true
        if state.borderTween then state.borderTween:Cancel(); state.borderTween=nil end
        if state.borderGradient then state.borderGradient:Destroy(); state.borderGradient=nil end
        if not state.borderEnabled or not motion then return end
        local gradient=make("UIGradient",border,{Color=ColorSequence.new({
            ColorSequenceKeypoint.new(0,border.Color),ColorSequenceKeypoint.new(.5,accent),
            ColorSequenceKeypoint.new(1,border.Color)})})
        state.borderGradient=gradient
        state.borderTween=Tween:Create(gradient,TweenInfo.new(4/state.speed,Enum.EasingStyle.Linear,
            Enum.EasingDirection.InOut,-1,false),{Rotation=360})
        state.borderTween:Play()
    end
    function api:SetThemeTransitions(enabled)
        state.themeTransitions=enabled==true
    end
    function api:SetTheme(name,transition)
        local t=assert(themes[name],"Unknown theme")
        theme=name
        state.activeCustomTheme=nil
        textOverride=nil
        local animated=(transition==nil and state.themeTransitions or transition==true) and motion
        for i=1,3 do palette[i]=Color3.fromHex(t[i]) end
        updateChrome()
        for obj,i in pairs(surfaces) do
            if animated then animate(obj,.22,{BackgroundColor3=palette[i]}) else obj.BackgroundColor3=palette[i] end
        end
        for obj in pairs(fonts) do obj.TextColor3=surfaceTextColor(surfaces[obj] or 2) end
        for label in pairs(neonLabels) do if label.Parent then label.TextColor3=Color3.new(1,1,1) end end
        for obj,i in pairs(surfaces) do if obj:IsA("TextBox") then obj.TextColor3=foreground(palette[i]) end end
        for _,c in ipairs(controls) do if c.Alpha then c.Paint() end end
        search.TextColor3=surfaceTextColor(3)
        UI.SetIconColor(searchIcon,surfaceTextColor(2))
        api:SetAccent(Color3.fromHex(t[4]))
        refresh()
    end
    function api:SetCompact(enabled)
        state.geometry.gap=nil
        state.density=nil
        compact=enabled
        for _,s in ipairs(sections) do s.Stack.Padding=UDim.new(0,compact and 3 or 9) end
        requestSectionLayout()
    end
    function api:SetDensity(name)
        local gaps={Compact=3,Normal=9,Relaxed=15}
        local gap=assert(gaps[name],"Unknown density")
        self:SetCompact(name=="Compact")
        self:SetGeometry({gap=gap})
        state.density=name
    end
    function api:SetColumns(n)
        capacity=math.clamp(math.floor(n),1,3)
        layout()
    end
    function api:SetAnimations(enabled)
        motion=enabled
        if not motion then updateTabIndicator(false) end
        if not motion then titleHover(false) end
        neonMotion(motion)
        if state.borderEnabled then self:SetAnimatedBorders(true) end
        if not motion then
            for _,section in ipairs(sections) do
                if section.FinishCollapse then section.FinishCollapse() end
            end
            if state.tabFade then state.tabFade:Destroy(); state.tabFade=nil end
            if searchTween then
                searchTween:Cancel()
                searchTween=nil
                search.Visible=searchOpen
                layout()
            end
            for tween,entry in pairs(table.clone(activeAnimations)) do
                safe(tween.Cancel,tween)
                activeAnimations[tween]=nil
                pcall(function()
                    for key,value in pairs(entry.properties) do entry.object[key]=value end
                end)
            end
            for _,control in ipairs(controls) do
                if control.Tween then
                    safe(control.Tween.Cancel,control.Tween)
                    control.Tween=nil
                    if control.Paint then safe(control.Paint) end
                end
            end
        end
        for card,setIconMotion in pairs(notificationIconStates) do
            if card.Parent then setIconMotion(motion) else notificationIconStates[card]=nil end
        end
    end
    function api:SetSize(width,height)
        w,h=math.max(320,width),math.max(240,height)
        layout()
    end
    local feed=block("Frame",root,rect(.9,0,0,154),rect(.5,0,1,-168))
    feed.AnchorPoint=Vector2.new(.5,0)
    feed.ZIndex=25
    local constraint=make("UISizeConstraint",feed,{MaxSize=Vector2.new(390,154)})
    local feedLayout=stack(feed,false,7)
    local notices={Side="Right",Vertical="Bottom",Duration=3,Limit=3,Margin=16,Width=340,
        SoundEnabled=true,SoundId="rbxassetid://12221990",SoundVolume=0.18}
    local notificationSound=make("Sound",gui,{Name="NineUINotification"})
    notificationIconStates=setmetatable({},{__mode="k"})
    function api:SetNotifications(config)
        for k,v in pairs(config) do notices[k]=v end
        local right=notices.Side~="Left"
        local bottom=notices.Vertical~="Top"
        notices.Limit=math.clamp(math.floor(notices.Limit),1,6)
        local height=notices.Limit*(state.notificationCards and 73 or 55)
        local m=notices.Margin
        feed.Size=rect(.9,0,0,height)
        constraint.MaxSize=Vector2.new(notices.Width,height)
        feed.AnchorPoint=Vector2.new(right and 1 or 0,bottom and 1 or 0)
        feed.Position=rect(right and 1 or 0,right and -m or m,bottom and 1 or 0,bottom and -m or m)
        feedLayout.VerticalAlignment=bottom and Enum.VerticalAlignment.Bottom or Enum.VerticalAlignment.Top
    end
    api:SetNotifications(opts.Notifications or {})
    local queue,live={},0
    local colors={Error=rgb(233,92,102),Success=rgb(92,210,157),Warning=rgb(255,191,85),Info=rgb(110,174,255)}
    function api:GetNotificationColor(kind)
        local custom=notices["Color"..kind]
        if type(custom)=="string" then
            local ok,c=pcall(Color3.fromHex,custom)
            if ok then return c end
        end
        if kind=="Info" then return accent end
        return colors[kind] or accent
    end
    function api:RenderNotificationCard(parent,kind,message,interactive,onClose,onAction)
        local tint=self:GetNotificationColor(kind)
        local card=createBlock("Frame",parent,rect(1,0,0,66),nil,palette[2],8)
        local outline=make("UIStroke",card,{Color=tint,Transparency=.42,Thickness=1})
        createBlock("Frame",card,px(3,46),px(0,10),tint,2)
        local iconBack=createBlock("Frame",card,px(28,28),px(12,10),palette[3],14)
        local glyphs={Info="i",Success="✓",Warning="!",Error="×"}
        local symbol=createCaption(iconBack,motion and (glyphs[kind] or "i") or "!",UDim2.fromScale(1,1))
        symbol.TextXAlignment=Enum.TextXAlignment.Center; symbol.Font=Enum.Font.GothamBold; symbol.TextSize=17
        symbol.TextColor3=tint
        local symbolScale=make("UIScale",symbol,{Scale=1})
        local iconTween
        local function setIconMotion(enabled)
            if iconTween then iconTween:Cancel(); iconTween=nil end
            symbol.Text=enabled and (glyphs[kind] or "i") or "!"
            symbol.Rotation=0; symbol.TextTransparency=0; symbolScale.Scale=1
            iconBack.Position=px(12,10)
            if not enabled then return end
            if kind=="Info" then
                iconTween=Tween:Create(symbolScale,TweenInfo.new(.8,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Scale=1.12})
            elseif kind=="Success" then
                iconTween=Tween:Create(symbolScale,TweenInfo.new(.55,Enum.EasingStyle.Back,Enum.EasingDirection.Out,-1,true),{Scale=1.14})
            elseif kind=="Warning" then
                iconTween=Tween:Create(iconBack,TweenInfo.new(.36,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Position=px(12,12)})
            else
                iconTween=Tween:Create(symbol,TweenInfo.new(.12,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Rotation=7})
            end
            iconTween:Play()
        end
        notificationIconStates[card]=setIconMotion
        card.Destroying:Once(function()
            if iconTween then iconTween:Cancel(); iconTween=nil end
            notificationIconStates[card]=nil
        end)
        setIconMotion(motion)
        local labels={Info="Информация",Success="Успешно",Warning="Предупреждение",Error="Ошибка"}
        local heading=createCaption(card,lang=="ru" and (labels[kind] or kind) or kind,rect(1,-82,0,20),px(48,7))
        heading.Font=Enum.Font.GothamBold; heading.TextColor3=tint
        local label=createCaption(card,message,rect(1,-82,0,23),px(48,27),nil,onAction)
        label.TextXAlignment=Enum.TextXAlignment.Left
        if interactive then
            local close=createCaption(card,"×",px(24,24),rect(1,-30,0,7),nil,onClose)
            close.TextSize=22; close.Font=Enum.Font.GothamBold
        end
        local track=createBlock("Frame",card,rect(1,-24,0,4),px(12,57),palette[3],2)
        local progress=createBlock("Frame",track,rect(.65,0,1,0),nil,tint,2)
        return card,progress,outline,heading,label
    end
    local function pump()
        if dead or #queue==0 or live>=notices.Limit then return end
        local n=table.remove(queue,1)
        if notices.SoundEnabled and type(notices.SoundId)=="string" and notices.SoundId~="" then
            pcall(function()
                notificationSound.SoundId=notices.SoundId
                notificationSound.Volume=math.clamp(tonumber(notices.SoundVolume) or 0.4,0,1)
                notificationSound.TimePosition=0
                notificationSound:Play()
            end)
        end
        live=live+1
        local done,paused=false,false
        local holder=createBlock("Frame",feed,rect(1,0,0,48))
        local node,progress
        if state.notificationCards then
            local ok,card,bar=pcall(function()
                return api:RenderNotificationCard(holder,n.kind,n.text,false)
            end)
            if ok then node,progress=card,bar; holder.Size=rect(1,0,0,66) end
        end
        if not node then
            node=createBlock("Frame",holder,rect(1,0,0,48),nil,panel,6)
            make("UIStroke",node,{Color=colors[n.kind] or accent,Transparency=.35})
        end
        node.Position=px(notices.Side=="Left" and -65 or 65,0)
        animate(node,.24,{Position=px(0,0)})
        local function finish()
            if done or dead then return end
            done=true
            animate(node,.14,{Position=rect(notices.Side=="Left" and -1 or 1,0,0,0)})
            task.delay(motion and .14/state.speed or 0,function()
                if dead or gui.Parent==nil then return end
                holder:Destroy()
                live=live-1
                pump()
            end)
        end
        if not progress then createCaption(node,n.text,rect(1,-42,1,-4),px(6,0),nil,function()
            if done or dead then return end
            finish()
            if n.action then safe(n.action) end
        end)
        end
        if progress and n.action then
            createCaption(node,"",rect(1,-36,0,50),px(0,0),nil,function() finish(); safe(n.action) end).BackgroundTransparency=1
        end
        createCaption(node,"x",px(30,28),rect(1,-34,0,4),nil,finish)
        local line=progress or createBlock("Frame",node,rect(1,0,0,2),rect(0,0,1,-2),colors[n.kind] or accent)
        node.MouseEnter:Connect(function() paused=true end)
        node.MouseLeave:Connect(function() paused=false end)
        local remaining=n.duration
        local function tickNotice()
            if done or dead or gui.Parent==nil then return end
            if not paused then remaining=remaining-.1 end
            if remaining<=0 then finish() return end
            if motion then
                if progress then line.Size=rect(math.clamp(remaining/n.duration,0,1),0,1,0)
                else line.Size=rect(remaining/n.duration,0,0,2) end
            end
            task.delay(.1,tickNotice)
        end
        task.delay(.1,tickNotice)
    end
    function api:Notify(message,seconds,kind,action)
        if dead or gui.Parent==nil then return end
        local last=state.logs[#state.logs]
        if last and last.text==tostring(message) and os.clock()-last.at<.5 then return end
        local n={text=tostring(message),duration=seconds or notices.Duration,kind=kind or "Info",at=os.clock(),action=action}
        bounded(state.logs,n)
        bounded(queue,n)
        pump()
    end
    function api:EnableNotificationCards(enabled)
        state.notificationCards=enabled==true
        self:SetNotifications({})
    end
    function api:ResetNotificationColors()
        for _,kind in ipairs({"Info","Success","Warning","Error"}) do notices["Color"..kind]=nil end
    end
    function api:CreateNotificationPreview(parent,kind)
        local frame=createBlock("Frame",parent,rect(1,0,1,0))
        local current,lastAppearance
        local function update(newKind)
            if newKind then kind=newKind end
            local appearance=table.concat({kind or "Info",lang,tostring(palette[1]),tostring(palette[2]),
                tostring(palette[3]),tostring(accent),tostring(notices.ColorInfo),tostring(notices.ColorSuccess),
                tostring(notices.ColorWarning),tostring(notices.ColorError)},"|")
            if current and appearance==lastAppearance then return end
            lastAppearance=appearance
            if current then current:Destroy() end
            current=self:RenderNotificationCard(frame,kind or "Info",lang=="ru" and "Пример уведомления" or "Notification preview",false)
            current.Size=rect(1,-16,0,66)
            current.AnchorPoint=Vector2.new(.5,.5)
            current.Position=UDim2.fromScale(.5,.5)
        end
        update()
        state.noticePreviewUpdates=state.noticePreviewUpdates or setmetatable({},{__mode="k"})
        state.noticePreviewUpdates[frame]=update
        frame.Destroying:Once(function() state.noticePreviewUpdates[frame]=nil end)
        return frame,update
    end
    function api:PreviewNotification(kind)
        self:Notify(lang=="ru" and "Пример уведомления" or "Notification preview",notices.Duration,kind or "Info")
    end
    function api:NotificationPosition(position,anchor)
        feed.Position=position
        feed.AnchorPoint=anchor or Vector2.zero
    end
    function api:GetHotkey() return menuKey end
    function api:SetHotkey(key)
        for _,c in ipairs(shortcuts) do assert(c:Get()~=key.Name,"Key in use") end
        menuKey=key
    end
    function api:OnShortcut(key,fn,hold)
        local pressed=false
        listen(Input.InputBegan,function(e,used)
            if dead or gui.Parent==nil or state.loading or state.drop or used or state.close or capture
                or textFocus() or recentTextInput() or e.KeyCode~=key then return end
            pressed=hold==true
            safe(fn,true)
        end)
        if hold then
            local function releaseShortcut()
                if pressed then
                    pressed=false
                    safe(fn,false)
                end
            end
            table.insert(heldShortcuts,releaseShortcut)
            listen(Input.InputEnded,function(e)
                if e.KeyCode==key then releaseShortcut() end
            end)
            listen(Input.WindowFocusReleased,releaseShortcut)
        end
    end
    function api:Diagnostics()
        local activeConnections,activeTasks=0,0
        local mounted={}
        for _,connection in ipairs(connections) do
            if connection.Connected then activeConnections=activeConnections+1 end
        end
        for id,entry in pairs(integrations) do
            table.insert(mounted,id)
            for _,connection in ipairs(entry.connections) do
                if connection.Connected then activeConnections=activeConnections+1 end
            end
            for thread in pairs(entry.tasks) do
                if coroutine.status(thread)~="dead" then activeTasks=activeTasks+1 end
            end
        end
        table.sort(mounted)
        return {controls=#controls,sections=#sections,tabs=#pages,connections=activeConnections,
            tasks=activeTasks,integrations=mounted,uptime=os.clock()-state.started,
            changes=state.changes,errors=state.errors,notifications=state.logs}
    end
    function api:ShowDiagnostics()
        local d=self:Diagnostics()
        local environment=UI.GetCapabilities()
        local unavailable={}
        for name,available in pairs(environment) do
            if not available then table.insert(unavailable,name) end
        end
        table.sort(unavailable)
        local format=lang=="ru" and "Вкладки: %d  Разделы: %d  Элементы: %d\nСоединения: %d  Ошибки: %d\nНедоступные API: %s"
            or "Tabs: %d  Sections: %d  Controls: %d\nConnections: %d  Errors: %d\nUnavailable APIs: %s"
        local text=string.format(format,tonumber(d.tabs) or 0,tonumber(d.sections) or 0,tonumber(d.controls) or 0,
            tonumber(d.connections) or 0,#d.errors,#unavailable>0 and table.concat(unavailable,", ") or (lang=="ru" and "нет" or "none"))
        text=text.."\n"..(lang=="ru" and "Задачи: " or "Tasks: ")..tostring(d.tasks)
            ..(lang=="ru" and "  Интеграции: " or "  Integrations: ")
            ..(#d.integrations>0 and table.concat(d.integrations,", ") or (lang=="ru" and "нет" or "none"))
        if #d.errors>0 then
            text=text.."\n\n"..(lang=="ru" and "Последние ошибки" or "Recent errors")
            for i=math.max(1,#d.errors-4),#d.errors do
                text=text.."\n• "..tostring(d.errors[i]):gsub("[\r\n]+"," "):sub(1,240)
            end
        end
        local box=popup(nil,480,330)
        state.modal=true
        local title=createCaption(box,lang=="ru" and "Диагностика" or "Diagnostics",rect(1,-36,0,32),px(18,12))
        title.TextSize=17
        title.TextColor3=surfaceTextColor(2)
        local details=scroll(box,rect(1,-36,1,-108),px(18,52))
        local label=createCaption(details,text,rect(1,-10,0,0),px(0,0))
        label.AutomaticSize=Enum.AutomaticSize.Y
        label.TextWrapped=true
        label.TextTruncate=Enum.TextTruncate.None
        label.TextYAlignment=Enum.TextYAlignment.Top
        label.TextColor3=surfaceTextColor(2)
        createCaption(box,lang=="ru" and "Закрыть" or "Close",rect(1,-36,0,34),rect(0,18,1,-48),field,closeFloat)
    end
    local function replay(from,to,index)
        local change=table.remove(from)
        if not change then return end
        state.replay=true
        safe(change[1].Set,change[1],change[index])
        state.replay=false
        bounded(to,change)
    end
    function api:Undo() replay(state.undo,state.redo,2) end
    function api:Redo() replay(state.redo,state.undo,3) end
    function api:ResetLayout()
        x,y=nil,nil
        w,h=opts.Width or 1280,opts.Height or 720
        state.focus,state.filter=nil,nil
        for i,s in ipairs(sections) do s.Column=nil s.Closed=false s.Pinned=false s.Frame.LayoutOrder=2*i end
        for i,p in ipairs(pages) do p.Button.LayoutOrder=2*i end
        layout()
        refresh()
    end
    function api:Filter(predicate)
        api:BuildAll()
        state.filter=predicate
        refresh()
    end
    function api:LockLayout(v) state.lock=v; refresh() end
    function api:SetStyle(name)
        local spec=assert(({Modern={8,13,5},Classic={1,13,4},Minimal={4,13,3},Compact={4,12,1},Soft={12,14,9}})[name])
        state.style=name
        state.geometry.radius=nil
        state.geometry.text=nil
        state.geometry.gap=nil
        state.density=nil
        state.titleSize=nil
        customTextSize=spec[2]
        for obj in pairs(surfaces) do
            local corner=obj:FindFirstChildOfClass("UICorner")
            if corner then corner.CornerRadius=UDim.new(0,corner:GetAttribute("NineUISectionShape") or spec[1]) end
        end
        for obj in pairs(fonts) do if obj~=bar then obj.TextSize=spec[2] end end
        for _,s in ipairs(sections) do s.Stack.Padding=UDim.new(0,spec[3]) end
        refresh()
    end
    function api:SetPerformance(name)
        state.performance=name
        if name=="Potato" then api:SetAnimations(false) end
        state.interval=({Quality=.1,Balanced=.25,Potato=1})[name]
    end
    function api:Every(fn)
        local stopped=false
        local function step()
            if dead or stopped then return end
            if win.Visible and not collapsed then safe(fn) end
            task.delay(state.interval or .25,step)
        end
        step()
        return function() stopped=true end
    end
    function api:AutoSave(name)
        state.seq=(state.seq or 0)+1
        state.autosave=name and function()
            state.seq=state.seq+1
            local seq=state.seq
            task.delay(1,function()
                if not dead and seq==state.seq and state.autosave then api:SaveProfile(name) end
            end)
        end or nil
    end
    function api:CopyProfile(src,dst,move)
        profiles[dst]=assert(profiles[src],"Unknown profile")
        if not move and src~=dst then
            local ok,data=pcall(function() return JSON:JSONDecode(profiles[dst]) end)
            if ok and type(data)=="table" then
                local now=os.time()
                data._meta={createdAt=now,modifiedAt=now}
                profiles[dst]=JSON:JSONEncode(data)
            end
        end
        if opts.Store then safe(opts.Store,dst,profiles[dst]) end
        if move and src~=dst then api:DeleteProfile(src) end
    end
    function api:Backup(name) return state.saved[name] end
    function api:Diff(name)
        assert(profiles[name],"Unknown profile")
        local a=JSON:JSONDecode(profiles[name]).values
        local b=JSON:JSONDecode(api:Export()).values
        local list={}
        for k,v in pairs(b) do if JSON:JSONEncode(v)~=JSON:JSONEncode(a[k]) then table.insert(list,k) end end
        return list
    end

    -- Optional project landing page. It lives inside the window, outside the tab list.
    function api:ConfigureHome(options)
        assert(type(options)=="table","Expected home options")
        state.homeOptions=options
        bar.Size=px(math.min(280,math.max(100,#tostring(opts.Title or "NineUI")*15+14)),44)
        if not state.homeTitle then
            local label=createCaption(bar,bar.Text,UDim2.fromScale(1,1),UDim2.fromScale(0,.5))
            label.AnchorPoint=Vector2.new(0,.5)
            label.TextSize=23
            label.Font=Enum.Font.GothamBold
            label.BackgroundTransparency=1
            bar.TextTransparency=1
            state.homeTitle=label
            state.homeTitleScale=make("UIScale",label,{Scale=1})
            if opts.TitleNeon~=false then self:StyleNeonText(label) end
            bar:GetPropertyChangedSignal("Text"):Connect(function() label.Text=bar.Text end)
        end
        if state.homeFrame then state.homeFrame:Destroy(); state.homeFrame=nil end
        return self
    end
    function api:HideHome()
        if not state.homeVisible then return end
        state.homeVisible=false
        if layout then layout() end
        if state.homeFrame then state.homeFrame.Visible=false end
        content.Visible=true
        updateScrollbar()
    end
    function api:ShowHome()
        local o=state.homeOptions
        if not o or dead then return false end
        if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(win) then GuiService.SelectedObject=nil end
        if not state.homeFrame then
            local home=scroll(body,rect(1,-10,1,-114),px(10,66))
            state.homeFrame=home
            home.ZIndex=10
            home.ScrollBarThickness=4
            local hero=block("Frame",home,rect(1,-4,0,205),px(2,12),palette[2],10)
            make("UIStroke",hero,{Color=border.Color,Transparency=.55})
            local function homeText(parent,value,size,pos,font,textSize)
                local label=caption(parent,tostring(value or ""),size,pos)
                label.BackgroundTransparency=1
                label.TextColor3=surfaceTextColor(2)
                label.TextXAlignment=Enum.TextXAlignment.Left
                label.Font=font or Enum.Font.GothamMedium
                label.TextSize=textSize or 14
                label.ZIndex=11
                return label
            end
            local eyebrow=homeText(hero,lang=="ru" and "ДОБРО ПОЖАЛОВАТЬ" or "WELCOME",
                rect(1,-40,0,22),px(20,14),Enum.Font.GothamBold,12)
            eyebrow.TextColor3=accent
            local heading=homeText(hero,o.Title or opts.Title or "NineUI",rect(1,-40,0,45),px(20,38),Enum.Font.GothamBold,30)
            self:StyleNeonText(heading,true)
            homeText(hero,o.Subtitle or "",rect(1,-40,0,27),px(20,85),Enum.Font.GothamMedium,16)
            local description=homeText(hero,o.Description or "",rect(1,-40,0,65),px(20,119),nil,14)
            description.TextWrapped=true
            description.TextYAlignment=Enum.TextYAlignment.Top
            local y=229
            local entries=o.Details or {
                {lang=="ru" and "Автор" or "Author",o.Creator or "—"},
                {lang=="ru" and "Версия" or "Version",o.Version or "—"},
            }
            local details=block("Frame",home,rect(1,-4,0,42+#entries*25),px(2,y),palette[2],10)
            make("UIStroke",details,{Color=border.Color,Transparency=.55})
            homeText(details,lang=="ru" and "О скрипте" or "About this script",rect(1,-32,0,26),px(16,8),Enum.Font.GothamBold,16)
            for i,entry in ipairs(entries) do
                homeText(details,tostring(entry[1]).."  /  "..tostring(entry[2]),rect(1,-32,0,23),px(16,12+i*25))
            end
            y=y+54+#entries*25
            local cards=o.Cards or {}
            state.homeCardRefs={}
            for first=1,#cards,2 do
                local left,right=cards[first],cards[first+1]
                local leftRows=left.Rows or {}
                local rightRows=right and right.Rows or {}
                local rows=math.max(#leftRows,#rightRows)
                local cardHeight=42+rows*24
                local holder=block("Frame",home,rect(1,-4,0,cardHeight),px(2,y),nil)
                local function drawCard(data,column)
                    if not data then return end
                    local card=block("Frame",holder,rect(.5,-6,1,0),px(column==1 and 0 or 6,0),palette[2],9)
                    make("UIStroke",card,{Color=border.Color,Transparency=.55})
                    homeText(card,data.Title or "",rect(1,-28,0,25),px(14,7),Enum.Font.GothamBold,14)
                    local values={}
                    for i,row in ipairs(data.Rows or {}) do
                        local label,value=tr(tostring(row.Label or row[1] or "")),tr(tostring(row.Value or row[2] or ""))
                        local line=homeText(card,label,rect(.52,-16,0,21),px(14,31+(i-1)*24),Enum.Font.GothamMedium,12)
                        local valueLabel=homeText(card,value,rect(.48,-26,0,21),rect(.52,0,0,31+(i-1)*24),Enum.Font.GothamMedium,12)
                        valueLabel.TextXAlignment=Enum.TextXAlignment.Right
                        values[i]=valueLabel
                    end
                    state.homeCardRefs[data.ID or data.Id or tostring(data.Title)]=values
                end
                drawCard(left,1); drawCard(right,2)
                y=y+cardHeight+10
            end
            local guide=block("Frame",home,rect(1,-4,0,100),px(2,y),palette[2],10)
            make("UIStroke",guide,{Color=border.Color,Transparency=.55})
            homeText(guide,lang=="ru" and "Начало работы" or "Getting started",rect(1,-32,0,26),px(16,8),Enum.Font.GothamBold,16)
            homeText(guide,o.Hint or (lang=="ru" and "Выбери вкладку выше." or "Select a tab above to explore."),rect(1,-32,0,23),px(16,34))
            local action=caption(guide,o.ActionText or (lang=="ru" and "Открыть" or "Open"),
                px(130,27),px(16,65),field,function()
                    if o.OnAction then o.OnAction()
                    elseif o.OpenTab then
                        for _,page in ipairs(pages) do if page.Name==o.OpenTab then page:Select(); return end end
                    elseif pages[1] then pages[1]:Select() end
                end)
            action.ZIndex=11
            home.CanvasSize=px(0,y+112)
        end
        state.homeVisible=true
        if layout then layout() end
        state.homeFrame.Visible=true
        content.Visible=false
        scrollRail.Visible=false
        refresh()
        return true
    end
    function api:SetHomeCard(id,rows)
        assert(type(id)=="string" and type(rows)=="table","Expected card ID and rows")
        local options=state.homeOptions
        assert(options and type(options.Cards)=="table","Home cards have not been configured")
        local card
        for _,entry in ipairs(options.Cards) do
            if (entry.ID or entry.Id)==id then card=entry break end
        end
        assert(card,"Unknown home card: "..id)
        card.Rows=rows
        local labels=state.homeCardRefs and state.homeCardRefs[id]
        if labels then
            for i,label in ipairs(labels) do
                local row=rows[i]
                if row then label.Text=tr(tostring(row.Value or row[2] or "")) end
            end
        end
        return self
    end

    -- Explicit startup barrier. A project can append yielding initializers.
    function api:Start(jobs)
        assert(not dead and not state.loading,"Window unavailable")
        state.loading=true
        win.Visible=false
        if opts.StartupSound then
            local sound=make("Sound",gui,{Name="NineUIStartup",SoundId="rbxassetid://12221990",Volume=.16,PlaybackSpeed=.9})
            pcall(function() sound:Play() end)
            task.delay(8,function() sound:Destroy() end)
        end
        local card=createBlock("Frame",root,rect(.86,0,0,168),UDim2.fromScale(.5,.5),palette[2],8)
        card.AnchorPoint=Vector2.new(.5,.5)
        card.ZIndex=60
        make("UISizeConstraint",card,{MaxSize=Vector2.new(368,168)})
        make("UIStroke",card,{Color=accent,Thickness=1})
        local ring=createBlock("Frame",card,px(44,44),rect(.5,-22,0,20))
        for i=1,12 do
            local angle=i*math.pi/6
            local dot=createBlock("Frame",ring,px(5,5),px(20+18*math.cos(angle),20+18*math.sin(angle)),accent,3)
            dot.BackgroundTransparency=i/15
        end
        local spin
        if motion then
            spin=Tween:Create(ring,TweenInfo.new(.86/state.speed,Enum.EasingStyle.Linear,Enum.EasingDirection.InOut,-1),{Rotation=360})
            spin:Play()
        end
        local title=createCaption(card,opts.Title or "NineUI",rect(1,-32,0,26),px(16,70))
        title.TextSize=26
        title.Font=Enum.Font.GothamBold
        api:StyleNeonText(title)
        title.TextXAlignment=Enum.TextXAlignment.Center
        title.TextColor3=surfaceTextColor(2)
        local label=createCaption(card,"",rect(1,-40,0,22),px(20,101))
        label.TextColor3=title.TextColor3
        local track=createBlock("Frame",card,rect(1,-40,0,5),px(20,134),palette[3],3)
        local fill=createBlock("Frame",track,px(0,5),nil,accent,3)
        local stages={}
        for _,page in ipairs(pages) do
            if not opts.LazyTabs or (page==active and not (state.homeOptions and state.homeOptions.OpenOnStart~=false)) then
                table.insert(stages,{page.Name,function() page:Build() end})
            end
        end
        for _,job in ipairs(jobs or {}) do table.insert(stages,job) end
        table.insert(stages,{lang=="ru" and "Размещение" or "Layout",function() layout() translate() refresh() end})
        local function prepare()
            for i,job in ipairs(stages) do
                if dead then return end
                label.Text=tr(job[1]).."   "..(i-1).." / "..#stages
                task.wait()
                if dead then return end
                job[2]()
                if dead then return end
                fill.Size=UDim2.fromScale(i/#stages,1)
            end
            label.Text=lang=="ru" and "Готово   100%" or "Ready   100%"
            task.wait()
        end
        local ok,err=pcall(prepare)
        if spin then spin:Cancel() end
        state.loading=false
        if dead then return false,"Window destroyed during startup" end
        card:Destroy()
        if not ok then
            bounded(state.errors,tostring(err))
            warn(err)
            api:Notify(lang=="ru" and "Ошибка загрузки. Проверьте Output." or "Loading failed. Check Output.",6,"Error")
            return false,err
        end
        win.Visible=true
        if motion then
            local reveal=createBlock("Frame",win,UDim2.fromScale(1,1),nil,palette[1])
            reveal.ZIndex=40
            reveal.BackgroundTransparency=.78
            local tween=Tween:Create(reveal,TweenInfo.new(.25,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{BackgroundTransparency=1})
            tween.Completed:Once(function() reveal:Destroy() end)
            tween:Play()
        end
        if state.homeOptions and state.homeOptions.OpenOnStart~=false then self:ShowHome() end
        if opts.ReleaseNotice~=false and not releaseNoticeSeen() then self:ShowReleaseNotes() end
        return true
    end

    function api:BuildAll()
        for _,p in ipairs(pages) do p:Build() end
    end
    function api:SetLanguage(code)
        assert(code=="ru" or code=="en")
        lang=code
        translate()
        refresh()
    end
    search.FocusLost:Connect(function(enter)
        if not enter or search.Text=="" then return end
        refresh()
        local match
        for _,c in ipairs(controls) do
            if c.Run and c.Row.Visible then
                if match then
                    api:Notify(lang=="ru" and "Уточни запрос" or "Refine the search")
                    return
                end
                match=c
            end
        end
        if match then match.Run() end
    end)
    function api:Palette(localOnly)
        if hideToolbar then return end
        setSearchOpen(true)
        state.localOnly,state.filter,state.focus=localOnly,nil,nil
        api:SetVisible(true)
        collapsed=false
        body.Visible=true
        grip.Visible=not opts.FixedWindow
        layout()
        api:BuildAll()
        stars=false
        search.Text=""
        search:CaptureFocus()
        refresh()
    end
    function api:SetScale(v)
        scale=math.clamp(v,.7,1.4)
        zoom.Scale=scale
        layout()
    end
    function api:SetFont(name)
        local font=Enum.Font[name]
        assert(font,"Unknown font")
        face=font
        for obj in pairs(fonts) do if obj~=bar then obj.Font=face end end
        bar.Font=Enum.Font.GothamBold
        refresh()
    end
    function api:DynamicWatermark(provider,seconds)
        local token={}
        state.clock=token
        local function sample()
            if dead or state.clock~=token then return end
            if mark.Visible then mark.Text=tostring(provider()) end
            task.delay(math.max(.1,seconds or 1),sample)
        end
        sample()
        return function() if state.clock==token then state.clock=nil end end
    end
    function api:Watermark(enabled,title)
        mark.Text=title or "NineUI   /   0.5"
        mark.Visible=enabled
    end
    local stripe=block("Frame",win,rect(1,-30,0,3),px(15,1),rgb(255,255,255),2)
    local gradient=make("UIGradient",stripe,{})
    stripe.Visible=false
    function api:Gradient(enabled,a,b,angle)
        assert(typeof(a)=="Color3" and typeof(b)=="Color3","Expected gradient colors")
        assert(type(angle)=="number","Expected gradient angle")
        gradient.Color=ColorSequence.new(a,b)
        gradient.Rotation=angle
        stripe.Visible=enabled
        state.gradient={enabled=enabled==true,start=a:ToHex(),finish=b:ToHex(),angle=angle}
    end
    function api:Surface(index,color,transition)
        assert(type(index)=="number" and index%1==0 and index>=1 and index<=3,"Invalid surface")
        assert(typeof(color)=="Color3","Expected surface color")
        palette[index]=color
        updateChrome()
        local animated=(transition==nil and state.themeTransitions or transition==true) and motion
        for obj,i in pairs(surfaces) do
            if i==index then
                if animated then animate(obj,.22,{BackgroundColor3=color}) else obj.BackgroundColor3=color end
                if obj:IsA("TextBox") or obj:IsA("TextButton") then obj.TextColor3=surfaceTextColor(index) end
            end
        end
        if index==2 then
            for obj in pairs(fonts) do if not surfaces[obj] then obj.TextColor3=surfaceTextColor(2) end end
            for label in pairs(neonLabels) do if label.Parent then label.TextColor3=Color3.new(1,1,1) end end
        elseif index==3 then
            search.TextColor3=surfaceTextColor(3)
            UI.SetIconColor(searchIcon,surfaceTextColor(2))
        end
        api:SetAccent(accent)
        refresh()
    end
    function api:SetSurfaceOpacity(index,opacity)
        assert(type(index)=="number" and index%1==0 and index>=1 and index<=3,"Invalid surface")
        assert(type(opacity)=="number" and opacity==opacity and opacity>=0 and opacity<=1,"Invalid opacity")
        surfaceOpacity[index]=opacity
        if index==1 then state.geometry.opacity=nil end
        for obj,i in pairs(surfaces) do
            if i==index then obj.BackgroundTransparency=1-opacity end
        end
        if index==1 then updateChrome() end
    end
    function api:SetTextColor(color)
        assert(color==nil or typeof(color)=="Color3","Expected text color")
        textOverride=color
        for obj in pairs(fonts) do obj.TextColor3=surfaceTextColor(surfaces[obj] or 2) end
        for label in pairs(neonLabels) do if label.Parent then label.TextColor3=Color3.new(1,1,1) end end
        for obj,i in pairs(surfaces) do
            if obj:IsA("TextBox") then obj.TextColor3=surfaceTextColor(i) end
        end
        search.TextColor3=surfaceTextColor(3)
        UI.SetIconColor(searchIcon,surfaceTextColor(2))
        api:SetAccent(accent)
        refresh()
    end
    function api:ThemeSnapshot()
        return {palette[1],palette[2],palette[3],accent}
    end
    function api:GetWindowBounds()
        local viewport=root.AbsoluteSize
        local pos=win.AbsolutePosition-root.AbsolutePosition
        local size=win.AbsoluteSize
        return {Position=pos,Size=size,Viewport=viewport}
    end
    function api:Center()
        x,y=nil,nil
        layout()
    end
    function api:GetAppearance()
        local radii={Modern=8,Classic=1,Minimal=4,Compact=4,Soft=12}
        return {Colors=self:ThemeSnapshot(),Radius=state.geometry.radius or radii[state.style] or 10,
            TextSize=customTextSize or 13,Font=face,Border=border.Color,BorderWidth=border.Thickness,
            Opacity=1-win.BackgroundTransparency,Scale=scale,Pattern=patternName,
            Image=backgroundAsset,ImageOpacity=backgroundOpacity}
    end
    function api:ApplyPalette(colors)
        for i=1,3 do api:Surface(i,colors[i]) end
        api:SetAccent(colors[4])
    end
    local function themeSnapshot()
        return {
            schema=1,base=theme,
            colors={palette[1]:ToHex(),palette[2]:ToHex(),palette[3]:ToHex(),accent:ToHex()},
            textColor=textOverride and textOverride:ToHex() or nil,
            borderColor=border.Color:ToHex(),borderWidth=border.Thickness,
            opacity={surfaceOpacity[1],surfaceOpacity[2],surfaceOpacity[3]},
            windowOpacity=1-win.BackgroundTransparency
        }
    end
    local function validateTheme(data)
        assert(type(data)=="table" and data.schema==1 and themes[data.base] and type(data.colors)=="table","Invalid theme")
        local function color(value)
            assert(type(value)=="string" and value:match("^%x%x%x%x%x%x$"),"Invalid theme color")
        end
        for i=1,4 do color(data.colors[i]) end
        if data.textColor~=nil then color(data.textColor) end
        color(data.borderColor)
        assert(type(data.borderWidth)=="number" and data.borderWidth>=0 and data.borderWidth<=5,"Invalid theme border")
        assert(type(data.opacity)=="table","Invalid theme opacity")
        for i=1,3 do
            local value=data.opacity[i]
            assert(type(value)=="number" and value==value and value>=0 and value<=1,"Invalid theme opacity")
        end
        assert(type(data.windowOpacity)=="number" and data.windowOpacity==data.windowOpacity
            and data.windowOpacity>=0 and data.windowOpacity<=1,"Invalid window opacity")
        return {
            schema=1,base=data.base,colors=table.clone(data.colors),textColor=data.textColor,
            borderColor=data.borderColor,borderWidth=data.borderWidth,opacity=table.clone(data.opacity),
            windowOpacity=data.windowOpacity
        }
    end
    local function validThemeName(name)
        if type(name)~="string" or #name==0 or #name>80 or name:find("[%c]") then return false end
        local ok,length=pcall(utf8.len,name)
        return ok and length~=nil
    end
    local function themePath(name)
        local encoded=name:gsub(".",function(char) return string.format("%02x",string.byte(char)) end)
        return "NineUI/themes/"..encoded..".json"
    end
    local function storeTheme(name,data)
        if opts.ThemeStore then
            local ok,result,reason=pcall(opts.ThemeStore,name,data)
            if not ok then return false,tostring(result) end
            if result==false then return false,tostring(reason or "Theme store failed") end
            return true,"adapter"
        end
        if type(writefile)~="function" or type(isfolder)~="function" or type(makefolder)~="function" then
            return true,"memory"
        end
        local ok,reason=pcall(function()
            if not isfolder("NineUI") then makefolder("NineUI") end
            if not isfolder("NineUI/themes") then makefolder("NineUI/themes") end
            local path=themePath(name)
            if data==nil then
                local remove=delfile or deletefile
                assert(type(remove)=="function","Theme deletion is unavailable")
                if type(isfile)~="function" or isfile(path) then remove(path) end
            else
                writefile(path,data)
            end
        end)
        if not ok then return false,tostring(reason) end
        return true,"file"
    end
    function api:SavedThemes()
        local found={}
        for name in pairs(state.customThemes) do found[name]=true end
        if opts.ThemeList then
            local ok,names=pcall(opts.ThemeList)
            if ok and type(names)=="table" then
                for _,name in ipairs(names) do if validThemeName(name) then found[name]=true end end
            end
        elseif not opts.ThemeStore and type(listfiles)=="function" and type(isfolder)=="function" then
            local ok,files=pcall(function()
                if not isfolder("NineUI/themes") then return {} end
                return listfiles("NineUI/themes")
            end)
            if ok and type(files)=="table" then
                for _,path in ipairs(files) do
                    local encoded=type(path)=="string" and path:match("([^/\\]+)%.json$")
                    if encoded and #encoded%2==0 and encoded:match("^%x+$") then
                        local name=encoded:gsub("%x%x",function(pair) return string.char(tonumber(pair,16)) end)
                        if validThemeName(name) then found[name]=true end
                    end
                end
            end
        end
        local result={}
        for name in pairs(found) do table.insert(result,name) end
        table.sort(result)
        return result
    end
    local function getSavedTheme(name)
        local data=state.customThemes[name]
        if not data then
            local ok,raw
            if opts.ThemeFetch then
                ok,raw=pcall(opts.ThemeFetch,name)
            elseif not opts.ThemeStore and type(readfile)=="function" then
                ok,raw=pcall(readfile,themePath(name))
            end
            if ok and type(raw)=="string" then
                local parsed,decoded=pcall(function() return validateTheme(JSON:JSONDecode(raw)) end)
                if not parsed then return nil,tostring(decoded) end
                data=decoded
                state.customThemes[name]=data
            elseif ok==false and opts.ThemeFetch then
                return nil,tostring(raw)
            end
        end
        if not data then return nil,"Unknown saved theme" end
        return validateTheme(data)
    end
    function api:SaveTheme(name)
        assert(validThemeName(name),"Invalid theme name")
        local data=themeSnapshot()
        local encoded=JSON:JSONEncode(data)
        local ok,reason=storeTheme(name,encoded)
        if not ok then return false,reason end
        state.customThemes[name]=data
        if state.themeListRefresh then state.themeListRefresh() end
        return true,reason
    end
    function api:ExportTheme(name)
        local data
        if name then
            assert(validThemeName(name),"Invalid theme name")
            local reason
            data,reason=getSavedTheme(name)
            assert(data,reason)
        else
            data=themeSnapshot()
        end
        local copy=validateTheme(data)
        copy.name=name
        return JSON:JSONEncode(copy)
    end
    function api:ImportTheme(raw,name)
        assert(type(raw)=="string","Expected theme JSON")
        local decoded=JSON:JSONDecode(raw)
        local themeName=name or (type(decoded)=="table" and decoded.name)
        assert(validThemeName(themeName),"Invalid theme name")
        local data=validateTheme(decoded)
        local ok,reason=storeTheme(themeName,JSON:JSONEncode(data))
        if not ok then return false,reason end
        state.customThemes[themeName]=data
        if state.themeListRefresh then state.themeListRefresh() end
        return true,reason
    end
    function api:DeleteTheme(name)
        assert(validThemeName(name),"Invalid theme name")
        local ok,reason=storeTheme(name,nil)
        if not ok then return false,reason end
        state.customThemes[name]=nil
        if state.activeCustomTheme==name then state.activeCustomTheme=nil end
        if state.themeListRefresh then state.themeListRefresh() end
        return true
    end
    function api:ApplySavedTheme(name,transition)
        assert(validThemeName(name),"Invalid theme name")
        local data,reason=getSavedTheme(name)
        if not data then return false,reason end
        self:SetTheme(data.base,transition)
        for i=1,3 do self:Surface(i,Color3.fromHex(data.colors[i]),transition) end
        self:SetAccent(Color3.fromHex(data.colors[4]))
        self:SetBorder(Color3.fromHex(data.borderColor),data.borderWidth)
        for i=1,3 do self:SetSurfaceOpacity(i,data.opacity[i]) end
        self:SetGeometry({opacity=data.windowOpacity})
        self:SetTextColor(data.textColor and Color3.fromHex(data.textColor) or nil)
        state.activeCustomTheme=name
        if state.settingsRefresh then state.settingsRefresh() end
        return true
    end
    function api:PreviewTheme(name)
        local old,colors,oldText=theme,api:ThemeSnapshot(),textOverride
        api:SetTheme(name)
        return function() api:SetTheme(old); api:ApplyPalette(colors); api:SetTextColor(oldText) end
    end
    function api:PreviewThemeWithConfirmation(name)
        closeFloat()
        local revert=self:PreviewTheme(name)
        local accepted=false
        local box=popup(nil,424,202,function()
            if not accepted and not dead then revert() end
            if state.settingsRefresh and not dead then state.settingsRefresh() end
        end)
        state.modal=true
        local title=createCaption(box,lang=="ru" and "Предпросмотр темы" or "Theme preview",rect(1,-36,0,32),px(18,12))
        title.TextSize=17
        title.TextColor3=surfaceTextColor(2)
        local info=createCaption(box,lang=="ru" and "Сохранить эту тему?" or "Keep this theme?",rect(1,-36,0,80),px(18,45))
        info.TextWrapped=true
        info.TextColor3=surfaceTextColor(2)
        createCaption(box,lang=="ru" and "Отменить" or "Revert",rect(.5,-24,0,34),px(16,151),field,closeFloat)
        createCaption(box,lang=="ru" and "Сохранить" or "Keep",rect(.5,-24,0,34),rect(.5,8,0,151),field,function()
            accepted=true
            closeFloat()
        end)
    end
    function api:SetGeometry(spec)
        for key,value in pairs(spec) do
            if key=="gap" or key=="radius" or key=="text" or key=="stripe" or key=="opacity" or key=="border" then
                assert(type(value)=="number" and value==value and math.abs(value)<math.huge,"Invalid geometry value: "..key)
            end
        end
        for _,key in ipairs({"gap","radius","text","stripe","opacity","border"}) do
            if spec[key]~=nil then state.geometry[key]=spec[key] end
        end
        if spec.gap then
            state.density=nil
            for _,s in ipairs(sections) do s.Stack.Padding=UDim.new(0,spec.gap) end
            requestSectionLayout()
        end
        if spec.radius then
            for obj in pairs(surfaces) do
                local corner=obj:FindFirstChildOfClass("UICorner")
                if corner then corner.CornerRadius=UDim.new(0,corner:GetAttribute("NineUISectionShape") or spec.radius) end
            end
        end
        if spec.text then
            customTextSize=spec.text
            for obj in pairs(fonts) do if obj~=bar then obj.TextSize=spec.text end end
        end
        if spec.text then state.titleSize=math.max(16,spec.text+3) end
        for _,s in ipairs(sections) do s.Header.TextSize=state.titleSize or 16 end
        if spec.stripe then stripe.Size=rect(1,-30,0,spec.stripe) end
        if spec.opacity then win.BackgroundTransparency=1-spec.opacity; updateChrome() end
        if spec.border then
            border.Thickness=spec.border
            for stroke in pairs(componentBorders) do
                if stroke.Parent then stroke.Thickness=spec.border else componentBorders[stroke]=nil end
            end
        end
    end
    function api:SetWatermarkStyle(spec)
        if spec.offset then mark.Position=spec.offset end
        if spec.width then mark.Size=px(spec.width,30) end
        if spec.color then mark.TextColor3=spec.color end
        if spec.opacity then mark.BackgroundTransparency=1-spec.opacity end
        if spec.fontSize then mark.TextSize=spec.fontSize end
    end
    handle(mark,function(start)
        local pos=mark.AbsolutePosition
        return function(p)
            mark.AnchorPoint=Vector2.zero
            mark.Position=px(math.clamp(pos.X+p.X-start.X,0,math.max(0,root.AbsoluteSize.X-mark.AbsoluteSize.X)),
                math.clamp(pos.Y+p.Y-start.Y,0,math.max(0,root.AbsoluteSize.Y-mark.AbsoluteSize.Y)))
        end
    end)
    function api:SaveProfile(name)
        state.profile=name
        state.saved[name]={backup=profiles[name],time=os.time()}
        local previous=profiles[name]
        if not previous and opts.Fetch then
            local ok,raw=pcall(opts.Fetch,name)
            if ok then previous=raw end
        end
        local meta
        if previous then
            local ok,data=pcall(function() return JSON:JSONDecode(previous) end)
            if ok and type(data)=="table" then meta=data._meta end
        end
        local data=JSON:JSONDecode(api:Export())
        local now=os.time()
        data._meta={createdAt=type(meta)=="table" and meta.createdAt or now,modifiedAt=now}
        profiles[name]=JSON:JSONEncode(data)
        if opts.Store then safe(opts.Store,name,profiles[name]) end
        api:Notify((lang=="ru" and "Сохранено · " or "Saved · ")..name)
    end
    function api:GetProfileMetadata(name)
        local raw=profiles[name]
        if not raw and opts.Fetch then raw=opts.Fetch(name) end
        if not raw then return nil end
        local ok,data=pcall(function() return JSON:JSONDecode(raw) end)
        if ok and type(data)=="table" and type(data._meta)=="table" then return table.clone(data._meta) end
    end
    function api:LoadProfile(name)
        if not profiles[name] and opts.Fetch then profiles[name]=opts.Fetch(name) end
        if profiles[name] then state.profile=name api:Import(profiles[name]) api:Notify(name)
        else api:Notify(lang=="ru" and "Профиль пуст" or "Empty profile") end
    end
    function api:DeleteProfile(name)
        profiles[name]=nil
        if opts.Store then safe(opts.Store,name,nil) end
        api:Notify(lang=="ru" and "Профиль очищен" or "Profile cleared")
    end

    function api:Profiles()
        local result={}
        for name in pairs(profiles) do result[#result+1]=name end
        table.sort(result)
        return result
    end
    function api:Export(options)
        api:BuildAll()
        local data={borderWidth=border.Thickness,borderColor=border.Color:ToHex(),notifications=notices,tabOrder={},speed=state.speed,opacity={},style=state.style,position={x,y},layout={},colors={palette[1]:ToHex(),palette[2]:ToHex(),palette[3]:ToHex()},language=lang,scale=scale,schema=1,theme=theme,accent=accent:ToHex(),compact=compact,
            motion=motion,columns=capacity,width=w,height=h,values={},favorites={},font=face.Name,tabPosition=tabPosition,
            geometry=table.clone(state.geometry),gradient=state.gradient,performance=state.performance,
            textColor=textOverride and textOverride:ToHex() or nil,
            surfaceOpacity={surfaceOpacity[1],surfaceOpacity[2],surfaceOpacity[3]},
            themeTransitions=state.themeTransitions,customThemes=state.customThemes,density=state.density,
            backgroundPattern=patternName,backgroundImage=backgroundAsset,backgroundOpacity=backgroundOpacity,
            locked=state.lock==true,menuKey=menuKey.Name,
            watermark={enabled=mark.Visible,text=mark.Text,
                color=mark.TextColor3:ToHex(),opacity=1-mark.BackgroundTransparency,
                fontSize=mark.TextSize,width=mark.Size.X.Offset,
                position={mark.Position.X.Scale,mark.Position.X.Offset,mark.Position.Y.Scale,mark.Position.Y.Offset},
                anchor={mark.AnchorPoint.X,mark.AnchorPoint.Y}}}
        for _,c in ipairs(controls) do
            if not (options and options.LayoutOnly) then
            if c.Alpha and not c.Skip then data.opacity[c.ID]=c.Alpha end
            if c.Get and not c.Skip then
                assert(data.values[c.ID]==nil,"Duplicate id "..c.ID)
                local v=c:Get()
                data.values[c.ID]=typeof(v)=="Color3" and v:ToHex() or v
            end
            end
        end
        for _,p in ipairs(pages) do data.tabOrder[p.Name]=p.Button.LayoutOrder end
        for _,s in ipairs(sections) do
            if s.Favorite then data.favorites[s.Page.Name.."/"..s.Name]=true end
            data.layout[s.Page.Name.."/"..s.Name]={s.Column or 0,s.Closed or false,s.Frame.LayoutOrder,
                s.Pinned==true,s.Span or 1,s.MinHeight or 0,s.Shape or "Default",s.FullWidth==true,s.WidthFactor or 1}
        end
        return JSON:JSONEncode(data)
    end
    function api:Import(raw,silent)
        api:BuildAll()
        local d=JSON:JSONDecode(raw)
        assert(type(d)=="table" and d.schema==1 and themes[d.theme] and type(d.values)=="table" and type(d.favorites)=="table","Invalid config")
        assert(type(d.motion)=="boolean" and type(d.compact)=="boolean","Invalid config flags")
        local function number(value,name,minimum,maximum)
            assert(type(value)=="number" and value==value and value>=minimum and value<=maximum,"Invalid "..name)
            return value
        end
        local function hex(value,name)
            assert(type(value)=="string" and value:match("^%x%x%x%x%x%x$"),"Invalid "..name)
            return Color3.fromHex(value)
        end
        number(d.columns,"columns",1,3)
        assert(d.columns%1==0,"Invalid columns")
        number(d.width,"width",1,10000)
        number(d.height,"height",1,10000)
        if d.scale~=nil then number(d.scale,"scale",.1,10) end
        if d.speed~=nil then number(d.speed,"speed",.1,10) end
        assert(d.language==nil or d.language=="en" or d.language=="ru","Invalid language")
        assert(d.tabPosition==nil or d.tabPosition=="Top" or d.tabPosition=="Left","Invalid tab position")
        local styles={Modern=true,Classic=true,Minimal=true,Compact=true,Soft=true}
        assert(d.style==nil or styles[d.style],"Invalid style")
        assert(d.font==nil or (type(d.font)=="string" and Enum.Font[d.font]),"Invalid font")
        local performances={Quality=true,Balanced=true,Potato=true}
        assert(d.performance==nil or performances[d.performance],"Invalid performance")
        assert(d.locked==nil or type(d.locked)=="boolean","Invalid layout lock")
        assert(d.muted==nil or type(d.muted)=="boolean","Invalid mute setting")
        local tint=hex(d.accent,"accent")
        local importedTextColor=d.textColor and hex(d.textColor,"text color")
        assert(d.themeTransitions==nil or type(d.themeTransitions)=="boolean","Invalid theme transition setting")
        local densities={Compact=true,Normal=true,Relaxed=true}
        assert(d.density==nil or densities[d.density],"Invalid density")
        assert(d.backgroundPattern==nil or d.backgroundPattern=="None" or d.backgroundPattern=="Grid" or d.backgroundPattern=="Diagonal" or d.backgroundPattern=="Vertical" or d.backgroundPattern=="Horizontal","Invalid background pattern")
        assert(d.backgroundImage==nil or d.backgroundImage=="" or (type(d.backgroundImage)=="string" and d.backgroundImage:match("^rbxassetid://%d+$")),"Invalid background image")
        if d.backgroundOpacity~=nil then number(d.backgroundOpacity,"background opacity",0,1) end
        if d.surfaceOpacity~=nil then
            assert(type(d.surfaceOpacity)=="table","Invalid surface opacity")
            for i=1,3 do number(d.surfaceOpacity[i],"surface opacity",0,1) end
        end
        local importedThemes
        if d.customThemes~=nil then
            assert(type(d.customThemes)=="table","Invalid saved themes")
            importedThemes={}
            for name,data in pairs(d.customThemes) do
                assert(validThemeName(name),"Invalid saved theme name")
                importedThemes[name]=validateTheme(data)
            end
        end
        local decodedColors
        if d.colors~=nil then
            assert(type(d.colors)=="table","Invalid colors")
            decodedColors={}
            for i=1,3 do decodedColors[i]=hex(d.colors[i],"color") end
        end
        local borderColor=d.borderColor and hex(d.borderColor,"border color")
        if d.borderWidth~=nil then number(d.borderWidth,"border width",0,100) end
        if d.position~=nil then
            assert(type(d.position)=="table","Invalid position")
            if d.position[1]~=nil then number(d.position[1],"position x",-100000,100000) end
            if d.position[2]~=nil then number(d.position[2],"position y",-100000,100000) end
        end
        if d.geometry~=nil then
            assert(type(d.geometry)=="table","Invalid geometry")
            local ranges={gap={0,100},radius={0,100},text={1,100},stripe={0,100},opacity={0,1},border={0,100}}
            for key,range in pairs(ranges) do
                if d.geometry[key]~=nil then number(d.geometry[key],key,range[1],range[2]) end
            end
        end
        local gradientColors
        if d.gradient~=nil then
            assert(type(d.gradient)=="table" and type(d.gradient.enabled)=="boolean","Invalid gradient")
            gradientColors={hex(d.gradient.start,"gradient start"),hex(d.gradient.finish,"gradient finish")}
            number(d.gradient.angle,"gradient angle",-3600,3600)
        end
        local watermarkColor
        if d.watermark~=nil then
            local markData=d.watermark
            assert(type(markData)=="table" and type(markData.enabled)=="boolean" and type(markData.text)=="string","Invalid watermark")
            if markData.color~=nil then watermarkColor=hex(markData.color,"watermark color") end
            if markData.opacity~=nil then number(markData.opacity,"watermark opacity",0,1) end
            if markData.fontSize~=nil then number(markData.fontSize,"watermark font size",1,100) end
            if markData.width~=nil then number(markData.width,"watermark width",0,10000) end
            if markData.position~=nil then
                assert(type(markData.position)=="table","Invalid watermark position")
                for i=1,4 do number(markData.position[i],"watermark position",-100000,100000) end
            end
            if markData.anchor~=nil then
                assert(type(markData.anchor)=="table","Invalid watermark anchor")
                for i=1,2 do number(markData.anchor[i],"watermark anchor",-1000,1000) end
            end
        end
        if d.notifications~=nil then
            assert(type(d.notifications)=="table","Invalid notifications")
            local n=d.notifications
            assert(n.Side==nil or n.Side=="Left" or n.Side=="Right","Invalid notification side")
            assert(n.Vertical==nil or n.Vertical=="Top" or n.Vertical=="Bottom","Invalid notification position")
            if n.Limit~=nil then number(n.Limit,"notification limit",1,6) end
            if n.Duration~=nil then number(n.Duration,"notification duration",-100000,100000) end
            if n.Margin~=nil then number(n.Margin,"notification margin",0,1000) end
            if n.Width~=nil then number(n.Width,"notification width",1,5000) end
            if n.SoundVolume~=nil then number(n.SoundVolume,"sound volume",-100000,100000) end
            assert(n.SoundEnabled==nil or type(n.SoundEnabled)=="boolean","Invalid sound setting")
            assert(n.SoundId==nil or type(n.SoundId)=="string","Invalid sound ID")
        end
        assert(d.opacity==nil or type(d.opacity)=="table","Invalid control opacity")
        assert(d.tabOrder==nil or type(d.tabOrder)=="table","Invalid tab order")
        assert(d.layout==nil or type(d.layout)=="table","Invalid layout")
        for _,value in pairs(d.opacity or {}) do number(value,"control opacity",0,1) end
        for _,value in pairs(d.tabOrder or {}) do
            number(value,"tab order",-100000,100000)
            assert(value%1==0,"Invalid tab order")
        end
        for _,value in pairs(d.layout or {}) do
            assert(type(value)=="table" and type(value[2])=="boolean","Invalid section layout")
            number(value[1],"section column",0,3)
            assert(value[1]%1==0,"Invalid section column")
            if value[3]~=nil then
                number(value[3],"section order",-100000,100000)
                assert(value[3]%1==0,"Invalid section order")
            end
            assert(value[4]==nil or type(value[4])=="boolean","Invalid section pin")
            if value[5]~=nil then
                number(value[5],"section span",1,3)
                assert(value[5]%1==0,"Invalid section span")
            end
            if value[6]~=nil then number(value[6],"section height",0,2000) end
            local shapes={Default=true,Square=true,Soft=true,Round=true}
            assert(value[7]==nil or shapes[value[7]],"Invalid section shape")
            assert(value[8]==nil or type(value[8])=="boolean","Invalid section width")
            if value[9]~=nil then number(value[9],"section width factor",.1,3) end
        end
        local newKey
        if d.menuKey~=nil then
            assert(type(d.menuKey)=="string" and Enum.KeyCode[d.menuKey],"Invalid menu key")
            newKey=Enum.KeyCode[d.menuKey]
        end
        local pending={}
        for _,c in ipairs(controls) do
            local v=d.values[c.ID]
            if c.Get and not c.Skip and v~=nil then
                if typeof(c:Get())=="Color3" then v=hex(v,"control color") end
                assert(typeof(v)==typeof(c:Get()),"Invalid value "..c.ID)
                pending[c]=c.Normalize(v,newKey,true)
                if c.Validator then
                    local valid,reason=c.Validator(pending[c])
                    assert(valid~=false,reason or ("Invalid value "..c.ID))
                end
            end
        end
        local usedKeys,duplicateKeys={},{}
        for _,c in ipairs(shortcuts) do
            local key=pending[c] or c:Get()
            if key~="None" then
                if usedKeys[key] then duplicateKeys[key]=true end
                usedKeys[key]=true
            end
            if newKey then assert(key~=newKey.Name,"Menu key is in use") end
        end
        for key in pairs(duplicateKeys) do
            local message="Duplicate key in config: "..key
            bounded(state.errors,message)
            warn(message)
        end

        if d.style then api:SetStyle(d.style) end
        api:SetLanguage(d.language or lang)
        api:SetScale(d.scale or 1)
        if d.performance then api:SetPerformance(d.performance) end
        api:SetAnimations(d.motion)
        api:SetTheme(d.theme,false)
        if d.font then api:SetFont(d.font) end
        for _,c in ipairs(controls) do
            if c.Alpha and not c.Skip and d.opacity and d.opacity[c.ID]~=nil then c:SetAlpha(d.opacity[c.ID],silent) end
            if pending[c]~=nil then c:Set(pending[c],silent,newKey,true) end
        end
        if borderColor then api:SetBorder(borderColor,d.borderWidth) end
        if d.notifications then api:SetNotifications(d.notifications) end
        if d.speed then api:SetAnimationSpeed(d.speed) end
        for _,p in ipairs(pages) do
            if d.tabOrder and d.tabOrder[p.Name] then p.Button.LayoutOrder=d.tabOrder[p.Name] end
        end
        if d.position then x,y=d.position[1],d.position[2] end
        for _,section in ipairs(sections) do
            section.Favorite=d.favorites[section.Page.Name.."/"..section.Name]==true
            if not section.Favorite then
                for _,control in ipairs(section.Items) do
                    if d.favorites[control.ID] then section.Favorite=true; break end
                end
            end
            local sectionLayout=d.layout and d.layout[section.Page.Name.."/"..section.Name]
            if sectionLayout then
                section.Column=sectionLayout[1]>0 and sectionLayout[1] or nil
                section.Closed=sectionLayout[2]
                section.Frame.LayoutOrder=sectionLayout[3] or section.Frame.LayoutOrder
                if sectionLayout[4]~=nil then
                    section.Pinned=sectionLayout[4]
                elseif sectionLayout[3] and sectionLayout[3]<0 then
                    section.Pinned=true
                    section.Frame.LayoutOrder=2*(table.find(sections,section) or 1)
                end
                if sectionLayout[9]~=nil then section.WidthFactor=sectionLayout[9] end
                if sectionLayout[5]~=nil then
                    section:SetLayout({Span=sectionLayout[5],MinHeight=sectionLayout[6] or 0,
                        Shape=sectionLayout[7] or "Default",Width=sectionLayout[8] and "Full" or "Column"})
                end
            end
        end
        api:SetSize(d.width,d.height)
        if d.tabPosition then api:SetTabPosition(d.tabPosition) end
        if d.backgroundPattern then api:SetBackgroundPattern(d.backgroundPattern) end
        if d.backgroundImage~=nil or d.backgroundOpacity~=nil then api:SetBackgroundImage(d.backgroundImage or "",d.backgroundOpacity) end
        api:SetColumns(d.columns)
        api:SetCompact(d.compact)
        api:SetTheme(d.theme,false)
        if decodedColors then for i=1,3 do api:Surface(i,decodedColors[i],false) end end
        if d.surfaceOpacity then
            for i=1,3 do api:SetSurfaceOpacity(i,d.surfaceOpacity[i]) end
        end
        if d.geometry then api:SetGeometry(d.geometry) end
        if d.density then state.density=d.density end
        api:SetAccent(tint)
        api:SetTextColor(importedTextColor)
        if d.themeTransitions~=nil then api:SetThemeTransitions(d.themeTransitions) end
        if importedThemes then
            state.customThemes=importedThemes
            if state.themeListRefresh then state.themeListRefresh() end
        end
        if gradientColors then api:Gradient(d.gradient.enabled,gradientColors[1],gradientColors[2],d.gradient.angle) end
        if d.watermark then
            api:Watermark(d.watermark.enabled,d.watermark.text)
            api:SetWatermarkStyle({color=watermarkColor,opacity=d.watermark.opacity,
                fontSize=d.watermark.fontSize,width=d.watermark.width})
            if d.watermark.position then
                local pos=d.watermark.position
                mark.Position=UDim2.new(pos[1],pos[2],pos[3],pos[4])
            end
            if d.watermark.anchor then mark.AnchorPoint=Vector2.new(d.watermark.anchor[1],d.watermark.anchor[2]) end
        end
        if d.locked~=nil then api:LockLayout(d.locked) end
        if newKey then api:SetHotkey(newKey) end
        if state.settingsRefresh then state.settingsRefresh() end
    end

    function api:Tab(name,builder,options)
        if type(builder)=="table" then options=builder; builder=nil end
        assert(builder==nil or type(builder)=="function","Expected a tab builder")
        options=options or {}
        if options.Icon~=nil then
            assert(type(options.Icon)=="string" and table.find(UI.Icons,string.lower(options.Icon)),"Unknown tab icon")
        end
        local page={Name=name}
        function page:Build()
            if self.BuildError then error(self.BuildError) end
            if builder then
                local fn=builder
                builder=nil
                local success,reason=pcall(fn,self)
                if not success then
                    self.BuildError=reason
                    error(reason)
                end
                translate()
            end
        end
        function page:Select()
            api:HideHome()
            state.filter,state.localOnly,state.focus=nil,nil,nil
            local changedPage=page~=active
            if changedPage and state.tabFade then state.tabFade:Destroy(); state.tabFade=nil end
            active=page
            page:Build()
            if layout then layout() end
            stars=false
            search.Text=""
            content.CanvasPosition=Vector2.zero
            refresh()
            if changedPage and motion then
                local fade=createBlock("Frame",body,content.Size,content.Position,palette[1])
                fade.BackgroundTransparency=.88
                fade.ZIndex=35
                fade.Active=false
                state.tabFade=fade
                local tween=Tween:Create(fade,TweenInfo.new(.16,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{BackgroundTransparency=1})
                tween.Completed:Once(function()
                    if state.tabFade==fade then state.tabFade=nil end
                    fade:Destroy()
                end)
                tween:Play()
            end
        end
        function page:SetPreview(builder,width,options)
            assert(builder==nil or type(builder)=="function","Expected preview builder")
            if self.Preview then self.Preview:Destroy(); self.Preview=nil end
            if builder then
                local holder=block("Frame",tabPreviewHost,UDim2.fromScale(1,1))
                holder.Visible=false
                self.Preview=holder
                self.PreviewWidth=math.clamp(width or 180,120,280)
                self.PreviewFullHeight=type(options)=="table" and options.FullHeight==true
                local ok,err=pcall(builder,holder)
                if not ok then holder:Destroy(); self.Preview=nil; warn("NineUI preview: "..tostring(err)) end
            end
            if layout and active==self then layout() end
        end
        page.Button=caption(tabs,name,px(math.max(76,#name*8+22),31),nil,panel,function()
            if page.Moving or os.clock()<(page.IgnoreUntil or 0) then return end
            page:Select()
        end)
        page.Button.LayoutOrder=2*(#pages+1)
        if options.Icon then
            page.Icon=UI.CreateIcon(page.Button,options.Icon,surfaceTextColor(2),16)
            page.Icon.Position=px(7,7)
            page.IconLabel=caption(page.Button,tr(name),rect(1,-31,1,0),px(27,0))
            page.IconLabel.TextXAlignment=Enum.TextXAlignment.Left
            page.Button.Text=""
        end
        handle(page.Button,function(p) return arrange(page,true,p) end)
        table.insert(pages,page)
        active=active or page
        function page:Section(title,options)
            options=options or {}
            local radii={Square=0,Soft=10,Round=18}
            local radius=options.Shape and assert(radii[options.Shape],"Unknown section shape") or state.geometry.radius or 10
            assert(options.Width==nil or options.Width=="Column" or options.Width=="Full","Unknown section width")
            local span=options.Span or 1
            local minHeight=options.MinHeight or 0
            assert(type(span)=="number" and span%1==0 and span>=1 and span<=3,"Invalid section span")
            assert(type(minHeight)=="number" and minHeight>=0 and minHeight<=2000,"Invalid section height")
            local s={Page=page,Name=title,Items={},FullWidth=options.Width=="Full",Span=span,MinHeight=minHeight,
                Shape=options.Shape,Responsive=options.Responsive==true}
            table.insert(sections,s)
            local f=block("Frame",content,px(0,minHeight),nil,panel,radius)
            s.Frame=f
            f:GetPropertyChangedSignal("AbsoluteSize"):Connect(requestSectionLayout)
            f:GetPropertyChangedSignal("Size"):Connect(function()
                if s.LayoutWriting or s.ParentSection or s.Floating or not s.BaseWidth or s.BaseWidth<=0 then return end
                if f.Size.X.Scale==0 and f.Size.Y.Scale==0 and f.Size.X.Offset==s.LayoutWidth and f.Size.Y.Offset==s.LayoutHeight then return end
                local width=f.Size.X.Scale*content.AbsoluteSize.X/scale+f.Size.X.Offset
                s.WidthFactor=math.clamp(width/s.BaseWidth,.1,3)
                if f.Size.Y.Scale==0 then s.MinHeight=math.clamp(f.Size.Y.Offset,0,2000) end
                requestSectionLayout()
            end)
            local shapeCorner=f:FindFirstChildOfClass("UICorner")
            if shapeCorner and options.Shape then shapeCorner:SetAttribute("NineUISectionShape",radius) end
            f.LayoutOrder=2*#sections
            s.Outline=f:FindFirstChildOfClass("UIStroke") or make("UIStroke",f,{Color=border.Color,Thickness=border.Thickness})
            s.Outline.Transparency=.68
            f.MouseEnter:Connect(function() animate(s.Outline,.15,{Transparency=.4}) end)
            f.MouseLeave:Connect(function() animate(s.Outline,.16,{Transparency=.68}) end)
            local resize=block("Frame",content,px(17,17),nil)
            resize.Name="NineUIResizeGrip"
            resize.ZIndex=4
            s.ResizeGrip=resize
            local function syncResizeGrip()
                local parentSize=content.AbsoluteSize/scale
                local size=f.AbsoluteSize/scale
                local x=f.Position.X.Scale*parentSize.X+f.Position.X.Offset
                local y=f.Position.Y.Scale*parentSize.Y+f.Position.Y.Offset
                resize.Position=UDim2.fromOffset(x+size.X-17,y+size.Y-17)
            end
            s.SyncResizeGrip=syncResizeGrip
            f:GetPropertyChangedSignal("AbsoluteSize"):Connect(syncResizeGrip)
            f:GetPropertyChangedSignal("Position"):Connect(syncResizeGrip)
            content:GetPropertyChangedSignal("AbsoluteSize"):Connect(syncResizeGrip)
            syncResizeGrip()
            for i=0,1 do
                local line=block("Frame",resize,px(7+i*5,2),px(12-i*4,12-i*4),muted,1)
                line.AnchorPoint=Vector2.new(.5,.5)
                line.Rotation=-45
            end
            handle(resize,function(p)
                if state.lock then return function() end end
                local initialWidth=f.Size.X.Offset
                local initialHeight=math.max(s.MinHeight,f.AbsoluteSize.Y/scale)
                local gap=math.max(12,state.geometry.gap or 10)
                local columnWidth=math.max(1,(content.AbsoluteSize.X/scale-24-gap*(count-1))/count)
                return function(q)
                    local dx,dy=(q.X-p.X)/scale,(q.Y-p.Y)/scale
                    if math.abs(dx)>4 then
                        local wanted=math.max(columnWidth*.35,initialWidth+dx)
                        local span=math.clamp(math.floor((wanted+gap)/(columnWidth+gap)+.5),1,count)
                        local baseWidth=columnWidth*span+gap*(span-1)
                        s.FullWidth=false
                        s.Span=span
                        if math.abs(wanted-baseWidth)<=10 then wanted=baseWidth end
                        s.WidthFactor=math.clamp(wanted/baseWidth,.35,1)
                    end
                    if math.abs(dy)>4 then s.MinHeight=math.clamp(initialHeight+dy,0,2000) end
                    requestSectionLayout()
                end
            end)
            f.AutomaticSize=Enum.AutomaticSize.Y
            s.Stack=stack(f,false,state.geometry.gap or (compact and 3 or 9))
            s.Stack.HorizontalAlignment=Enum.HorizontalAlignment.Left
            make("UIPadding",f,{PaddingLeft=UDim.new(0,9),PaddingRight=UDim.new(0,9),
                PaddingBottom=UDim.new(0,16),PaddingTop=UDim.new(0,5)})
            local function setClosed(closed)
                closed=closed==true
                if s.Animating or (s.Closed==true)==closed then return end
                if not motion then s.Closed=closed; refresh(); return end
                s.Animating=true
                if not closed then s.Closed=false; refresh() end
                local rows,tweens={},{}
                for _,item in ipairs(s.Items) do
                    if item.Row.Visible then
                        local row=item.Row
                        table.insert(rows,{row=row,size=row.Size,clipped=row.ClipsDescendants})
                        row.ClipsDescendants=true
                        if not closed then row.Size=UDim2.new(row.Size.X.Scale,row.Size.X.Offset,0,0) end
                        local tween=Tween:Create(row,TweenInfo.new(.16/state.speed,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),
                            {Size=closed and UDim2.new(row.Size.X.Scale,row.Size.X.Offset,0,0) or rows[#rows].size})
                        table.insert(tweens,tween)
                        tween:Play()
                    end
                end
                local function finish()
                    if not s.Animating then return end
                    s.FinishCollapse=nil
                    for _,tween in ipairs(tweens) do tween:Cancel() end
                    if dead then return end
                    s.Closed=closed
                    refresh()
                    for _,entry in ipairs(rows) do
                        entry.row.Size=entry.size
                        entry.row.ClipsDescendants=entry.clipped
                    end
                    s.Animating=false
                    refresh()
                end
                s.FinishCollapse=finish
                task.delay(.17/state.speed,finish)
            end
            s.SetClosed=setClosed
            s.Header=caption(f,title,rect(1,0,0,30),nil,nil,function()
                if not stars and search.Text=="" then setClosed(not s.Closed) end
            end)
            s.Header.TextXAlignment=Enum.TextXAlignment.Left
            s.Header.Size=rect(1,hideToolbar and 0 or -62,0,38)
            s.Rail=block("Frame",s.Header,px(3,18),px(0,9),accent,2)
            block("Frame",s.Header,rect(1,hideToolbar and 0 or 62,0,1),rect(0,0,1,-1),border.Color).BackgroundTransparency=.48
            local starButton=caption(s.Header,"",px(24,24),rect(1,1,0,2),field,function()
                s.Favorite=not s.Favorite
                refresh()
            end)
            local starIcon=UI.CreateIcon(starButton,"star",muted,17)
            starIcon.AnchorPoint=Vector2.new(.5,.5)
            starIcon.Position=UDim2.fromScale(.5,.5)
            s.StarIcon=starIcon
            starButton.Visible=not hideToolbar
            s.StarButton=starButton
            local gripButton=caption(s.Header,"",px(26,24),rect(1,34,0,2),field)
            s.GripButton=gripButton
            gripButton.TextXAlignment=Enum.TextXAlignment.Center
            for i=0,5 do block("Frame",gripButton,px(3,3),px(8+i%2*7,4+math.floor(i/2)*6),muted,2) end
            handle(gripButton,function(p) return arrange(s,false,p) end)
            local function item(label,height)
                local c={ID=name.."/"..title.."/"..label,Index=string.lower(name.." "..title.." "..label),BaseHeight=height or 32}
                c.Row=block("Frame",f,rect(1,0,0,c.BaseHeight))
                c.Label=caption(c.Row,label,rect(.56,0,0,30),px(0,0))
                c.Row.MouseLeave:Connect(function()
                    if not c.Hint then tip.Visible=false end
                end)
                c.Row.MouseMoved:Connect(function(mx,my)
                    if state.close or c.Hint then return end
                    local textObject=c.Caption or c.Label
                    if textObject and textObject.Visible and textObject.TextFits==false then
                        tip.Text=textObject.Text
                        tip.Position=px(math.clamp(mx+10,0,math.max(0,root.AbsoluteSize.X-284)),math.max(0,my-70))
                        tip.Visible=true
                    else
                        tip.Visible=false
                    end
                end)
                c.Name=label
                c.Group=s
                c.RU=fold((words[name] or name).." "..(words[title] or title).." "..(words[label] or label))
                c.LocalIndex=fold(tr(name).." "..tr(title).." "..tr(label))
                c.Caption=c.Label
                c.Label.Text=tr(label)
                function c:Description(message)
                    assert(type(message)=="string","Expected description text")
                    if self.DescriptionLabel then self.DescriptionLabel:Destroy() end
                    local baseHeight=self.BaseHeight or self.Row.Size.Y.Offset or 32
                    self.DescriptionLabel=caption(self.Row,tr(message),rect(1,-8,0,18),px(2,baseHeight),nil)
                    self.DescriptionLabel.TextColor3=muted
                    self.DescriptionLabel.TextSize=10
                    self.DescriptionLabel.TextWrapped=true
                    self.DescriptionLabel.TextYAlignment=Enum.TextYAlignment.Top
                    self.Row.Size=rect(1,0,0,baseHeight+20)
                    self.DescriptionMessage=message
                    local previousTranslate=self.Translate
                    self.Translate=function()
                        if previousTranslate then previousTranslate() end
                        if self.DescriptionLabel and self.DescriptionLabel.Parent then self.DescriptionLabel.Text=tr(message) end
                    end
                    requestSectionLayout()
                    return self
                end
                function c:Tooltip(message,defaultValue)
                    state.searchQuery=nil
                    self.Hint=fold(message.." "..tr(message))
                    self.Row.MouseMoved:Connect(function(mx,my)
                        if state.close then return end
                        local default=defaultValue
                        if default==nil then default=self.Default end
                        if typeof(default)=="Color3" then default="#"..default:ToHex() end
                        tip.Text=tr(message)..(default~=nil and ("\n"..(lang=="ru" and "По умолчанию: " or "Default: ")..tostring(default)) or "")
                        tip.Position=px(math.clamp(mx+10,0,math.max(0,root.AbsoluteSize.X-284)),math.max(0,my-70))
                        tip.Visible=true
                    end)
                    self.Row.MouseLeave:Connect(function() tip.Visible=false end)
                    return self
                end
                function c:Aliases(aliases)
                    assert(type(aliases)=="table","Expected an alias list")
                    self.AliasIndex=fold(table.concat(aliases," "))
                    state.searchQuery=nil
                    return self
                end
                function c:DependsOn(source,expected)
                    source.Watched=true
                    local previous=self.Condition
                    self.Condition=function() return (not previous or previous()) and source:Get()==expected end
                    schedule()
                    return self
                end
                table.insert(s.Items,c)
                table.insert(controls,c)
                schedule()
                return c
            end
            local function bind(c,value,paint,callback,normalize)
                c.Normalize=normalize
                local changedHooks={}
                function c:OnChanged(fn)
                    assert(type(fn)=="function","Expected callback")
                    table.insert(changedHooks,fn)
                    return self
                end
                function c:OnHover(fn)
                    assert(type(fn)=="function","Expected callback")
                    self.Row.MouseEnter:Connect(function() safe(fn,true) end)
                    self.Row.MouseLeave:Connect(function() safe(fn,false) end)
                    return self
                end
                function c:OnFocus(fn)
                    assert(type(fn)=="function","Expected callback")
                    for _,obj in ipairs(self.Row:GetDescendants()) do
                        if obj:IsA("TextBox") then
                            obj.Focused:Connect(function() safe(fn,true) end)
                            obj.FocusLost:Connect(function() safe(fn,false) end)
                        elseif obj:IsA("GuiButton") then
                            obj.SelectionGained:Connect(function() safe(fn,true) end)
                            obj.SelectionLost:Connect(function() safe(fn,false) end)
                        end
                    end
                    return self
                end
                function c:Validate(fn)
                    assert(fn==nil or type(fn)=="function","Expected validator")
                    self.Validator=fn
                    return self
                end
                function c:SetState(status)
                    assert(status=="Enabled" or status=="Disabled" or status=="Loading","Invalid control state")
                    self.Status=status
                    for _,obj in ipairs(self.Row:GetDescendants()) do
                        if obj:IsA("GuiButton") or obj:IsA("TextBox") then
                            pcall(function() obj.Interactable=status=="Enabled" end)
                        end
                    end
                    return self
                end
                function c:Destroy()
                    if self.Destroyed then return end
                    self.Destroyed=true
                    if self.ResponsiveConnection then self.ResponsiveConnection:Disconnect() end
                    for _,collection in ipairs({s.Items,controls,shortcuts}) do
                        for i=#collection,1,-1 do if collection[i]==self then table.remove(collection,i) end end
                    end
                    self.Row:Destroy()
                    state.searchQuery=nil
                    schedule()
                end
                function c:Transient() c.Skip=true return c end
                function c:Reset() c:Set(c.Default) end
                c.Row.InputBegan:Connect(function(e)
                    if e.UserInputType==Enum.UserInputType.MouseButton2 then
                        api:ContextMenu(c.Row,{{lang=="ru" and "Сбросить" or "Reset",function() c:Reset() end}})
                    end
                end)
                c.Paint=function() paint(value) end
                function c:Responsive(breakpoint)
                    if self.ResponsiveConnection then return self end
                    local originalRow=self.Row.Size
                    local originalLabel=self.Label.Size
                    local parts={}
                    for _,obj in ipairs(self.Row:GetChildren()) do
                        if obj~=self.Label and obj:IsA("GuiObject") and obj.Position.X.Scale>=.5 then
                            parts[obj]={Size=obj.Size,Position=obj.Position}
                        end
                    end
                    local stacked=false
                    local function fit()
                        local narrow=self.Row.AbsoluteSize.X/scale<(breakpoint or 220)
                        if narrow==stacked then return end
                        stacked=narrow
                        self.Label.Size=narrow and rect(1,0,0,26) or originalLabel
                        self.Row.Size=narrow and UDim2.new(originalRow.X.Scale,originalRow.X.Offset,0,originalRow.Y.Offset+26) or originalRow
                        for obj,old in pairs(parts) do
                            if narrow then
                                obj.Position=px(0,old.Position.Y.Offset+26)
                                obj.Size=rect(1,-4,old.Size.Y.Scale,old.Size.Y.Offset)
                            else obj.Position=old.Position; obj.Size=old.Size end
                        end
                        requestSectionLayout()
                    end
                    self.ResponsiveConnection=self.Row:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
                    table.insert(connections,self.ResponsiveConnection)
                    fit()
                    return self
                end
                function c:Id(id)
                    assert(type(id)=="string" and id~="")
                    self.ID=id
                    return self
                end
                function c:Get() return value end
                function c:Set(nextValue,silent,keyOverride,skipKeyConflicts)
                    assert(not c.Destroyed,"Control destroyed")
                    if c.Status and c.Status~="Enabled" and not silent then return end
                    nextValue=normalize(nextValue,keyOverride,skipKeyConflicts)
                    if c.Validator then
                        local valid,reason=c.Validator(nextValue)
                        assert(valid~=false,reason or "Validation failed")
                    end
                    if nextValue==value then return end
                    if not state.replay and not silent then
                        local last=state.undo[#state.undo]
                        if last and last[1]==c and os.clock()-last[4]<.35 then last[3],last[4]=nextValue,os.clock()
                        else bounded(state.undo,{c,value,nextValue,os.clock()}) end
                        state.redo={}
                        c.Changed=os.clock()
                        bounded(state.changes,c.ID)
                        if state.autosave then state.autosave() end
                    end
                    if c.Hold and c.Pressed then
                        local held=c.Pressed
                        c.Pressed=nil
                        if c.Action then task.spawn(safe,c.Action,false,held) end
                    end
                    value=nextValue
                    c.Paint()
                    if not silent then for _,fn in ipairs(changedHooks) do safe(fn,value) end end
                    if c.Watched or state.filter then schedule() end
                    if callback and not silent then
                        local ok,err=pcall(callback,value)
                        if not ok then
                            bounded(state.errors,tostring(err))
                            error(err,0)
                        end
                    end
                end
                value=normalize(value)
                c.Default=value
                c.Paint()
                if s.Responsive and c.Row.Size.Y.Offset<=34 then c:Responsive() end
                return c
            end
            function s:Toggle(label,initial,callback)
                local c=item(label)
                c.Tinted=true
                c.Run=function() c:Set(not c:Get()) end
                local switch=caption(c.Row,"",px(40,22),rect(1,-42,0,4),field,function() c:Set(not c:Get()) end)
                c.Label.Size=UDim2.new(1,-56,0,c.BaseHeight)
                c.Label.TextWrapped=true
                c.Label.TextTruncate=Enum.TextTruncate.None
                c.Label.TextYAlignment=Enum.TextYAlignment.Center
                local fitting=false
                local function fitToggleLabel()
                    if fitting or not c.Row.Parent then return end
                    local width=c.Row.AbsoluteSize.X/scale-56
                    if width<=0 then return end
                    fitting=true
                    local bounds=TextService:GetTextSize(c.Label.Text,c.Label.TextSize,c.Label.Font,Vector2.new(width,1000))
                    local height=math.max(c.BaseHeight,math.ceil(bounds.Y)+4)
                    if math.abs(c.Row.Size.Y.Offset-height)>1 then
                        c.Row.Size=UDim2.new(c.Row.Size.X.Scale,c.Row.Size.X.Offset,0,height)
                    end
                    c.Label.Size=UDim2.new(1,-56,0,height)
                    switch.Position=UDim2.new(1,-42,0,math.max(0,(height-22)/2))
                    fitting=false
                end
                c.Row:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitToggleLabel)
                c.Label:GetPropertyChangedSignal("Text"):Connect(fitToggleLabel)
                c.Label:GetPropertyChangedSignal("TextSize"):Connect(fitToggleLabel)
                c.Label:GetPropertyChangedSignal("Font"):Connect(fitToggleLabel)
                fitToggleLabel()
                make("UICorner",block("Frame",switch,px(16,16),nil,ink),{CornerRadius=UDim.new(1,0)})
                local knob=switch:FindFirstChildOfClass("Frame")
                return bind(c,initial,function(v)
                    switch.BackgroundColor3=v and accent or palette[3]
                    knob.BackgroundColor3=v and foreground(accent) or ink
                    local target=px(v and 21 or 3,3)
                    if c.Tween then c.Tween:Cancel() c.Tween=nil end
                    if motion and c.Last~=nil and c.Last~=v then
                        c.Tween=Tween:Create(knob,TweenInfo.new(.12/state.speed),{Position=target})
                        c.Tween:Play()
                    else knob.Position=target end
                    c.Last=v
                end,callback,function(v) return v==true end)
            end
            function s:Slider(label,lo,hi,step,initial,callback)
                assert(hi>lo and step>0)
                local c=item(label,49)
                c.Label.Size=rect(1,-94,0,30)
                c.Tinted=true
                local number=caption(c.Row,"",px(68,30),rect(1,-70,0,0))
                number.TextXAlignment=Enum.TextXAlignment.Right
                local hit=block("Frame",c.Row,rect(1,-4,0,19),px(0,28))
                local track=block("Frame",hit,rect(1,0,0,5),px(0,7),field,3)
                local fill=block("Frame",track,px(0,5),nil,accent,3)
                local knob=block("Frame",track,px(14,14),nil,accent,7)
                knob.AnchorPoint=Vector2.new(.5,.5)
                handle(hit,function()
                    animate(knob,.12,{Size=px(18,18)})
                    return function(p)
                        local t=math.clamp((p.X-hit.AbsolutePosition.X)/math.max(1,hit.AbsoluteSize.X),0,1)
                        c:Set(lo+t*(hi-lo))
                    end
                end,function() animate(knob,.15,{Size=px(14,14)}) end)
                return bind(c,initial,function(v)
                    number.Text=tostring(v)
                    local fraction=(v-lo)/(hi-lo)
                    fill.Size=UDim2.fromScale(fraction,1)
                    fill.BackgroundColor3=accent
                    knob.Position=UDim2.fromScale(fraction,.5)
                    knob.BackgroundColor3=accent
                end,callback,function(v)
                    return math.clamp(lo+math.floor((v-lo)/step+.5)*step,lo,hi)
                end)
            end
            local function choice(label,options,initial,callback,multi)
                local c=item(label)
                local btn
                local dropdownOpen=false
                local function open()
                    local searchable=#options>6
                    local offset=searchable and 40 or 6
                    local limit=math.min(7,#options)
                    local box=popup(btn,math.max(188,btn.AbsoluteSize.X),offset+limit*31+(multi and 42 or 6),function() dropdownOpen=false end)
                    dropdownOpen=true
                    local list=scroll(box,rect(1,-12,1,-offset-(multi and 42 or 6)),px(6,offset))
                    list.AutomaticCanvasSize=Enum.AutomaticSize.None
                    local rows,items={},{}
                    local index=1
                    local function paint()
                        local first=math.floor(list.CanvasPosition.Y/31)
                        for i,row in ipairs(rows) do
                            local j=i+first
                            local v=items[j]
                            row.Visible=v~=nil
                            if v then
                                row.Position=px(0,(j-1)*31)
                                local selected=multi and table.find(c:Get(),v) or c:Get()==v
                                row.Text=(selected and "+   " or "")..tr(v)
                                row.BackgroundColor3=selected and accent or j==index and rgb(74,77,92) or palette[3]
                                row.TextColor3=foreground(row.BackgroundColor3)
                            end
                        end
                    end
                    local function choose(v)
                        if not v then return end
                        if not multi then closeFloat() c:Set(v) return end
                        local copy={table.unpack(c:Get())}
                        local i=table.find(copy,v)
                        if i then table.remove(copy,i) else table.insert(copy,v) end
                        c:Set(copy)
                        paint()
                    end
                    for i=1,limit+1 do
                        rows[i]=createCaption(list,"",rect(1,-5,0,29),nil,field,function()
                            choose(items[i+math.floor(list.CanvasPosition.Y/31)])
                        end)
                    end
                    local function filter(q)
                        items={}
                        for _,option in ipairs(options) do
                            if fold(tr(option)):find(fold(q),1,true) then table.insert(items,option) end
                        end
                        index=1
                        list.CanvasSize=px(0,#items*31)
                        list.CanvasPosition=Vector2.zero
                        paint()
                    end
                    list:GetPropertyChangedSignal("CanvasPosition"):Connect(paint)
                    if searchable then
                        local input=createBlock("TextBox",box,rect(1,-12,0,28),px(6,6),field,5)
                        input.Text=""
                        input.TextColor3=surfaceTextColor(3)
                        input.TextSize=13
                        input.PlaceholderText=lang=="ru" and "Поиск" or "Search"
                        input:GetPropertyChangedSignal("Text"):Connect(function() filter(input.Text) end)
                    end
                    if multi then
                        createCaption(box,lang=="ru" and "Все" or "All",rect(.5,-9,0,30),rect(0,6,1,-36),field,function() c:Set(options) paint() end)
                        createCaption(box,lang=="ru" and "Очистить" or "Clear",rect(.5,-9,0,30),rect(.5,3,1,-36),field,function() c:Set({}) paint() end)
                    end
                    state.nav=function(key)
                        if key==Enum.KeyCode.Return then choose(items[index])
                        elseif key==Enum.KeyCode.Down or key==Enum.KeyCode.Up then
                            index=math.clamp(index+(key==Enum.KeyCode.Down and 1 or -1),1,math.max(1,#items))
                            list.CanvasPosition=Vector2.new(0,math.max(0,index-limit)*31)
                            paint()
                        end
                    end
                    filter("")
                end
                btn=caption(c.Row,"",rect(.44,0,0,28),rect(.56,0,0,1),field,open)
                for i=1,2 do
                    local line=block("Frame",btn,px(6,2),rect(1,-21+(i-1)*4,.5,0),muted)
                    line.Rotation=i==1 and 42 or -42
                end
                c.Translate=function() c.Paint() end
                bind(c,initial or (multi and {} or options[1]),function(v)
                    btn.Text=(multi and (#v.." / "..#options) or tr(v)).."    "
                end,callback,function(v)
                    if not multi then assert(table.find(options,v),"Unknown choice") return v end
                    local out={}
                    for _,key in ipairs(options) do if table.find(v,key) then table.insert(out,key) end end
                    return out
                end)
                function c:SetOptions(newOptions,silent)
                    assert(type(newOptions)=="table","Expected an options array")
                    assert(multi or #newOptions>0,"A dropdown needs at least one option")
                    local replacement=table.clone(newOptions)
                    for _,option in ipairs(replacement) do assert(type(option)=="string","Expected string options") end
                    if dropdownOpen then closeFloat() end
                    options=replacement
                    local selected=self:Get()
                    if multi then
                        self.Default=self.Normalize(self.Default)
                        self:Set(selected,silent)
                    elseif not table.find(options,selected) then
                        if not table.find(options,self.Default) then self.Default=options[1] end
                        self:Set(options[1],silent)
                    else
                        if not table.find(options,self.Default) then self.Default=options[1] end
                        self.Paint()
                    end
                end
                return c
            end
            function s:Dropdown(...) return choice(... ) end
            function s:PlayerDropdown(label,initial,callback,options)
                options=options or {}
                local emptyLabel=lang=="ru" and "Нет игроков" or "No players"
                local function playerOptions()
                    local out={}
                    for _,candidate in ipairs(Players:GetPlayers()) do
                        if options.IncludeLocal or candidate~=Players.LocalPlayer then table.insert(out,candidate.Name) end
                    end
                    table.sort(out,function(a,b) return string.lower(a)<string.lower(b) end)
                    if #out==0 then out[1]=emptyLabel end
                    return out
                end
                local choices=playerOptions()
                local start=table.find(choices,initial) and initial or choices[1]
                local control=choice(label,choices,start,callback,false)
                function control:GetPlayer()
                    local selected=self:Get()
                    return selected~=emptyLabel and Players:FindFirstChild(selected) or nil
                end
                local function refreshPlayers()
                    if not control.Row or not control.Row.Parent then return end
                    local nextChoices=playerOptions()
                    if #choices==1 and choices[1]==emptyLabel and #nextChoices==1 and nextChoices[1]==emptyLabel then return end
                    choices=nextChoices
                    control:SetOptions(choices,true)
                end
                local added=Players.PlayerAdded:Connect(refreshPlayers)
                local removing=Players.PlayerRemoving:Connect(refreshPlayers)
                control.Row.AncestryChanged:Connect(function(_,parent)
                    if not parent then added:Disconnect(); removing:Disconnect() end
                end)
                return control
            end
            function s:MultiDropdown(label,options,initial,callback)
                return choice(label,options,initial,callback,true)
            end

            function s:Input(label,initial,callback)
                local c=item(label)
                local box=block("TextBox",c.Row,rect(.44,0,0,28),rect(.56,0,0,1),field,5)
                box.ClearTextOnFocus=false
                box.TextColor3=surfaceTextColor(3)
                box.TextSize=13
                box.Font=Enum.Font.Gotham
                box.ClipsDescendants=true
                box.FocusLost:Connect(function() c:Set(box.Text) end)
                return bind(c,initial or "",function(v) box.Text=v end,callback,tostring)
            end
            function s:Keybind(label,initial,action,options)
                local c
                local function normalize(v,keyOverride,skipKeyConflicts)
                    if typeof(v)=="EnumItem" and v.EnumType==Enum.KeyCode then v=v.Name end
                    if v==nil or v=="None" or v=="" then return "None" end
                    local key=Enum.KeyCode[v]
                    local reserved=keyOverride or menuKey
                    if key==reserved then error("Key reserved for menu: "..reserved.Name) end
                    assert(key and key~=Enum.KeyCode.Unknown and key~=Enum.KeyCode.Escape,"Reserved key")
                    if not skipKeyConflicts then
                        for _,other in ipairs(shortcuts) do
                            assert(other==c or other:Get()~=v,"Key in use: "..v)
                        end
                    end
                    return v
                end
                normalize(initial)
                c=item(label)
                c.Action=action
                c.Hold=type(options)=="table" and options.Hold==true
                local btn
                btn=caption(c.Row,"",rect(.44,0,0,28),rect(.56,0,0,1),field,function()
                    if capture then capture.Paint() end
                    capture=c
                    btn.Text=lang=="ru" and "Клавиша…" or "Press key…"
                end)
                table.insert(shortcuts,c)
                c.Translate=function() c.Paint() end
                return bind(c,initial or "None",function(v)
                    btn.Text=v=="None" and (lang=="ru" and "Не назначено" or "Unbound") or v
                end,nil,normalize)
            end
            function s:ColorPicker(label,initial,callback)
                local c=item(label)
                local colors
                local btn=caption(c.Row,"",px(28,22),rect(1,-30,0,4),nil,function()
                    api:PickColor(c:Get(),function(color) c:Set(color) end,{Title=tr(label),Palette=colors})
                end)
                btn.BackgroundTransparency=0
                local corner=btn:FindFirstChildOfClass("UICorner") or make("UICorner",btn,{})
                corner.CornerRadius=UDim.new(0,3)
                function c:Open() api:PickColor(self:Get(),function(color) self:Set(color) end,{Title=tr(label),Palette=colors}) end
                function c:SetPalette(values)
                    assert(type(values)=="table" and #values>0 and #values<=14,"Expected 1–14 colors")
                    for _,v in ipairs(values) do assert(typeof(v)=="Color3","Expected Color3") end
                    colors=table.clone(values)
                    return self
                end
                c.Alpha=1
                function c:OnAlpha(fn) self.AlphaCallback=fn; return self end
                function c:SetAlpha(v,silent)
                    self.Alpha=math.clamp(v,0,1)
                    if self.AlphaCallback and not silent then safe(self.AlphaCallback,self.Alpha) end
                end
                return bind(c,initial,function(v) btn.BackgroundColor3=v end,callback,function(v)
                    assert(typeof(v)=="Color3") return v
                end)
            end

            function s:Button(label,callback,options)
                options=options or {}
                if options.Icon~=nil then
                    assert(type(options.Icon)=="string" and table.find(UI.Icons,string.lower(options.Icon)),"Unknown button icon")
                end
                local c=item(label)
                c.Label.Visible=false
                if callback then c.Run=function(...) safe(callback,...) end end
                local button=caption(c.Row,tr(label),rect(1,0,0,30),px(0,0),field,c.Run)
                if options.Icon then
                    c.Icon=UI.CreateIcon(button,options.Icon,surfaceTextColor(3),16)
                    c.Icon.Position=px(8,7)
                    c.IconLabel=caption(button,tr(label),rect(1,-34,1,0),px(29,0))
                    c.IconLabel.TextXAlignment=Enum.TextXAlignment.Left
                    c.Caption=nil
                    button.Text=""
                    c.Translate=function() c.IconLabel.Text=tr(label) end
                else
                    c.Caption=button
                end
                return c
            end
            function s:Label(label)
                local c=item(label)
                c.Label.Size=rect(1,-4,0,30)
                c.Label.TextWrapped=true
                c.Label.TextTruncate=Enum.TextTruncate.None
                c.Label.AutomaticSize=Enum.AutomaticSize.None
                c.Label.TextYAlignment=Enum.TextYAlignment.Center
                local lastWidth=0
                local function fitLabel(force)
                    local width=c.Label.AbsoluteSize.X/math.max(.01,scale)
                    if width<2 or (not force and width==lastWidth) then return end
                    lastWidth=width
                    local ok,size=pcall(function()
                        return TextService:GetTextSize(c.Label.Text,c.Label.TextSize,c.Label.Font,Vector2.new(width,100000))
                    end)
                    local measured=(ok and size and size.Y) or (c.Label.TextBounds and c.Label.TextBounds.Y) or 32
                    local height=math.max(32,math.ceil(measured)+6)
                    if c.Label.Size.Y.Offset~=height then
                        c.Label.Size=rect(1,-4,0,height)
                        c.Row.Size=rect(1,0,0,height)
                        requestSectionLayout()
                    end
                end
                c.Label:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() fitLabel(false) end)
                c.Label:GetPropertyChangedSignal("Text"):Connect(function() fitLabel(true) end)
                c.Label:GetPropertyChangedSignal("TextSize"):Connect(function() fitLabel(true) end)
                c.Label:GetPropertyChangedSignal("Font"):Connect(function() fitLabel(true) end)
                fitLabel(true)
                function c:Set(v) c.Caption=nil; c.Label.Text=tostring(v); fitLabel(true) end
                return c
            end
            function s:Custom(label,height,build)
                local c=item(label,height)
                c.Caption=nil
                c.Label.Visible=false
                local holder=block("Frame",c.Row,rect(1,0,1,0),px(0,0))
                local fn=build(holder,c)
                if fn then api:OnUnload(fn) end
                function c:SetHeight(value)
                    assert(type(value)=="number" and value>=0 and value<=2000,"Invalid control height")
                    c.Row.Size=rect(1,0,0,value)
                    requestSectionLayout()
                    return c
                end
                return c
            end
            function s:Reset()
                for _,c in ipairs(s.Items) do if c.Reset then c:Reset() end end
            end
            function s:DisableToggles()
                local disabled={}
                for _,c in ipairs(s.Items) do
                    if c.Get and c.Set and c:Get()==true then
                        table.insert(disabled,c)
                        local ok,err=pcall(c.Set,c,false)
                        if not ok then warn(err) end
                    end
                end
                local restored=false
                return function()
                    if restored or dead then return end
                    restored=true
                    for _,c in ipairs(disabled) do
                        if c:Get()==false then
                            local ok,err=pcall(c.Set,c,true)
                            if not ok then warn(err) end
                        end
                    end
                end
            end
            function s:Focus(on) state.focus=on and self or nil refresh() end
            function s:SetLayout(layoutOptions)
                assert(type(layoutOptions)=="table","Expected section layout options")
                local newSpan=layoutOptions.Span
                local newHeight=layoutOptions.MinHeight
                local newWidth=layoutOptions.Width
                local newShape=layoutOptions.Shape
                if newSpan~=nil then assert(type(newSpan)=="number" and newSpan%1==0 and newSpan>=1 and newSpan<=3,"Invalid section span") end
                if newHeight~=nil then assert(type(newHeight)=="number" and newHeight>=0 and newHeight<=2000,"Invalid section height") end
                if newWidth~=nil then assert(newWidth=="Column" or newWidth=="Full","Unknown section width") end
                if newShape~=nil then assert(newShape=="Default" or radii[newShape]~=nil,"Unknown section shape") end
                if newSpan~=nil then self.Span=newSpan end
                if newHeight~=nil then self.MinHeight=newHeight end
                if newWidth~=nil then self.FullWidth=newWidth=="Full" end
                if newShape~=nil then
                    if newShape=="Default" then self.Shape=nil else self.Shape=newShape end
                    local corner=self.Frame:FindFirstChildOfClass("UICorner")
                    local styleRadii={Modern=8,Classic=1,Minimal=4,Compact=4,Soft=12}
                    local newRadius=self.Shape and radii[self.Shape] or state.geometry.radius or styleRadii[state.style]
                    corner:SetAttribute("NineUISectionShape",self.Shape and newRadius or nil)
                    corner.CornerRadius=UDim.new(0,newRadius)
                end
                requestSectionLayout()
            end
            function s:SetFavorite(on) self.Favorite=on==true; refresh() end
            function s:SetOrder(order)
                assert(type(order)=="number","Expected section order")
                self.Frame.LayoutOrder=order
                requestSectionLayout()
            end
            function s:Pin(on) self.Pinned=on==true; refresh() end
            function s:Accordion(closed) self.SetClosed(closed) end
            function s:ConfirmButton(label,description,fn)
                local c=self:Button(label,function() api:Confirm(tr(label),tr(description),fn) end)
                c.Run=nil
                return c
            end
            function s:Checkbox(label,initial,callback)
                local c=item(label)
                c.Run=function() c:Set(not c:Get()) end
                local box=caption(c.Row,"",px(26,26),rect(1,-28,0,2),field,c.Run)
                return bind(c,initial,function(v) box.Text=v and "X" or "" end,callback,function(v) return v==true end)
            end
            function s:NumberInput(label,lo,hi,step,initial,callback)
                local c=item(label)
                local v=block("TextBox",c.Row,rect(.44,-56,0,28),rect(.56,28,0,1),field,4)
                v.TextColor3=surfaceTextColor(3)
                v.TextSize=13
                caption(c.Row,"-",px(25,28),rect(.56,0,0,1),field,function() c:Set(c:Get()-step) end)
                caption(c.Row,"+",px(25,28),rect(1,-25,0,1),field,function() c:Set(c:Get()+step) end)
                v.FocusLost:Connect(function() c:Set(tonumber(v.Text) or c:Get()) c.Paint() end)
                return bind(c,initial,function(n) v.Text=tostring(n) end,callback,function(n)
                    return math.clamp(lo+math.floor((n-lo)/step+.5)*step,lo,hi)
                end)
            end
            function s:RangeSlider(label,lo,hi,step,initial,callback)
                local c=item(label,53)
                local read=caption(c.Row,"",rect(.44,0,0,30),rect(.56,0,0,0))
                read.TextXAlignment=Enum.TextXAlignment.Right
                local rail=block("Frame",c.Row,rect(1,-6,0,12),px(0,33),field,5)
                local fill=block("Frame",rail,px(0,12),nil,accent,5)
                local function number(p) return lo+(hi-lo)*(p.X-rail.AbsolutePosition.X)/math.max(1,rail.AbsoluteSize.X) end
                handle(rail,function(start)
                    local a,b=table.unpack(c:Get())
                    local lower=number(start)<(a+b)/2
                    return function(p)
                        local n=number(p)
                        c:Set(lower and {math.min(n,b),b} or {a,math.max(n,a)})
                    end
                end)
                c.Tinted=true
                return bind(c,initial,function(v)
                    read.Text=v[1].." – "..v[2]
                    fill.BackgroundColor3=accent
                    fill.Position=rect((v[1]-lo)/(hi-lo),0,0,0)
                    fill.Size=rect((v[2]-v[1])/(hi-lo),0,1,0)
                end,callback,function(v)
                    local function snap(n) return math.clamp(lo+math.floor(.5+(n-lo)/step)*step,lo,hi) end
                    return {snap(math.min(v[1],v[2])),snap(math.max(v[1],v[2]))}
                end)
            end
            function s:Segmented(label,options,initial,callback)
                local c=item(label,63)
                local buttons={}
                for i,v in ipairs(options) do
                    buttons[v]=caption(c.Row,tr(v),rect(1/#options,-4,0,28),rect((i-1)/#options,0,0,31),field,function() c:Set(v) end)
                end
                c.Translate=function() c.Paint() end
                c.Tinted=true
                return bind(c,initial,function(v)
                    for key,obj in pairs(buttons) do
                        obj.Text=tr(key)
                        obj.BackgroundColor3=key==v and accent or palette[3]
                        obj.TextColor3=foreground(obj.BackgroundColor3)
                    end
                end,callback,function(v) assert(buttons[v]) return v end)
            end
            s.RadioGroup=s.Segmented
            s.SubTabs=s.Segmented
            function s:ButtonGroup(label,entries)
                local c=item(label,63)
                for i,v in ipairs(entries) do
                    caption(c.Row,tr(v[1]),rect(1/#entries,-4,0,28),rect((i-1)/#entries,0,0,31),field,v[2])
                end
                return c
            end
            function s:DualToggle(a,b)
                local c=item(a[1].." / "..b[1])
                c.Caption=nil
                c.Label.Visible=false
                local buttons={}
                for i,v in ipairs({a,b}) do
                    buttons[i]=caption(c.Row,v[1],rect(.5,-4,0,28),rect((i-1)/2,i==1 and 0 or 4,0,1),field,function()
                        local pair={table.unpack(c:Get())}
                        pair[i]=not pair[i]
                        c:Set(pair)
                    end)
                end
                c.Tinted=true
                return bind(c,{a[2],b[2]},function(v)
                    for i,obj in ipairs(buttons) do
                        obj.BackgroundColor3=v[i] and accent or palette[3]
                        obj.TextColor3=foreground(obj.BackgroundColor3)
                    end
                end,function(v) if a[3] then a[3](v[1]) end if b[3] then b[3](v[2]) end end,
                    function(v) return {v[1]==true,v[2]==true} end)
            end
            function s:ProgressBar(label,value)
                local c=item(label,42)
                local fill=block("Frame",c.Row,px(0,5),px(0,31),accent,3)
                function c:Set(v) fill.Size=rect(math.clamp(v,0,1),0,0,5) end
                c:Set(value)
                return c
            end
            function s:Badge(label,text,color)
                local c=item(label)
                local pill=caption(c.Row,text,rect(.42,0,0,24),rect(.58,0,0,3),color or accent, function() end)
                pill.AutoButtonColor=false
                pill.TextColor3=foreground(color or accent)
                function c:Set(v) pill.Text=tostring(v) end
                return c
            end
            s.Status=s.Badge
            function s:Paragraph(text,height)
                local c=self:Label(text)
                c.Label.AutomaticSize=Enum.AutomaticSize.None
                c.Row.Size=rect(1,0,0,height or 62)
                c.Label.Size=rect(1,0,1,0)
                c.Label.TextWrapped=true
                c.Label.TextTruncate=Enum.TextTruncate.None
                return c
            end
            function s:RichParagraph(markup,height)
                assert(type(markup)=="string","Expected RichText markup")
                local c=self:Paragraph(markup,height or 62)
                c.Label.RichText=true
                c.Label.Text=markup
                c.Label.TextYAlignment=Enum.TextYAlignment.Top
                c.Label.TextSize=13
                c.RichText=true
                return c
            end
            function s:Callout(title,message,kind)
                local tone={Info=rgb(76,160,230),Success=rgb(75,190,130),Warning=rgb(238,177,70),Error=rgb(230,88,92)}
                local color=tone[kind or "Info"] or tone.Info
                local c=item(title,68)
                c.Label.Visible=false
                c.Caption=nil
                c.CalloutFrame=block("Frame",c.Row,rect(1,-2,1,-2),px(1,1),palette[2],7)
                make("UIStroke",c.CalloutFrame,{Color=color,Transparency=.45})
                block("Frame",c.CalloutFrame,px(3,44),px(0,10),color,2)
                c.CalloutTitle=caption(c.CalloutFrame,tr(title),rect(1,-24,0,22),px(12,7))
                c.CalloutTitle.Font=Enum.Font.GothamBold
                c.CalloutBody=caption(c.CalloutFrame,tr(message),rect(1,-24,0,30),px(12,30))
                c.CalloutBody.TextWrapped=true
                c.CalloutBody.TextYAlignment=Enum.TextYAlignment.Top
                c.CalloutBody.TextColor3=muted
                function c:SetMessage(value) self.CalloutBody.Text=tr(tostring(value)) end
                return c
            end
            function s:TextArea(label,initial,callback)
                local c=item(label,118)
                local box=block("TextBox",c.Row,rect(1,0,0,84),px(0,30),field,4)
                box.MultiLine=true
                box.ClearTextOnFocus=false
                box.TextWrapped=true
                box.ClipsDescendants=true
                box.TextSize=13
                box.TextColor3=surfaceTextColor(3)
                box.TextXAlignment=Enum.TextXAlignment.Left
                box.TextYAlignment=Enum.TextYAlignment.Top
                box.FocusLost:Connect(function() c:Set(box.Text) end)
                c.Box=box
                return bind(c,initial,function(v) box.Text=v end,callback,tostring)
            end
            function s:CodeBox(label,code)
                local c=self:TextArea(label,code)
                c.Box.Font=Enum.Font.Code
                c.Box.TextEditable=false
                return c:Transient()
            end
            function s:Separator(label)
                local c=self:Label(label or "")
                block("Frame",c.Row,rect(1,0,0,1),px(0,30),field)
                return c
            end
            function s:Image(label,url,height)
                local c=item(label,32+height)
                local img=block("ImageLabel",c.Row,rect(1,0,0,height),px(0,31))
                img.ScaleType=Enum.ScaleType.Fit
                function c:Set(src) img.Image=src end
                c:Set(url)
                return c
            end
            function s:Avatar(label,id)
                return self:Image(label,"rbxthumb://type=AvatarHeadShot&id="..id.."&w=150&h=150",76)
            end
            function s:Graph(label,data)
                local c=item(label,110)
                local bars={}
                local function render(values)
                    local n=math.min(48,#values)
                    local max=.001
                    for i=1,n do max=math.max(max,values[#values-n+i]) end
                    for i=1,math.max(n,#bars) do
                        bars[i]=bars[i] or block("Frame",c.Row,px(0,0),nil,accent)
                        local bar=bars[i]
                        bar.Visible=i<=n
                        if i<=n then
                            local height=math.max(1,72*values[#values-n+i]/max)
                            bar.Size=rect(1/n,-2,0,height)
                            bar.Position=rect((i-1)/n,0,0,105-height)
                        end
                    end
                end
                local rate,last,pending,scheduled=30,nil,nil,false
                function c:SetUpdateRate(hz)
                    assert(type(hz)=="number" and hz>=0,"Expected nonnegative update rate")
                    rate=hz
                    return self
                end
                function c:Set(values)
                    assert(type(values)=="table","Expected graph values")
                    local now=os.clock()
                    if rate==0 or not last or now-last>=1/rate then
                        pending=nil; last=now; render(values); return
                    end
                    pending=table.clone(values)
                    if scheduled then return end
                    scheduled=true
                    task.delay(math.max(0,1/rate-(now-last)),function()
                        scheduled=false
                        if dead or not c.Row.Parent or not pending then return end
                        local latest=pending
                        pending=nil; last=os.clock(); render(latest)
                    end)
                end
                c:Set(data)
                return c
            end
            s.Chart=s.Graph
            function s:List(label,data)
                local c=item(label,156)
                local list=scroll(c.Row,rect(1,0,0,122),px(0,32))
                local pool={}
                list.AutomaticCanvasSize=Enum.AutomaticSize.None
                local function paint()
                    local first=math.floor(list.CanvasPosition.Y/24)
                    for i=1,7 do
                        local v=data[first+i]
                        local row=pool[i]
                        row.Position=px(0,(first+i-1)*24)
                        row.Text=type(v)=="table" and table.concat(v,"    ") or tostring(v or "")
                    end
                end
                for i=1,7 do pool[i]=caption(list,"",rect(1,-6,0,24)) end
                function c:Set(values) data=values list.CanvasSize=px(0,#values*24) paint() end
                list:GetPropertyChangedSignal("CanvasPosition"):Connect(paint)
                c:Set(data)
                return c
            end
            s.Table=s.List
            function s:SortableTable(label,columns,rows)
                assert(type(columns)=="table" and #columns>0,"Expected table columns")
                assert(type(rows)=="table","Expected table rows")
                local c=item(label,184)
                local header=block("Frame",c.Row,rect(1,0,0,26),px(0,30))
                local list=scroll(c.Row,rect(1,0,0,122),px(0,58))
                list.AutomaticCanvasSize=Enum.AutomaticSize.None
                local data,pool,headers={},{},{}
                local sortColumn,ascending=nil,true
                local function paint()
                    local first=math.floor(list.CanvasPosition.Y/24)
                    for i,row in ipairs(pool) do
                        local value=data[first+i]
                        row.Position=px(0,(first+i-1)*24)
                        row.Visible=value~=nil
                        if value then
                            local cells={}
                            for column=1,#columns do cells[column]=tostring(value[column] or "") end
                            row.Text=table.concat(cells,"    ")
                        end
                    end
                end
                local function sortRows()
                    if not sortColumn then return end
                    local indexed={}
                    local numeric=true
                    for index,row in ipairs(data) do
                        indexed[index]={row=row,index=index}
                        local value=row[sortColumn]
                        if type(value)~="number" or value~=value then numeric=false end
                    end
                    table.sort(indexed,function(left,right)
                        local a,b=left.row[sortColumn],right.row[sortColumn]
                        if not numeric then
                            a,b=string.lower(tostring(a or "")),string.lower(tostring(b or ""))
                        end
                        if a==b then return left.index<right.index end
                        if ascending then return a<b end
                        return a>b
                    end)
                    for index,entry in ipairs(indexed) do data[index]=entry.row end
                end
                local function paintHeaders()
                    for index,button in ipairs(headers) do
                        button.Text=tr(tostring(columns[index]))..(index==sortColumn and (ascending and " ^" or " v") or "")
                    end
                end
                for index,column in ipairs(columns) do
                    headers[index]=caption(header,tr(tostring(column)),rect(1/#columns,-2,1,0),rect((index-1)/#columns,0,0,0),field,function()
                        c:SortBy(index)
                    end)
                end
                c.Translate=paintHeaders
                for index=1,7 do pool[index]=caption(list,"",rect(1,-6,0,24)) end
                function c:SortBy(index,direction)
                    assert(type(index)=="number" and index%1==0 and index>=1 and index<=#columns,"Invalid sort column")
                    assert(direction==nil or type(direction)=="boolean","Expected a sort direction")
                    if direction==nil then
                        if sortColumn==index then ascending=not ascending else ascending=true end
                    else
                        ascending=direction
                    end
                    sortColumn=index
                    paintHeaders()
                    sortRows()
                    list.CanvasPosition=Vector2.zero
                    paint()
                end
                function c:GetRows()
                    local result={}
                    for index,row in ipairs(data) do result[index]=table.clone(row) end
                    return result
                end
                function c:Set(values)
                    assert(type(values)=="table","Expected table rows")
                    local copy={}
                    for index,row in ipairs(values) do
                        assert(type(row)=="table","Expected a row array")
                        copy[index]=table.clone(row)
                    end
                    data=copy
                    sortRows()
                    list.CanvasSize=px(0,#data*24)
                    list.CanvasPosition=Vector2.zero
                    paint()
                end
                list:GetPropertyChangedSignal("CanvasPosition"):Connect(paint)
                c:Set(rows)
                return c
            end
            function s:EventLog(label,limit)
                limit=math.clamp(math.floor(tonumber(limit) or 100),1,1000)
                local events={}
                local c=self:List(label,events)
                local setList=c.Set
                function c:Set(values)
                    assert(type(values)=="table","Expected an event array")
                    local copy={}
                    for index=math.max(1,#values-limit+1),#values do
                        table.insert(copy,tostring(values[index]))
                    end
                    events=copy
                    setList(self,events)
                end
                function c:Append(value)
                    table.insert(events,tostring(value))
                    if #events>limit then table.remove(events,1) end
                    setList(self,events)
                end
                function c:Clear()
                    table.clear(events)
                    setList(self,events)
                end
                function c:GetEvents() return table.clone(events) end
                return c
            end
            s.Progress=s.ProgressBar
            s.Timeline=s.EventLog
            function s:Meter(label,value,minimum,maximum,options)
                minimum,maximum=minimum or 0,maximum or 100
                assert(maximum>minimum,"Invalid meter range")
                options=options or {}
                local c=self:ProgressBar(label,0)
                local fill=c.Row:FindFirstChildOfClass("Frame")
                local read=caption(c.Row,"",px(90,26),rect(1,-90,0,0))
                read.TextXAlignment=Enum.TextXAlignment.Right
                function c:Set(v)
                    v=math.clamp(tonumber(v) or minimum,minimum,maximum)
                    fill.Size=rect((v-minimum)/(maximum-minimum),0,0,5)
                    fill.BackgroundColor3=(options.Warning and v>=options.Warning and options.WarningColor) or options.Color or accent
                    read.Text=tostring(v)..(options.Unit or "")
                end
                c:Set(value or minimum)
                return c
            end
            function s:ColorPalette(label,initial,colors,callback)
                local c=self:ColorPicker(label,initial,callback)
                if colors then c:SetPalette(colors) end
                return c
            end
            function s:SplitButton(label,action,entries)
                local c=item(label)
                local main=caption(c.Row,tr(label),rect(.34,-3,0,28),rect(.56,0,0,1),field,action)
                local more
                more=caption(c.Row,">",px(26,28),rect(1,-26,0,1),field,function()
                    api:ContextMenu(more,entries)
                end)
                more.TextXAlignment=Enum.TextXAlignment.Center
                return c
            end
            function s:Component(kind,...)
                local factory=state.components and state.components[kind]
                assert(factory,"Unknown component: "..tostring(kind))
                return factory(self,...)
            end
            function s:Breadcrumbs(parts) return self:Label(table.concat(parts,"   /   ")) end
            function s:Spinner(label)
                local c=self:Badge(label,"...",accent)
                local index=0
                c.Stop=api:Every(function()
                    if self.Frame.Visible then index=index%3+1 c:Set(string.rep(".",index)) end
                end)
                return c
            end
            function s:InlineColorPicker(label,enabled,color,onToggle,onColor)
                local toggle=self:Toggle(label,enabled,onToggle)
                local picker=self:ColorPicker(label.." RGB",color,onColor)
                toggle.Label.Size=rect(.45,-24,0,30)
                picker.Label.Visible=false
                picker.Row.Parent=toggle.Row
                picker.Row.Position=rect(.45,0,0,0)
                picker.Row.Size=rect(.55,-52,0,30)
                return toggle,picker
            end
            function s:InlineKeybind(label,enabled,key,onToggle,action)
                local toggle=self:Toggle(label,enabled,onToggle)
                local binding=self:Keybind(label.." Key",key,action)
                toggle.Label.Size=rect(.42,-24,0,30)
                binding.Row.Parent=toggle.Row
                binding.Row.Position=rect(.42,0,0,0)
                binding.Row.Size=rect(.58,-52,0,30)
                binding.Label.Visible=false
                return toggle,binding
            end

            function s:Stepper(label,lo,hi,step,initial,callback)
                assert(hi>=lo and step>0,"Invalid stepper range")
                local c=item(label)
                local minus,plus
                minus=caption(c.Row,"−",px(26,26),rect(1,-88,0,2),field,function()
                    c:Set(c:Get()-step)
                end)
                local value=caption(c.Row,"",px(30,26),rect(1,-60,0,2))
                value.BackgroundTransparency=1
                value.TextXAlignment=Enum.TextXAlignment.Center
                plus=caption(c.Row,"+",px(26,26),rect(1,-28,0,2),field,function()
                    c:Set(c:Get()+step)
                end)
                return bind(c,initial,function(v)
                    value.Text=tostring(v)
                    minus.TextTransparency=v<=lo and .55 or 0
                    plus.TextTransparency=v>=hi and .55 or 0
                end,callback,function(v)
                    return math.clamp(lo+math.floor((v-lo)/step+.5)*step,lo,hi)
                end)
            end
            function s:Dial(label,lo,hi,step,initial,callback)
                assert(hi>lo and step>0,"Invalid dial range")
                local c=item(label,76)
                c.Label.Size=rect(1,-76,1,0)
                local ring=block("Frame",c.Row,px(68,68),rect(1,-72,0,4))
                local dots={}
                for i=1,25 do
                    local a=math.rad(135+(i-1)*270/24)
                    dots[i]=block("Frame",ring,px(5,5),px(31.5+27*math.cos(a),31.5+27*math.sin(a)),palette[3],3)
                end
                local value=caption(ring,"",UDim2.fromScale(1,1),nil)
                value.TextXAlignment=Enum.TextXAlignment.Center
                handle(ring,function()
                    return function(p)
                        local center=ring.AbsolutePosition+ring.AbsoluteSize/2
                        local angle=(math.deg(math.atan2(p.Y-center.Y,p.X-center.X))+360)%360
                        if angle<45 then angle=angle+360
                        elseif angle<135 then angle=angle<90 and 405 or 135 end
                        c:Set(lo+math.clamp((angle-135)/270,0,1)*(hi-lo))
                    end
                end)
                c.Tinted=true
                return bind(c,initial,function(v)
                    value.Text=tostring(v)
                    local fraction=(v-lo)/(hi-lo)
                    for i,dot in ipairs(dots) do dot.BackgroundColor3=(i-1)/24<=fraction and accent or palette[3] end
                end,function(v) if callback then callback(v) end end,function(v)
                    return math.clamp(lo+math.floor((v-lo)/step+.5)*step,lo,hi)
                end)
            end
            function s:Tags(label,initial,callback)
                local c=item(label,70)
                local input=block("TextBox",c.Row,rect(.44,-4,0,27),rect(.56,0,0,1),field,5)
                input.PlaceholderText=lang=="ru" and "Добавить" or "Add tag"
                input.Text=""; input.ClearTextOnFocus=false; input.TextColor3=surfaceTextColor(3)
                local list=scroll(c.Row,rect(1,0,0,32),px(0,35),true)
                local chips=block("Frame",list,px(0,30))
                local function normalize(v)
                    assert(type(v)=="table","Expected tag array")
                    local out,seen={},{}
                    for _,tag in ipairs(v) do
                        tag=tostring(tag):match("^%s*(.-)%s*$"):sub(1,40)
                        if tag~="" and not seen[tag] and #out<50 then
                            seen[tag]=true; table.insert(out,tag)
                        end
                    end
                    return out
                end
                input.FocusLost:Connect(function(enter)
                    if enter and input.Text:match("%S") then
                        local next=table.clone(c:Get())
                        table.insert(next,input.Text); input.Text=""; c:Set(next)
                    end
                end)
                return bind(c,initial or {},function(v)
                    chips:ClearAllChildren()
                    local x=0
                    for i,tag in ipairs(v) do
                        local width=math.max(44,(utf8.len(tag) or #tag)*8+24)
                        local chip=caption(chips,tag.." ×",px(width,26),px(x,2),field,function()
                            local next=table.clone(c:Get()); table.remove(next,i); c:Set(next)
                        end)
                        x=x+width+5
                    end
                    chips.Size=px(x,30); list.CanvasSize=px(x,30)
                end,callback,normalize)
            end
            function s:VirtualList(label,items,options,callback)
                options=options or {}
                local rowHeight=math.clamp(options.RowHeight or 28,20,80)
                local height=math.clamp(options.Height or 140,40,800)
                local c=item(label,height+34)
                local list=scroll(c.Row,rect(1,0,0,height),px(0,32))
                list.AutomaticCanvasSize=Enum.AutomaticSize.None
                local pool,data={},items or {}
                local function paint()
                    local first=math.floor(list.CanvasPosition.Y/rowHeight)
                    list.CanvasSize=px(0,#data*rowHeight)
                    for i,slot in ipairs(pool) do
                        local index=first+i
                        slot.Index=index
                        slot.Button.Visible=data[index]~=nil
                        if data[index]~=nil then
                            slot.Button.Position=px(0,(index-1)*rowHeight)
                            slot.Button.Text=options.Format and tostring(options.Format(data[index],index)) or tostring(data[index])
                            slot.Button.BackgroundColor3=c.Get and c:Get()==index and accent or field
                        end
                    end
                end
                for i=1,math.ceil(height/rowHeight)+2 do
                    local slot={}
                    slot.Button=caption(list,"",rect(1,-8,0,rowHeight-2),nil,field,function()
                        if data[slot.Index]~=nil then c:Set(slot.Index) end
                    end)
                    pool[i]=slot
                end
                list:GetPropertyChangedSignal("CanvasPosition"):Connect(paint)
                function c:SetItems(values)
                    assert(type(values)=="table","Expected array")
                    data=values
                    if c:Get()>#data then c:Set(0,true) end
                    paint()
                    return c
                end
                return bind(c,0,function() paint() end,function(index)
                    if callback then callback(data[index],index) end
                end,function(index) return math.clamp(math.floor(index or 0),0,#data) end)
            end
            function s:Subsection(childTitle,childOptions)
                local child=page:Section(childTitle,childOptions)
                local holder=block("Frame",f,rect(1,0,0,0))
                holder.AutomaticSize=Enum.AutomaticSize.Y
                child.ParentSection=self
                child.Frame.Parent=holder
                child.Frame.Position=px(0,0)
                child.Frame.Size=rect(1,0,0,0)
                child.StarButton.Visible=false
                child.GripButton.Visible=false
                child.Header.Size=rect(1,0,0,38)
                child.Closed=true
                child.Rail.Visible=false
                child.Disclosure=block("TextLabel",child.Header,px(18,30),px(7,4))
                child.Disclosure.BackgroundTransparency=1
                child.Disclosure.Text=">"
                child.Disclosure.TextSize=17
                child.Disclosure.Font=Enum.Font.GothamBold
                child.Disclosure.TextColor3=accent
                child.Disclosure.TextXAlignment=Enum.TextXAlignment.Center
                if child.ResizeGrip then child.ResizeGrip.Visible=false end
                local index=fold(name.." "..title.." "..childTitle)
                local entry={Row=holder,Name=childTitle,Index=index,LocalIndex=index,RU=index}
                child.ParentRow=entry
                table.insert(self.Items,entry)
                requestSectionLayout()
                schedule()
                return child
            end
            function s:TabSections(names,initial)
                assert(type(names)=="table" and #names>0,"Expected section names")
                local selector=self:Segmented("Pages",names,initial or names[1],function() schedule() end)
                local children={}
                for _,childTitle in ipairs(names) do
                    local child=self:Subsection(childTitle)
                    child.Closed=false
                    child.ParentRow.Condition=function() return selector:Get()==childTitle end
                    children[childTitle]=child
                end
                schedule()
                return children,selector
            end
            function s:Floatable()
                assert(not self.ParentSection,"Nested sections cannot float")
                if self.FloatButton then return self end
                self.Header.Size=rect(1,-28,0,38)
                self.StarButton.Position=rect(1,-62,0,2)
                self.GripButton.Position=rect(1,-30,0,2)
                self.FloatButton=caption(self.Header,"",px(26,24),rect(1,0,0,2),field,function()
                    if self.Floating then self:Dock() else self:Float() end
                end)
                self.FloatButton.ZIndex=5
                self.FloatMark=block("Frame",self.FloatButton,px(14,14),rect(.5,-7,.5,-7))
                block("Frame",self.FloatMark,px(9,2),px(4,2),ink,2)
                block("Frame",self.FloatMark,px(2,9),px(11,2),ink,2)
                local diagonal=block("Frame",self.FloatMark,px(12,2),px(1,7),ink,2)
                diagonal.Rotation=-45
                return self
            end
            function s:Float()
                self:Floatable()
                if self.Floating then return self end
                local width=math.max(220,math.floor(f.AbsoluteSize.X/scale))
                self.Floating=true
                f.Parent=root
                f.ZIndex=10
                f.Position=px(24,60)
                f.Size=px(width,0)
                self.FloatMark.Rotation=180
                self.StarButton.Visible=false
                self.Header.Size=rect(1,-28,0,38)
                self.FloatDrag=block("Frame",self.Header,rect(1,-30,1,0),px(0,0))
                self.FloatDrag.ZIndex=4
                handle(self.FloatDrag,function(p)
                    local start=f.Position
                    return function(q)
                        local bounds=root.AbsoluteSize/scale-f.AbsoluteSize/scale
                        f.Position=px(math.clamp(start.X.Offset+(q.X-p.X)/scale,0,math.max(0,bounds.X)),
                            math.clamp(start.Y.Offset+(q.Y-p.Y)/scale,0,math.max(0,bounds.Y)))
                    end
                end)
                refresh()
                return self
            end
            function s:Dock()
                if not self.Floating then return self end
                if self.FloatDrag then self.FloatDrag:Destroy(); self.FloatDrag=nil end
                f.Parent=content
                f.ZIndex=1
                self.Floating=false
                self.FloatMark.Rotation=0
                self.StarButton.Visible=not hideToolbar
                self.Header.Size=rect(1,-28,0,38)
                requestSectionLayout()
                refresh()
                return self
            end
            return s
        end
        function page:PreviewSection(title,parent)
            assert(typeof(parent)=="Instance" and parent:IsA("GuiObject"),"Expected preview container")
            local section=self:Section(title)
            section.InPreview=true
            section.Frame.Parent=parent
            section.Frame.Size=UDim2.new(1,0,0,0)
            section.Frame.Position=UDim2.new()
            section.Frame.AutomaticSize=Enum.AutomaticSize.Y
            if section.ResizeGrip then section.ResizeGrip:Destroy(); section.ResizeGrip=nil end
            if section.StarButton then section.StarButton.Visible=false end
            if section.GripButton then section.GripButton.Visible=false end
            section.Header.Size=UDim2.new(1,0,0,38)
            requestSectionLayout()
            return section
        end
        if active==page then page:Build() end
        translate()
        schedule()
        return page
    end
    function api:AddSettingsPage(name)
        assert(not state.settingsRefresh,"Settings page already exists")
        name=name or "Settings"
        for _,existing in ipairs(pages) do assert(existing.Name~=name,"Tab already exists: "..name) end
        local defaults={
            Settings="Настройки",Appearance="Оформление",Language="Язык",Theme="Тема",
            ["Preview theme"]="Предпросмотр темы",["Try theme"]="Проверить тему",Style="Стиль",
            Font="Шрифт",Scale="Масштаб",Columns="Колонки",Compact="Компактно",
            Animations="Анимации",["Text size"]="Размер текста",Notifications="Уведомления",
            ["Notification sound"]="Звук уведомлений",Mute="Без уведомлений",Diagnostics="Диагностика",
            Performance="Производительность",["Animation speed"]="Скорость анимаций",["Corner radius"]="Скругление",
            ["Border thickness"]="Толщина рамки",Spacing="Интервал",Opacity="Непрозрачность",
            Side="Сторона",Position="Положение",Limit="Количество",Duration="Длительность",Volume="Громкость",
            Gradient="Градиент",["Gradient start"]="Начало градиента",["Gradient end"]="Конец градиента",
            ["Gradient angle"]="Угол градиента",["Window width"]="Ширина окна",["Window height"]="Высота окна",
            Quality="Качество",Balanced="Баланс",Potato="Экономия",Right="Справа",Left="Слева",Top="Сверху",Bottom="Снизу",
            Modern="Современный",Classic="Классический",Soft="Мягкий",Minimal="Минималистичный",
            ["Lock layout"]="Закрепить расположение",["Show watermark"]="Показывать подпись",
            ["Watermark text"]="Текст подписи",["Sound ID"]="ID звука",
            ["Tab position"]="Расположение вкладок",["Theme transitions"]="Плавная смена темы",
            Density="Плотность",Normal="Обычная",Relaxed="Свободная",Custom="Своя",
            ["Text color"]="Цвет текста",["Border color"]="Цвет рамки",["Automatic text color"]="Автоцвет текста",
            ["Background opacity"]="Непрозрачность фона",["Panel opacity"]="Непрозрачность панелей",
            ["Input opacity"]="Непрозрачность полей",["Saved themes"]="Сохранённые темы",
            ["Theme name"]="Название темы",["Choose saved theme"]="Выбрать тему",
            ["Save theme"]="Сохранить тему",["Apply theme"]="Применить тему",
            ["Delete theme"]="Удалить тему",["Theme JSON"]="JSON темы",
            ["Export theme"]="Экспорт темы",["Import theme"]="Импорт темы",
            Accent="Акцент",Canvas="Фон",Panels="Панели",Inputs="Поля"
        }
        for key,value in pairs(defaults) do if words[key]==nil then words[key]=value end end
        local page=self:Tab(name)
        local appearance=page:Section("Appearance",{Shape="Round"})
        local styleRadii={Modern=8,Classic=1,Minimal=4,Compact=4,Soft=12}
        local styleTextSizes={Modern=13,Classic=13,Minimal=13,Compact=12,Soft=14}
        local values={}
        local sync
        values.language=appearance:Dropdown("Language",{"en","ru"},lang,function(v) self:SetLanguage(v) end):Transient()
        values.theme=appearance:Dropdown("Theme",UI.Themes,theme,function(v) self:SetTheme(v); sync() end):Transient()
        values.transitions=appearance:Toggle("Theme transitions",state.themeTransitions,function(v) self:SetThemeTransitions(v) end):Transient()
        local preview=appearance:Dropdown("Preview theme",UI.Themes,theme):Transient()
        appearance:Button("Try theme",function() self:PreviewThemeWithConfirmation(preview:Get()) end)
        values.style=appearance:Dropdown("Style",{"Modern","Classic","Soft","Compact","Minimal"},state.style,function(v) self:SetStyle(v); sync() end):Transient()
        local fontNames={"GothamMedium","Gotham","Code","SourceSans","Arial"}
        if not table.find(fontNames,face.Name) then table.insert(fontNames,face.Name) end
        values.font=appearance:Dropdown("Font",fontNames,face.Name,function(v) self:SetFont(v) end):Transient()
        values.scale=appearance:Slider("Scale",70,140,5,math.floor(scale*100+.5),function(v) self:SetScale(v/100) end):Transient()
        values.columns=appearance:Stepper("Columns",1,3,1,capacity,function(v) self:SetColumns(v) end):Transient()
        values.tabPosition=appearance:Dropdown("Tab position",{"Top","Left"},tabPosition,function(v) self:SetTabPosition(v) end):Transient()
        values.density=appearance:Dropdown("Density",{"Compact","Normal","Relaxed","Custom"},state.density or "Custom",function(v)
            if v~="Custom" then self:SetDensity(v); sync() end
        end):Transient()
        values.width=appearance:Slider("Window width",320,2000,10,w,function(v) self:SetSize(v,h) end):Transient()
        values.height=appearance:Slider("Window height",240,1400,10,h,function(v) self:SetSize(w,v) end):Transient()
        values.lock=appearance:Toggle("Lock layout",state.lock==true,function(v) self:LockLayout(v) end):Transient()
        values.compact=appearance:Toggle("Compact",compact,function(v) self:SetCompact(v); sync() end):Transient()
        values.animations=appearance:Toggle("Animations",motion,function(v) self:SetAnimations(v) end):Transient()
        values.performance=appearance:Dropdown("Performance",{"Quality","Balanced","Potato"},state.performance,function(v) self:SetPerformance(v); sync() end):Transient()
        values.speed=appearance:Slider("Animation speed",50,200,5,math.floor(state.speed*100+.5),function(v) self:SetAnimationSpeed(v/100) end):Transient()
        values.textSize=appearance:Slider("Text size",11,24,1,state.geometry.text or styleTextSizes[state.style],function(v) self:SetGeometry({text=v}) end):Transient()
        values.radius=appearance:Slider("Corner radius",0,24,1,state.geometry.radius or styleRadii[state.style],function(v) self:SetGeometry({radius=v}) end):Transient()
        values.border=appearance:Slider("Border thickness",0,5,1,border.Thickness,function(v) self:SetGeometry({border=v}) end):Transient()
        values.gap=appearance:Slider("Spacing",0,20,1,state.geometry.gap or appearance.Stack.Padding.Offset,function(v) self:SetGeometry({gap=v}); sync() end):Transient()
        values.opacity=appearance:Slider("Opacity",30,100,1,math.floor((1-win.BackgroundTransparency)*100+.5),function(v) self:SetGeometry({opacity=v/100}) end):Transient()
        values.accent=appearance:ColorPicker("Accent",accent,function(v) self:SetAccent(v) end):Transient()
        values.textColor=appearance:ColorPicker("Text color",surfaceTextColor(2),function(v) self:SetTextColor(v) end):Transient()
        appearance:Button("Automatic text color",function() self:SetTextColor(nil); sync() end)
        values.borderColor=appearance:ColorPicker("Border color",border.Color,function(v) self:SetBorder(v,border.Thickness) end):Transient()
        local names={"Canvas","Panels","Inputs"}
        for i,key in ipairs(names) do
            values[key]=appearance:ColorPicker(key,palette[i],function(v) self:Surface(i,v) end):Transient()
        end
        local opacityLabels={"Background opacity","Panel opacity","Input opacity"}
        values.surfaceOpacity={}
        for i,key in ipairs(opacityLabels) do
            values.surfaceOpacity[i]=appearance:Slider(key,0,100,5,math.floor(surfaceOpacity[i]*100+.5),function(v)
                self:SetSurfaceOpacity(i,v/100)
                sync()
            end):Transient()
        end
        local savedSection=page:Section("Saved themes",{Width="Full",Shape="Round"})
        local themeName=savedSection:Input("Theme name",""):Transient()
        local available=self:SavedThemes()
        local savedChoice=savedSection:Dropdown("Choose saved theme",#available>0 and available or {"(none)"},available[1] or "(none)"):Transient()
        local themeJson=savedSection:TextArea("Theme JSON",""):Transient()
        local function refreshThemeList()
            local names=self:SavedThemes()
            savedChoice:SetOptions(#names>0 and names or {"(none)"},true)
        end
        state.themeListRefresh=refreshThemeList
        savedSection:Button("Save theme",function()
            local ok,result,reason=pcall(self.SaveTheme,self,themeName:Get())
            if not ok or not result then self:Notify(tostring(ok and reason or result),4,"Error")
            else
                savedChoice:Set(themeName:Get(),true)
                local message=reason=="memory" and (lang=="ru" and "Тема сохранена до закрытия" or "Theme saved for this session")
                    or (lang=="ru" and "Тема сохранена" or "Theme saved")
                self:Notify(message,3,"Success")
            end
        end,{Icon="folder"})
        savedSection:Button("Apply theme",function()
            local ok,reason=self:ApplySavedTheme(savedChoice:Get())
            if not ok then self:Notify(tostring(reason),4,"Error") else sync() end
        end)
        savedSection:Button("Delete theme",function()
            local ok,reason=self:DeleteTheme(savedChoice:Get())
            if not ok then self:Notify(tostring(reason),4,"Error") end
        end)
        savedSection:Button("Export theme",function()
            local ok,result=pcall(self.ExportTheme,self,savedChoice:Get())
            if not ok then self:Notify(tostring(result),4,"Error"); return end
            themeJson:Set(result,true)
            if type(setclipboard)=="function" then pcall(setclipboard,result) end
        end)
        savedSection:Button("Import theme",function()
            local ok,result,reason=pcall(self.ImportTheme,self,themeJson.Box.Text,themeName:Get())
            if not ok or not result then self:Notify(tostring(ok and reason or result),4,"Error")
            else savedChoice:Set(themeName:Get(),true); self:Notify(lang=="ru" and "Тема импортирована" or "Theme imported",3,"Success") end
        end)
        local gradientSettings=page:Section("Gradient")
        local gradientDefaults=state.gradient or {enabled=false,start="7CEFD4",finish="B08FFF",angle=0}
        local function applyGradient()
            self:Gradient(values.gradientEnabled:Get(),values.gradientStart:Get(),values.gradientEnd:Get(),values.gradientAngle:Get())
        end
        values.gradientEnabled=gradientSettings:Toggle("Gradient",gradientDefaults.enabled,applyGradient):Transient()
        values.gradientStart=gradientSettings:ColorPicker("Gradient start",Color3.fromHex(gradientDefaults.start),applyGradient):Transient()
        values.gradientEnd=gradientSettings:ColorPicker("Gradient end",Color3.fromHex(gradientDefaults.finish),applyGradient):Transient()
        values.gradientAngle=gradientSettings:Slider("Gradient angle",0,360,5,gradientDefaults.angle,applyGradient):Transient()
        local watermarkSettings=page:Section("Watermark")
        values.watermark=watermarkSettings:Toggle("Show watermark",mark.Visible,function(v) self:Watermark(v,mark.Text) end):Transient()
        values.watermarkText=watermarkSettings:Input("Watermark text",mark.Text,function(v) self:Watermark(mark.Visible,v) end):Transient()
        local notifications=page:Section("Notifications")
        values.side=notifications:Dropdown("Side",{"Right","Left"},notices.Side=="Left" and "Left" or "Right",function(v) self:SetNotifications({Side=v}) end):Transient()
        values.position=notifications:Dropdown("Position",{"Bottom","Top"},notices.Vertical=="Top" and "Top" or "Bottom",function(v) self:SetNotifications({Vertical=v}) end):Transient()
        values.limit=notifications:Stepper("Limit",1,6,1,notices.Limit,function(v) self:SetNotifications({Limit=v}) end):Transient()
        values.duration=notifications:Slider("Duration",1,15,1,notices.Duration,function(v) self:SetNotifications({Duration=v}) end):Transient()
        values.sound=notifications:Toggle("Notification sound",notices.SoundEnabled==true,function(v) self:SetNotifications({SoundEnabled=v}) end):Transient()
        values.soundId=notifications:Input("Sound ID",type(notices.SoundId)=="string" and notices.SoundId or "",function(v) self:SetNotifications({SoundId=v}) end):Transient()
        values.volume=notifications:Slider("Volume",0,100,5,math.floor((tonumber(notices.SoundVolume) or .4)*100+.5),function(v) self:SetNotifications({SoundVolume=v/100}) end):Transient()
        notifications:Button("Preview notification",function() self:PreviewNotification() end)
        notifications:Custom("Notification preview",74,function(holder) self:CreateNotificationPreview(holder) end)
        notifications:Button("Diagnostics",function() self:ShowDiagnostics() end)
        sync=function()
            values.language:Set(lang,true)
            values.theme:Set(theme,true)
            values.transitions:Set(state.themeTransitions,true)
            values.style:Set(state.style,true)
            if not table.find(fontNames,face.Name) then
                table.insert(fontNames,face.Name)
                values.font:SetOptions(fontNames,true)
            end
            values.font:Set(face.Name,true)
            values.scale:Set(scale*100,true)
            values.columns:Set(capacity,true)
            values.tabPosition:Set(tabPosition,true)
            values.density:Set(state.density or "Custom",true)
            values.width:Set(w,true)
            values.height:Set(h,true)
            values.lock:Set(state.lock==true,true)
            values.compact:Set(compact,true)
            values.animations:Set(motion,true)
            values.performance:Set(state.performance,true)
            values.speed:Set(state.speed*100,true)
            values.textSize:Set(state.geometry.text or styleTextSizes[state.style],true)
            values.radius:Set(state.geometry.radius or styleRadii[state.style],true)
            values.border:Set(border.Thickness,true)
            values.gap:Set(state.geometry.gap or appearance.Stack.Padding.Offset,true)
            values.opacity:Set((1-win.BackgroundTransparency)*100,true)
            values.accent:Set(accent,true)
            values.textColor:Set(surfaceTextColor(2),true)
            values.borderColor:Set(border.Color,true)
            for i,key in ipairs(names) do
                values[key]:Set(palette[i],true)
                values.surfaceOpacity[i]:Set(surfaceOpacity[i]*100,true)
            end
            local currentGradient=state.gradient or gradientDefaults
            values.gradientEnabled:Set(currentGradient.enabled,true)
            values.gradientStart:Set(Color3.fromHex(currentGradient.start),true)
            values.gradientEnd:Set(Color3.fromHex(currentGradient.finish),true)
            values.gradientAngle:Set(currentGradient.angle,true)
            values.watermark:Set(mark.Visible,true)
            values.watermarkText:Set(mark.Text,true)
            values.side:Set(notices.Side=="Left" and "Left" or "Right",true)
            values.position:Set(notices.Vertical=="Top" and "Top" or "Bottom",true)
            values.limit:Set(notices.Limit,true)
            values.duration:Set(notices.Duration,true)
            values.sound:Set(notices.SoundEnabled==true,true)
            values.soundId:Set(type(notices.SoundId)=="string" and notices.SoundId or "",true)
            values.volume:Set((tonumber(notices.SoundVolume) or .4)*100,true)
        end
        page.Refresh=sync
        state.settingsRefresh=sync
        sync()
        return page
    end

    function api:Batch(fn,...)
        assert(type(fn)=="function","Expected batch callback")
        state.batchDepth=(state.batchDepth or 0)+1
        local results=table.pack(pcall(fn,...))
        state.batchDepth=state.batchDepth-1
        if state.batchDepth==0 and state.batchDirty then
            state.batchDirty=false
            layoutSections()
            refresh()
        end
        if not results[1] then error(results[2],0) end
        return table.unpack(results,2,results.n)
    end
    function api:RegisterComponent(name,factory)
        assert(type(name)=="string" and name~="" and type(factory)=="function","Invalid component")
        state.components=state.components or {}
        assert(not state.components[name],"Component already registered")
        state.components[name]=factory
    end
    function api:CheckKeybind(key,exclude)
        local name=typeof(key)=="EnumItem" and key.Name or tostring(key)
        local conflicts={}
        if name=="None" then return conflicts end
        if menuKey and menuKey.Name==name then conflicts[#conflicts+1]="Menu" end
        for _,c in ipairs(shortcuts) do
            if c~=exclude and c:Get()==name then conflicts[#conflicts+1]=c.ID end
        end
        return conflicts
    end
    function api:GetPerformanceStats()
        local parked=0
        for _,s in ipairs(sections) do if s.ParkedHeight then parked=parked+1 end end
        return {Sections=#sections,Controls=#controls,ParkedSections=parked,
            GuiObjects=#gui:GetDescendants(),Virtualization=state.virtualCards==true}
    end
    function api:Inspect()
        local result={}
        for _,c in ipairs(controls) do
            result[#result+1]={ID=c.ID,Name=c.Name,State=c.Status or "Enabled",Visible=c.Row.Visible}
        end
        return result
    end
    function api:ShowInspector()
        local box=popup(nil,420,360,nil,true)
        state.modal=true
        createCaption(box,"UI Inspector",px(250,30),px(14,8))
        createCaption(box,"×",px(32,28),rect(1,-42,0,8),field,closeFloat)
        local list=scroll(box,rect(1,-24,1,-52),px(12,44))
        stack(list,false,3)
        for i,entry in ipairs(self:Inspect()) do
            local row=createCaption(list,entry.ID.."  /  "..entry.State,rect(1,-5,0,25),nil,field)
            row.LayoutOrder=i
        end
    end
    function api:Prompt(title,initial,callback)
        local box=popup(nil,380,162,nil,true)
        state.modal=true
        createCaption(box,tostring(title),rect(1,-50,0,30),px(14,8))
        createCaption(box,"×",px(30,28),rect(1,-40,0,8),field,closeFloat)
        local input=createBlock("TextBox",box,rect(1,-28,0,32),px(14,48),field,5)
        input.Text=tostring(initial or ""); input.ClearTextOnFocus=false
        input.TextColor3=surfaceTextColor(3)
        local finished=false
        local function submit()
            if finished then return end
            finished=true
            local value=input.Text
            closeFloat()
            if callback then safe(callback,value) end
        end
        createCaption(box,lang=="ru" and "Готово" or "Confirm",rect(1,-28,0,30),px(14,105),field,submit)
        input.FocusLost:Connect(function(enter) if enter then submit() end end)
        input:CaptureFocus()
    end
    function api:CommandPalette(commands)
        assert(type(commands)=="table","Expected command list")
        local box=popup(nil,440,360,nil,true)
        state.modal=true
        local input=createBlock("TextBox",box,rect(1,-52,0,32),px(12,10),field,5)
        input.Text=""; input.PlaceholderText=lang=="ru" and "Поиск команд" or "Search commands"
        input.ClearTextOnFocus=false; input.TextColor3=surfaceTextColor(3)
        createCaption(box,"×",px(30,28),rect(1,-40,0,10),field,closeFloat)
        local list=scroll(box,rect(1,-24,1,-54),px(12,46))
        stack(list,false,4)
        local first
        local function populate()
            list:ClearAllChildren(); stack(list,false,4); first=nil
            local query=fold(input.Text)
            for _,entry in ipairs(commands) do
                if type(entry[1])=="string" and type(entry[2])=="function" and fold(entry[1]):find(query,1,true) then
                    local action=entry[2]
                    local function run() closeFloat(); safe(action) end
                    createCaption(list,entry[1],rect(1,-5,0,30),nil,field,run)
                    first=first or run
                end
            end
        end
        input:GetPropertyChangedSignal("Text"):Connect(populate)
        input.FocusLost:Connect(function(enter) if enter and first then first() end end)
        populate(); input:CaptureFocus()
    end
    translate()
    api:SetTheme(initialTheme)
    if opts.BackgroundPattern then api:SetBackgroundPattern(opts.BackgroundPattern) end
    if opts.BackgroundImage then api:SetBackgroundImage(opts.BackgroundImage,opts.BackgroundOpacity) end
    if opts.Accent then api:SetAccent(opts.Accent) end
    return api
end
function UI.Demo()
    local ru={
        Motion="Движение",Speed="Скорость (%)",Notifications="Уведомления",Side="Сторона",Left="Слева",Right="Справа",Top="Сверху",Bottom="Снизу",Position="Положение",Duration="Секунды",Limit="Количество",Test="Проверить",Frame="Рамка",
        Geometry="Геометрия",Corner="Скругление",Border="Контур",Spacing="Интервал",Thickness="Толщина",Opacity="Непрозрачность",
        ["Profile name"]="Имя профиля",["Save as"]="Сохранить как",["Load by name"]="Загрузить по имени",
        ["Delete profile?"]="Удалить профиль?",["Delete"]="Удалить",["Text size"]="Размер текста",["Unload NineUI"]="Выгрузить NineUI",
        ["Preview marker"]="Предпросмотр подписи",["Tools"]="Инструменты",Appearance="Вид",Style="Стиль",Performance="Режим",["Lock layout"]="Закрепить секции",Mute="Без уведомлений",["Reset theme"]="Сброс темы",History="История",Undo="Отменить",Redo="Повторить",Changed="Изменённые",Diagnostics="Диагностика",Unload="Выгрузить",Components="Компоненты",Range="Диапазон",Value="Значение",Sample="Пример",Design="Оформление",Workspace="Интерфейс",Profiles="Профили",Help="Справка",
        Language="Язык",Theme="Тема",Accent="Акцент",Canvas="Фон",Panels="Панели",
        Inputs="Поля",Palette="Палитра",Layout="Размещение",Columns="Колонки",
        Compact="Компактно",Animations="Анимации",Scale="Масштаб (%)",Font="Шрифт",
        Gradient="Градиент",Enabled="Включить",Start="Начало",Finish="Конец",Angle="Угол",
        Watermark="Подпись",Title="Заголовок",Show="Показать",Version="Версия",
        Date="Дата",Time="Время",Details="Состав",Preview="Пример",Shortcut="Клавиша",
        Save="Сохранить",Restore="Загрузить",Clear="Очистить",Slot="Профиль",
        ["Session only"]="До закрытия окна",["Reset size"]="Сбросить размер",
        ["Drag the dotted grip to another column"]="Перетащи секцию за точки в другую колонку",
        ["Close the picker to remember a color"]="Закрой палитру, чтобы запомнить цвет",
        ["Ctrl + K   /   search commands"]="Ctrl + K   /   поиск команд",
        ["K   /   hide or show"]="K   /   скрыть или открыть",
        ["Esc   /   cancel key capture"]="Esc   /   отменить назначение",
        ["Click a star to pin a setting"]="Звёздочка добавляет в избранное",
        ["Maximum number of columns. Narrow windows adapt automatically."]="Максимум колонок. Узкое окно подстроится автоматически.",
        ["Saved in memory until the window closes"]="Сохраняется в памяти до закрытия окна",
        ["Live preview"]="Обновить подпись",["Back to Design"]="К оформлению"
    }
    local w=UI.CreateWindow({Title="NineUI    /    "..UI.Version,Translations=ru,DeferOpen=true})
    local main=w:Tab("Design")
    local a=main:Section("Palette")
    a:Dropdown("Language",{"Русский","English"},"Русский",function(v)
        w:SetLanguage(v=="English" and "en" or "ru")
    end)
    local picks={}
    local themeChoice=a:Dropdown("Theme",UI.Themes,"Iris",function(v)
        w:SetTheme(v)
        for i,p in ipairs(picks) do p:Set(Color3.fromHex(themes[v][i]),true) end
    end)
    for i,k in ipairs({"Canvas","Panels","Inputs","Accent"}) do
        picks[i]=a:ColorPicker(k,Color3.fromHex(themes.Iris[i]),function(v)
            if i==4 then w:SetAccent(v) else w:Surface(i,v) end
        end):Tooltip("Close the picker to remember a color")
    end
    local b=main:Section("Layout")
    b:Slider("Scale",70,140,5,100,function(v) w:SetScale(v/100) end)
    b:Slider("Columns",1,3,1,3,function(v) w:SetColumns(v) end):Tooltip("Maximum number of columns. Narrow windows adapt automatically.")
    b:Toggle("Compact",true,function(v) w:SetCompact(v) end)
    b:Toggle("Animations",true,function(v) w:SetAnimations(v) end)
    b:Dropdown("Font",{"GothamMedium","Gotham","Code","SourceSans","Arial"},"GothamMedium",function(v) w:SetFont(v) end)
    b:Button("Reset size",function() w:ResetLayout() end)
    local g=main:Section("Gradient")
    local enabled,left,right,angle
    local function draw()
        w:Gradient(enabled:Get(),left:Get(),right:Get(),angle:Get())
    end
    enabled=g:Toggle("Enabled",true,draw)
    left=g:ColorPicker("Start",rgb(124,239,212),draw):DependsOn(enabled,true)
    right=g:ColorPicker("Finish",rgb(176,143,255),draw):DependsOn(enabled,true)
    angle=g:Slider("Angle",0,360,5,0,draw):DependsOn(enabled,true)
    draw()
    w:Tab("Workspace",function(page)
        local m=page:Section("Watermark")
        local show,title,details
        local function update(preview)
            local parts={title:Get()}
            for _,key in ipairs(details:Get()) do
                table.insert(parts,key=="Version" and UI.Version or os.date(key=="Date" and "%d.%m" or "%H:%M"))
            end
            local text=table.concat(parts," · ")
            w:Watermark(show:Get(),text)
            if preview=="preview" then w:Notify(text,4) end
        end
        show=m:Toggle("Show",false,update)
        title=m:Input("Title","NineUI",update)
        details=m:MultiDropdown("Details",{"Version","Date","Time"},{"Version"},update)
        local previewLabel=m:Label("Preview marker")
        m:Button("Live preview",function()
            update("preview")
            previewLabel:Set(title:Get().."   /   "..table.concat(details:Get()," · "))
        end)
        w:DynamicWatermark(function()
            local parts={title:Get()}
            for _,key in ipairs(details:Get()) do
                table.insert(parts,key=="Version" and UI.Version or os.date(key=="Date" and "%d.%m" or "%H:%M"))
            end
            return table.concat(parts," · ")
        end)
        m:Keybind("Shortcut","P",function() update("preview") end)
        local p=page:Section("Profiles")
        local slot=p:Dropdown("Slot",{"01","02","03","04","05"},"01")
        local save=p:Button("Save",function() w:SaveProfile(slot:Get()) end):Tooltip("Saved in memory until the window closes")
        save.Run=nil
        p:Button("Restore",function() w:LoadProfile(slot:Get()) end)
        local clear=p:ConfirmButton("Clear","Delete profile?",function() w:DeleteProfile(slot:Get()) end)
        local name=p:Input("Profile name","Custom"):Transient()
        p:Button("Save as",function() w:SaveProfile(name:Get()) end).Run=nil
        p:Button("Load by name",function() w:LoadProfile(name:Get()) end)
        p:ConfirmButton("Delete","Delete profile?",function() w:DeleteProfile(name:Get()) end)
        local geometry=page:Section("Geometry")
        for _,v in ipairs({{"Corner","radius",0,16,8},{"Border","border",0,4,2},{"Spacing","gap",0,14,3},{"Thickness","stripe",1,8,3},{"Text size","text",11,18,13}}) do
            geometry:Slider(v[1],v[3],v[4],1,v[5],function(n) w:SetGeometry({[v[2]]=n}) end)
        end
        geometry:Slider("Opacity",30,100,1,100,function(n) w:SetGeometry({opacity=n/100}) end)
        geometry:Button("Unload NineUI",function() w:RequestUnload() end)
        clear.Run=nil
        p:Label("Session only")
    end)
    w:Tab("Help",function(page)
        local s=page:Section("Help")
        for _,key in ipairs({"Ctrl + K   /   search commands","K   /   hide or show","Esc   /   cancel key capture","Click a star to pin a setting","Drag the dotted grip to another column"}) do
            s:Label(key):Tooltip(key)
        end
        s:Button("Back to Design",function() main:Select() end)
    end)
    w:Tab("Tools",function(p)
        local a=p:Section("Appearance")
        a:Dropdown("Style",{"Modern","Classic","Soft","Compact","Minimal"},"Modern",function(v) w:SetStyle(v) end)
        a:Dropdown("Performance",{"Quality","Balanced","Potato"},"Balanced",function(v) w:SetPerformance(v) end)
        a:Toggle("Lock layout",false,function(v) w:LockLayout(v) end)
        a:Button("Reset theme",function()
            themeChoice:Set("Iris",true)
            w:SetTheme("Iris")
            for i,pick in ipairs(picks) do pick:Set(Color3.fromHex(themes.Iris[i]),true) end
        end)
        local b=p:Section("History")
        b:Button("Undo",function() w:Undo() end)
        b:Button("Redo",function() w:Redo() end)
        b:Button("Changed",function() w:Filter(function(c) return c.Changed~=nil end) end)
        b:Button("Enabled",function() w:Filter(function(c) return c.Get and c:Get()==true end) end)
        local info=b:Label("Diagnostics")
        b:Button("Diagnostics",function()
            local d=w:Diagnostics()
            info:Set(d.tabs.." / "..d.sections.." / "..d.controls.." / "..#d.errors)
        end)
        b:Button("Unload",function() w:RequestUnload() end)
        local c=p:Section("Components")
        c:RangeSlider("Range",0,100,1,{20,80})
        c:NumberInput("Value",0,100,1,35)
        c:Checkbox("Preview",true)
        c:Graph("Sample",{10,18,16,24,32,28,44,32,25,30,22,18,24,36,29})
    end)

    w:Tab("Motion",function(page)
        local a=page:Section("Motion")
        a:Slider("Speed",50,200,5,100,function(n) w:SetAnimationSpeed(n/100) end)
        local stroke=a:ColorPicker("Frame",rgb(126,132,156),function(v) w:SetBorder(v) end)
        local n=page:Section("Notifications")
        n:Dropdown("Side",{"Right","Left"},"Right",function(v) w:SetNotifications({Side=v}) end)
        n:Dropdown("Position",{"Bottom","Top"},"Bottom",function(v) w:SetNotifications({Vertical=v}) end)
        n:Slider("Limit",1,6,1,3,function(v) w:SetNotifications({Limit=v}) end)
        n:Slider("Duration",1,10,1,3,function(v) w:SetNotifications({Duration=v}) end)
        n:Button("Test",function() w:Notify("NineUI  /  "..UI.Version,nil,"Success") end)
    end)
    main:Select()
    w:Start()
    return w
end

-- Local avatar preview. Only a supplied character is cloned into the viewport.
function UI.CreateMannequinPreview(parent)
    local stage
    local function frame(p,color)
        local f=Instance.new("Frame")
        f.BorderSizePixel=0; f.BackgroundColor3=color or Color3.new(1,1,1)
        if p==stage then f.ZIndex=3 end
        f.Parent=p
        return f
    end
    local function label(p,text)
        local f=Instance.new("TextLabel")
        f.BorderSizePixel=0; f.BackgroundTransparency=1; f.Text=text
        f.TextColor3=Color3.new(1,1,1); f.Font=Enum.Font.GothamMedium
        f.TextSize=12
        if p==stage then f.ZIndex=3 end
        f.Parent=p
        return f
    end
    local title=label(parent,"Avatar preview")
    title.Position=px(10,4); title.Size=rect(1,-20,0,24)
    title.TextXAlignment=Enum.TextXAlignment.Left
    stage=frame(parent,rgb(23,30,39))
    stage.Position=px(8,32); stage.Size=rect(1,-16,1,-40); stage.ClipsDescendants=true
    local gradient=Instance.new("UIGradient")
    gradient.Rotation=90
    gradient.Color=ColorSequence.new(rgb(32,37,44),rgb(22,26,32))
    gradient.Parent=stage
    local view=Instance.new("ViewportFrame")
    view.Size=UDim2.fromScale(1,1); view.BackgroundTransparency=1
    view.Ambient=rgb(215,215,220); view.LightColor=rgb(255,255,255)
    view.LightDirection=Vector3.new(-1,-1,-1)
    view.Parent=stage
    local outlineView=Instance.new("ViewportFrame")
    outlineView.Size=UDim2.fromScale(1,1); outlineView.BackgroundTransparency=1
    outlineView.Ambient=Color3.new(1,1,1); outlineView.LightColor=Color3.new(0,0,0)
    outlineView.Parent=stage
    view.ZIndex=outlineView.ZIndex+1
    local outlineWorld=Instance.new("WorldModel"); outlineWorld.Parent=outlineView
    local world=Instance.new("WorldModel"); world.Parent=view
    local camera=Instance.new("Camera"); camera.FieldOfView=35; camera.Parent=view
    view.CurrentCamera=camera; outlineView.CurrentCamera=camera
    local fallback=frame(stage,rgb(105,119,135))
    fallback.BackgroundTransparency=1; fallback.Size=UDim2.fromScale(1,1)
    local pieces={
        {.40,.17,.20,.16},{.32,.35,.36,.25},{.16,.35,.13,.28},{.71,.35,.13,.28},
        {.33,.62,.15,.29},{.52,.62,.15,.29}
    }
    for _,r in ipairs(pieces) do
        local f=frame(fallback,rgb(105,119,135))
        f.Position=UDim2.fromScale(r[1],r[2]); f.Size=UDim2.fromScale(r[3],r[4])
    end
    local fill=frame(stage); fill.BackgroundTransparency=1
    local fillStroke=Instance.new("UIStroke"); fillStroke.Parent=fill
    local edges={}
    for i=1,8 do edges[i]=frame(stage) end
    local bones={}
    local pairsOfParts={
        {"Head","UpperTorso"},{"UpperTorso","LowerTorso"},
        {"UpperTorso","LeftUpperArm"},{"LeftUpperArm","LeftLowerArm"},{"LeftLowerArm","LeftHand"},
        {"UpperTorso","RightUpperArm"},{"RightUpperArm","RightLowerArm"},{"RightLowerArm","RightHand"},
        {"LowerTorso","LeftUpperLeg"},{"LeftUpperLeg","LeftLowerLeg"},{"LeftLowerLeg","LeftFoot"},
        {"LowerTorso","RightUpperLeg"},{"RightUpperLeg","RightLowerLeg"},{"RightLowerLeg","RightFoot"},
        {"Head","Torso"},{"Torso","Left Arm"},{"Torso","Right Arm"},{"Torso","Left Leg"},{"Torso","Right Leg"}
    }
    for i=1,#pairsOfParts do bones[i]=frame(stage) end
    local tracer=frame(stage)
    local healthBorder=frame(stage,rgb(12,14,16))
    local healthBack=frame(stage,rgb(12,14,16))
    local health=frame(stage,rgb(0,255,0))
    local dividers={}
    for i=1,4 do dividers[i]=frame(stage,rgb(12,14,16)) end
    local name=label(stage,"Sample")
    local distance=label(stage,"24 m")
    local healthText=label(stage,"100 HP")
    local model,bounds,boundsSize,original=nil,nil,nil,{}
    local snapshot,disposed=nil,false
    local visualOverrides={}
    local opts={}
    local api={}
    local function place(obj,x,y,w,h)
        local size=stage.AbsoluteSize
        local sw,sh=math.max(1,size.X),math.max(1,size.Y)
        obj.Position=UDim2.fromScale(x/sw,y/sh)
        obj.Size=UDim2.fromScale(w/sw,h/sh)
    end
    local function segment(obj,x1,y1,x2,y2,thickness,color,alpha)
        local dx,dy=x2-x1,y2-y1
        obj.AnchorPoint=Vector2.new(.5,.5)
        local size=stage.AbsoluteSize
        obj.Position=UDim2.fromScale((x1+x2)/2/math.max(1,size.X),(y1+y2)/2/math.max(1,size.Y))
        obj.Size=UDim2.fromScale(math.sqrt(dx*dx+dy*dy)/math.max(1,size.X),thickness/math.max(1,size.Y))
        obj.Rotation=math.deg(math.atan2(dy,dx))
        obj.BackgroundColor3=color; obj.BackgroundTransparency=alpha or 0
        obj.Visible=true
    end
    local function restoreVisuals()
        for i=#visualOverrides,1,-1 do
            local entry=visualOverrides[i]
            pcall(function() entry[1][entry[2]]=entry[3] end)
        end
        table.clear(visualOverrides)
    end
    local function override(obj,key,value)
        local ok,old=pcall(function() return obj[key] end)
        if not ok then return end
        if pcall(function() obj[key]=value end) then
            table.insert(visualOverrides,{obj,key,old})
        end
    end
    local function render()
        local w,h=stage.AbsoluteSize.X,stage.AbsoluteSize.Y
        if w<2 or h<2 then return end
        local left,top,right,bottom=w*.11,h*.14,w*.89,h*.93
        local function project(point)
            local v=camera.CFrame:PointToObjectSpace(point)
            local factor=h/(2*math.tan(math.rad(camera.FieldOfView/2))*math.max(.01,-v.Z))
            return w/2+v.X*factor,h/2-v.Y*factor
        end
        if model and bounds and boundsSize then
            local aspect=w/h
            local tangent=math.tan(math.rad(camera.FieldOfView/2))
            local d=(math.max(boundsSize.Y/(2*tangent),boundsSize.X/(2*tangent*aspect))+boundsSize.Z/2)*1.06
            local center=bounds.Position
            d=d*math.max(1,opts.PreviewScale or 1)
            camera.CFrame=CFrame.lookAt(center+Vector3.new(0,0,-d),center)
            left,top,right,bottom=w,h,0,0
            for _,x in ipairs({-1,1}) do for _,y in ipairs({-1,1}) do for _,z in ipairs({-1,1}) do
                local point=bounds:PointToWorldSpace(Vector3.new(boundsSize.X*x/2,boundsSize.Y*y/2,boundsSize.Z*z/2))
                local a,b=project(point)
                left=math.min(left,a); right=math.max(right,a); top=math.min(top,b); bottom=math.max(bottom,b)
            end end end
        end
        local cx,cy=(left+right)/2,(top+bottom)/2
        local bw,bh=(right-left)*(opts.BoxSize or 1),(bottom-top)*(opts.BoxSize or 1)
        local l,r,t,b=cx-bw/2,cx+bw/2,cy-bh/2,cy+bh/2
        for _,e in ipairs(edges) do e.Visible=false end
        if opts.Outline then
            local c=opts.OutlineColor or Color3.new(1,1,1)
            local thick=math.clamp(opts.Thickness or 1,1,6)
            local alpha=math.clamp(opts.Transparency or 0,0,1)
            if opts.BoxStyle=="Corners" then
                local dx,dy=bw*math.clamp(opts.CornerLength or .28,.05,.5),bh*math.clamp(opts.CornerLength or .28,.05,.5)
                local coords={{l,t,l+dx,t},{l,t,l,t+dy},{r,t,r-dx,t},{r,t,r,t+dy},
                    {l,b,l+dx,b},{l,b,l,b-dy},{r,b,r-dx,b},{r,b,r,b-dy}}
                for i,q in ipairs(coords) do segment(edges[i],q[1],q[2],q[3],q[4],thick,c,alpha) end
            else
                local coords={{l,t,r,t},{r,t,r,b},{r,b,l,b},{l,b,l,t}}
                for i,q in ipairs(coords) do segment(edges[i],q[1],q[2],q[3],q[4],thick,c,alpha) end
            end
        end
        gradient.Color=ColorSequence.new(opts.PreviewBackgroundTop or rgb(32,37,44),opts.PreviewBackgroundBottom or rgb(22,26,32))
        title.Text=opts.PreviewTitle or "Avatar preview"
        restoreVisuals()
        fill.Visible=false
        outlineView.Visible=opts.Highlight==true and (opts.HighlightOutlineOpacity or 1)>0
        outlineView.ImageTransparency=1-math.clamp(opts.HighlightOutlineOpacity or 1,0,1)
        local outlineColor=opts.HighlightOutline or rgb(255,60,60)
        for _,part in ipairs(outlineWorld:GetDescendants()) do
            if part:IsA("BasePart") then part.Color=outlineColor end
        end
        for part,col in pairs(original) do
            if part.Parent then
                part.Color=col
            end
        end
        if model and opts.ChamsEnabled and (opts.ChamsMode=="Solid" or opts.ChamsMode=="Original") then
            local color=opts.ChamsColor or Color3.new(1,1,1)
            local material=Enum.Material[opts.ChamsMaterial or "SmoothPlastic"] or Enum.Material.SmoothPlastic
            local opacity=math.clamp(opts.ChamsOpacity or 1,0,1)
            for _,obj in ipairs(model:GetDescendants()) do
                if obj:IsA("BasePart") and obj.Name~="HumanoidRootPart" and obj.Transparency<1 then
                    override(obj,"Color",color); override(obj,"Material",material)
                    override(obj,"Transparency",1-(1-obj.Transparency)*opacity)
                    if opts.ChamsMode=="Solid" and obj:IsA("MeshPart") and not (obj.Name=="Head" and opts.ChamsKeepHead) and not (obj.Name~="Head" and opts.ChamsKeepClothing) then override(obj,"TextureID","") end
                elseif obj:IsA("SpecialMesh") then
                    if opts.ChamsMode=="Solid" and not opts.ChamsKeepHead then override(obj,"TextureId","") end
                elseif obj:IsA("Decal") or obj:IsA("Texture") then
                    if opts.ChamsMode=="Solid" and not opts.ChamsKeepHead then override(obj,"Transparency",1) end
                elseif obj:IsA("SurfaceAppearance") then
                    if opts.ChamsMode=="Solid" and not opts.ChamsKeepClothing then override(obj,"Parent",nil) end
                elseif obj:IsA("Shirt") or obj:IsA("Pants") or obj:IsA("ShirtGraphic") then
                    if opts.ChamsMode=="Solid" and not opts.ChamsKeepClothing then override(obj,"Parent",nil) end
                end
            end
        end
        name.Visible=opts.Name==true
        local nameText=opts.NameText or "Sample"
        local format=opts.NameFormat or "Name"
        if format:find("HP",1,true) then nameText=nameText.." [100 HP]" end
        if format:find("Dist",1,true) then nameText=nameText.." ["..(opts.DistanceText or "24 m").."]" end
        name.Text=nameText; name.TextColor3=opts.NameColor or Color3.new(1,1,1)
        name.TextStrokeTransparency=opts.NameOutline and .2 or 1
        name.TextSize=math.clamp(opts.NameSize or 13,8,24)
        place(name,left-20+(opts.NameX or 0),top-22-(opts.NameY or 0),right-left+40,20)
        distance.Visible=opts.Distance==true
        distance.Text=opts.DistanceText or "24 m"; distance.TextColor3=opts.DistanceColor or Color3.new(1,1,1)
        distance.TextSize=math.clamp(opts.DistanceSize or 12,8,24)
        place(distance,left-20,bottom+1,right-left+40,20)
        health.Visible=opts.Health==true
        local hw=math.clamp(opts.HealthWidth or 3,1,8)
        local hl=opts.HealthOrientation=="Horizontal" and right-left or bottom-top
        hw=math.min(hw,hl*.12)
        local hx,hy,barW,barH
        if opts.HealthOrientation=="Horizontal" then
            hx=cx-hl/2+(opts.HealthX or 0); hy=bottom+(opts.HealthY or 0)
            barW,barH=hl,hw
        else
            hx=left+(opts.HealthX or 0); hy=bottom+(opts.HealthY or 0)-hl
            barW,barH=hw,hl
        end
        local border=math.clamp(opts.HealthBorderWidth or 0,0,5)
        local pct=math.clamp(opts.HealthPercent or 1,0,1)
        healthBorder.Visible=health.Visible and border>0
        healthBorder.BackgroundColor3=opts.HealthBorderColor or rgb(12,14,16)
        place(healthBorder,hx-border,hy-border,barW+2*border,barH+2*border)
        healthBack.Visible=health.Visible
        healthBack.BackgroundColor3=opts.HealthBackground or rgb(12,14,16)
        place(healthBack,hx,hy,barW,barH)
        health.BackgroundColor3=(opts.HealthLowColor or rgb(245,75,75)):Lerp(opts.HealthHighColor or rgb(80,220,130),pct)
        health.Visible=health.Visible and pct>0
        if opts.HealthOrientation=="Horizontal" then place(health,hx,hy,barW*pct,barH)
        else place(health,hx,hy+barH*(1-pct),barW,barH*pct) end
        for i,d in ipairs(dividers) do
            d.Visible=opts.Health==true and opts.HealthSegmented==true and hl>=20
            local gap=math.min(2,hw*.6)
            if opts.HealthOrientation=="Horizontal" then place(d,hx+barW*i/5-gap/2,hy-.75,gap,barH+1.5)
            else place(d,hx-.75,hy+barH*i/5-gap/2,barW+1.5,gap) end
        end
        healthText.Visible=opts.Health==true and opts.HealthText==true
        local hp=math.floor(pct*100+0.5)
        healthText.Text=opts.HealthFormat=="PERCENT" and (tostring(hp).."%") or (opts.HealthFormat=="HP/MAX" and (tostring(hp).."/100") or (tostring(hp).." HP"))
        local hpPos,hpSize=health.Position,health.Size
        place(healthText,hpPos.X.Scale*w-25,hpPos.Y.Scale*h-19,math.max(50,hpSize.X.Scale*w),18)
        tracer.Visible=false
        if opts.Tracer then
            segment(tracer,w/2,opts.TracerOrigin=="Middle" and h/2 or h,cx,b,
                opts.TracerThickness or 1,opts.TracerColor or rgb(255,60,60))
        end
        for _,bone in ipairs(bones) do bone.Visible=false end
        if opts.Skeleton and model then
            for i,pair in ipairs(pairsOfParts) do
                local a,bp=model:FindFirstChild(pair[1]),model:FindFirstChild(pair[2])
                if a and bp and a:IsA("BasePart") and bp:IsA("BasePart") then
                    local x1,y1=project(a.Position); local x2,y2=project(bp.Position)
                    segment(bones[i],x1,y1,x2,y2,opts.SkeletonThickness or 1,opts.SkeletonColor or Color3.new(1,1,1))
                end
            end
        end
    end
    local function prepare(copy)
        for _,obj in ipairs(copy:GetDescendants()) do
            if obj:IsA("LuaSourceContainer") or obj:IsA("Tool") or obj:IsA("Animator") then
                obj:Destroy()
            elseif obj:IsA("Humanoid") then
                -- A viewport is a static illustration and must not enter the death state.
                obj.BreakJointsOnDeath=false
                obj.RequiresNeck=false
                obj.EvaluateStateMachine=false
                obj.Health=obj.MaxHealth
                obj.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
            elseif obj:IsA("BasePart") then
                obj.Anchored=true; obj.CanCollide=false; obj.CanTouch=false; obj.CanQuery=false
            end
        end
        assert(copy:FindFirstChild("Head"),"Incomplete avatar")
        copy:PivotTo(CFrame.new())
    end
    local function install(copy)
        local newBounds,newSize=copy:GetBoundingBox()
        assert(newSize.Y>0,"Empty avatar")
        local colors={}
        for _,obj in ipairs(copy:GetDescendants()) do
            if obj:IsA("BasePart") then colors[obj]=obj.Color end
        end
        restoreVisuals()
        local previous=model
        model,bounds,boundsSize,original=copy,newBounds,newSize,colors
        copy.Parent=world
        outlineWorld:ClearAllChildren()
        local silhouette=copy:Clone()
        if silhouette then
            for _,obj in ipairs(silhouette:GetDescendants()) do
                if obj:IsA("Decal") or obj:IsA("Texture") or obj:IsA("SurfaceAppearance") then obj:Destroy()
                elseif obj:IsA("BasePart") then
                    obj.Size=obj.Size+Vector3.new(.06,.06,.06)
                    obj.Material=Enum.Material.SmoothPlastic
                    if obj:IsA("MeshPart") then pcall(function() obj.TextureID="" end) end
                end
            end
            silhouette.Parent=outlineWorld
        end
        if previous then previous:Destroy() end
        view.Visible=true; fallback.Visible=false
        copy.AncestryChanged:Connect(function()
            if disposed or model~=copy or copy.Parent==world then return end
            task.defer(function()
                if disposed or model~=copy or not world.Parent or not snapshot then return end
                local ok,replacement=pcall(function() return snapshot:Clone() end)
                if ok and replacement then
                    local installed=pcall(install,replacement)
                    if installed then render() else replacement:Destroy() end
                end
            end)
        end)
    end
    function api:SetCharacter(character)
        if disposed or not character then return false end
        local humanoid=character:FindFirstChildOfClass("Humanoid")
        if humanoid and humanoid.Health<=0 then return false end
        local arch=character.Archivable
        local ok,copy=pcall(function() character.Archivable=true; return character:Clone() end)
        pcall(function() character.Archivable=arch end)
        if not ok or not copy then return false end
        local ready,backup=pcall(function()
            prepare(copy)
            copy.Archivable=true
            return copy:Clone()
        end)
        if not ready or not backup then copy:Destroy(); return false end
        local installed=pcall(install,copy)
        if not installed then backup:Destroy(); copy:Destroy(); return false end
        local old=snapshot
        snapshot=backup
        if old then old:Destroy() end
        render()
        return true
    end
    if view.Destroying then
        view.Destroying:Connect(function()
            disposed=true
            restoreVisuals()
            if snapshot then snapshot:Destroy(); snapshot=nil end
        end)
    end
    function api:SetOptions(options) opts=options or {}; render() end
    stage:GetPropertyChangedSignal("AbsoluteSize"):Connect(render)
    view.Visible=false
    return api
end

-- Overlay API. Instances are created only on request; ordinary windows do not depend on it.
function UI.CreateOverlay(options)
    options=options or {}
    local parent=options.Parent or Players.LocalPlayer:WaitForChild("PlayerGui")
    local gui=Instance.new("ScreenGui")
    gui.Name=options.Name or "NineUIOverlay"
    gui.ResetOnSpawn=false
    gui.IgnoreGuiInset=true
    gui.DisplayOrder=options.DisplayOrder or 40
    local groups={}
    local editing,dead=false,false
    local connections={}
    local drag,backup
    local function makeGui(class,p,props)
        local obj=Instance.new(class)
        for k,v in pairs(props) do obj[k]=v end
        obj.Parent=p
        return obj
    end
    local root=makeGui("Frame",gui,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,BorderSizePixel=0})
    local border=makeGui("Frame",root,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,BorderSizePixel=0,Visible=false,ZIndex=20})
    makeGui("UIStroke",border,{Color=Color3.fromRGB(211,76,83),Thickness=2})
    local vx=makeGui("Frame",root,{Size=UDim2.new(0,1,1,0),Position=UDim2.fromScale(.5,0),BackgroundColor3=Color3.fromRGB(100,205,235),BorderSizePixel=0,Visible=false,ZIndex=21})
    local hy=makeGui("Frame",root,{Size=UDim2.new(1,0,0,1),Position=UDim2.fromScale(0,.5),BackgroundColor3=Color3.fromRGB(100,205,235),BorderSizePixel=0,Visible=false,ZIndex=21})
    local function button(p,text,pos,size,fn)
        local b=makeGui("TextButton",p,{Text=text,Position=pos,Size=size,BackgroundColor3=Color3.fromRGB(39,42,49),TextColor3=Color3.fromRGB(240,242,248),Font=Enum.Font.GothamMedium,TextSize=12,BorderSizePixel=0,ZIndex=30})
        b.Activated:Connect(fn)
        return b
    end
    local bar=makeGui("Frame",root,{AnchorPoint=Vector2.new(.5,.5),Size=UDim2.fromOffset(300,40),Position=UDim2.fromScale(.5,.5),BackgroundColor3=Color3.fromRGB(25,27,32),BorderSizePixel=0,Visible=false,ZIndex=30})
    local overlay={}
    local function viewport()
        local v=root.AbsoluteSize
        if not v or v.X<1 or v.Y<1 then return Vector2.new(1920,1080) end
        return v
    end
    local responsive=options.Responsive==true
    local refWidth,refHeight=options.ReferenceWidth or 1920,options.ReferenceHeight or 1080
    local function layout(g)
        local vp=viewport()
        local factor=responsive and math.clamp(math.min(vp.X/math.max(1,refWidth),vp.Y/math.max(1,refHeight)),.65,1.5) or 1
        local sc=g.Scale*factor
        local x,y,w,h=0,0,0,0
        for _,item in ipairs(g.Items) do
            local iw,ih
            if item.Kind=="Text" then
                iw=math.max(18,math.ceil(#item.Text*item.Size*sc*.60))
                ih=math.ceil(item.Size*sc*1.35)
                item.Frame.TextSize=math.clamp(item.Size*sc,8,64)
            else
                iw,ih=math.max(1,item.Width*sc),math.max(1,item.Height*sc)
            end
            item.Frame.Position=UDim2.fromOffset(x+item.X,y+item.Y)
            item.Frame.Size=UDim2.fromOffset(iw,ih)
            item.Frame.Visible=item.Visible or (editing and g.EditWhenHidden)
            if item.Visible then
                w=math.max(w,x+item.X+iw); h=math.max(h,y+item.Y+ih)
                if g.Layout=="Horizontal" then x=x+iw+g.Gap*sc else y=y+ih+g.Gap*sc end
            end
        end
        g.Frame.Size=UDim2.fromOffset(math.max(12,w+10),math.max(12,h+8))
        g.Frame.Position=UDim2.fromScale(g.X,g.Y)
        g.Frame.Visible=g.Visible or (editing and g.EditWhenHidden)
        g.Frame.BackgroundTransparency=editing and .65 or 1-g.Opacity
        g.Outline.Enabled=editing
        g.Handle.Visible=editing
        g.Grip.Visible=editing
    end
    local function bind(obj,g,item,mode)
        obj.InputBegan:Connect(function(input)
            if not editing or input.UserInputType~=Enum.UserInputType.MouseButton1 then return end
            drag={Group=g,Item=item,Mode=mode,Mouse=game:GetService("UserInputService"):GetMouseLocation(),X=g.X,Y=g.Y,Scale=g.Scale,
                IX=item and item.X or 0,IY=item and item.Y or 0,
                BaseSize=item and item.Size,BaseWidth=item and item.Width,BaseHeight=item and item.Height}
        end)
    end
    function overlay:AddGroup(spec)
        assert(not dead,"Overlay destroyed")
        spec=spec or {}
        local f=makeGui("Frame",root,{BackgroundColor3=Color3.fromRGB(20,22,26),BorderSizePixel=0,Active=true})
        local g={Frame=f,Items={},X=spec.X or .02,Y=spec.Y or .9,Scale=spec.Scale or 1,Layout=spec.Layout or "Horizontal",
            Gap=spec.Gap or 8,Opacity=spec.Opacity or 0,Visible=spec.Visible~=false,EditWhenHidden=spec.EditWhenHidden==true}
        g.Outline=makeGui("UIStroke",f,{Color=Color3.fromRGB(100,205,235),Thickness=1,Enabled=true})
        g.Handle=makeGui("TextButton",f,{Text="Move",Size=UDim2.fromOffset(55,18),Position=UDim2.fromOffset(0,-18),BackgroundColor3=Color3.fromRGB(39,42,49),TextColor3=Color3.new(1,1,1),TextSize=11,ZIndex=25,BorderSizePixel=0})
        g.Grip=makeGui("TextButton",f,{Text="◢",Size=UDim2.fromOffset(17,17),Position=UDim2.new(1,-17,1,-17),BackgroundColor3=Color3.fromRGB(39,42,49),TextColor3=Color3.new(1,1,1),TextSize=12,ZIndex=25,BorderSizePixel=0})
        bind(g.Handle,g,nil,"Move"); bind(g.Grip,g,nil,"Scale")
        function g:SetPosition(x,y) self.X,self.Y=x,y; layout(self) end
        function g:SetScale(v) self.Scale=math.clamp(v,.5,2); layout(self) end
        function g:SetLayout(v) assert(v=="Horizontal" or v=="Vertical"); self.Layout=v; layout(self) end
        function g:SetVisible(v) self.Visible=v==true; layout(self) end
        function g:SetOpacity(v) self.Opacity=math.clamp(v,0,1); layout(self) end
        local function item(kind,text,color,sp)
            sp=sp or {}
            local obj
            if kind=="Text" then
                obj=makeGui("TextLabel",f,{Text=text,TextColor3=color or Color3.new(1,1,1),Font=Enum.Font.Code,BackgroundTransparency=1,BorderSizePixel=0,TextXAlignment=Enum.TextXAlignment.Left,Active=true})
            else
                obj=makeGui("Frame",f,{BackgroundColor3=Color3.fromRGB(35,38,43),BorderSizePixel=0,Active=true})
            end
            local it={Kind=kind,Frame=obj,Text=text or "",Size=sp.Size or 13,Width=sp.Width or 180,Height=sp.Height or 8,X=sp.X or 0,Y=sp.Y or 0,Visible=sp.Visible~=false}
            if kind=="Bar" then
                it.Fill=makeGui("Frame",obj,{Size=UDim2.fromScale(1,1),BackgroundColor3=color or Color3.new(1,1,1),BorderSizePixel=0})
            end
            it.Outline=makeGui("UIStroke",obj,{Color=Color3.fromRGB(115,125,137),Thickness=1,Enabled=editing})
            function it:SetText(v) if self.Kind~="Text" or self.Text==v then return end; self.Text=tostring(v); self.Frame.Text=self.Text; layout(g) end
            function it:SetColor(v) if self.Kind=="Text" then self.Frame.TextColor3=v else self.Fill.BackgroundColor3=v end end
            function it:SetValueColor(value,rules,defaultColor)
                local selected=defaultColor
                for _,rule in ipairs(rules or {}) do
                    if (rule.Below and value<rule.Below) or (rule.Above and value>rule.Above) then
                        selected=rule.Color; break
                    end
                end
                if selected then self:SetColor(selected) end
            end
            function it:SetProgress(v) if self.Fill then self.Fill.Size=UDim2.fromScale(math.clamp(v,0,1),1) end end
            function it:SetVisible(v) if self.Visible~=(v==true) then self.Visible=v==true; layout(g) end end
            function it:SetOffset(x,y) self.X,self.Y=x,y; layout(g) end
            function it:SetSize(w,h)
                if self.Kind=="Text" then self.Size=math.clamp(w,8,64)
                else self.Width=math.max(1,w); self.Height=math.max(1,h or self.Height) end
                layout(g)
            end
            it.Grip=makeGui("TextButton",obj,{Text="◢",Size=UDim2.fromOffset(12,12),Position=UDim2.new(1,-12,1,-12),TextSize=10,BackgroundColor3=Color3.fromRGB(39,42,49),TextColor3=Color3.new(1,1,1),BorderSizePixel=0,ZIndex=25,Visible=editing})
            if options.MoveItems==false then
                bind(obj,g,nil,"Move")
                it.Grip.Visible=false
            else
                bind(obj,g,it,"Item")
                bind(it.Grip,g,it,"Scale")
            end
            table.insert(g.Items,it); layout(g)
            return it
        end
        function g:AddText(text,color,sp) return item("Text",tostring(text),color,sp) end
        function g:AddBar(color,sp) return item("Bar","",color,sp) end
        table.insert(groups,g); layout(g)
        return g
    end
    function overlay:GetLayout()
        local data={}
        for i,g in ipairs(groups) do
            local row={X=g.X,Y=g.Y,Scale=g.Scale,Layout=g.Layout,Opacity=g.Opacity,Items={}}
            for j,it in ipairs(g.Items) do row.Items[j]={X=it.X,Y=it.Y,Size=it.Size,Width=it.Width,Height=it.Height} end
            data[i]=row
        end
        return data
    end
    function overlay:SetLayout(data)
        for i,row in ipairs(data or {}) do
            local g=groups[i]
            if g then
                g.X=row.X or g.X; g.Y=row.Y or g.Y; g.Scale=row.Scale or g.Scale
                g.Layout=row.Layout or g.Layout; g.Opacity=row.Opacity or g.Opacity
                for j,v in ipairs(row.Items or {}) do
                    local it=g.Items[j]
                    if it then it.X=v.X or 0; it.Y=v.Y or 0; it.Size=v.Size or it.Size; it.Width=v.Width or it.Width; it.Height=v.Height or it.Height end
                end
                layout(g)
            end
        end
    end
    local zoneFrames={}
    local function drawZones()
        for _,z in ipairs(zoneFrames) do z:Destroy() end
        table.clear(zoneFrames)
        if not editing or options.ShowSafeZones==false then return end
        for _,z in ipairs(options.SafeZones or {}) do
            local f=makeGui("Frame",root,{Position=UDim2.fromScale(z.X or 0,z.Y or 0),Size=UDim2.fromScale(z.Width or .1,z.Height or .1),
                BackgroundColor3=Color3.fromRGB(228,157,72),BackgroundTransparency=.90,BorderSizePixel=0,ZIndex=15})
            makeGui("UIStroke",f,{Color=Color3.fromRGB(228,157,72),Transparency=.45,Thickness=1})
            makeGui("TextLabel",f,{Text=z.Name or "Safe zone",Size=UDim2.new(1,0,0,18),BackgroundTransparency=1,
                TextColor3=Color3.fromRGB(240,185,112),TextSize=11,Font=Enum.Font.GothamMedium,ZIndex=16})
            table.insert(zoneFrames,f)
        end
    end
    function overlay:SetResponsive(enabled,width,height)
        responsive=enabled==true
        refWidth=width or refWidth; refHeight=height or refHeight
        for _,g in ipairs(groups) do layout(g) end
    end
    function overlay:SetSafeZones(zones,show)
        options.SafeZones=zones or {}
        options.ShowSafeZones=show~=false
        drawZones()
    end
    table.insert(connections,root:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
        if responsive then for _,g in ipairs(groups) do layout(g) end end
    end))
    local styleList,styleButton
    function overlay:SetEditing(value,commit)
        if dead or editing==(value==true) then return end
        editing=value==true
        if editing then backup=self:GetLayout()
        elseif commit==false and backup then self:SetLayout(backup) end
        drag=nil; border.Visible=editing; bar.Visible=editing; vx.Visible=false; hy.Visible=false
        drawZones()
        if styleList then
            styleList.Visible=false
            if editing and options.GetStyle then styleButton.Text="Style: "..tostring(options.GetStyle()) end
        end
        for _,g in ipairs(groups) do
            for _,it in ipairs(g.Items) do it.Outline.Enabled=editing and options.MoveItems~=false; it.Grip.Visible=editing and options.MoveItems~=false end
            layout(g)
        end
        if not editing and options.OnEditFinished then options.OnEditFinished(commit~=false,self:GetLayout()) end
    end
    function overlay:Destroy()
        if dead then return end
        dead=true
        for _,c in ipairs(connections) do c:Disconnect() end
        gui:Destroy()
    end
    local apply=button(bar,"Apply",UDim2.fromOffset(143,5),UDim2.fromOffset(75,30),function() overlay:SetEditing(false,true) end)
    apply.TextColor3=Color3.fromRGB(163,232,255)
    apply.TextStrokeColor3=Color3.fromRGB(60,185,255)
    apply.TextStrokeTransparency=.35
    apply.Font=Enum.Font.GothamBold
    makeGui("UIStroke",apply,{Color=Color3.fromRGB(100,205,235),Transparency=.25,Thickness=1})
    button(bar,"Cancel",UDim2.fromOffset(223,5),UDim2.fromOffset(72,30),function() overlay:SetEditing(false,false) end)
    if options.EditorStyles then
        styleList=makeGui("Frame",root,{AnchorPoint=Vector2.new(.5,0),Position=UDim2.new(.5,0,.5,24),Size=UDim2.fromOffset(140,#options.EditorStyles*32),
            BackgroundColor3=Color3.fromRGB(25,27,32),BorderSizePixel=0,Visible=false,ZIndex=31})
        local current=options.CurrentStyle or options.EditorStyles[1]
        styleButton=button(bar,"Style: "..tostring(current),UDim2.fromOffset(5,5),UDim2.fromOffset(133,30),function()
            styleList.Visible=not styleList.Visible
        end)
        for i,name in ipairs(options.EditorStyles) do
            local b=button(styleList,name,UDim2.fromOffset(0,(i-1)*32),UDim2.fromOffset(140,30),function()
                current=name; styleButton.Text="Style: "..name; styleList.Visible=false
                if options.OnStyleChanged then options.OnStyleChanged(name) end
            end)
            b.ZIndex=32
        end
    end
    if options.ToggleKey then
        local keys=game:GetService("UserInputService")
        table.insert(connections,keys.InputBegan:Connect(function(e,used)
            local key=type(options.ToggleKey)=="function" and options.ToggleKey() or options.ToggleKey
            if editing and not used and e.KeyCode==key then overlay:SetEditing(false,true) end
        end))
    end
    local input=game:GetService("UserInputService")
    table.insert(connections,input.InputChanged:Connect(function(e)
        if not drag or e.UserInputType~=Enum.UserInputType.MouseMovement then return end
        local d=input:GetMouseLocation()-drag.Mouse
        local g,it=drag.Group,drag.Item
        local vp=viewport()
        vx.Visible=false; hy.Visible=false
        if drag.Mode=="Scale" then
            local factor=math.clamp(1+d.X/160,.5,2)
            if it then
                if it.Kind=="Text" then it.Size=math.clamp(drag.BaseSize*factor,8,64)
                else
                    it.Width=math.clamp(drag.BaseWidth*factor,20,600); it.Height=math.clamp(drag.BaseHeight*factor,3,32)
                end
            else g.Scale=math.clamp(drag.Scale*factor,.5,2) end
        elseif it then
            it.X,it.Y=drag.IX+d.X,drag.IY+d.Y
        else
            local x=math.clamp(drag.X+d.X/vp.X,0,.98)
            local y=math.clamp(drag.Y+d.Y/vp.Y,0,.98)
            if options.Snap~=false then
                local threshold=options.SnapDistance or 12
                local sz=g.Frame.AbsoluteSize
                if math.abs(x*vp.X+sz.X/2-vp.X/2)<=threshold then x=(vp.X/2-sz.X/2)/vp.X; vx.Visible=true end
                if math.abs(y*vp.Y+sz.Y/2-vp.Y/2)<=threshold then y=(vp.Y/2-sz.Y/2)/vp.Y; hy.Visible=true end
            end
            g.X,g.Y=x,y
        end
        layout(g)
    end))
    table.insert(connections,input.InputEnded:Connect(function(e)
        if e.UserInputType==Enum.UserInputType.MouseButton1 then
            if drag and drag.Item then drag.Item._baseSize=nil; drag.Item._baseWidth=nil; drag.Item._baseHeight=nil end
            drag=nil; vx.Visible=false; hy.Visible=false
        end
    end))
    parent=parent or game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
    gui.Parent=parent
    overlay.Gui=gui
    return overlay
end

-- Optional component factories. All returned handles support :Destroy().
local function component(parent,kind,size,pos,color)
    return block(kind,parent,size or UDim2.fromScale(1,1),pos,color,6)
end
local function labelFor(parent,value,size,pos,click)
    return caption(parent,tostring(value),size,pos,click and field or nil,click)
end
local function handleFor(root)
    local h={Root=root}
    function h:Destroy() root:Destroy() end
    return h
end
function UI.CreateSplitView(parent,options)
    options=options or {}
    local root=component(parent,"Frame")
    local left=component(root,"Frame",UDim2.fromScale(.5,1))
    local right=component(root,"Frame",UDim2.fromScale(.5,1))
    local grip=component(root,"TextButton",px(6,1),nil,field)
    grip.Text=""; grip.Size=UDim2.new(0,6,1,0)
    local ratio=math.clamp(options.Ratio or .5,.15,.85)
    local function layout()
        left.Size=UDim2.new(ratio,-3,1,0)
        right.Position=UDim2.new(ratio,3,0,0)
        right.Size=UDim2.new(1-ratio,-3,1,0)
        grip.Position=UDim2.new(ratio,-3,0,0)
    end
    local dragging=false
    grip.InputBegan:Connect(function(e) if e.UserInputType==Enum.UserInputType.MouseButton1 then dragging=true end end)
    local c=Input.InputChanged:Connect(function(e)
        if dragging and e.UserInputType==Enum.UserInputType.MouseMovement and root.AbsoluteSize.X>0 then
            ratio=math.clamp((e.Position.X-root.AbsolutePosition.X)/root.AbsoluteSize.X,.15,.85); layout()
        end
    end)
    local endC=Input.InputEnded:Connect(function(e) if e.UserInputType==Enum.UserInputType.MouseButton1 then dragging=false end end)
    root.Destroying:Connect(function() c:Disconnect(); endC:Disconnect() end)
    layout()
    local h=handleFor(root); h.Left=left; h.Right=right
    function h:GetRatio() return ratio end
    return h
end
function UI.CreateBreadcrumbs(parent,items,onSelect)
    local root=component(parent,"Frame")
    local h=handleFor(root)
    function h:Set(values)
        root:ClearAllChildren()
        local row=component(root,"Frame")
        stack(row,true,6)
        for i,value in ipairs(values) do
            local b=labelFor(row,value,px(math.max(48,#tostring(value)*8+16),28),nil,function() if onSelect then onSelect(i,value) end end)
            b.TextXAlignment=Enum.TextXAlignment.Center
        end
    end
    h:Set(items or {}); return h
end
function UI.CreateVirtualKeyboard(parent,options)
    options=options or {}
    local root=component(parent,"Frame")
    local h=handleFor(root)
    local keys=options.Keys or {"1 2 3 4 5 6 7 8 9 0","Q W E R T Y U I O P","A S D F G H J K L","Z X C V B N M","Space Backspace"}
    local target=options.Target
    for r,line in ipairs(keys) do
        local row=component(root,"Frame",UDim2.new(1,0,1/#keys,0),UDim2.fromScale(0,(r-1)/#keys))
        local letters={}
        for key in line:gmatch("%S+") do table.insert(letters,key) end
        for i,key in ipairs(letters) do
            local b=labelFor(row,key,UDim2.new(1/#letters,-3,1,-3),UDim2.fromScale((i-1)/#letters,0),function()
                if not target or not target:IsA("TextBox") then return end
                if key=="Backspace" then target.Text=target.Text:sub(1,-2)
                else target.Text=target.Text..(key=="Space" and " " or key) end
            end)
            b.TextXAlignment=Enum.TextXAlignment.Center
        end
    end
    function h:SetTarget(box) target=box end
    return h
end
function UI.CreateNumberInput(parent,options)
    options=options or {}
    local root=component(parent,"Frame",UDim2.new(1,0,0,30))
    local box=component(root,"TextBox",UDim2.fromScale(1,1),nil,field)
    box.ClearTextOnFocus=false; box.TextColor3=ink; box.Font=Enum.Font.GothamMedium; box.TextSize=13
    local value
    local h=handleFor(root)
    function h:Set(v,silent)
        v=tonumber(v)
        if not v or v~=v or math.abs(v)==math.huge then box.Text=tostring(value or 0); return false end
        value=math.clamp(v,options.Min or -1e9,options.Max or 1e9)
        box.Text=tostring(value)..(options.Unit and (" "..options.Unit) or "")
        if not silent and options.Changed then options.Changed(value) end
        return true
    end
    function h:Get() return value end
    box.FocusLost:Connect(function()
        local raw=box.Text
        if options.Unit then raw=raw:gsub("%s*"..options.Unit:gsub("(%W)","%%%1").."$","") end
        h:Set(raw)
    end)
    h:Set(options.Value or 0,true); return h
end
function UI.CreateTimeInput(parent,options)
    options=options or {}
    local root=component(parent,"Frame",UDim2.new(1,0,0,30))
    local box=component(root,"TextBox",UDim2.fromScale(1,1),nil,field)
    box.ClearTextOnFocus=false; box.TextColor3=ink; box.Font=Enum.Font.GothamMedium; box.TextSize=13
    local h=handleFor(root); local seconds=0
    function h:Set(v,silent)
        seconds=math.clamp(math.floor(tonumber(v) or seconds),0,86399)
        box.Text=string.format("%02d:%02d:%02d",math.floor(seconds/3600),math.floor(seconds/60)%60,seconds%60)
        if not silent and options.Changed then options.Changed(seconds) end
    end
    function h:Get() return seconds end
    box.FocusLost:Connect(function()
        local a,b,c=box.Text:match("^(%d%d?):(%d%d?):(%d%d?)$")
        if a and tonumber(a)<24 and tonumber(b)<60 and tonumber(c)<60 then
            h:Set(tonumber(a)*3600+tonumber(b)*60+tonumber(c))
        else h:Set(seconds,true) end
    end)
    h:Set(options.Value or 0,true); return h
end
function UI.CreateAsyncButton(parent,title,action)
    local busy=false
    local b
    b=labelFor(parent,title,UDim2.new(1,0,0,30),nil,function()
        if busy then return end
        busy=true
        local obj=b
        if obj then obj.Text="…" end
        task.spawn(function()
            local ok,err=pcall(action)
            busy=false
            if obj and obj.Parent then obj.Text=title end
            if not ok then warn(err) end
        end)
    end)
    b.Name="NineUIAsyncButton"; b.TextXAlignment=Enum.TextXAlignment.Center
    return handleFor(b)
end
function UI.MigrateConfig(data,target,steps)
    assert(type(data)=="table","Expected config table")
    local function clone(v,seen)
        if type(v)~="table" then return v end
        seen=seen or {}; if seen[v] then return seen[v] end
        local out={}; seen[v]=out
        for k,x in pairs(v) do out[k]=clone(x,seen) end
        return out
    end
    local result=clone(data)
    local version=tonumber(result.__version) or 1
    assert(version<=target,"Config is newer than target")
    while version<target do
        local step=steps and steps[version]
        if step then local updated=step(result); if updated then result=updated end end
        version=version+1; result.__version=version
    end
    return result
end

local focusOrder=0
local modalStacks=setmetatable({},{__mode="k"})
function UI.FocusWindow(window)
    if not window or not window.Gui or not window.Gui.Parent then return end
    focusOrder+=1
    window.Gui.DisplayOrder=20+focusOrder
end
function UI.PushModal(window,title,size)
    assert(window and window.Gui,"Expected NineUI window")
    local stackList=modalStacks[window] or {}; modalStacks[window]=stackList
    local gui=window.Gui
    local layer=component(gui,"Frame",UDim2.fromScale(1,1),nil,base)
    layer.BackgroundTransparency=.35; layer.ZIndex=80+#stackList*2; layer.Active=true
    local card=component(layer,"Frame",size or px(360,220),UDim2.fromScale(.5,.5),panel)
    card.AnchorPoint=Vector2.new(.5,.5); card.ZIndex=layer.ZIndex+1
    labelFor(card,title,UDim2.new(1,-48,0,32),px(12,6))
    local h=handleFor(layer); h.Body=card
    local destroy=h.Destroy
    function h:Destroy()
        local index=table.find(stackList,self)
        if index then table.remove(stackList,index) end
        destroy(self)
    end
    local close=labelFor(card,"×",px(30,28),UDim2.new(1,-38,0,8),function() h:Destroy() end)
    close.TextXAlignment=Enum.TextXAlignment.Center
    table.insert(stackList,h)
    layer.Destroying:Connect(function()
        local index=table.find(stackList,h); if index then table.remove(stackList,index) end
    end)
    return h
end
function UI.ShowCommandPalette(window,commands)
    local modal=UI.PushModal(window,"Commands",px(380,320))
    local box=component(modal.Body,"TextBox",UDim2.new(1,-24,0,30),px(12,44),field)
    box.ClearTextOnFocus=false; box.PlaceholderText="Search commands"; box.Text=""; box.TextColor3=ink
    local list=component(modal.Body,"ScrollingFrame",UDim2.new(1,-24,1,-86),px(12,82))
    list.ScrollBarThickness=4
    local function render()
        list:ClearAllChildren()
        local n=0
        for _,cmd in ipairs(commands or {}) do
            if tostring(cmd.Name):lower():find(box.Text:lower(),1,true) then
                local b=labelFor(list,cmd.Name,UDim2.new(1,-6,0,28),px(0,n*32),function()
                    modal:Destroy(); if cmd.Run then task.spawn(cmd.Run) end
                end)
                n+=1
            end
        end
        list.CanvasSize=px(0,n*32)
    end
    box:GetPropertyChangedSignal("Text"):Connect(render); render(); return modal
end
function UI.CreateTestHarness(window)
    local modal=UI.PushModal(window,"Component test",px(400,330))
    local area=component(modal.Body,"Frame",UDim2.new(1,-24,1,-48),px(12,40))
    local number=UI.CreateNumberInput(area,{Value=5,Min=0,Max=10})
    local time=UI.CreateTimeInput(component(area,"Frame",UDim2.new(1,0,0,30),px(0,38)),{Value=3600})
    local action=UI.CreateAsyncButton(component(area,"Frame",UDim2.new(1,0,0,30),px(0,76)),"Test action",function() task.wait(.5) end)
    local crumbs=UI.CreateBreadcrumbs(component(area,"Frame",UDim2.new(1,0,0,30),px(0,114)),{"Home","Test"})
    return modal
end
-- SetLanguage on each window updates registered translations in place.
function UI.SetWindowLanguage(window,code) return window:SetLanguage(code) end

return UI
