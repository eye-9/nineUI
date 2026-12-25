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
    