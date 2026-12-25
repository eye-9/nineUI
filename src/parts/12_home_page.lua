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

