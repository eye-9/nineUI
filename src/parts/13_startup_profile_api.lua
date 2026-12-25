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

