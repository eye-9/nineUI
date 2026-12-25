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
    