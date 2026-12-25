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
        