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
