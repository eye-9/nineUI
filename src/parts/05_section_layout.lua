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
    