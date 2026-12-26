return function(UI,ctx)
    local Input,GuiService,Players,Tween,JSON,TextService=ctx.Input,ctx.GuiService,ctx.Players,ctx.Tween,ctx.JSON,ctx.TextService
    local px,rect,rgb=ctx.px,ctx.rect,ctx.rgb
    local base,panel,field,ink,muted=ctx.base,ctx.panel,ctx.field,ctx.ink,ctx.muted
    local make,block,caption,boldCross,stack,scroll=ctx.make,ctx.block,ctx.caption,ctx.boldCross,ctx.stack,ctx.scroll
    local luminance,foreground=ctx.luminance,ctx.foreground
    local themes,colorClipboard,instances=ctx.themes,ctx.colorClipboard,ctx.instances
    local sharedEnvironment=ctx.sharedEnvironment
ctx.windowOwners=setmetatable({},{__mode="kv"})
function UI.ThemeColors(name)
    local preset=assert(themes[name],"Unknown theme")
    return {Color3.fromHex(preset[1]),Color3.fromHex(preset[2]),Color3.fromHex(preset[3]),Color3.fromHex(preset[4])}
end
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
    local fonts,scale,history,profiles=setmetatable({},{__mode="k"}),1,{},{}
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
    local surfaces=setmetatable({},{__mode="k"})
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
    local state={undo={},redo={},hooks={},logs={},errors={},changes={},recent={},saved={},configOrder={},started=os.clock(),style="Modern",performance="Balanced",geometry={},customThemes={},themeTransitions=opts.ThemeTransitions==true}
    state.textMetrics={}
    state.metricCount=0
    function state.textSize(text,size,font,bounds)
        if #text>128 then return TextService:GetTextSize(text,size,font,bounds) end
        local item=state.textMetrics[text]
        if item and item.size==size and item.font==font and item.bounds==bounds then return item.result end
        local result=TextService:GetTextSize(text,size,font,bounds)
        if not item then
            if state.metricCount>=512 then table.clear(state.textMetrics); state.metricCount=0 end
            state.metricCount+=1
        end
        state.textMetrics[text]={size=size,font=font,bounds=bounds,result=result}
        return result
    end
    state.timings={}
    function state.measure(kind,start,name)
        local t=state.timings[kind]
        if not t then t={Count=0,PeakMs=0,MeanMs=0}; state.timings[kind]=t end
        local ms=(os.clock()-start)*1000
        t.Count+=1
        t.LastMs,t.Page=ms,name
        t.PeakMs=math.max(t.PeakMs,ms)
        t.MeanMs+=(ms-t.MeanMs)/t.Count
        if opts.Diagnostics or gui:GetAttribute("NineUIDiagnostics")==true then
            print(string.format("[NineUI] %s %s %.3f ms (avg %.3f, peak %.3f)",kind,name or "",ms,t.MeanMs,t.PeakMs))
        end
    end
    function api:GetUITimings(reset)
        local result={}
        for kind,sample in pairs(state.timings) do result[kind]=table.clone(sample) end
        if reset then table.clear(state.timings) end
        return result
    end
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
        state.appearanceChanged()
    end
    local function bounded(t,v)
        table.insert(t,v)
        if #t>80 then table.remove(t,1) end
    end
    local function safe(fn,...)
        local ok,err=pcall(fn,...)
        if not ok then bounded(state.errors,tostring(err)) warn(err) end
    end
    ctx.windowOwners[gui]=api
    state.appearanceHandlers={}
    state.dynamic=setmetatable({},{__mode="k"})
    state.decorations=setmetatable({},{__mode="k"})
    function api:OnAppearanceChanged(fn)
        state.appearanceHandlers[fn]=true
        return function() state.appearanceHandlers[fn]=nil end
    end
    function state.appearanceChanged()
        if dead or state.appearanceQueued or not next(state.appearanceHandlers) then return end
        state.appearanceQueued=true
        task.defer(function()
            state.appearanceQueued=false
            if dead then return end
            for fn in pairs(state.appearanceHandlers) do safe(fn) end
        end)
    end
    function state.decorate(obj)
        state.decorations[obj]=true
        obj.BackgroundColor3=state.detail or muted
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
    -- The content backdrop starts directly beneath the header and reaches the footer.
    patternLayer=createBlock("Frame",win,rect(1,0,1,-146),px(0,94))
    patternLayer.Name="BackgroundPattern"
    patternLayer.ClipsDescendants=true
    local patternName="None"
    local patternLines={}
    local backgroundAsset,backgroundOpacity="",.08
    local backgroundImage=createBlock("ImageLabel",patternLayer,UDim2.fromScale(1,1))
    backgroundImage.BackgroundTransparency=1
    backgroundImage.ScaleType=Enum.ScaleType.Crop
    backgroundImage.Visible=false
    backgroundImage.ZIndex=2
    local imageRequest
    function api:SetBackgroundImage(asset,opacity,onResult)
        assert(type(asset)=="string","Expected a Roblox asset ID")
        asset=asset:match("^%s*(.-)%s*$") or asset
        local id=asset:match("^rbxassetid://(%d+)$") or asset:match("^(%d+)$")
            or asset:match("[?&]id=(%d+)") or asset:match("/library/(%d+)")
            or asset:match("/catalog/(%d+)") or asset:match("/store/asset/(%d+)")
        assert(asset=="" or id,"Invalid Roblox asset ID")
        assert(opacity==nil or (type(opacity)=="number" and opacity>=0 and opacity<=1),"Invalid image opacity")
        local nextAsset=id and ("rbxassetid://"..id) or ""
        backgroundOpacity=opacity or backgroundOpacity
        state.appearanceChanged()
        backgroundImage.ImageTransparency=1-backgroundOpacity
        if nextAsset==backgroundAsset and not onResult and imageRequest then return end
        backgroundAsset=nextAsset
        local request={}
        imageRequest=request
        backgroundImage.Visible=false
        patternLayer.Visible=(patternName~="None" or id~=nil) and not collapsed
        if not id then
            backgroundImage.Image=""
            if onResult then onResult("cleared") end
            return
        end
        task.spawn(function()
            local function current()
                return imageRequest==request and not dead and backgroundImage.Parent~=nil
            end
            for index,url in ipairs({nextAsset,"rbxthumb://type=Asset&id="..id.."&w=420&h=420"}) do
                if not current() then return end
                backgroundImage.Image=url
                local deadline=os.clock()+6
                repeat
                    task.wait(.1)
                    if not current() then return end
                    if backgroundImage.IsLoaded then
                        backgroundImage.Visible=true
                        if onResult then onResult(backgroundOpacity==0 and "hidden" or index==1 and "loaded" or "thumbnail") end
                        return
                    end
                until os.clock()>=deadline
            end
            imageRequest=nil
            if onResult then onResult("failed") end
        end)
    end
    rebuildPattern=function()
        local size=patternLayer.AbsoluteSize
        local width,height=size.X/math.max(.01,scale),size.Y/math.max(.01,scale)
        patternLayer.Visible=(patternName~="None" or backgroundAsset~="") and not collapsed
        if patternName=="None" or width<2 or height<2 then
            for _,entry in ipairs(patternLines) do entry.Frame.Visible=false end
            return
        end
        local slate=patternName=="Grid" or patternName=="Vertical"
        local c1=border.Color:Lerp(slate and rgb(85,115,130) or rgb(105,110,125),.65)
        local c2=border.Color:Lerp(slate and rgb(105,125,140) or rgb(120,113,138),.70)
        local colors
        local used=0
        local function line(w,h,x,y,rotation)
            used+=1
            local entry=patternLines[used]
            if not entry then
                local obj=createBlock("Frame",patternLayer,px(w,h),px(x,y),Color3.new(1,1,1))
                obj.AnchorPoint=Vector2.new(.5,.5)
                obj.BackgroundTransparency=.68
                entry={Frame=obj,Gradient=make("UIGradient",obj,{})}
                patternLines[used]=entry
            end
            local obj=entry.Frame
            obj.Size=px(w,h)
            obj.Position=px(x,y)
            obj.Rotation=rotation or 0
            entry.Gradient.Rotation=h>w and 90 or 0
            if entry.First~=c1 or entry.Middle~=c2 then
                colors=colors or ColorSequence.new({
                    ColorSequenceKeypoint.new(0,c1),ColorSequenceKeypoint.new(.52,c2),ColorSequenceKeypoint.new(1,c1)})
                entry.Gradient.Color=colors
                entry.First,entry.Middle=c1,c2
            end
            obj.Visible=true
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
        for i=used+1,#patternLines do patternLines[i].Frame.Visible=false end
    end
    function api:SetBackgroundPattern(name)
        assert(name=="None" or name=="Grid" or name=="Diagonal" or name=="Vertical" or name=="Horizontal","Unknown background pattern")
        patternName=name
        state.appearanceChanged()
        rebuildPattern()
    end
    patternLayer:GetPropertyChangedSignal("AbsoluteSize"):Connect(rebuildPattern)
    -- Window chrome sits behind the controls and shares the active palette.
    local header=createBlock("Frame",win,rect(1,0,0,88),nil,nil,12)
    local headerCorner=header:FindFirstChildOfClass("UICorner")
    local headerFill=createBlock("Frame",header,rect(1,0,0,12),UDim2.new(0,0,1,-12))
    local headerRule=createBlock("Frame",header,rect(1,-2,0,1),rect(0,1,1,-1))
    local footer=createBlock("Frame",win,rect(1,0,0,52),rect(0,0,1,-52),nil,12)
    local footerCorner=footer:FindFirstChildOfClass("UICorner")
    local footerFill=createBlock("Frame",footer,rect(1,0,0,12),px(0,0))
    local footerRule=createBlock("Frame",footer,rect(1,-2,0,1),px(1,0))
    local chromeGradientSurfaces={}
    local chromeGradientObjects=setmetatable({},{__mode="k"})
    local white=Color3.new(1,1,1)
    patternLayer.BackgroundColor3=white
    local patternGradient=make("UIGradient",patternLayer,{Rotation=90})
    local function chromeShade()
        local a,b=palette[2],palette[3]
        local mixed=Color3.new(a.R*.3+b.R*.7,a.G*.3+b.G*.7,a.B*.3+b.B*.7)
        return mixed:Lerp(accent,.035)
    end
    local function addChromeGradient(obj,baseColor,highlight,shade)
        local gradient=make("UIGradient",obj,{Rotation=90})
        local entry={Object=obj,Gradient=gradient,BaseColor=baseColor,Highlight=highlight or .025,Shade=shade or .035}
        chromeGradientObjects[obj]=true
        table.insert(chromeGradientSurfaces,entry)
        return entry
    end
    local function updateChromeGradient(entry)
        local color=entry.BaseColor()
        local top=color:Lerp(white,entry.Highlight)
        local bottom=color:Lerp(Color3.new(0,0,0),entry.Shade)
        entry.Object.BackgroundColor3=white
        entry.Object.BackgroundTransparency=win.BackgroundTransparency
        entry.Gradient.Color=ColorSequence.new(top,bottom)
        return top,bottom
    end
    local chromeBase=function() return chromeShade() end
    local headerGradient=addChromeGradient(header,chromeBase).Gradient
    local footerGradient=addChromeGradient(footer,chromeBase).Gradient
    local headerFillGradient=make("UIGradient",headerFill,{Rotation=90})
    local footerFillGradient=make("UIGradient",footerFill,{Rotation=90})
    updateChrome=function()
        for _,obj in ipairs({header,footer}) do
            obj.BackgroundColor3=white
            obj.BackgroundTransparency=win.BackgroundTransparency
        end
        local headerTop,headerBottom,footerTop,footerBottom
        for _,entry in ipairs(chromeGradientSurfaces) do
            local top,bottom=updateChromeGradient(entry)
            if entry.Object==header then headerTop,headerBottom=top,bottom
            elseif entry.Object==footer then footerTop,footerBottom=top,bottom end
        end
        local headerRatio=math.clamp(headerFill.AbsoluteSize.Y/math.max(1,header.AbsoluteSize.Y),0,1)
        local footerRatio=math.clamp(footerFill.AbsoluteSize.Y/math.max(1,footer.AbsoluteSize.Y),0,1)
        headerFill.BackgroundColor3=white
        headerFill.BackgroundTransparency=win.BackgroundTransparency
        headerFillGradient.Color=ColorSequence.new(headerTop:Lerp(headerBottom,1-headerRatio),headerBottom)
        footerFill.BackgroundColor3=white
        footerFill.BackgroundTransparency=win.BackgroundTransparency
        footerFillGradient.Color=ColorSequence.new(footerTop,footerTop:Lerp(footerBottom,footerRatio))
        local backgroundBase=palette[1]
        patternLayer.BackgroundColor3=white
        patternLayer.BackgroundTransparency=win.BackgroundTransparency
        local themedBackground=backgroundBase:Lerp(accent,.025)
        patternGradient.Color=ColorSequence.new(
            themedBackground:Lerp(rgb(55,69,82),.045),
            themedBackground:Lerp(Color3.new(0,0,0),.015))
        for _,obj in ipairs({headerRule,footerRule}) do
            obj.BackgroundColor3=border.Color
            obj.BackgroundTransparency=.72
        end
    end
    updateChrome()
    -- Only vertical ratios affect the panel gradients.
    do
        local previousHeader,previousFooter
        local function syncRatios()
            local h=headerFill.AbsoluteSize.Y/math.max(1,header.AbsoluteSize.Y)
            local f=footerFill.AbsoluteSize.Y/math.max(1,footer.AbsoluteSize.Y)
            if previousHeader==h and previousFooter==f then return end
            previousHeader,previousFooter=h,f
            updateChrome()
        end
        for _,surface in ipairs({header,headerFill,footer,footerFill}) do
            surface:GetPropertyChangedSignal("AbsoluteSize"):Connect(syncRatios)
        end
    end
    local bar=caption(win,opts.Title or "NineUI",rect(1,-196,0,44),px(16,0),nil,function() end)
    bar.TextXAlignment=Enum.TextXAlignment.Left
    bar.TextSize=23
    bar.Font=Enum.Font.GothamBold
    bar.Active=not opts.FixedWindow
    -- Follow the object's real ancestors, including detached panels and previews
    -- hosted in a different ScreenGui. No polling when a panel is closed.
    function api:IsShowing(obj)
        local node=obj or win
        while node and not dead do
            if node:IsA("LayerCollector") then return node.Enabled and node.Parent~=nil end
            if node:IsA("GuiObject") and not node.Visible then return false end
            node=node.Parent
        end
        return false
    end
    state.visibilityStops={}
    function api:WatchVisibility(obj,changed)
        local links={}
        local last,stopped,ancestry,destroying
        local function sync()
            if stopped or dead then return end
            local shown=api:IsShowing(obj)
            if last~=shown then last=shown; safe(changed,shown) end
        end
        local function detach()
            for _,link in ipairs(links) do link:Disconnect() end
            table.clear(links)
        end
        local function bind()
            if stopped or dead then return end
            detach()
            local node=obj
            while node do
                local layer=node:IsA("LayerCollector")
                if layer or node:IsA("GuiObject") then
                    table.insert(links,node:GetPropertyChangedSignal(layer and "Enabled" or "Visible"):Connect(sync))
                end
                if layer then break end
                node=node.Parent
            end
            sync()
        end
        local function stop()
            if stopped then return end
            stopped=true
            detach()
            ancestry:Disconnect()
            destroying:Disconnect()
            state.visibilityStops[stop]=nil
        end
        ancestry=obj.AncestryChanged:Connect(bind)
        destroying=obj.Destroying:Once(function()
            stop()
            if last and not dead then safe(changed,false) end
        end)
        state.visibilityStops[stop]=true
        bind()
        return stop
    end
    local neonLabels={}
    function state.tintNeon(label,entry)
        if state.classicNeon then
            label.TextColor3=Color3.new(1,1,1)
            label.TextStrokeColor3=rgb(125,201,255)
            label.TextStrokeTransparency=entry.Subtle and .92 or .78
            entry.Gradient.Color=ColorSequence.new({
                ColorSequenceKeypoint.new(0,rgb(235,240,249)),
                ColorSequenceKeypoint.new(.32,rgb(219,232,248)),
                ColorSequenceKeypoint.new(.48,rgb(130,232,255)),
                ColorSequenceKeypoint.new(.56,rgb(255,255,255)),
                ColorSequenceKeypoint.new(.67,rgb(193,175,255)),
                ColorSequenceKeypoint.new(1,rgb(235,240,249))})
            return
        end
        local tint=state.neonAccent or accent
        local ink=foreground(palette[2])
        local base=ink:Lerp(tint,.20)
        local glow=tint:Lerp(ink,.34)
        label.TextColor3=Color3.new(1,1,1)
        label.TextStrokeColor3=tint
        label.TextStrokeTransparency=entry.Subtle and .92 or .78
        entry.Gradient.Color=ColorSequence.new({
            ColorSequenceKeypoint.new(0,base),
            ColorSequenceKeypoint.new(.32,ink:Lerp(tint,.38)),
            ColorSequenceKeypoint.new(.48,glow),
            ColorSequenceKeypoint.new(.56,ink),
            ColorSequenceKeypoint.new(.67,glow),
            ColorSequenceKeypoint.new(1,base)})
    end
    function api:SetNeonAccent(value,classic)
        if classic~=nil then state.classicNeon=classic end
        state.neonAccent=value
        for label,entry in pairs(neonLabels) do
            if label.Parent then state.tintNeon(label,entry) end
        end
    end
    function state.animateNeon(entry,enabled)
        if entry.Tween then entry.Tween:Cancel(); entry.Tween=nil end
        entry.Gradient.Offset=Vector2.new(enabled and -1 or 0,0)
        if enabled then
            entry.Tween=Tween:Create(entry.Gradient,TweenInfo.new(2.8,Enum.EasingStyle.Linear,Enum.EasingDirection.InOut,-1,false),{Offset=Vector2.new(1,0)})
            if entry.Shown then entry.Tween:Play() end
        end
    end
    local function neonMotion(enabled)
        for _,entry in pairs(neonLabels) do state.animateNeon(entry,enabled) end
    end
    function api:StyleNeonText(label,subtle)
        assert(label:IsA("TextLabel") or label:IsA("TextButton"),"Expected text control")
        if neonLabels[label] then return label end
        neonLabels[label]={Gradient=make("UIGradient",label,{}),Subtle=subtle==true}
        local entry=neonLabels[label]
        state.tintNeon(label,entry)
        self:WatchVisibility(label,function(shown)
            entry.Shown=shown
            if entry.Tween then
                if shown then entry.Tween:Play() else entry.Tween:Pause() end
            end
        end)
        label.Destroying:Once(function()
            local entry=neonLabels[label]
            if entry and entry.Tween then entry.Tween:Cancel() end
            neonLabels[label]=nil
        end)
        state.animateNeon(neonLabels[label],motion)
        return label
    end
    if opts.TitleNeon~=false then api:StyleNeonText(bar) end
    local titleDragged=false
    local titleHoverTween
    local function titleHover(hovered)
        local titleScale=state.homeTitleScale
        if not titleScale then return end
        if titleHoverTween then titleHoverTween:Cancel(); titleHoverTween=nil end
        local target=hovered and 1.12 or 1
        if motion then
            titleHoverTween=Tween:Create(titleScale,TweenInfo.new(.22,Enum.EasingStyle.Sine,Enum.EasingDirection.Out),{Scale=target})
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
    local sidePane=block("Frame",win,px(0,0),px(12,100),panel,0)
    sidePane.Visible=false
    local sidePaneWidth,paneWidth=0,0
    local tabPreviewHost=createBlock("Frame",win,px(0,0),px(0,0))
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
    local subTabSidebar=block("Frame",body,rect(0,0,1,-50),px(0,50),palette[1])
    subTabSidebar.Name="NineUISubTabSidebar"
    subTabSidebar.Visible=false
    subTabSidebar.ClipsDescendants=true
    subTabSidebar.ZIndex=5
    local sidebarStroke=subTabSidebar:FindFirstChildOfClass("UIStroke")
    if sidebarStroke then sidebarStroke:Destroy() end
    addChromeGradient(subTabSidebar,function() return palette[1]:Lerp(accent,.025) end)
    updateChromeGradient(chromeGradientSurfaces[#chromeGradientSurfaces])
    local subTabDivider=block("Frame",subTabSidebar,rect(0,1,1,0),rect(1,-1,0,0),border.Color)
    subTabDivider.ZIndex=6
    local subTabNav=scroll(subTabSidebar,rect(1,0,1,0),px(0,0),true)
    subTabNav.Name="NineUISubTabList"
    subTabNav.BackgroundTransparency=1
    subTabNav.BorderSizePixel=0
    subTabNav.ScrollBarThickness=0
    subTabNav.ScrollingDirection=Enum.ScrollingDirection.Y
    subTabNav.HorizontalScrollBarInset=Enum.ScrollBarInset.None
    subTabNav.VerticalScrollBarInset=Enum.ScrollBarInset.None
    subTabNav.AutomaticCanvasSize=Enum.AutomaticSize.None
    local subTabPadding=make("UIPadding",subTabNav,{PaddingLeft=UDim.new(0,6),PaddingRight=UDim.new(0,6),
        PaddingTop=UDim.new(0,12),PaddingBottom=UDim.new(0,12)})
    local subTabStack=stack(subTabNav,false,6)
    local subTabButtons={}
    local content
    local subTabSidebarCollapsed=false
    local layout,updateSubTabButtons,toggleSubTabSidebar
    local subTabCollapse=caption(subTabSidebar,"",px(36,44),UDim2.new(1,-18,.5,0),nil,function()
        toggleSubTabSidebar(not subTabSidebarCollapsed)
    end)
    subTabCollapse.AnchorPoint=Vector2.new(.5,.5)
    subTabCollapse.ZIndex=12
    -- Draw the triangle at a fixed size independent of font and text-size settings.
    local arrow=make("Frame",subTabCollapse,{Size=px(18,22),AnchorPoint=Vector2.new(.5,.5),
        Position=UDim2.fromScale(.5,.5),BackgroundTransparency=1,BorderSizePixel=0,ZIndex=13})
    for x=0,17 do
        make("Frame",arrow,{Position=UDim2.new(0,x,.5,0),AnchorPoint=Vector2.new(0,.5),
            Size=px(1,math.round(22*(x+1)/18)),BackgroundColor3=accent,BorderSizePixel=0,ZIndex=13})
    end
    function state.tintSidebarArrow()
        for _,strip in ipairs(arrow:GetChildren()) do
            if strip:IsA("Frame") then strip.BackgroundColor3=accent end
        end
    end
    subTabCollapse.BackgroundTransparency=1
    subTabCollapse.TextColor3=accent
    subTabCollapse.Font=Enum.Font.GothamBold
    local collapseStroke=subTabCollapse:FindFirstChildOfClass("UIStroke")
    if collapseStroke then collapseStroke.Transparency=1 end
    local collapseCorner=subTabCollapse:FindFirstChildOfClass("UICorner")
    if collapseCorner then collapseCorner.CornerRadius=UDim.new(0,0) end
    local function syncSubTabCanvas()
        subTabNav.CanvasSize=px(0,math.ceil(subTabStack.AbsoluteContentSize.Y/scale+24))
        subTabDivider.BackgroundColor3=border.Color
    end
    subTabStack:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(syncSubTabCanvas)
    subTabNav:GetPropertyChangedSignal("AbsoluteSize"):Connect(syncSubTabCanvas)
    updateSubTabButtons=function()
        subTabSidebar.BackgroundColor3=white
        subTabDivider.BackgroundColor3=border.Color
        arrow.Rotation=subTabSidebarCollapsed and 180 or 0
        subTabCollapse.TextColor3=accent
        subTabPadding.PaddingLeft=UDim.new(0,subTabSidebarCollapsed and 0 or 6)
        subTabPadding.PaddingRight=UDim.new(0,subTabSidebarCollapsed and 0 or 6)
        for _,entry in ipairs(subTabButtons) do
            local selected=entry.Id==entry.Page.SubTabSelected
            entry.Button.BackgroundColor3=selected and palette[2] or palette[1]
            entry.Button.BackgroundTransparency=1
            entry.Button.TextColor3=surfaceTextColor(2)
            entry.Button.Text=""
            entry.Letter.Text=not subTabSidebarCollapsed and entry.Label or entry.Initial
            entry.Letter.TextSize=(subTabSidebarCollapsed and 15 or 13)+(selected and 2 or 0)
            entry.UpdateHover()
            entry.Letter.Visible=true
            entry.Letter.TextColor3=selected and accent or surfaceTextColor(2):Lerp(palette[1],.18)
            entry.Letter.Font=selected and Enum.Font.GothamBold or Enum.Font.GothamSemibold
            local stroke=entry.Button:FindFirstChildOfClass("UIStroke")
            if stroke then stroke.Transparency=1 end
        end
    end
    toggleSubTabSidebar=function(value)
        value=value==true
        if value==subTabSidebarCollapsed then return end
        local oldSize,oldNavSize=subTabSidebar.Size,subTabNav.Size
        local oldCollapsePosition=subTabCollapse.Position
        local oldPosition,oldContentSize=content.Position,content.Size
        subTabSidebarCollapsed=value
        if layout then layout() end
        local targetSize,targetNavSize=subTabSidebar.Size,subTabNav.Size
        local targetCollapsePosition=subTabCollapse.Position
        local targetPosition,targetContentSize=content.Position,content.Size
        if motion then
            subTabSidebar.Size=oldSize
            subTabNav.Size=oldNavSize
            subTabCollapse.Position=oldCollapsePosition
            content.Position,content.Size=oldPosition,oldContentSize
            local info=TweenInfo.new(.22,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
            Tween:Create(subTabSidebar,info,{Size=targetSize}):Play()
            Tween:Create(subTabNav,info,{Size=targetNavSize}):Play()
            Tween:Create(subTabCollapse,info,{Position=targetCollapsePosition}):Play()
            Tween:Create(content,info,{Position=targetPosition,Size=targetContentSize}):Play()
        end
        updateSubTabButtons()
    end
    local function renderSubTabButtons(page)
        if subTabButtons~=page.SidebarButtons then
            for _,entry in ipairs(subTabButtons) do
                entry.Hovered=false
                if entry.HoverTween then entry.HoverTween:Cancel(); entry.HoverTween=nil end
                entry.Scale.Scale=1
                entry.HoverTarget=nil
                entry.Button.Visible=false
            end
        end
        subTabButtons=page.SidebarButtons or {}
        if page.SidebarButtons then
            for _,entry in ipairs(subTabButtons) do entry.Button.Visible=true end
        elseif page.SubTabItems then
            page.SidebarButtons=subTabButtons
            for index,item in ipairs(page.SubTabItems) do
                local itemId,itemLabel=item.Id,item.Label
                local start=itemLabel:find("%S") or 1
                local firstEnd=utf8.offset(itemLabel,2,start) or (#itemLabel+1)
                local initial=string.sub(itemLabel,start,firstEnd-1)
                local entry={Page=page,Id=itemId,Label=itemLabel,Initial=initial}
                entry.Button=caption(subTabNav,"",rect(1,0,0,38),nil,palette[1],function()
                    if page.SubTabController then page.SubTabController:Select(itemId) end
                end)
                state.dynamic[entry.Button]=true
                entry.Button.LayoutOrder=index
                entry.Button.Font=Enum.Font.GothamSemibold
                entry.Button.TextSize=13
                entry.Button.TextYAlignment=Enum.TextYAlignment.Center
                entry.Button.ZIndex=8
                local corner=entry.Button:FindFirstChildOfClass("UICorner")
                if corner then corner.CornerRadius=UDim.new(0,0) end
                entry.Letter=make("TextLabel",entry.Button,{Size=UDim2.fromScale(1,1),
                    Position=UDim2.fromScale(.5,.5),AnchorPoint=Vector2.new(.5,.5),
                    BackgroundTransparency=1,Text=initial,TextColor3=surfaceTextColor(2),TextSize=15,
                    Font=Enum.Font.GothamSemibold,TextXAlignment=Enum.TextXAlignment.Center,
                    TextYAlignment=Enum.TextYAlignment.Center,Visible=true,Active=false,Selectable=false,ZIndex=9})
                local hoverScale=make("UIScale",entry.Letter,{Scale=1})
                entry.Scale=hoverScale
                function entry.UpdateHover()
                    local selected=page.SubTabSelected==itemId
                    local target=motion and not selected and entry.Hovered and 1.12 or 1
                    if entry.HoverTarget==target and motion and not selected then return end
                    entry.HoverTarget=target
                    if entry.HoverTween then entry.HoverTween:Cancel(); entry.HoverTween=nil end
                    if selected or not motion then
                        hoverScale.Scale=1
                    elseif hoverScale.Scale~=target then
                        entry.HoverTween=Tween:Create(hoverScale,TweenInfo.new(.16,Enum.EasingStyle.Quad,
                            Enum.EasingDirection.Out),{Scale=target})
                        entry.HoverTween:Play()
                    end
                end
                entry.Button.MouseEnter:Connect(function() entry.Hovered=true; entry.UpdateHover() end)
                entry.Button.MouseLeave:Connect(function() entry.Hovered=false; entry.UpdateHover() end)
                local stroke=entry.Button:FindFirstChildOfClass("UIStroke")
                if stroke then stroke.Transparency=1 end
                table.insert(subTabButtons,entry)
            end
        end
        subTabNav.CanvasPosition=Vector2.zero
        syncSubTabCanvas()
        updateSubTabButtons()
    end
    local search
    local function showSubTabSidebar()
        return not stars and active~=nil and active.SubTabItems~=nil and not hideTabs and tabPosition=="Top"
            and not state.homeVisible
    end
    -- A fixed breadcrumb follows the sidebar edge, outside both scrolling panes.
    do
        local row=createBlock("Frame",win,rect(1,-164,0,34),px(152,94))
        row.Name="SubTabPath"
        row.Visible=false
        row.ClipsDescendants=true
        row.ZIndex=4
        local rail=createBlock("Frame",row,px(4,19),px(0,8),accent,2)
        local parentText=createCaption(row,"",px(0,34),px(14,0))
        local childText=createCaption(row,"",px(0,34))
        for _,label in ipairs({parentText,childText}) do
            label.Font=Enum.Font.GothamBold
            label.TextSize=14
            label.TextXAlignment=Enum.TextXAlignment.Left
            label.TextTruncate=Enum.TextTruncate.AtEnd
        end
        local rule=createBlock("Frame",row,px(0,1),nil,accent)
        make("UIGradient",rule,{Transparency=NumberSequence.new({
            NumberSequenceKeypoint.new(0,.15),NumberSequenceKeypoint.new(.52,.72),
            NumberSequenceKeypoint.new(1,1)})})
        local measuredParent,measuredChild=0,0
        local function fitPath()
            if not row.Visible then return end
            local x=subTabSidebar.Size.X.Offset+20
            local width=math.max(0,win.Size.X.Offset-x-16)
            row.Position=px(x,header.Size.Y.Offset)
            row.Size=px(width,34)
            local space=math.max(0,width-14)
            local parentWidth=math.min(measuredParent,math.floor(space*.58))
            local childWidth=math.min(measuredChild,space-parentWidth)
            parentText.Size=px(parentWidth,34)
            childText.Position=px(14+parentWidth,0)
            childText.Size=px(childWidth,34)
            local start=14+parentWidth+childWidth+20
            rule.Position=px(start,17)
            rule.Size=px(math.max(0,width-start),1)
            rule.Visible=width-start>=32
        end
        function state.updatePath()
            row.Visible=showSubTabSidebar() and not collapsed
            if not row.Visible then return end
            local selected
            for _,item in ipairs(active.SubTabItems) do
                if item.Id==active.SubTabSelected then selected=item.Label; break end
            end
            if not selected then row.Visible=false; return end
            local a,b=tr(active.Name).." —",tr(selected)
            if parentText.Text~=a or childText.Text~=b then
                parentText.Text,childText.Text=a,b
                local limit=Vector2.new(10000,34)
                measuredParent=state.textSize(a,14,parentText.Font,limit).X+5
                measuredChild=state.textSize(b,14,childText.Font,limit).X+2
            end
            -- For neutral accents, measure contrast against the subtab itself.
            local monochrome=theme=="Carbon" and accent.R==accent.G and accent.G==accent.B and accent.R>.7
            parentText.TextColor3=monochrome and accent:Lerp(Color3.new(0,0,0),.24)
                or surfaceTextColor(1):Lerp(Color3.new(0,0,0),.2)
            childText.TextColor3=accent
            rail.BackgroundColor3=accent
            rule.BackgroundColor3=accent
            fitPath()
        end
        subTabSidebar:GetPropertyChangedSignal("Size"):Connect(fitPath)
        win:GetPropertyChangedSignal("Size"):Connect(fitPath)
    end
    local toolbar=block("Frame",body,rect(1,0,0,52),rect(0,0,1,-42))
    local toolbarButtons={}
    local leftToolbarCount,plainRightCount=0,0
    toolbar.Name="BottomToolbar"
    toolbar.ZIndex=15
    search=block("TextBox",toolbar,px(0,31),px(90,10.5),panel,8)
    search.PlaceholderText="Search all tabs"
    search.ClearTextOnFocus=false
    search.Text=""
    search.TextColor3=ink
    search.TextSize=13
    search.Font=Enum.Font.Gotham
    search.Visible=false
    local searchOpen=false
    local searchTween
    search.ClipsDescendants=true
    local function setSearchOpen(open)
        if hideToolbar then return end
        if open and state.homeVisible then api:HideHome() end
        if searchTween then searchTween:Cancel(); searchTween=nil end
        searchOpen=open
        if state.searchButton and state.searchIcon then
            state.searchButton.BackgroundColor3=open and accent or palette[2]
            UI.SetIconColor(state.searchIcon,open and foreground(accent) or surfaceTextColor(2))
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
    content=scroll(body,rect(1,0,1,-92),px(0,46))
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
        local started=os.clock()
        local group=state.layoutGroup or sections
        local cache=active and group==active.PageSections and active.LayoutCache
        local key=active and (active.SubTabSelected or false)
        local prev=cache and cache[key]
        local reuse=prev and prev.width==width and prev.columns==count and prev.gap==gap and prev.scale==scale
        local n=0
        if reuse then
            for _,section in ipairs(group) do
                if section.Frame.Visible and not section.InPreview and not section.ParentSection and not section.Floating then
                    n+=1
                    local f=section.Frame
                    local height=section.ParkedHeight or f.AbsoluteSize.Y/scale
                    local old=prev.cards[n]
                    if not old or old.section~=section or old.height~=height or old.order~=f.LayoutOrder
                        or old.pinned~=section.Pinned or old.column~=section.Column or old.span~=section.Span
                        or old.full~=section.FullWidth or old.minimum~=section.MinHeight or old.factor~=section.WidthFactor
                        or old.size~=f.Size or old.position~=f.Position then reuse=false; break end
                end
            end
        end
        local height=0
        if reuse and n==#prev.cards then
            height=prev.height
            for _,entry in ipairs(prev.cards) do
                local s=entry.section
                if s.SyncResizeGrip then s.SyncResizeGrip() end
            end
        else
            local heights={0,0,0}
            local ordered={}
            for index,section in ipairs(group) do
                local f=section.Frame
                if f.Visible and not section.InPreview and not section.ParentSection and not section.Floating then
                    table.insert(ordered,{section=section,index=index,order=f.LayoutOrder,
                        pinned=section.Pinned,column=section.Column,span=section.Span,full=section.FullWidth,
                        minimum=section.MinHeight,factor=section.WidthFactor})
                end
            end
            local original=cache and table.clone(ordered)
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
                    section.ResizeGrip.Visible=not section.Fixed and not state.lock and not section.Moving
                end
                for i=column,column+span-1 do heights[i]=top+cardHeight+gap end
            end
            for i=1,count do height=math.max(height,heights[i]) end
            if cache then
                for _,entry in ipairs(original) do
                    local f=entry.section.Frame
                    entry.position,entry.size=f.Position,f.Size
                    entry.height=entry.section.ParkedHeight or f.AbsoluteSize.Y/scale
                end
                cache[key]={cards=original,width=width,height=height,columns=count,gap=gap,scale=scale}
            end
        end
        content.CanvasSize=px(0,height+8)
        updateScrollbar()
        for i,col in ipairs(cols) do
            col.Visible=i<=count
            col.Size=px(columnWidth,math.max(height,content.AbsoluteSize.Y/scale))
            col.Position=px(12+(i-1)*(columnWidth+gap),0)
        end
        if updateVirtualCards then updateVirtualCards() end
        state.measure("Layout",started,active and active.Name)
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
        local na,nb=utf8.len(a),utf8.len(b)
        if not na or not nb or na<4 or nb<4 or na>32 or nb>32 or math.abs(na-nb)>2 then return false end
        local x,y={},{}
        for _,n in utf8.codes(a) do x[#x+1]=n end
        for _,n in utf8.codes(b) do y[#y+1]=n end
        local limit=math.max(na,nb)>7 and 2 or 1
        local row,nextRow={},{}
        for j=0,nb do row[j]=j end
        for i=1,na do
            nextRow[0]=i
            local best=i
            for j=1,nb do
                local value=math.min(nextRow[j-1]+1,row[j]+1,row[j-1]+(x[i]==y[j] and 0 or 1))
                nextRow[j]=value
                best=math.min(best,value)
            end
            if best>limit then return false end
            row,nextRow=nextRow,row
        end
        return row[nb]<=limit
    end
    local function matchesSearch(c,q,swapped)
        if q=="" then return true end
        if state.searchQuery~=q then
            state.searchQuery=q
            state.searchCache={}
            state.queryWords={}
            for word in q:gmatch("%S+") do
                table.insert(state.queryWords,{text=word,results={}})
            end
        end
        local cached=state.searchCache[c]
        if cached~=nil then return cached end
        local fields={c.Index,c.LocalIndex,c.RU,c.Hint or "",c.AliasIndex or ""}
        local matched=false
        for _,field in ipairs(fields) do
            if field:find(q,1,true) or field:find(swapped,1,true) then matched=true; break end
        end
        if not matched then
            matched=#state.queryWords>0
            for _,part in ipairs(state.queryWords) do
                local word=part.text
                local found=false
                for _,field in ipairs(fields) do
                    for candidate in field:gmatch("%S+") do
                        found=part.results[candidate]
                        if found==nil then
                            found=candidate:find(word,1,true)~=nil or closeWord(word,candidate)
                            if not found and searchAliases[candidate] then
                                for _,alias in ipairs(searchAliases[candidate]) do
                                    if fold(alias):find(word,1,true) then found=true; break end
                                end
                            end
                            part.results[candidate]=found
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
        local started=os.clock()
        state.refreshTicket=nil
        local q=fold(search.Text)
        local swapped=state.swap(q)
        local global=stars or q~="" or state.filter~=nil
        if layout and subTabSidebar.Visible~=(showSubTabSidebar() and not collapsed) then layout() end
        updateSubTabButtons()
        state.updatePath()
        state.dynamic[favorite]=true
        favorite.BackgroundColor3=stars and accent or palette[2]
        UI.SetIconColor(favoriteIcon,stars and foreground(accent) or surfaceTextColor(2))
        if state.searchButton then
            state.dynamic[state.searchButton]=true
            state.searchButton.BackgroundColor3=searchOpen and accent or palette[2]
            UI.SetIconColor(searchIcon,searchOpen and foreground(accent) or surfaceTextColor(2))
        end
        for _,entry in ipairs(toolbarButtons) do
            local selected=state.activeToolbar==entry
            state.dynamic[entry.Button]=true
            entry.Button.BackgroundColor3=selected and accent or palette[2]
            UI.SetIconColor(entry.Icon,selected and foreground(accent) or surfaceTextColor(2))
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
        -- Global results and detached cards need the full tree. On a normal
        -- switch only retire the previous page and evaluate the current one.
        local scoped=active and not global and (state.floatingCount or 0)==0
        local group=scoped and active.PageSections or sections
        if not scoped or state.sectionCount~=#sections or state.fullRefresh then
            group=sections
        elseif state.lastPage and state.lastPage~=active then
            for _,s in ipairs(state.lastPage.PageSections) do
                s.Frame.Visible=false
                if s.ResizeGrip then s.ResizeGrip.Visible=false end
            end
        end
        state.lastPage=active
        state.fullRefresh=not scoped
        state.sectionCount=#sections
        state.layoutGroup=scoped and active.PageSections or sections
        local n=0
        for _,s in ipairs(group) do
            local found=false
            local eligible=s.Floating or ((not state.localOnly or s.Page==active)
                and (global or (active==s.Page and (not active.SubTabFilter or active.SubTabFilter(s)))))
            eligible=eligible and (not stars or s.Favorite) and (not state.focus or state.focus==s)
            for _,c in ipairs(s.Items) do
                local show=eligible and (not s.ParentRow or not s.ParentRow.Condition or s.ParentRow.Condition())
                    and (not state.filter or state.filter(c)) and (not c.Condition or c.Condition())
                    and matchesSearch(c,q,swapped)
                local visible=show and (global or not s.Closed) or false
                if c.Row.Visible~=visible then c.Row.Visible=visible end
                if visible and c.Icon then
                    c.IconLabel.TextColor3=surfaceTextColor(3)
                    UI.SetIconColor(c.Icon,surfaceTextColor(3))
                end
                found=found or show
            end
            s.Frame.Visible=found and not s.Moving or false
            if s.StarButton then
                s.StarButton.BackgroundColor3=s.Favorite and accent or palette[3]
                s.StarButton.BackgroundTransparency=s.Favorite and 0 or (1-surfaceOpacity[3])
                UI.SetIconColor(s.StarIcon,s.Favorite and foreground(accent) or state.detail or muted)
            end
            if s.ResizeGrip then s.ResizeGrip.Visible=not s.Fixed and found and not s.InPreview and not s.Moving and not state.lock and not s.ParentSection and not s.Floating end
            if s.GripButton then s.GripButton.Visible=not s.Fixed and not s.InPreview and not state.lock and not s.ParentSection and not s.Floating end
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
        for i=#group,1,-1 do
            local child=group[i]
            if child.ParentSection and child.Frame.Visible then
                child.ParentSection.Frame.Visible=true
                if global or not child.ParentSection.Closed then child.ParentRow.Row.Visible=true end
            end
        end
        requestSectionLayout()
        empty.Visible=n==0
        empty.Text=lang=="ru" and (stars and "Нет избранного" or "Нет совпадений") or (stars and "No favorites found" or "No matches")
        state.measure("Refresh",started,active and active.Name)
    end
    local function schedule()
        if state.refreshTicket or dead then return end
        local ticket={}
        state.refreshTicket=ticket
        task.defer(function()
            if state.refreshTicket==ticket and not dead then refresh() end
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
        local headerHeight=(collapsed or hideTabs or tabPosition=="Left") and 44 or 94
        local a,b=math.min(w,math.max(1,v.X-12)),math.min(h,math.max(1,v.Y-12))
        paneWidth=sidePaneWidth>0 and math.min(sidePaneWidth,math.floor(a*.38)) or 0
        local inset=paneWidth>0 and paneWidth+12 or 0
        previewWidth=(active and active.Preview and not active.PreviewHidden and not state.homeVisible and a>=680)
            and math.min(active.PreviewWidth or 180,math.floor(a*.28)) or 0
        local rightInset=previewWidth>0 and previewWidth+16 or 0
        local subTabsVisible=showSubTabSidebar()
        local pathOffset=subTabsVisible and 26 or 0
        local subTabWidth=subTabsVisible and (subTabSidebarCollapsed and 40 or 132) or 0
        subTabSidebar.Visible=subTabsVisible and not collapsed
        local subTabTop=math.max(0,headerHeight-44)
        local bottomOffset=subTabTop+(opts.HideFooter and 4 or 42)
        subTabSidebar.Position=px(-12,subTabTop)
        subTabSidebar.Size=rect(0,subTabWidth,1,-bottomOffset)
        subTabNav.Position=px(0,15)
        subTabNav.Size=rect(1,0,1,-15)
        subTabCollapse.Position=UDim2.new(1,-18,.5,0)
        tabPreviewHost.Visible=previewWidth>0 and not collapsed
        local previewTop=44+pathOffset+((hideTabs or tabPosition=="Left") and (hideTabs and 5 or 0) or 59)+14
        tabPreviewHost.Position=rect(1,-12-previewWidth,0,previewTop)
        local availableHeight=math.max(1,b-previewTop-54)
        tabPreviewHost.Size=px(previewWidth,active and active.PreviewFullHeight and availableHeight or math.min(340,availableHeight))
        tabPreviewHost.BackgroundColor3=palette[2]
        tabPreviewHost.BackgroundTransparency=active and active.PreviewFullHeight and 1 or 0
        tabPreviewHost.ZIndex=3
        for _,child in ipairs(tabPreviewHost:GetChildren()) do
            if child:IsA("GuiObject") then child.Visible=active and not active.PreviewHidden and child==active.Preview or false end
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
            content.Position=px(subTabWidth,59+pathOffset)
            content.Size=rect(1,-subTabWidth-(previewWidth>0 and 8 or 0),1,(opts.HideFooter and -63 or -105)-pathOffset)
            scrollRail.Position=rect(1,-8,0,59+pathOffset)
            scrollRail.Size=rect(0,8,1,(opts.HideFooter and -63 or -105)-pathOffset)
        end
        header.Size=rect(1,0,0,headerHeight)
        state.updatePath()
        local patternBottom=opts.HideFooter and 0 or 52
        patternLayer.Position=px(0,headerHeight)
        patternLayer.Size=rect(1,0,1,-headerHeight-patternBottom)
        headerFill.Position=px(0,headerHeight==94 and 44 or 22)
        headerFill.Size=rect(1,0,0,headerHeight==94 and 50 or 22)
        footer.Visible=not collapsed and not opts.HideFooter
        patternLayer.Visible=(patternName~="None" or backgroundAsset~="") and not collapsed
        local toolbarTabShift=132/2-76
        toolbar.Position=rect(0,left+toolbarTabShift,1,-42)
        toolbar.Size=rect(1,-left-toolbarTabShift,0,52)
        empty.Position=px(left+subTabWidth+8,tabPosition=="Left" and 4 or 50+pathOffset)
        if not searchTween then search.Size=px(searchOpen and math.min(sw,math.max(0,a-left-inset-100-#toolbarButtons*42)) or 0,31) end
        search.Position=px(90+leftToolbarCount*42,10.5)
        if collapsed then b=44 end
        x=math.clamp(x or (v.X-a)/2,0,v.X-a)
        y=math.clamp(y or (v.Y-b)/2,0,math.max(0,v.Y-b))
        win.Position,win.Size=px(x,y),px(a,b)
        local k=math.clamp(math.floor((a-left-inset-rightInset-subTabWidth-14)/342),1,capacity)
        local changed=count~=k
        count=k
        requestSectionLayout()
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
                entry.Button.BackgroundColor3=accent
                UI.SetIconColor(entry.Icon,foreground(accent))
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
            local edge=(root.AbsoluteSize-win.AbsoluteSize)/scale
            if opts.Snap~=false then
                if x<9 then x=0 elseif x>edge.X-9 then x=edge.X end
                if y<9 then y=0 elseif y>edge.Y-9 then y=edge.Y end
            end
            -- A translation changes no column widths or card heights.
            x=math.clamp(x,0,math.max(0,edge.X))
            y=math.clamp(y,0,math.max(0,edge.Y))
            win.Position=px(x,y)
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
        local started=os.clock()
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
        if value then state.measure("Open",started,active and active.Name) end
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
        if id and instances[id]==api then instances[id]=nil end
        if not guiDestroying then safe(function() gui.Enabled=false end) end
        ctx.windowOwners[gui]=nil
        table.clear(state.appearanceHandlers)
        for stop in pairs(state.visibilityStops) do stop() end
        safe(neonMotion,false)
        if state.borderTween then safe(state.borderTween.Cancel,state.borderTween) end
        safe(releaseHeldKeybinds)
        for _,releaseShortcut in ipairs(heldShortcuts) do safe(releaseShortcut) end
        table.clear(heldShortcuts)
        safe(closeFloat)
        if state.configDragConnections then
            for _,connection in pairs(state.configDragConnections) do safe(connection.Disconnect,connection) end
            state.configDragConnections,state.configDragRows,state.configDrag=nil,nil,nil
        end
        for _,c in ipairs(controls) do if c.Tween then safe(c.Tween.Cancel,c.Tween) end end
        for tween in pairs(table.clone(activeAnimations)) do safe(tween.Cancel,tween) end
        table.clear(activeAnimations)
        safe(release)
        for _,conn in ipairs(connections) do safe(conn.Disconnect,conn) end
        table.clear(connections)
        if not guiDestroying then safe(gui.Destroy,gui) end
        local mounted=table.clone(integrationOrder)
        for i=#mounted,1,-1 do safe(detachIntegration,mounted[i]) end
        for i=#mounted,1,-1 do safe(runIntegrationCleanups,mounted[i]) end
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
        local layer=createBlock("TextButton",root,UDim2.fromScale(1,1),nil,palette[1])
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
        createCaption(box,lang=="ru" and "Отмена" or "Cancel",rect(.5,-24,0,34),px(16,151),palette[3],closeFloat)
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
        local close=createCaption(box,"×",px(32,30),rect(1,-44,0,10),palette[3],closeFloat)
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
        local search=createBlock("TextBox",leftPane,px(leftWidth-64,32),px(12,12),palette[3],6)
        search.PlaceholderText=t("Search configurations","Поиск конфигураций")
        search.Text=""; search.TextColor3=surfaceTextColor(3); search.ClearTextOnFocus=false
        search.TextXAlignment=Enum.TextXAlignment.Left
        make("UIPadding",search,{PaddingLeft=UDim.new(0,10),PaddingRight=UDim.new(0,6)})
        outlineControl(search)
        local name=createBlock("TextBox",leftPane,px(120,32),px(12,12),palette[3],6)
        name.PlaceholderText=t("New config name","Имя нового конфига")
        name.Text=""; name.TextColor3=surfaceTextColor(3); name.ClearTextOnFocus=false; name.Visible=false
        addButton=createCaption(leftPane,"+",px(32,32),px(leftWidth-44,12),palette[3],function()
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
        cancelNewButton=createCaption(leftPane,"×",px(30,32),px(198,12),palette[3],function()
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
        local function pointerInGui()
            local pointerPosition=Input:GetMouseLocation()
            local inset=GuiService:GetGuiInset()
            return pointerPosition-inset
        end
        local function applyConfigOrder(names)
            local rank={}
            for i,n in ipairs(state.configOrder) do rank[n]=i end
            table.sort(names,function(a,b)
                local ai,bi=rank[a],rank[b]
                if ai and bi then return ai<bi end
                if ai then return true end
                if bi then return false end
                return a<b
            end)
            return names
        end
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
        local renameButton=createCaption(detail,"⋯",px(34,30),rect(1,-48,0,12),palette[3],function()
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
        local renameAction=createCaption(renameMenu,t("Rename","Переименовать"),rect(1,0,1,0),px(0,0),palette[3],function()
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
        local editCancel=createCaption(detail,t("Cancel","Отмена"),rect(.5,-20,0,34),rect(.5,6,0,144),palette[3],function()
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
        local duplicateButton=createCaption(detail,t("Duplicate","Дублировать"),px(actionWidth,36),px(14+actionWidth+actionGap,actionY),palette[3],function()
            if selected then editing=true; mode="duplicate"; populate(); editInput:CaptureFocus() end
        end)
        outlineControl(duplicateButton)
        local deleteButton=createCaption(detail,t("Delete","Удалить"),px(actionWidth,36),px(14+(actionWidth+actionGap)*2,actionY),palette[3],function()
            if not selected then return end
            local removing=selected
            self:Confirm(t("Delete configuration?","Удалить конфигурацию?"),removing,function()
                if execute(remove,removing) then self:ShowConfigManager(options) end
            end,t("Delete","Удалить"))
        end)
        deleteButton.BackgroundColor3=palette[3]:Lerp(rgb(155,57,65),.23)
        outlineControl(deleteButton)
        local function date(value)
            if type(value)~="number" then return t("Unknown","Неизвестно") end
            return os.date(ru and "%d.%m.%Y %H:%M" or "%Y-%m-%d %H:%M",value)
        end
        populate=function()
            local ok,names=pcall(listNames)
            if not ok or type(names)~="table" then names={} end
            names=applyConfigOrder(table.clone(names))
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
            local rowByName={}
            for i,n in ipairs(visible) do
                local row=createCaption(list,n,rect(1,0,0,34),nil,selected==n and palette[3]:Lerp(accent,.2) or palette[3],function()
                    local activeDrag=state.configDrag
                    if activeDrag and activeDrag.name==n and activeDrag.ghost then return end
                    if state.configDragSuppressName==n and os.clock()<(state.configDragSuppressUntil or 0) then return end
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
                rowByName[n]=row
            end
            state.configDragRows=rowByName
            -- Config rows have no visible handle: hold the left mouse button on a row to reorder.
            if not state.configDragConnections then
                local drag={}
                drag.changed=Input.InputChanged:Connect(function(input)
                    local activeDrag=state.configDrag
                    if not activeDrag or input.UserInputType~=Enum.UserInputType.MouseMovement then return end
                    local pos=pointerInGui()
                    if not activeDrag.ghost and (math.abs(pos.X-activeDrag.start.X)+math.abs(pos.Y-activeDrag.start.Y)<6) then return end
                    if not activeDrag.ghost then
                        local source=activeDrag.row
                        local originalSize=source.AbsoluteSize
                        local ghost=source:Clone()
                        ghost.Name="ConfigDragPreview"
                        ghost.Parent=box
                        ghost.AnchorPoint=activeDrag.anchor
                        ghost.Size=px(originalSize.X/scale,originalSize.Y/scale)
                        ghost.ZIndex=80
                        for _,node in ipairs(ghost:GetDescendants()) do
                            if node:IsA("GuiObject") then node.ZIndex=81 end
                        end
                        local ghostScale=make("UIScale",ghost,{Scale=1})
                        animate(ghostScale,.12,{Scale=.94})
                        local rim=make("UIStroke",ghost,{Color=accent,Thickness=2,Transparency=.08})
                        rim.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
                        source.Size=px(originalSize.X/scale,0)
                        source.Visible=false
                        local slot=createBlock("Frame",list,rect(1,0,0,34),nil,accent,6)
                        slot.BackgroundTransparency=1
                        slot.ZIndex=4
                        make("UIStroke",slot,{Color=accent,Thickness=1,Transparency=.18})
                        animate(slot,.12,{BackgroundTransparency=.84})
                        activeDrag.ghost=ghost
                        activeDrag.ghostScale=ghostScale
                        activeDrag.slot=slot
                    end
                    local ghost=activeDrag.ghost
                    local top=box.AbsolutePosition
                    ghost.Position=px(pos.X-top.X,pos.Y-top.Y)
                    local remaining={}
                    for _,n in ipairs(activeDrag.names) do if n~=activeDrag.name then table.insert(remaining,n) end end
                    local insertAt=#remaining+1
                    for i,n in ipairs(remaining) do
                        local row=state.configDragRows and state.configDragRows[n]
                        if row and row.Visible and pos.Y<row.AbsolutePosition.Y+row.AbsoluteSize.Y/2 then insertAt=i; break end
                    end
                    activeDrag.insertAt=insertAt
                    activeDrag.preview=remaining
                    if activeDrag.lastInsertAt~=insertAt then
                        activeDrag.lastInsertAt=insertAt
                        animate(activeDrag.slot,.1,{BackgroundTransparency=.68})
                    end
                    activeDrag.slot.LayoutOrder=insertAt*2-1
                    for i,n in ipairs(remaining) do
                        local row=state.configDragRows and state.configDragRows[n]
                        if row then row.LayoutOrder=i*2 end
                    end
                end)
                drag.ended=Input.InputEnded:Connect(function(input)
                    local activeDrag=state.configDrag
                    if not activeDrag or input.UserInputType~=Enum.UserInputType.MouseButton1 then return end
                    state.configDrag=nil
                    if activeDrag.ghost then
                        state.configDragSuppressName=activeDrag.name
                        state.configDragSuppressUntil=os.clock()+.25
                        task.delay(.27,function()
                            if state.configDragSuppressName==activeDrag.name then
                                state.configDragSuppressName=nil
                                state.configDragSuppressUntil=nil
                            end
                        end)
                        local ordered=activeDrag.preview or {}
                        table.insert(ordered,math.clamp(activeDrag.insertAt or #ordered+1,1,#ordered+1),activeDrag.name)
                        state.configOrder=table.clone(ordered)
                        if type(options.Reorder)=="function" then execute(options.Reorder,table.clone(ordered)) end
                        animate(activeDrag.ghostScale,.12,{Scale=1.04})
                        animate(activeDrag.ghost,.12,{BackgroundTransparency=.22})
                        task.delay(.14/state.speed,function()
                            if activeDrag.ghost and activeDrag.ghost.Parent then activeDrag.ghost:Destroy() end
                        end)
                        populate()
                    end
                end)
                drag.destroying=box.Destroying:Connect(function()
                    drag.changed:Disconnect(); drag.ended:Disconnect(); drag.destroying:Disconnect()
                    state.configDragRows=nil
                    state.configDrag=nil
                    state.configDragConnections=nil
                end)
                state.configDragConnections=drag
            end
            for _,n in ipairs(visible) do
                local row=rowByName[n]
                row.Active=true
                row.MouseButton1Down:Connect(function()
                    if search.Text~="" or editing then return end
                    state.configDragSuppressName=nil
                    state.configDragSuppressUntil=nil
                    local pointerPos=pointerInGui()
                    local rowPos,rowSize=row.AbsolutePosition,row.AbsoluteSize
                    local anchor=Vector2.new(
                        math.clamp((pointerPos.X-rowPos.X)/math.max(1,rowSize.X),0,1),
                        math.clamp((pointerPos.Y-rowPos.Y)/math.max(1,rowSize.Y),0,1))
                    state.configDrag={name=n,row=row,start=pointerPos,anchor=anchor,names=table.clone(visible)}
                end)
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
        local restore=createCaption(box,t("Restore defaults","Восстановить по умолчанию"),rect(1,-32,0,32),rect(0,16,1,-54),palette[3],function()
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
                entry.Button.BackgroundColor3=accent
                UI.SetIconColor(entry.Icon,foreground(accent))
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
            createCaption(box,v[1],rect(1,-12,0,29),px(6,6+(i-1)*32),palette[3],function()
                closeFloat()
                v[2]()
            end)
        end
    end

    function api:SetAccent(value,classic)
        accent=value
        state.detail=theme=="Carbon" and accent.R==accent.G and accent.G==accent.B and muted
            or surfaceTextColor(2):Lerp(accent,.24):Lerp(palette[2],.24)
        for obj in pairs(state.decorations) do obj.BackgroundColor3=state.detail end
        tabPreviewHost.BackgroundColor3=palette[2]
        tip.BackgroundColor3=palette[3]
        mark.BackgroundColor3=palette[2]
        tabs.ScrollBarImageColor3=state.detail
        scrollThumb.BackgroundColor3=state.detail
        if state.eyebrow then state.eyebrow.TextColor3=accent end
        state.appearanceChanged()
        updateSubTabButtons()
        state.tintSidebarArrow()
        self:SetNeonAccent(value,classic)
        state.updatePath()
        if state.borderGradient then
            state.borderGradient.Color=ColorSequence.new({
                ColorSequenceKeypoint.new(0,border.Color),ColorSequenceKeypoint.new(.5,accent),
                ColorSequenceKeypoint.new(1,border.Color)})
        end
        edgeHover(false)
        if stars then favorite.BackgroundColor3=accent; UI.SetIconColor(favoriteIcon,foreground(accent)) end
        if state.activeToolbar then
            state.activeToolbar.Button.BackgroundColor3=accent
            UI.SetIconColor(state.activeToolbar.Icon,foreground(accent))
        end
        if searchOpen and state.searchButton then
            state.searchButton.BackgroundColor3=accent
            UI.SetIconColor(searchIcon,foreground(accent))
        end
        if active and not stars and search.Text=="" and not state.homeVisible and not state.filter then
            active.Button.BackgroundColor3=accent
            active.Button.TextColor3=foreground(accent)
        end
        for _,s in ipairs(sections) do
            s.Header.TextColor3=surfaceTextColor(2)
            s.Rail.BackgroundColor3=accent
            if s.Rule then s.Rule.BackgroundColor3=border.Color end
            if s.StarIcon then UI.SetIconColor(s.StarIcon,s.Favorite and foreground(accent) or state.detail) end
            if s.StarButton and s.Favorite then s.StarButton.BackgroundColor3=accent end
        end
        for _,c in ipairs(controls) do
            if c.Tinted then c.Paint() end
        end
        updateChrome()
    end
    api:WatchVisibility(win,function(shown)
        if state.borderTween then
            if shown then state.borderTween:Play() else state.borderTween:Pause() end
        end
    end)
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
        if self:IsShowing() then state.borderTween:Play() end
    end
    function api:SetThemeTransitions(enabled)
        state.themeTransitions=enabled==true
    end
    function state.endColorTweens(index)
        for tween,entry in pairs(activeAnimations) do
            if entry.properties.BackgroundColor3 and (not index or surfaces[entry.object]==index) then
                tween:Cancel()
                activeAnimations[tween]=nil
            end
        end
    end
    function api:SetTheme(name,transition,colors,classic)
        local t=assert(themes[name],"Unknown theme")
        state.endColorTweens()
        theme=name
        state.activeCustomTheme=nil
        textOverride=nil
        local animated=(transition==nil and state.themeTransitions or transition==true) and motion
        for i=1,3 do palette[i]=colors and colors[i] or Color3.fromHex(t[i]) end
        for obj,i in pairs(surfaces) do
            if not chromeGradientObjects[obj] and not state.dynamic[obj] then
                if animated and obj.BackgroundColor3~=palette[i] and self:IsShowing(obj) then
                    animate(obj,.22,{BackgroundColor3=palette[i]})
                else obj.BackgroundColor3=palette[i] end
            end
        end
        for obj in pairs(fonts) do obj.TextColor3=surfaceTextColor(surfaces[obj] or 2) end
        for label in pairs(neonLabels) do if label.Parent then label.TextColor3=Color3.new(1,1,1) end end
        for obj,i in pairs(surfaces) do if obj:IsA("TextBox") then obj.TextColor3=foreground(palette[i]) end end
        search.TextColor3=surfaceTextColor(3)
        UI.SetIconColor(searchIcon,surfaceTextColor(2))
        api:SetAccent(colors and colors[4] or Color3.fromHex(t[4]),classic)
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
        for _,entry in ipairs(subTabButtons) do entry.UpdateHover() end
        neonMotion(motion)
        if state.borderEnabled then self:SetAnimatedBorders(true) end
        if not motion then
            for _,section in ipairs(sections) do
                if section.FinishCollapse then section.FinishCollapse() end
            end
            if state.tabFade then state.fadeTween:Cancel(); state.tabFade.Visible=false end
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
    local notices={Side="Right",Vertical="Bottom",Duration=3,Limit=3,Margin=16,Width=340,
        SoundEnabled=true,SoundId="rbxassetid://12221990",SoundVolume=0.18}
    do -- Keep notification internals local to this block.
        local feed=block("Frame",root,rect(.9,0,0,154),rect(.5,0,1,-168))
        feed.AnchorPoint=Vector2.new(.5,0)
        feed.ZIndex=25
        local constraint=make("UISizeConstraint",feed,{MaxSize=Vector2.new(390,154)})
        local feedLayout=stack(feed,false,7)
        local notificationSound=make("Sound",gui,{Name="NineUINotification"})
        notificationIconStates=setmetatable({},{__mode="k"})
        function api:SetNotifications(config)
            for k,v in pairs(config) do notices[k]=v end
            local right=notices.Side~="Left"
            local bottom=notices.Vertical~="Top"
            state.appearanceChanged()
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
                if self:IsShowing(card) then iconTween:Play() end
            end
            self:WatchVisibility(card,function(shown)
                if iconTween then
                    if shown then iconTween:Play() else iconTween:Pause() end
                end
            end)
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
                node=createBlock("Frame",holder,rect(1,0,0,48),nil,palette[2],6)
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
        for _,kind in ipairs({"Open","Home","Tab","Subtab","Refresh","Layout"}) do
            local sample=state.timings[kind]
            if sample then
                text=text..string.format("\n%s   %.2f ms  /  avg %.2f  /  max %.2f",kind,sample.LastMs,sample.MeanMs,sample.PeakMs)
            end
        end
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
        createCaption(box,lang=="ru" and "Закрыть" or "Close",rect(1,-36,0,34),rect(0,18,1,-48),palette[3],closeFloat)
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
        state.appearanceChanged()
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
        if headerCorner then headerCorner.CornerRadius=UDim.new(0,spec[1]) end
        if footerCorner then footerCorner.CornerRadius=UDim.new(0,spec[1]) end
        for obj in pairs(fonts) do if obj~=bar then obj.TextSize=spec[2] end end
        for _,s in ipairs(sections) do s.Stack.Padding=UDim.new(0,spec[3]) end
        refresh()
    end
    function api:SetPerformance(name)
        state.performance=name
        if name=="Potato" then api:SetAnimations(false) end
        state.interval=({Quality=.1,Balanced=.25,Potato=1})[name]
    end
    function api:Every(fn,owner)
        local timer,running,stopped,shown
        local function step()
            timer=nil
            if dead or stopped or not shown or running then return end
            running=true
            if not collapsed then safe(fn) end
            running=false
            if shown and not dead and not stopped then timer=task.delay(state.interval or .25,step) end
        end
        local disconnect=self:WatchVisibility(owner or win,function(visible)
            shown=visible
            if visible then step()
            elseif timer then task.cancel(timer); timer=nil end
        end)
        return function()
            stopped=true
            disconnect()
            if timer then task.cancel(timer); timer=nil end
        end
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
        if state.homeFrame then
            for i=#chromeGradientSurfaces,1,-1 do
                local entry=chromeGradientSurfaces[i]
                if entry.Object:IsDescendantOf(state.homeFrame) then
                    chromeGradientObjects[entry.Object]=nil
                    table.remove(chromeGradientSurfaces,i)
                end
            end
            state.homeFrame:Destroy(); state.homeFrame=nil; state.eyebrow=nil
        end
        return self
    end
    function api:HideHome(skipLayout)
        if not state.homeVisible then return end
        state.homeVisible=false
        if layout and not skipLayout then layout() end
        if state.homeFrame then state.homeFrame.Visible=false end
        content.Visible=true
        updateScrollbar()
    end
    function state.sectionGradient(frame)
        local entry=addChromeGradient(frame,function() return palette[2]:Lerp(accent,.025) end,.008,.012)
        updateChromeGradient(entry)
        local rim=frame:FindFirstChildOfClass("UIStroke")
        if rim then rim.Transparency=.68 end
    end
    function api:ShowHome()
        local started=os.clock()
        local o=state.homeOptions
        if not o or dead then return false end
        if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(win) then GuiService.SelectedObject=nil end
        if not state.homeFrame then
            local home=scroll(body,rect(1,-10,1,-114),px(10,66))
            state.homeFrame=home
            home.ZIndex=10
            home.ScrollBarThickness=4
            local hero=block("Frame",home,rect(1,-4,0,205),px(2,12),palette[2],10)
            state.sectionGradient(hero)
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
            state.eyebrow=eyebrow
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
            state.sectionGradient(details)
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
                    state.sectionGradient(card)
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
            state.sectionGradient(guide)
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
        state.measure("Home",started)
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
        state.appearanceChanged()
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
        state.appearanceChanged()
        zoom.Scale=scale
        layout()
    end
    function api:SetFont(name)
        local font=Enum.Font[name]
        assert(font,"Unknown font")
        face=font
        state.appearanceChanged()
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
        state.endColorTweens(index)
        palette[index]=color
        updateChrome()
        local animated=(transition==nil and state.themeTransitions or transition==true) and motion
        for obj,i in pairs(surfaces) do
            if i==index then
                if not chromeGradientObjects[obj] and not state.dynamic[obj] then
                    if animated and obj.BackgroundColor3~=color and self:IsShowing(obj) then
                        animate(obj,.22,{BackgroundColor3=color})
                    else obj.BackgroundColor3=color end
                end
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
        state.appearanceChanged()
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
        createCaption(box,lang=="ru" and "Отменить" or "Revert",rect(.5,-24,0,34),px(16,151),palette[3],closeFloat)
        createCaption(box,lang=="ru" and "Сохранить" or "Keep",rect(.5,-24,0,34),rect(.5,8,0,151),palette[3],function()
            accepted=true
            closeFloat()
        end)
    end
    function api:SetGeometry(spec)
        state.appearanceChanged()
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
        if spec.radius~=nil then
            for obj in pairs(surfaces) do
                local corner=obj:FindFirstChildOfClass("UICorner")
                if corner then corner.CornerRadius=UDim.new(0,corner:GetAttribute("NineUISectionShape") or spec.radius) end
            end
            if headerCorner then headerCorner.CornerRadius=UDim.new(0,spec.radius) end
            if footerCorner then footerCorner.CornerRadius=UDim.new(0,spec.radius) end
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
        local page={Name=name,PageSections={},LayoutCache={}}
        function page:SubTabs(items,subOptions)
            assert(type(items)=="table" and #items>0,"Expected a non-empty subtab list")
            subOptions=subOptions or {}
            local normalized={}
            for index,item in ipairs(items) do
                local id,label
                if type(item)=="string" then id,label=item,item
                elseif type(item)=="table" then
                    id=item.Id or item[1]
                    label=item.Label or item.Title or item[2] or id
                else error("Subtab entries must be strings or tables") end
                assert(type(id)=="string" and id~="","Subtab Id must be a non-empty string")
                assert(type(label)=="string" and label~="","Subtab label must be a non-empty string")
                normalized[index]={Id=id,Label=label}
            end
            local exists=false
            for _,entry in ipairs(normalized) do if entry.Id==self.SubTabSelected then exists=true end end
            if not exists then
                self.SubTabSelected=normalized[1].Id
                for _,entry in ipairs(normalized) do
                    if entry.Id==subOptions.Selected then self.SubTabSelected=entry.Id; break end
                end
            end
            if self.SidebarButtons then
                for _,entry in ipairs(self.SidebarButtons) do
                    if entry.HoverTween then entry.HoverTween:Cancel() end
                    entry.Button:Destroy()
                end
                if subTabButtons==self.SidebarButtons then subTabButtons={} end
                self.SidebarButtons=nil
            end
            table.clear(self.LayoutCache)
            self.SubTabItems=normalized
            local controller={Page=self}
            function controller:GetSelected() return self.Page.SubTabSelected end
            function controller:Select(id,silent)
                local valid=false
                for _,entry in ipairs(self.Page.SubTabItems or {}) do if entry.Id==id then valid=true; break end end
                if not valid then return false end
                local previous=self.Page.SubTabSelected
                if previous==id then return true end
                local started=os.clock()
                self.Page.SubTabSelected=id
                if active==self.Page then refresh() end
                if not silent and self.Page.OnSubTabChanged then self.Page.OnSubTabChanged(id,previous) end
                state.measure("Subtab",started,self.Page.Name.." / "..id)
                return true
            end
            function controller:OnChanged(callback)
                assert(type(callback)=="function","Expected a subtab callback")
                self.Page.OnSubTabChanged=callback
                return self
            end
            function controller:SetFilter(callback)
                assert(callback==nil or type(callback)=="function","Expected a subtab filter")
                self.Page.SubTabFilter=callback
                if active==self.Page then refresh() end
                return self
            end
            function controller:SetCollapsed(value)
                toggleSubTabSidebar(value)
                return self
            end
            function controller:IsCollapsed() return subTabSidebarCollapsed end
            self.SubTabController=controller
            if active==self then renderSubTabButtons(self) end
            if active==self and layout then layout(); refresh() end
            return controller
        end
        function page:SetSubTabFilter(callback)
            assert(callback==nil or type(callback)=="function","Expected a subtab filter")
            self.SubTabFilter=callback
            if active==self then refresh() end
        end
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
            local started=os.clock()
            api:HideHome(true)
            state.filter,state.localOnly,state.focus=nil,nil,nil
            local changedPage=page~=active
            active=page
            renderSubTabButtons(page)
            page:Build()
            stars=false
            search.Text=""
            if layout then layout() end
            content.CanvasPosition=Vector2.zero
            refresh()
            if changedPage and motion then
                local fade=state.tabFade
                if not fade then
                    fade=createBlock("Frame",body,content.Size,content.Position,palette[1])
                    state.tabFade=fade
                    fade.ZIndex=35
                    fade.Active=false
                    state.fadeTween=Tween:Create(fade,TweenInfo.new(.16,Enum.EasingStyle.Quad,
                        Enum.EasingDirection.Out),{BackgroundTransparency=1})
                    state.fadeTween.Completed:Connect(function(status)
                        if status==Enum.PlaybackState.Completed and not dead then fade.Visible=false end
                    end)
                end
                state.fadeTween:Cancel()
                fade.Size,fade.Position=content.Size,content.Position
                fade.BackgroundColor3=palette[1]
                fade.BackgroundTransparency=.88
                fade.Visible=true
                state.fadeTween:Play()
            end
            state.measure("Tab",started,page.Name)
        end
        function page:SetPreviewVisible(enabled)
            local hidden=not enabled
            if (self.PreviewHidden==true)==hidden then return end
            self.PreviewHidden=hidden
            if layout and active==self then layout() end
        end
        function page:SetPreview(builder,width,options)
            self.PreviewHidden=false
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
        state.dynamic[page.Button]=true
        page.Button.Font=Enum.Font.GothamSemibold
        page.Button.TextSize=13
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
            local s={Page=page,Name=title,Items={},Fixed=options.Fixed==true,FullWidth=options.Width=="Full",Span=span,MinHeight=minHeight,
                Shape=options.Shape,Responsive=options.Responsive==true}
            table.insert(sections,s)
            table.insert(page.PageSections,s)
            local f=block("Frame",content,px(0,minHeight),nil,panel,radius)
            state.sectionGradient(f)
            s.Frame=f
            f:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
                if f.Visible and not s.InPreview and not s.Floating then requestSectionLayout() end
            end)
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
                if not f.Visible or s.InPreview or s.ParentSection or s.Floating then return end
                local parentSize=content.AbsoluteSize/scale
                local size=f.AbsoluteSize/scale
                local x=f.Position.X.Scale*parentSize.X+f.Position.X.Offset
                local y=f.Position.Y.Scale*parentSize.Y+f.Position.Y.Offset
                resize.Position=UDim2.fromOffset(x+size.X-17,y+size.Y-17)
            end
            s.SyncResizeGrip=syncResizeGrip
            f:GetPropertyChangedSignal("AbsoluteSize"):Connect(syncResizeGrip)
            f:GetPropertyChangedSignal("Position"):Connect(syncResizeGrip)
            syncResizeGrip()
            for i=0,1 do
                local line=block("Frame",resize,px(7+i*5,2),px(12-i*4,12-i*4),muted,1)
                state.decorate(line)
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
            s.Rule=block("Frame",s.Header,rect(1,hideToolbar and 0 or 62,0,1),rect(0,0,1,-1),border.Color)
            s.Rule.BackgroundTransparency=.48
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
            state.dynamic[starButton]=true
            local gripButton=caption(s.Header,"",px(26,24),rect(1,34,0,2),field)
            s.GripButton=gripButton
            gripButton.TextXAlignment=Enum.TextXAlignment.Center
            for i=0,5 do state.decorate(block("Frame",gripButton,px(3,3),px(8+i%2*7,4+math.floor(i/2)*6),muted,2)) end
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
                state.dynamic[switch]=true
                c.Label.Size=UDim2.new(1,-56,0,c.BaseHeight)
                c.Label.TextWrapped=true
                c.Label.TextTruncate=Enum.TextTruncate.None
                c.Label.TextYAlignment=Enum.TextYAlignment.Center
                local fitting=false
                local lastWidth,lastText,lastSize,lastFont,lastBase
                local function fitToggleLabel()
                    if fitting or not c.Row.Parent then return end
                    local width=c.Row.AbsoluteSize.X/scale-56
                    if width<=0 then return end
                    local text,size,font=c.Label.Text,c.Label.TextSize,c.Label.Font
                    if lastWidth==width and lastText==text and lastSize==size and lastFont==font and lastBase==c.BaseHeight then return end
                    lastWidth,lastText,lastSize,lastFont,lastBase=width,text,size,font,c.BaseHeight
                    fitting=true
                    local bounds=state.textSize(text,size,font,Vector2.new(width,1000))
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
                                row.BackgroundColor3=selected and accent or j==index and palette[3]:Lerp(accent,.18) or palette[3]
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
                        rows[i]=createCaption(list,"",rect(1,-5,0,29),nil,palette[3],function()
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
                        local input=createBlock("TextBox",box,rect(1,-12,0,28),px(6,6),palette[3],5)
                        input.Text=""
                        input.TextColor3=surfaceTextColor(3)
                        input.TextSize=13
                        input.PlaceholderText=lang=="ru" and "Поиск" or "Search"
                        input:GetPropertyChangedSignal("Text"):Connect(function() filter(input.Text) end)
                    end
                    if multi then
                        createCaption(box,lang=="ru" and "Все" or "All",rect(.5,-9,0,30),rect(0,6,1,-36),palette[3],function() c:Set(options) paint() end)
                        createCaption(box,lang=="ru" and "Очистить" or "Clear",rect(.5,-9,0,30),rect(.5,3,1,-36),palette[3],function() c:Set({}) paint() end)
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
                    state.decorate(line)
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
                local lastWidth,lastText,lastSize,lastFont
                local function fitLabel()
                    local width=c.Label.AbsoluteSize.X/math.max(.01,scale)
                    if width<2 then return end
                    local text,fontSize,font=c.Label.Text,c.Label.TextSize,c.Label.Font
                    if width==lastWidth and text==lastText and fontSize==lastSize and font==lastFont then return end
                    lastWidth,lastText,lastSize,lastFont=width,text,fontSize,font
                    local ok,size=pcall(function()
                        return state.textSize(c.Label.Text,c.Label.TextSize,c.Label.Font,Vector2.new(width,100000))
                    end)
                    local measured=(ok and size and size.Y) or (c.Label.TextBounds and c.Label.TextBounds.Y) or 32
                    local height=math.max(32,math.ceil(measured)+6)
                    if c.Label.Size.Y.Offset~=height then
                        c.Label.Size=rect(1,-4,0,height)
                        c.Row.Size=rect(1,0,0,height)
                        requestSectionLayout()
                    end
                end
                c.Label:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() fitLabel() end)
                c.Label:GetPropertyChangedSignal("Text"):Connect(function() fitLabel() end)
                c.Label:GetPropertyChangedSignal("TextSize"):Connect(function() fitLabel() end)
                c.Label:GetPropertyChangedSignal("Font"):Connect(function() fitLabel() end)
                fitLabel()
                function c:Set(v)
                    c.Caption=nil
                    local text=tostring(v)
                    if c.Label.Text~=text then c.Label.Text=text end
                    fitLabel()
                end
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
                    if c.Row.Size==rect(1,0,0,value) then return c end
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
                local fixed=layoutOptions.Fixed
                if newSpan~=nil then assert(type(newSpan)=="number" and newSpan%1==0 and newSpan>=1 and newSpan<=3,"Invalid section span") end
                if newHeight~=nil then assert(type(newHeight)=="number" and newHeight>=0 and newHeight<=2000,"Invalid section height") end
                if newWidth~=nil then assert(newWidth=="Column" or newWidth=="Full","Unknown section width") end
                if newShape~=nil then assert(newShape=="Default" or radii[newShape]~=nil,"Unknown section shape") end
                if fixed~=nil then assert(type(fixed)=="boolean","Expected a boolean Fixed option") end
                if newSpan~=nil then self.Span=newSpan end
                if newHeight~=nil then self.MinHeight=newHeight end
                if newWidth~=nil then self.FullWidth=newWidth=="Full" end
                if fixed~=nil then self.Fixed=fixed; refresh() end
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
                    index=index%3+1 c:Set(string.rep(".",index))
                end,c.Row)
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
                            slot.Button.BackgroundColor3=c.Get and c:Get()==index and accent or palette[3]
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
                state.floatingCount=(state.floatingCount or 0)+1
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
                state.floatingCount=math.max(0,(state.floatingCount or 1)-1)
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
            GuiObjects=#gui:GetDescendants(),Virtualization=state.virtualCards==true,Timings=self:GetUITimings()}
    end
    function api:Inspect()
        local result={}
        for _,c in ipairs(controls) do
            result[#result+1]={ID=c.ID,Name=c.Name,State=c.Status or "Enabled",Visible=c.Row.Visible and c.Row.Parent~=nil and c.Row.Parent.Visible}
        end
        return result
    end
    function api:ShowInspector()
        local box=popup(nil,420,360,nil,true)
        state.modal=true
        createCaption(box,"UI Inspector",px(250,30),px(14,8))
        createCaption(box,"×",px(32,28),rect(1,-42,0,8),palette[3],closeFloat)
        local list=scroll(box,rect(1,-24,1,-52),px(12,44))
        stack(list,false,3)
        for i,entry in ipairs(self:Inspect()) do
            local row=createCaption(list,entry.ID.."  /  "..entry.State,rect(1,-5,0,25),nil,palette[3])
            row.LayoutOrder=i
        end
    end
    function api:Prompt(title,initial,callback)
        local box=popup(nil,380,162,nil,true)
        state.modal=true
        createCaption(box,tostring(title),rect(1,-50,0,30),px(14,8))
        createCaption(box,"×",px(30,28),rect(1,-40,0,8),palette[3],closeFloat)
        local input=createBlock("TextBox",box,rect(1,-28,0,32),px(14,48),palette[3],5)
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
        createCaption(box,lang=="ru" and "Готово" or "Confirm",rect(1,-28,0,30),px(14,105),palette[3],submit)
        input.FocusLost:Connect(function(enter) if enter then submit() end end)
        input:CaptureFocus()
    end
    function api:CommandPalette(commands)
        assert(type(commands)=="table","Expected command list")
        local box=popup(nil,440,360,nil,true)
        state.modal=true
        local input=createBlock("TextBox",box,rect(1,-52,0,32),px(12,10),palette[3],5)
        input.Text=""; input.PlaceholderText=lang=="ru" and "Поиск команд" or "Search commands"
        input.ClearTextOnFocus=false; input.TextColor3=surfaceTextColor(3)
        createCaption(box,"×",px(30,28),rect(1,-40,0,10),palette[3],closeFloat)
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
                    createCaption(list,entry[1],rect(1,-5,0,30),nil,palette[3],run)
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
end
