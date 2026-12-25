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
    