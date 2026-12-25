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
