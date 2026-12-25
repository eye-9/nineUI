return function(UI,ctx)
    local Input,GuiService,Players,Tween,JSON,TextService=ctx.Input,ctx.GuiService,ctx.Players,ctx.Tween,ctx.JSON,ctx.TextService
    local px,rect,rgb=ctx.px,ctx.rect,ctx.rgb
    local base,panel,field,ink,muted=ctx.base,ctx.panel,ctx.field,ctx.ink,ctx.muted
    local make,block,caption,boldCross,stack,scroll=ctx.make,ctx.block,ctx.caption,ctx.boldCross,ctx.stack,ctx.scroll
    local luminance,foreground=ctx.luminance,ctx.foreground
    local themes,colorClipboard=ctx.themes,ctx.colorClipboard
function UI.Demo()
    local ru={
        Motion="Движение",Speed="Скорость (%)",Notifications="Уведомления",Side="Сторона",Left="Слева",Right="Справа",Top="Сверху",Bottom="Снизу",Position="Положение",Duration="Секунды",Limit="Количество",Test="Проверить",Frame="Рамка",
        Geometry="Геометрия",Corner="Скругление",Border="Контур",Spacing="Интервал",Thickness="Толщина",Opacity="Непрозрачность",
        ["Profile name"]="Имя профиля",["Save as"]="Сохранить как",["Load by name"]="Загрузить по имени",
        ["Delete profile?"]="Удалить профиль?",["Delete"]="Удалить",["Text size"]="Размер текста",["Unload NineUI"]="Выгрузить NineUI",
        ["Preview marker"]="Предпросмотр подписи",["Tools"]="Инструменты",Appearance="Вид",Style="Стиль",Performance="Режим",["Lock layout"]="Закрепить секции",Mute="Без уведомлений",["Reset theme"]="Сброс темы",History="История",Undo="Отменить",Redo="Повторить",Changed="Изменённые",Diagnostics="Диагностика",Unload="Выгрузить",Components="Компоненты",Range="Диапазон",Value="Значение",Sample="Пример",Design="Оформление",Workspace="Интерфейс",Profiles="Профили",Help="Справка",
        Language="Язык",Theme="Тема",Accent="Акцент",Canvas="Фон",Panels="Панели",
        Inputs="Поля",Palette="Палитра",Layout="Размещение",Columns="Колонки",
        Compact="Компактно",Animations="Анимации",Scale="Масштаб (%)",Font="Шрифт",
        Gradient="Градиент",Enabled="Включить",Start="Начало",Finish="Конец",Angle="Угол",
        Watermark="Подпись",Title="Заголовок",Show="Показать",Version="Версия",
        Date="Дата",Time="Время",Details="Состав",Preview="Пример",Shortcut="Клавиша",
        Save="Сохранить",Restore="Загрузить",Clear="Очистить",Slot="Профиль",
        ["Session only"]="До закрытия окна",["Reset size"]="Сбросить размер",
        ["Drag the dotted grip to another column"]="Перетащи секцию за точки в другую колонку",
        ["Close the picker to remember a color"]="Закрой палитру, чтобы запомнить цвет",
        ["Ctrl + K   /   search commands"]="Ctrl + K   /   поиск команд",
        ["K   /   hide or show"]="K   /   скрыть или открыть",
        ["Esc   /   cancel key capture"]="Esc   /   отменить назначение",
        ["Click a star to pin a setting"]="Звёздочка добавляет в избранное",
        ["Maximum number of columns. Narrow windows adapt automatically."]="Максимум колонок. Узкое окно подстроится автоматически.",
        ["Saved in memory until the window closes"]="Сохраняется в памяти до закрытия окна",
        ["Live preview"]="Обновить подпись",["Back to Design"]="К оформлению"
    }
    local w=UI.CreateWindow({Title="NineUI    /    "..UI.Version,Translations=ru,DeferOpen=true})
    local main=w:Tab("Design")
    local a=main:Section("Palette")
    a:Dropdown("Language",{"Русский","English"},"Русский",function(v)
        w:SetLanguage(v=="English" and "en" or "ru")
    end)
    local picks={}
    local themeChoice=a:Dropdown("Theme",UI.Themes,"Iris",function(v)
        w:SetTheme(v)
        for i,p in ipairs(picks) do p:Set(Color3.fromHex(themes[v][i]),true) end
    end)
    for i,k in ipairs({"Canvas","Panels","Inputs","Accent"}) do
        picks[i]=a:ColorPicker(k,Color3.fromHex(themes.Iris[i]),function(v)
            if i==4 then w:SetAccent(v) else w:Surface(i,v) end
        end):Tooltip("Close the picker to remember a color")
    end
    local b=main:Section("Layout")
    b:Slider("Scale",70,140,5,100,function(v) w:SetScale(v/100) end)
    b:Slider("Columns",1,3,1,3,function(v) w:SetColumns(v) end):Tooltip("Maximum number of columns. Narrow windows adapt automatically.")
    b:Toggle("Compact",true,function(v) w:SetCompact(v) end)
    b:Toggle("Animations",true,function(v) w:SetAnimations(v) end)
    b:Dropdown("Font",{"GothamMedium","Gotham","Code","SourceSans","Arial"},"GothamMedium",function(v) w:SetFont(v) end)
    b:Button("Reset size",function() w:ResetLayout() end)
    local g=main:Section("Gradient")
    local enabled,left,right,angle
    local function draw()
        w:Gradient(enabled:Get(),left:Get(),right:Get(),angle:Get())
    end
    enabled=g:Toggle("Enabled",true,draw)
    left=g:ColorPicker("Start",rgb(124,239,212),draw):DependsOn(enabled,true)
    right=g:ColorPicker("Finish",rgb(176,143,255),draw):DependsOn(enabled,true)
    angle=g:Slider("Angle",0,360,5,0,draw):DependsOn(enabled,true)
    draw()
    w:Tab("Workspace",function(page)
        local m=page:Section("Watermark")
        local show,title,details
        local function update(preview)
            local parts={title:Get()}
            for _,key in ipairs(details:Get()) do
                table.insert(parts,key=="Version" and UI.Version or os.date(key=="Date" and "%d.%m" or "%H:%M"))
            end
            local text=table.concat(parts," · ")
            w:Watermark(show:Get(),text)
            if preview=="preview" then w:Notify(text,4) end
        end
        show=m:Toggle("Show",false,update)
        title=m:Input("Title","NineUI",update)
        details=m:MultiDropdown("Details",{"Version","Date","Time"},{"Version"},update)
        local previewLabel=m:Label("Preview marker")
        m:Button("Live preview",function()
            update("preview")
            previewLabel:Set(title:Get().."   /   "..table.concat(details:Get()," · "))
        end)
        w:DynamicWatermark(function()
            local parts={title:Get()}
            for _,key in ipairs(details:Get()) do
                table.insert(parts,key=="Version" and UI.Version or os.date(key=="Date" and "%d.%m" or "%H:%M"))
            end
            return table.concat(parts," · ")
        end)
        m:Keybind("Shortcut","P",function() update("preview") end)
        local p=page:Section("Profiles")
        local slot=p:Dropdown("Slot",{"01","02","03","04","05"},"01")
        local save=p:Button("Save",function() w:SaveProfile(slot:Get()) end):Tooltip("Saved in memory until the window closes")
        save.Run=nil
        p:Button("Restore",function() w:LoadProfile(slot:Get()) end)
        local clear=p:ConfirmButton("Clear","Delete profile?",function() w:DeleteProfile(slot:Get()) end)
        local name=p:Input("Profile name","Custom"):Transient()
        p:Button("Save as",function() w:SaveProfile(name:Get()) end).Run=nil
        p:Button("Load by name",function() w:LoadProfile(name:Get()) end)
        p:ConfirmButton("Delete","Delete profile?",function() w:DeleteProfile(name:Get()) end)
        local geometry=page:Section("Geometry")
        for _,v in ipairs({{"Corner","radius",0,16,8},{"Border","border",0,4,2},{"Spacing","gap",0,14,3},{"Thickness","stripe",1,8,3},{"Text size","text",11,18,13}}) do
            geometry:Slider(v[1],v[3],v[4],1,v[5],function(n) w:SetGeometry({[v[2]]=n}) end)
        end
        geometry:Slider("Opacity",30,100,1,100,function(n) w:SetGeometry({opacity=n/100}) end)
        geometry:Button("Unload NineUI",function() w:RequestUnload() end)
        clear.Run=nil
        p:Label("Session only")
    end)
    w:Tab("Help",function(page)
        local s=page:Section("Help")
        for _,key in ipairs({"Ctrl + K   /   search commands","K   /   hide or show","Esc   /   cancel key capture","Click a star to pin a setting","Drag the dotted grip to another column"}) do
            s:Label(key):Tooltip(key)
        end
        s:Button("Back to Design",function() main:Select() end)
    end)
    w:Tab("Tools",function(p)
        local a=p:Section("Appearance")
        a:Dropdown("Style",{"Modern","Classic","Soft","Compact","Minimal"},"Modern",function(v) w:SetStyle(v) end)
        a:Dropdown("Performance",{"Quality","Balanced","Potato"},"Balanced",function(v) w:SetPerformance(v) end)
        a:Toggle("Lock layout",false,function(v) w:LockLayout(v) end)
        a:Button("Reset theme",function()
            themeChoice:Set("Iris",true)
            w:SetTheme("Iris")
            for i,pick in ipairs(picks) do pick:Set(Color3.fromHex(themes.Iris[i]),true) end
        end)
        local b=p:Section("History")
        b:Button("Undo",function() w:Undo() end)
        b:Button("Redo",function() w:Redo() end)
        b:Button("Changed",function() w:Filter(function(c) return c.Changed~=nil end) end)
        b:Button("Enabled",function() w:Filter(function(c) return c.Get and c:Get()==true end) end)
        local info=b:Label("Diagnostics")
        b:Button("Diagnostics",function()
            local d=w:Diagnostics()
            info:Set(d.tabs.." / "..d.sections.." / "..d.controls.." / "..#d.errors)
        end)
        b:Button("Unload",function() w:RequestUnload() end)
        local c=p:Section("Components")
        c:RangeSlider("Range",0,100,1,{20,80})
        c:NumberInput("Value",0,100,1,35)
        c:Checkbox("Preview",true)
        c:Graph("Sample",{10,18,16,24,32,28,44,32,25,30,22,18,24,36,29})
    end)

    w:Tab("Motion",function(page)
        local a=page:Section("Motion")
        a:Slider("Speed",50,200,5,100,function(n) w:SetAnimationSpeed(n/100) end)
        local stroke=a:ColorPicker("Frame",rgb(126,132,156),function(v) w:SetBorder(v) end)
        local n=page:Section("Notifications")
        n:Dropdown("Side",{"Right","Left"},"Right",function(v) w:SetNotifications({Side=v}) end)
        n:Dropdown("Position",{"Bottom","Top"},"Bottom",function(v) w:SetNotifications({Vertical=v}) end)
        n:Slider("Limit",1,6,1,3,function(v) w:SetNotifications({Limit=v}) end)
        n:Slider("Duration",1,10,1,3,function(v) w:SetNotifications({Duration=v}) end)
        n:Button("Test",function() w:Notify("NineUI  /  "..UI.Version,nil,"Success") end)
    end)
    main:Select()
    w:Start()
    return w
end

-- Local avatar preview. Only a supplied character is cloned into the viewport.
end
