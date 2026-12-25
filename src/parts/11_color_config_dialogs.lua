    -- Shared color editor. Only the close button dismisses it.
    function api:PickColor(initial,onChanged,options)
        assert(typeof(initial)=="Color3","Expected Color3")
        options=options or {}
        local box=popup(nil,380,386,options.OnClose,true)
        state.modal=true
        local h,s,v=initial:ToHSV()
        local current=initial
        local title=createCaption(box,options.Title or (lang=="ru" and "Выбор цвета" or "Color picker"),px(220,32),px(14,8))
        title.Font=Enum.Font.GothamBold; title.TextSize=17
        local close=createCaption(box,"×",px(32,30),rect(1,-44,0,9),palette[3],closeFloat)
        close.Font=Enum.Font.GothamBold; close.TextSize=30
        boldCross(close)
        local plane=block("Frame",box,rect(1,-28,0,122),px(14,48),Color3.fromHSV(h,1,1))
        make("UIGradient",plane,{Color=ColorSequence.new(Color3.new(1,1,1),Color3.fromHSV(h,1,1))})
        local shade=block("Frame",plane,UDim2.fromScale(1,1),nil,Color3.new(0,0,0))
        make("UIGradient",shade,{Rotation=90,Transparency=NumberSequence.new(1,0)})
        local cursor=block("Frame",shade,px(10,10),nil,Color3.new(1,1,1),5)
        cursor.AnchorPoint=Vector2.new(.5,.5)
        make("UIStroke",cursor,{Color=Color3.new(0,0,0),Thickness=1})
        local hue=block("Frame",box,rect(1,-28,0,15),px(14,178),Color3.new(1,1,1),4)
        local keys={}
        for i=0,6 do keys[i+1]=ColorSequenceKeypoint.new(i/6,Color3.fromHSV(i/6,1,1)) end
        make("UIGradient",hue,{Color=ColorSequence.new(keys)})
        local tick=block("Frame",hue,px(5,19),nil,Color3.new(1,1,1),2)
        tick.AnchorPoint=Vector2.new(.5,.5)
        local swatches={}
        local colors=options.Palette or {
            Color3.fromRGB(255,255,255),Color3.fromRGB(185,190,199),Color3.fromRGB(100,109,119),Color3.fromRGB(32,35,41),
            Color3.fromRGB(255,80,92),Color3.fromRGB(255,141,168),Color3.fromRGB(255,174,87),
            Color3.fromRGB(244,218,88),Color3.fromRGB(76,222,134),Color3.fromRGB(53,216,192),
            Color3.fromRGB(54,201,245),Color3.fromRGB(64,139,255),Color3.fromRGB(152,101,255),Color3.fromRGB(210,138,255)}
        assert(type(colors)=="table" and #colors>0 and #colors<=14,"Expected 1–14 colors")
        local function paint(notify)
            current=Color3.fromHSV(h,s,v)
            plane.BackgroundColor3=Color3.fromHSV(h,1,1)
            local gradient=plane:FindFirstChildOfClass("UIGradient")
            gradient.Color=ColorSequence.new(Color3.new(1,1,1),Color3.fromHSV(h,1,1))
            cursor.Position=UDim2.fromScale(s,1-v)
            tick.Position=UDim2.fromScale(h,.5)
            for i,sw in ipairs(swatches) do
                local selected=colors[i]==current
                sw.Thickness=selected and 2 or 1
                sw.Transparency=selected and 0 or .65
            end
            if notify and onChanged then safe(onChanged,current) end
        end
        local function setColor(color)
            h,s,v=color:ToHSV()
            paint(true)
        end
        local swWidth=(box.Size.X.Offset-28-6*8)/7
        for i,color in ipairs(colors) do
            local index=i
            local col,row=(i-1)%7,math.floor((i-1)/7)
            local sw=createCaption(box,"",px(swWidth,25),px(14+col*(swWidth+8),203+row*32),color,function()
                setColor(colors[index])
            end)
            sw.AutoButtonColor=false
            swatches[i]=make("UIStroke",sw,{Color=surfaceTextColor(2)})
        end
        local hexLabel=createCaption(box,"HEX",px(42,30),px(14,273))
        hexLabel.TextColor3=surfaceTextColor(2)
        local hex=block("TextBox",box,rect(1,-114,0,30),px(62,273),palette[3],5)
        hex.ClearTextOnFocus=false
        hex.Font=Enum.Font.Code; hex.TextSize=14; hex.TextColor3=surfaceTextColor(3)
        hex.Text="#"..initial:ToHex():upper()
        local preview=block("Frame",box,px(24,24),rect(1,-38,0,276),initial,4)
        local oldPaint=paint
        paint=function(notify)
            oldPaint(notify)
            hex.Text="#"..current:ToHex():upper()
            preview.BackgroundColor3=current
        end
        hex.FocusLost:Connect(function()
            local value=hex.Text:match("^#?(%x%x%x%x%x%x)$")
            if value then setColor(Color3.fromHex(value))
            else hex.Text="#"..current:ToHex():upper() end
        end)
        local function action(label,assetId,index,fn)
            local width=(box.Size.X.Offset-28-12)/3
            local btn=createCaption(box,"",px(width,34),px(14+(index-1)*(width+6),321),palette[3],fn)
            local glyph=UI.CreateAssetIcon(btn,assetId,surfaceTextColor(3),18)
            glyph.Position=px(7,8)
            local text=createCaption(btn,label,rect(1,-27,1,0),px(27,0))
            text.TextSize=11; text.TextColor3=surfaceTextColor(3)
        end
        action("Copy Color",6035053278,1,function()
            colorClipboard=current
            if type(setclipboard)=="function" then pcall(setclipboard,"#"..current:ToHex():upper()) end
        end)
        action("Paste Color",6035053285,2,function()
            local value
            local reader=type(getclipboard)=="function" and getclipboard or nil
            if reader then
                local ok,text=pcall(reader)
                if ok and type(text)=="string" then value=text:match("^#?(%x%x%x%x%x%x)$") end
            end
            if value then setColor(Color3.fromHex(value))
            elseif colorClipboard then setColor(colorClipboard) end
        end)
        action("Reset",6031097226,3,function() setColor(initial) end)
        local function planeInput(obj,isHue)
            handle(obj,function()
                return function(point)
                    local pos,size=obj.AbsolutePosition,obj.AbsoluteSize
                    local x=math.clamp((point.X-pos.X)/math.max(1,size.X),0,1)
                    if isHue then h=x else
                        s=x
                        v=1-math.clamp((point.Y-pos.Y)/math.max(1,size.Y),0,1)
                    end
                    paint(true)
                end
            end)
        end
        planeInput(shade,false)
        planeInput(hue,true)
        paint(false)
        return current
    end
    function api:ShowAbout(options)
        options=options or {}
        local box=popup(nil,790,590,nil,true)
        state.modal=true
        local width=box.Size.X.Offset
        local function text(parent,value,size,pos,font,fontsize)
            local label=createCaption(parent,value,size,pos)
            label.Font=font or Enum.Font.GothamMedium
            label.TextSize=fontsize or 14
            label.TextColor3=surfaceTextColor(2)
            return label
        end
        local heading=text(box,"Nine UI",px(math.max(80,width-280),32),
            rect(.5,0,0,5),Enum.Font.GothamBold,width<520 and 18 or 25)
        heading.AnchorPoint=Vector2.new(.5,0)
        heading.TextXAlignment=Enum.TextXAlignment.Center
        heading.TextTruncate=Enum.TextTruncate.AtEnd
        api:StyleNeonText(heading)
        local subtitle=text(box,"Roblox Interface Library",px(math.max(80,width-280),20),
            rect(.5,0,0,38),Enum.Font.GothamMedium,12)
        subtitle.AnchorPoint=Vector2.new(.5,0)
        subtitle.TextXAlignment=Enum.TextXAlignment.Center
        local version=text(box,UI.Version,px(68,30),rect(1,-132,0,18),Enum.Font.GothamBold,13)
        version.TextXAlignment=Enum.TextXAlignment.Center
        local close=createCaption(box,"×",px(34,30),rect(1,-46,0,16),palette[3],closeFloat)
        close.TextSize=30
        close.Font=Enum.Font.GothamBold
        close.TextXAlignment=Enum.TextXAlignment.Center
        local info=createBlock("Frame",box,rect(1,-32,0,126),px(16,66),palette[3],8)
        text(info,"ABOUT NINEUI",rect(1,-24,0,22),px(12,7),Enum.Font.GothamBold,12)
        local desc=text(info,"A customizable Roblox UI library for windows, controls, themes and configuration panels.",
            rect(1,-24,0,36),px(12,30))
        desc.TextWrapped=true
        desc.TextYAlignment=Enum.TextYAlignment.Top
        text(info,"Created by  /  "..(options.Creator or "NineUI contributors"),rect(1,-24,0,22),px(12,70),nil,13)
        text(info,"Repository  /  "..(options.Repository or "eye-9 / nineeyes"),rect(1,-24,0,22),px(12,94),nil,13)
        local changes=createBlock("Frame",box,rect(1,-32,1,-264),px(16,204),palette[3],8)
        text(changes,"LATEST CHANGES",rect(1,-24,0,26),px(12,7),Enum.Font.GothamBold,13)
        local body=scroll(changes,rect(1,-24,1,-42),px(12,36),false)
        body.ScrollBarThickness=4
        local notes=text(body,lang=="ru" and UI.ReleaseNotesRU or UI.ReleaseNotes or "Release notes unavailable.",rect(1,-10,0,0),px(0,0),nil,15)
        notes.AutomaticSize=Enum.AutomaticSize.Y
        notes.TextWrapped=true
        notes.TextYAlignment=Enum.TextYAlignment.Top
        local function link(name,icon,x,callback)
            local button=createCaption(box,"",px(126,34),rect(0,x,1,-46),palette[3],function()
                if callback then safe(callback) end
            end)
            local image=UI.CreateIcon(button,icon,surfaceTextColor(2),18)
            image.AnchorPoint=Vector2.new(.5,.5)
            image.Position=UDim2.fromScale(.17,.5)
            local label=text(button,name,px(78,34),px(40,0),Enum.Font.GothamBold,14)
            api:StyleNeonText(label)
        end
        link("GitHub","github",16,options.OnGitHub)
        link("Discord","discord",150,options.OnDiscord)
        return box
    end
    local function releaseNoticeSeen()
        local path="NineUI_release_seen.txt"
        if type(readfile)=="function" then
            local ok,value=pcall(readfile,path)
            if ok and value==UI.Version then return true end
        end
        local env=sharedEnvironment()
        return env~=nil and env.__NINEUI_RELEASE_NOTICE_VERSION==UI.Version
    end
    local function rememberReleaseNotice()
        local env=sharedEnvironment()
        if env then env.__NINEUI_RELEASE_NOTICE_VERSION=UI.Version end
        if type(writefile)=="function" then pcall(writefile,"NineUI_release_seen.txt",UI.Version) end
    end
    function api:ShowReleaseNotes()
        if state.close or dead then return false end
        local box=popup(nil,520,390,nil,true)
        state.modal=true
        local heading=createCaption(box,lang=="ru" and "Обновление NineUI" or "NineUI update",
            rect(1,-76,0,34),px(18,12))
        heading.Font=Enum.Font.GothamBold
        heading.TextSize=20
        api:StyleNeonText(heading)
        local version=createCaption(box,UI.Version,px(68,28),rect(1,-86,0,16),palette[3])
        version.TextXAlignment=Enum.TextXAlignment.Center
        version.TextColor3=surfaceTextColor(3)
        local description=createCaption(box,lang=="ru" and "Последние изменения библиотеки" or "Latest library changes",
            rect(1,-36,0,22),px(18,50))
        description.TextColor3=muted
        local body=scroll(box,rect(1,-36,1,-128),px(18,82))
        body.ScrollBarThickness=4
        local recent={}
        local releaseText=lang=="ru" and UI.ReleaseNotesRU or UI.ReleaseNotes or ""
        for _,entry in ipairs(string.split(releaseText, "\n\n")) do
            if #recent>=3 then break end
            if entry~="" then table.insert(recent,entry) end
        end
        local notes=createCaption(body,table.concat(recent,"\n\n"),rect(1,-12,0,0),px(2,2))
        notes.TextWrapped=true
        notes.TextYAlignment=Enum.TextYAlignment.Top
        notes.TextSize=14
        notes.AutomaticSize=Enum.AutomaticSize.Y
        notes.TextColor3=surfaceTextColor(2)
        local close=createCaption(box,lang=="ru" and "Понятно" or "Got it",
            rect(1,-36,0,34),rect(0,18,1,-50),accent,closeFloat)
        close.TextColor3=foreground(accent)
        rememberReleaseNotice()
        return box
    end
    function api:Confirm(title,description,fn,yes)
        local box=popup(nil,424,202)
        state.modal=true
        local header=createCaption(box,title,rect(1,-36,0,32),px(18,12))
        header.TextSize=17
        local info=createCaption(box,description,rect(1,-36,0,92),px(18,45))
        info.TextWrapped=true
        info.TextTruncate=Enum.TextTruncate.None
        header.TextColor3=surfaceTextColor(2)
        info.TextColor3=header.TextColor3
        createCaption(box,lang=="ru" and "Отмена" or "Cancel",rect(.5,-24,0,34),px(16,151),field,closeFloat)
        createCaption(box,yes or "OK",rect(.5,-24,0,34),rect(.5,8,0,151),rgb(170,53,71),function()
            closeFloat()
            fn()
        end)
    end
    function api:ShowConfigManager(options)
        options=options or {}
        local ru=lang=="ru"
        local box=popup(nil,680,430,nil,true)
        state.modal=true
        local function t(en,other) return ru and other or en end
        local function outlineControl(control)
            return make("UIStroke",control,{Color=palette[3]:Lerp(surfaceTextColor(2),.16),Thickness=1,Transparency=.24,
                ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
        end
        local title=createCaption(box,t("Configurations","Конфигурации"),px(250,34),px(16,8))
        title.TextSize=21; title.Font=Enum.Font.GothamBold
        api:StyleNeonText(title)
        local close=createCaption(box,"×",px(32,30),rect(1,-44,0,10),field,closeFloat)
        close.TextSize=28; close.Font=Enum.Font.GothamBold
        local boxWidth=box.AbsoluteSize.X/scale
        local leftWidth=math.clamp(boxWidth*.36,150,248)
        local rightX=leftWidth+28
        local rightWidth=math.max(160,boxWidth-rightX-16)
        local leftPane=createBlock("Frame",box,px(leftWidth,316),px(16,52),palette[3],8)
        local detail=createBlock("Frame",box,px(rightWidth,316),px(rightX,52),palette[3],8)
        local leftStroke=make("UIStroke",leftPane,{Color=border.Color,Thickness=1,Transparency=.58})
        local detailStroke=make("UIStroke",detail,{Color=border.Color,Thickness=1,Transparency=.58})
        local selected,editing,mode
        local newMode=false
        local populate,saveNew,commitEdit
        local addButton,newSaveButton,cancelNewButton,editInput
        local search=createBlock("TextBox",leftPane,px(leftWidth-64,32),px(12,12),field,6)
        search.PlaceholderText=t("Search configurations","Поиск конфигураций")
        search.Text=""; search.TextColor3=surfaceTextColor(3); search.ClearTextOnFocus=false
        search.TextXAlignment=Enum.TextXAlignment.Left
        make("UIPadding",search,{PaddingLeft=UDim.new(0,10),PaddingRight=UDim.new(0,6)})
        outlineControl(search)
        local name=createBlock("TextBox",leftPane,px(120,32),px(12,12),field,6)
        name.PlaceholderText=t("New config name","Имя нового конфига")
        name.Text=""; name.TextColor3=surfaceTextColor(3); name.ClearTextOnFocus=false; name.Visible=false
        addButton=createCaption(leftPane,"+",px(32,32),px(leftWidth-44,12),field,function()
            search.Text=""
            newMode=true; search.Visible=false; addButton.Visible=false; name.Visible=true
            newSaveButton.Visible=true; cancelNewButton.Visible=true
            name:CaptureFocus()
        end)
        addButton.TextSize=20; addButton.TextXAlignment=Enum.TextXAlignment.Center
        outlineControl(addButton)
        newSaveButton=createCaption(leftPane,t("Save","Сохранить"),px(54,32),px(140,12),accent,function()
            if saveNew then saveNew() end
        end)
        newSaveButton.TextColor3=foreground(accent); newSaveButton.Visible=false
        cancelNewButton=createCaption(leftPane,"×",px(30,32),px(198,12),field,function()
            newMode=false; name.Text=""; name.Visible=false; newSaveButton.Visible=false
            cancelNewButton.Visible=false; search.Visible=true; addButton.Visible=true
        end)
        cancelNewButton.TextSize=20; cancelNewButton.Visible=false
        local list=scroll(leftPane,px(leftWidth-24,248),px(12,54))
        list.ScrollBarThickness=4
        list.ClipsDescendants=true
        list.BackgroundTransparency=0
        list.BackgroundColor3=palette[2]:Lerp(palette[1],.58)
        make("UICorner",list,{CornerRadius=UDim.new(0,7)})
        make("UIStroke",list,{Color=border.Color,Thickness=1,Transparency=.58})
        local listNames=options.List or function() return self:Profiles() end
        local save=options.Save or function(n) self:SaveProfile(n) end
        local load=options.Load or function(n) self:LoadProfile(n) end
        local remove=options.Delete or function(n) self:DeleteProfile(n) end
        local rename=options.Rename or function(a,b) self:CopyProfile(a,b,true) end
        local duplicate=options.Duplicate or function(a,b) self:CopyProfile(a,b,false) end
        local function execute(fn,...)
            local ok,result,reason=pcall(fn,...)
            if not ok or result==false then
                self:Notify(tostring(ok and reason or result),4,"Error")
                return false
            end
            return true
        end
        local function valid(value)
            if type(value)=="string" and value:match("%S") then return true end
            self:Notify(t("Enter a config name","Введите имя"),3,"Warning")
            return false
        end
        local detailName=createCaption(detail,t("Select a configuration","Выбери конфигурацию"),rect(1,-62,0,32),px(14,16))
        detailName.TextSize=20; detailName.Font=Enum.Font.GothamBold
        local detailHint=createCaption(detail,t("Choose a saved configuration to view its details.","Выбери сохранённый конфиг, чтобы посмотреть сведения."),
            rect(1,-28,0,22),px(14,51))
        detailHint.TextWrapped=true; detailHint.TextSize=12; detailHint.TextColor3=surfaceTextColor(2)
        local renameMenu
        local renameButton=createCaption(detail,"⋯",px(34,30),rect(1,-48,0,12),field,function()
            if selected and renameMenu then renameMenu.Visible=not renameMenu.Visible end
        end)
        renameButton.TextSize=20; renameButton.TextXAlignment=Enum.TextXAlignment.Center
        outlineControl(renameButton)
        local preview=createBlock("Frame",detail,rect(1,-28,0,130),px(14,80),palette[2],7)
        make("UIStroke",preview,{Color=border.Color,Thickness=1,Transparency=.62})
        local previewTitle=createCaption(preview,t("Preview","Предпросмотр"),rect(1,-24,0,24),px(12,8))
        previewTitle.Font=Enum.Font.GothamBold; previewTitle.TextSize=14
        local function previewRow(label,y)
            local key=createCaption(preview,label,rect(.32,0,0,22),px(12,y))
            key.TextSize=12; key.TextColor3=surfaceTextColor(2)
            local value=createCaption(preview,"—",rect(.68,-24,0,22),rect(.32,12,0,y))
            value.TextSize=12; value.TextXAlignment=Enum.TextXAlignment.Right
            value.TextTruncate=Enum.TextTruncate.AtEnd
            return value
        end
        local previewName=previewRow(t("Name","Имя"),38)
        local previewCreated=previewRow(t("Created","Создан"),66)
        local previewModified=previewRow(t("Modified","Изменён"),94)
        renameMenu=createBlock("Frame",detail,px(132,36),rect(1,-146,0,46),palette[2],6)
        renameMenu.ZIndex=5; renameMenu.Visible=false
        local renameAction=createCaption(renameMenu,t("Rename","Переименовать"),rect(1,0,1,0),px(0,0),field,function()
            renameMenu.Visible=false
            if selected then editing=true; mode="rename"; populate(); editInput:CaptureFocus() end
        end)
        renameAction.ZIndex=6
        editInput=createBlock("TextBox",detail,rect(1,-28,0,36),px(14,92),palette[2],6)
        editInput.TextColor3=surfaceTextColor(1); editInput.ClearTextOnFocus=false; editInput.Visible=false
        local editSave=createCaption(detail,t("Save","Сохранить"),rect(.5,-20,0,34),px(14,144),accent,function()
            if commitEdit then commitEdit() end
        end)
        editSave.TextColor3=foreground(accent); editSave.Visible=false
        local editCancel=createCaption(detail,t("Cancel","Отмена"),rect(.5,-20,0,34),rect(.5,6,0,144),field,function()
            editing=nil; mode=nil; populate()
        end)
        editCancel.Visible=false
        local actionY=246
        local actionGap=8
        local actionWidth=(rightWidth-28-actionGap*2)/3
        local loadButton=createCaption(detail,t("Load","Загрузить"),px(actionWidth,36),px(14,actionY),accent,function()
            if selected and execute(load,selected) then closeFloat() end
        end)
        loadButton.TextColor3=foreground(accent)
        outlineControl(loadButton)
        local duplicateButton=createCaption(detail,t("Duplicate","Дублировать"),px(actionWidth,36),px(14+actionWidth+actionGap,actionY),field,function()
            if selected then editing=true; mode="duplicate"; populate(); editInput:CaptureFocus() end
        end)
        outlineControl(duplicateButton)
        local deleteButton=createCaption(detail,t("Delete","Удалить"),px(actionWidth,36),px(14+(actionWidth+actionGap)*2,actionY),field,function()
            if not selected then return end
            local removing=selected
            self:Confirm(t("Delete configuration?","Удалить конфигурацию?"),removing,function()
                if execute(remove,removing) then self:ShowConfigManager(options) end
            end,t("Delete","Удалить"))
        end)
        deleteButton.BackgroundColor3=field:Lerp(rgb(155,57,65),.23)
        outlineControl(deleteButton)
        local function date(value)
            if type(value)~="number" then return t("Unknown","Неизвестно") end
            return os.date(ru and "%d.%m.%Y %H:%M" or "%Y-%m-%d %H:%M",value)
        end
        populate=function()
            local ok,names=pcall(listNames)
            if not ok or type(names)~="table" then names={} end
            local query=string.lower(search.Text or "")
            local visible={}
            for _,n in ipairs(names) do
                if type(n)=="string" and (query=="" or string.find(string.lower(n),query,1,true)) then
                    table.insert(visible,n)
                end
            end
            local found=false
            for _,n in ipairs(visible) do if n==selected then found=true; break end end
            if not found then selected=visible[1] end
            for _,child in ipairs(list:GetChildren()) do
                if child:IsA("GuiObject") or child:IsA("UIListLayout") then child:Destroy() end
            end
            stack(list,false,4)
            for i,n in ipairs(visible) do
                local row=createCaption(list,n,rect(1,0,0,34),nil,selected==n and palette[3]:Lerp(accent,.2) or field,function()
                    selected=n; editing=nil; mode=nil; renameMenu.Visible=false
                    newMode=false; name.Text=""; name.Visible=false; newSaveButton.Visible=false
                    cancelNewButton.Visible=false; search.Visible=true; addButton.Visible=true
                    populate()
                end)
                row.LayoutOrder=i
                row.TextXAlignment=Enum.TextXAlignment.Left
                row.TextTruncate=Enum.TextTruncate.AtEnd
                row.Font=selected==n and Enum.Font.GothamBold or Enum.Font.GothamMedium
                make("UIPadding",row,{PaddingLeft=UDim.new(0,12),PaddingRight=UDim.new(0,8)})
                if selected==n then
                    row.BackgroundColor3=accent
                    row.TextColor3=foreground(accent)
                end
            end
            if #visible==0 then
                local empty=createCaption(list,query=="" and t("No saved configurations yet.","Сохранённых конфигураций пока нет.") or t("No matching configurations.","Совпадений нет."),
                    rect(1,0,0,46),nil)
                empty.TextWrapped=true; empty.TextColor3=surfaceTextColor(2); empty.TextSize=12
                empty.TextXAlignment=Enum.TextXAlignment.Center
            end
            local hasSelection=selected~=nil
            detailName.Text=hasSelection and selected or t("Select a configuration","Выбери конфигурацию")
            if hasSelection then api:StyleNeonText(detailName) end
            detailHint.Text=hasSelection and t("Saved configuration","Сохранённая конфигурация") or
                t("Choose a saved configuration to view its details.","Выбери сохранённый конфиг, чтобы посмотреть сведения.")
            preview.Visible=hasSelection and not editing
            loadButton.Visible=hasSelection and not editing
            duplicateButton.Visible=hasSelection and not editing
            deleteButton.Visible=hasSelection and not editing
            renameButton.Visible=hasSelection and not editing
            if not hasSelection or editing then renameMenu.Visible=false end
            editInput.Visible=hasSelection and editing==true
            editSave.Visible=hasSelection and editing==true
            editCancel.Visible=hasSelection and editing==true
            if hasSelection then
                local metadata
                if options.Metadata then
                    local metaOk,result=pcall(options.Metadata,selected)
                    if metaOk and type(result)=="table" then metadata=result end
                elseif not options.List then metadata=self:GetProfileMetadata(selected) end
                previewName.Text=selected
                previewCreated.Text=date(type(metadata)=="table" and metadata.createdAt)
                previewModified.Text=date(type(metadata)=="table" and metadata.modifiedAt)
                if editing then
                    detailHint.Text=mode=="rename" and t("Enter a new name","Введи новое имя") or
                        t("Enter a name for the copy","Введи имя для копии")
                    editInput.Text=mode=="duplicate" and (selected..t(" copy"," копия")) or selected
                    editInput.PlaceholderText=t("New name","Новое имя")
                end
            end
        end
        saveNew=function()
            if valid(name.Text) and execute(save,name.Text) then
                selected=name.Text; name.Text=""; newMode=false; name.Visible=false; addButton.Visible=true; newSaveButton.Visible=false
                cancelNewButton.Visible=false; search.Visible=true; editing=nil; mode=nil; populate()
            end
        end
        commitEdit=function()
            local value=editInput.Text
            if valid(value) and value~=selected and execute(mode=="rename" and rename or duplicate,selected,value) then
                selected=value; editing=nil; mode=nil; populate()
            elseif value==selected then
                self:Notify(t("Choose a different name","Укажи другое имя"),3,"Warning")
            end
        end
        local restore=createCaption(box,t("Restore defaults","Восстановить по умолчанию"),rect(1,-32,0,32),rect(0,16,1,-54),field,function()
            if not options.Restore then
                self:Notify(t("No defaults callback provided","Сброс не подключён"),4,"Warning"); return
            end
            self:Confirm(t("Restore defaults?","Восстановить настройки?"),
                t("Current settings will be reset. Saved configs stay intact.","Текущие настройки будут сброшены. Сохранённые конфиги останутся."),function()
                    if execute(options.Restore) then self:ShowConfigManager(options) end
                end,t("Restore","Восстановить"))
        end)
        restore.TextSize=12
        outlineControl(restore)
        search:GetPropertyChangedSignal("Text"):Connect(populate)
        populate()
        for _,entry in ipairs(toolbarButtons) do
            if entry.Kind=="config" then
                state.activeToolbar=entry
                entry.Button.BackgroundColor3=Color3.new(1,1,1)
                UI.SetIconColor(entry.Icon,rgb(20,22,25))
                break
            end
        end
    end
    function api:RequestUnload()
        local ru=lang=="ru"
        api:Confirm(ru and "Выгрузить NineUI?" or "Unload NineUI?",
            ru and "Меню и горячие клавиши отключатся. Профили в памяти будут потеряны. Для повторного открытия потребуется заново запустить скрипт."
            or "The menu and hotkeys will be removed. In-memory profiles will be lost. Run the script again to reopen the menu.",
            function() api:Destroy() end,ru and "Выгрузить" or "Unload")
    end
    function api:ContextMenu(anchor,items)
        local box=popup(anchor,212,12+32*#items)
        for i,v in ipairs(items) do
            createCaption(box,v[1],rect(1,-12,0,29),px(6,6+(i-1)*32),field,function()
                closeFloat()
                v[2]()
            end)
        end
    end

    function api:SetAccent(value)
        accent=value
        if state.borderGradient then
            state.borderGradient.Color=ColorSequence.new({
                ColorSequenceKeypoint.new(0,border.Color),ColorSequenceKeypoint.new(.5,accent),
                ColorSequenceKeypoint.new(1,border.Color)})
        end
        edgeHover(false)
        if stars then UI.SetIconColor(favoriteIcon,rgb(20,22,25)) end
        if active and not stars and search.Text=="" then
            active.Button.BackgroundColor3=accent
            active.Button.TextColor3=foreground(accent)
        end
        for _,s in ipairs(sections) do s.Header.TextColor3=surfaceTextColor(2) s.Rail.BackgroundColor3=accent end
        for _,s in ipairs(sections) do
            if s.StarIcon and s.Favorite then UI.SetIconColor(s.StarIcon,rgb(20,22,25)) end
        end
        for _,c in ipairs(controls) do
            if c.Tinted then c.Paint() end
        end
    end
    function api:SetAnimatedBorders(enabled)
        state.borderEnabled=enabled==true
        if state.borderTween then state.borderTween:Cancel(); state.borderTween=nil end
        if state.borderGradient then state.borderGradient:Destroy(); state.borderGradient=nil end
        if not state.borderEnabled or not motion then return end
        local gradient=make("UIGradient",border,{Color=ColorSequence.new({
            ColorSequenceKeypoint.new(0,border.Color),ColorSequenceKeypoint.new(.5,accent),
            ColorSequenceKeypoint.new(1,border.Color)})})
        state.borderGradient=gradient
        state.borderTween=Tween:Create(gradient,TweenInfo.new(4/state.speed,Enum.EasingStyle.Linear,
            Enum.EasingDirection.InOut,-1,false),{Rotation=360})
        state.borderTween:Play()
    end
    function api:SetThemeTransitions(enabled)
        state.themeTransitions=enabled==true
    end
    function api:SetTheme(name,transition)
        local t=assert(themes[name],"Unknown theme")
        theme=name
        state.activeCustomTheme=nil
        textOverride=nil
        local animated=(transition==nil and state.themeTransitions or transition==true) and motion
        for i=1,3 do palette[i]=Color3.fromHex(t[i]) end
        updateChrome()
        for obj,i in pairs(surfaces) do
            if animated then animate(obj,.22,{BackgroundColor3=palette[i]}) else obj.BackgroundColor3=palette[i] end
        end
        for obj in pairs(fonts) do obj.TextColor3=surfaceTextColor(surfaces[obj] or 2) end
        for label in pairs(neonLabels) do if label.Parent then label.TextColor3=Color3.new(1,1,1) end end
        for obj,i in pairs(surfaces) do if obj:IsA("TextBox") then obj.TextColor3=foreground(palette[i]) end end
        for _,c in ipairs(controls) do if c.Alpha then c.Paint() end end
        search.TextColor3=surfaceTextColor(3)
        UI.SetIconColor(searchIcon,surfaceTextColor(2))
        api:SetAccent(Color3.fromHex(t[4]))
        refresh()
    end
    function api:SetCompact(enabled)
        state.geometry.gap=nil
        state.density=nil
        compact=enabled
        for _,s in ipairs(sections) do s.Stack.Padding=UDim.new(0,compact and 3 or 9) end
        requestSectionLayout()
    end
    function api:SetDensity(name)
        local gaps={Compact=3,Normal=9,Relaxed=15}
        local gap=assert(gaps[name],"Unknown density")
        self:SetCompact(name=="Compact")
        self:SetGeometry({gap=gap})
        state.density=name
    end
    function api:SetColumns(n)
        capacity=math.clamp(math.floor(n),1,3)
        layout()
    end
    function api:SetAnimations(enabled)
        motion=enabled
        if not motion then updateTabIndicator(false) end
        if not motion then titleHover(false) end
        neonMotion(motion)
        if state.borderEnabled then self:SetAnimatedBorders(true) end
        if not motion then
            for _,section in ipairs(sections) do
                if section.FinishCollapse then section.FinishCollapse() end
            end
            if state.tabFade then state.tabFade:Destroy(); state.tabFade=nil end
            if searchTween then
                searchTween:Cancel()
                searchTween=nil
                search.Visible=searchOpen
                layout()
            end
            for tween,entry in pairs(table.clone(activeAnimations)) do
                safe(tween.Cancel,tween)
                activeAnimations[tween]=nil
                pcall(function()
                    for key,value in pairs(entry.properties) do entry.object[key]=value end
                end)
            end
            for _,control in ipairs(controls) do
                if control.Tween then
                    safe(control.Tween.Cancel,control.Tween)
                    control.Tween=nil
                    if control.Paint then safe(control.Paint) end
                end
            end
        end
        for card,setIconMotion in pairs(notificationIconStates) do
            if card.Parent then setIconMotion(motion) else notificationIconStates[card]=nil end
        end
    end
    function api:SetSize(width,height)
        w,h=math.max(320,width),math.max(240,height)
        layout()
    end
    local feed=block("Frame",root,rect(.9,0,0,154),rect(.5,0,1,-168))
    feed.AnchorPoint=Vector2.new(.5,0)
    feed.ZIndex=25
    local constraint=make("UISizeConstraint",feed,{MaxSize=Vector2.new(390,154)})
    local feedLayout=stack(feed,false,7)
    local notices={Side="Right",Vertical="Bottom",Duration=3,Limit=3,Margin=16,Width=340,
        SoundEnabled=true,SoundId="rbxassetid://12221990",SoundVolume=0.18}
    local notificationSound=make("Sound",gui,{Name="NineUINotification"})
    notificationIconStates=setmetatable({},{__mode="k"})
    function api:SetNotifications(config)
        for k,v in pairs(config) do notices[k]=v end
        local right=notices.Side~="Left"
        local bottom=notices.Vertical~="Top"
        notices.Limit=math.clamp(math.floor(notices.Limit),1,6)
        local height=notices.Limit*(state.notificationCards and 73 or 55)
        local m=notices.Margin
        feed.Size=rect(.9,0,0,height)
        constraint.MaxSize=Vector2.new(notices.Width,height)
        feed.AnchorPoint=Vector2.new(right and 1 or 0,bottom and 1 or 0)
        feed.Position=rect(right and 1 or 0,right and -m or m,bottom and 1 or 0,bottom and -m or m)
        feedLayout.VerticalAlignment=bottom and Enum.VerticalAlignment.Bottom or Enum.VerticalAlignment.Top
    end
    api:SetNotifications(opts.Notifications or {})
    local queue,live={},0
    local colors={Error=rgb(233,92,102),Success=rgb(92,210,157),Warning=rgb(255,191,85),Info=rgb(110,174,255)}
    function api:GetNotificationColor(kind)
        local custom=notices["Color"..kind]
        if type(custom)=="string" then
            local ok,c=pcall(Color3.fromHex,custom)
            if ok then return c end
        end
        if kind=="Info" then return accent end
        return colors[kind] or accent
    end
    function api:RenderNotificationCard(parent,kind,message,interactive,onClose,onAction)
        local tint=self:GetNotificationColor(kind)
        local card=createBlock("Frame",parent,rect(1,0,0,66),nil,palette[2],8)
        local outline=make("UIStroke",card,{Color=tint,Transparency=.42,Thickness=1})
        createBlock("Frame",card,px(3,46),px(0,10),tint,2)
        local iconBack=createBlock("Frame",card,px(28,28),px(12,10),palette[3],14)
        local glyphs={Info="i",Success="✓",Warning="!",Error="×"}
        local symbol=createCaption(iconBack,motion and (glyphs[kind] or "i") or "!",UDim2.fromScale(1,1))
        symbol.TextXAlignment=Enum.TextXAlignment.Center; symbol.Font=Enum.Font.GothamBold; symbol.TextSize=17
        symbol.TextColor3=tint
        local symbolScale=make("UIScale",symbol,{Scale=1})
        local iconTween
        local function setIconMotion(enabled)
            if iconTween then iconTween:Cancel(); iconTween=nil end
            symbol.Text=enabled and (glyphs[kind] or "i") or "!"
            symbol.Rotation=0; symbol.TextTransparency=0; symbolScale.Scale=1
            iconBack.Position=px(12,10)
            if not enabled then return end
            if kind=="Info" then
                iconTween=Tween:Create(symbolScale,TweenInfo.new(.8,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Scale=1.12})
            elseif kind=="Success" then
                iconTween=Tween:Create(symbolScale,TweenInfo.new(.55,Enum.EasingStyle.Back,Enum.EasingDirection.Out,-1,true),{Scale=1.14})
            elseif kind=="Warning" then
                iconTween=Tween:Create(iconBack,TweenInfo.new(.36,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Position=px(12,12)})
            else
                iconTween=Tween:Create(symbol,TweenInfo.new(.12,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Rotation=7})
            end
            iconTween:Play()
        end
        notificationIconStates[card]=setIconMotion
        card.Destroying:Once(function()
            if iconTween then iconTween:Cancel(); iconTween=nil end
            notificationIconStates[card]=nil
        end)
        setIconMotion(motion)
        local labels={Info="Информация",Success="Успешно",Warning="Предупреждение",Error="Ошибка"}
        local heading=createCaption(card,lang=="ru" and (labels[kind] or kind) or kind,rect(1,-82,0,20),px(48,7))
        heading.Font=Enum.Font.GothamBold; heading.TextColor3=tint
        local label=createCaption(card,message,rect(1,-82,0,23),px(48,27),nil,onAction)
        label.TextXAlignment=Enum.TextXAlignment.Left
        if interactive then
            local close=createCaption(card,"×",px(24,24),rect(1,-30,0,7),nil,onClose)
            close.TextSize=22; close.Font=Enum.Font.GothamBold
        end
        local track=createBlock("Frame",card,rect(1,-24,0,4),px(12,57),palette[3],2)
        local progress=createBlock("Frame",track,rect(.65,0,1,0),nil,tint,2)
        return card,progress,outline,heading,label
    end
    local function pump()
        if dead or #queue==0 or live>=notices.Limit then return end
        local n=table.remove(queue,1)
        if notices.SoundEnabled and type(notices.SoundId)=="string" and notices.SoundId~="" then
            pcall(function()
                notificationSound.SoundId=notices.SoundId
                notificationSound.Volume=math.clamp(tonumber(notices.SoundVolume) or 0.4,0,1)
                notificationSound.TimePosition=0
                notificationSound:Play()
            end)
        end
        live=live+1
        local done,paused=false,false
        local holder=createBlock("Frame",feed,rect(1,0,0,48))
        local node,progress
        if state.notificationCards then
            local ok,card,bar=pcall(function()
                return api:RenderNotificationCard(holder,n.kind,n.text,false)
            end)
            if ok then node,progress=card,bar; holder.Size=rect(1,0,0,66) end
        end
        if not node then
            node=createBlock("Frame",holder,rect(1,0,0,48),nil,panel,6)
            make("UIStroke",node,{Color=colors[n.kind] or accent,Transparency=.35})
        end
        node.Position=px(notices.Side=="Left" and -65 or 65,0)
        animate(node,.24,{Position=px(0,0)})
        local function finish()
            if done or dead then return end
            done=true
            animate(node,.14,{Position=rect(notices.Side=="Left" and -1 or 1,0,0,0)})
            task.delay(motion and .14/state.speed or 0,function()
                if dead or gui.Parent==nil then return end
                holder:Destroy()
                live=live-1
                pump()
            end)
        end
        if not progress then createCaption(node,n.text,rect(1,-42,1,-4),px(6,0),nil,function()
            if done or dead then return end
            finish()
            if n.action then safe(n.action) end
        end)
        end
        if progress and n.action then
            createCaption(node,"",rect(1,-36,0,50),px(0,0),nil,function() finish(); safe(n.action) end).BackgroundTransparency=1
        end
        createCaption(node,"x",px(30,28),rect(1,-34,0,4),nil,finish)
        local line=progress or createBlock("Frame",node,rect(1,0,0,2),rect(0,0,1,-2),colors[n.kind] or accent)
        node.MouseEnter:Connect(function() paused=true end)
        node.MouseLeave:Connect(function() paused=false end)
        local remaining=n.duration
        local function tickNotice()
            if done or dead or gui.Parent==nil then return end
            if not paused then remaining=remaining-.1 end
            if remaining<=0 then finish() return end
            if motion then
                if progress then line.Size=rect(math.clamp(remaining/n.duration,0,1),0,1,0)
                else line.Size=rect(remaining/n.duration,0,0,2) end
            end
            task.delay(.1,tickNotice)
        end
        task.delay(.1,tickNotice)
    end
    function api:Notify(message,seconds,kind,action)
        if dead or gui.Parent==nil then return end
        local last=state.logs[#state.logs]
        if last and last.text==tostring(message) and os.clock()-last.at<.5 then return end
        local n={text=tostring(message),duration=seconds or notices.Duration,kind=kind or "Info",at=os.clock(),action=action}
        bounded(state.logs,n)
        bounded(queue,n)
        pump()
    end
    function api:EnableNotificationCards(enabled)
        state.notificationCards=enabled==true
        self:SetNotifications({})
    end
    function api:ResetNotificationColors()
        for _,kind in ipairs({"Info","Success","Warning","Error"}) do notices["Color"..kind]=nil end
    end
    function api:CreateNotificationPreview(parent,kind)
        local frame=createBlock("Frame",parent,rect(1,0,1,0))
        local current,lastAppearance
        local function update(newKind)
            if newKind then kind=newKind end
            local appearance=table.concat({kind or "Info",lang,tostring(palette[1]),tostring(palette[2]),
                tostring(palette[3]),tostring(accent),tostring(notices.ColorInfo),tostring(notices.ColorSuccess),
                tostring(notices.ColorWarning),tostring(notices.ColorError)},"|")
            if current and appearance==lastAppearance then return end
            lastAppearance=appearance
            if current then current:Destroy() end
            current=self:RenderNotificationCard(frame,kind or "Info",lang=="ru" and "Пример уведомления" or "Notification preview",false)
            current.Size=rect(1,-16,0,66)
            current.AnchorPoint=Vector2.new(.5,.5)
            current.Position=UDim2.fromScale(.5,.5)
        end
        update()
        state.noticePreviewUpdates=state.noticePreviewUpdates or setmetatable({},{__mode="k"})
        state.noticePreviewUpdates[frame]=update
        frame.Destroying:Once(function() state.noticePreviewUpdates[frame]=nil end)
        return frame,update
    end
    function api:PreviewNotification(kind)
        self:Notify(lang=="ru" and "Пример уведомления" or "Notification preview",notices.Duration,kind or "Info")
    end
    function api:NotificationPosition(position,anchor)
        feed.Position=position
        feed.AnchorPoint=anchor or Vector2.zero
    end
    function api:GetHotkey() return menuKey end
    function api:SetHotkey(key)
        for _,c in ipairs(shortcuts) do assert(c:Get()~=key.Name,"Key in use") end
        menuKey=key
    end
    function api:OnShortcut(key,fn,hold)
        local pressed=false
        listen(Input.InputBegan,function(e,used)
            if dead or gui.Parent==nil or state.loading or state.drop or used or state.close or capture
                or textFocus() or recentTextInput() or e.KeyCode~=key then return end
            pressed=hold==true
            safe(fn,true)
        end)
        if hold then
            local function releaseShortcut()
                if pressed then
                    pressed=false
                    safe(fn,false)
                end
            end
            table.insert(heldShortcuts,releaseShortcut)
            listen(Input.InputEnded,function(e)
                if e.KeyCode==key then releaseShortcut() end
            end)
            listen(Input.WindowFocusReleased,releaseShortcut)
        end
    end
    function api:Diagnostics()
        local activeConnections,activeTasks=0,0
        local mounted={}
        for _,connection in ipairs(connections) do
            if connection.Connected then activeConnections=activeConnections+1 end
        end
        for id,entry in pairs(integrations) do
            table.insert(mounted,id)
            for _,connection in ipairs(entry.connections) do
                if connection.Connected then activeConnections=activeConnections+1 end
            end
            for thread in pairs(entry.tasks) do
                if coroutine.status(thread)~="dead" then activeTasks=activeTasks+1 end
            end
        end
        table.sort(mounted)
        return {controls=#controls,sections=#sections,tabs=#pages,connections=activeConnections,
            tasks=activeTasks,integrations=mounted,uptime=os.clock()-state.started,
            changes=state.changes,errors=state.errors,notifications=state.logs}
    end
    function api:ShowDiagnostics()
        local d=self:Diagnostics()
        local environment=UI.GetCapabilities()
        local unavailable={}
        for name,available in pairs(environment) do
            if not available then table.insert(unavailable,name) end
        end
        table.sort(unavailable)
        local format=lang=="ru" and "Вкладки: %d  Разделы: %d  Элементы: %d\nСоединения: %d  Ошибки: %d\nНедоступные API: %s"
            or "Tabs: %d  Sections: %d  Controls: %d\nConnections: %d  Errors: %d\nUnavailable APIs: %s"
        local text=string.format(format,tonumber(d.tabs) or 0,tonumber(d.sections) or 0,tonumber(d.controls) or 0,
            tonumber(d.connections) or 0,#d.errors,#unavailable>0 and table.concat(unavailable,", ") or (lang=="ru" and "нет" or "none"))
        text=text.."\n"..(lang=="ru" and "Задачи: " or "Tasks: ")..tostring(d.tasks)
            ..(lang=="ru" and "  Интеграции: " or "  Integrations: ")
            ..(#d.integrations>0 and table.concat(d.integrations,", ") or (lang=="ru" and "нет" or "none"))
        if #d.errors>0 then
            text=text.."\n\n"..(lang=="ru" and "Последние ошибки" or "Recent errors")
            for i=math.max(1,#d.errors-4),#d.errors do
                text=text.."\n• "..tostring(d.errors[i]):gsub("[\r\n]+"," "):sub(1,240)
            end
        end
        local box=popup(nil,480,330)
        state.modal=true
        local title=createCaption(box,lang=="ru" and "Диагностика" or "Diagnostics",rect(1,-36,0,32),px(18,12))
        title.TextSize=17
        title.TextColor3=surfaceTextColor(2)
        local details=scroll(box,rect(1,-36,1,-108),px(18,52))
        local label=createCaption(details,text,rect(1,-10,0,0),px(0,0))
        label.AutomaticSize=Enum.AutomaticSize.Y
        label.TextWrapped=true
        label.TextTruncate=Enum.TextTruncate.None
        label.TextYAlignment=Enum.TextYAlignment.Top
        label.TextColor3=surfaceTextColor(2)
        createCaption(box,lang=="ru" and "Закрыть" or "Close",rect(1,-36,0,34),rect(0,18,1,-48),field,closeFloat)
    end
    local function replay(from,to,index)
        local change=table.remove(from)
        if not change then return end
        state.replay=true
        safe(change[1].Set,change[1],change[index])
        state.replay=false
        bounded(to,change)
    end
    function api:Undo() replay(state.undo,state.redo,2) end
    function api:Redo() replay(state.redo,state.undo,3) end
    function api:ResetLayout()
        x,y=nil,nil
        w,h=opts.Width or 1280,opts.Height or 720
        state.focus,state.filter=nil,nil
        for i,s in ipairs(sections) do s.Column=nil s.Closed=false s.Pinned=false s.Frame.LayoutOrder=2*i end
        for i,p in ipairs(pages) do p.Button.LayoutOrder=2*i end
        layout()
        refresh()
    end
    function api:Filter(predicate)
        api:BuildAll()
        state.filter=predicate
        refresh()
    end
    function api:LockLayout(v) state.lock=v; refresh() end
    function api:SetStyle(name)
        local spec=assert(({Modern={8,13,5},Classic={1,13,4},Minimal={4,13,3},Compact={4,12,1},Soft={12,14,9}})[name])
        state.style=name
        state.geometry.radius=nil
        state.geometry.text=nil
        state.geometry.gap=nil
        state.density=nil
        state.titleSize=nil
        customTextSize=spec[2]
        for obj in pairs(surfaces) do
            local corner=obj:FindFirstChildOfClass("UICorner")
            if corner then corner.CornerRadius=UDim.new(0,corner:GetAttribute("NineUISectionShape") or spec[1]) end
        end
        for obj in pairs(fonts) do if obj~=bar then obj.TextSize=spec[2] end end
        for _,s in ipairs(sections) do s.Stack.Padding=UDim.new(0,spec[3]) end
        refresh()
    end
    function api:SetPerformance(name)
        state.performance=name
        if name=="Potato" then api:SetAnimations(false) end
        state.interval=({Quality=.1,Balanced=.25,Potato=1})[name]
    end
    function api:Every(fn)
        local stopped=false
        local function step()
            if dead or stopped then return end
            if win.Visible and not collapsed then safe(fn) end
            task.delay(state.interval or .25,step)
        end
        step()
        return function() stopped=true end
    end
    function api:AutoSave(name)
        state.seq=(state.seq or 0)+1
        state.autosave=name and function()
            state.seq=state.seq+1
            local seq=state.seq
            task.delay(1,function()
                if not dead and seq==state.seq and state.autosave then api:SaveProfile(name) end
            end)
        end or nil
    end
    function api:CopyProfile(src,dst,move)
        profiles[dst]=assert(profiles[src],"Unknown profile")
        if not move and src~=dst then
            local ok,data=pcall(function() return JSON:JSONDecode(profiles[dst]) end)
            if ok and type(data)=="table" then
                local now=os.time()
                data._meta={createdAt=now,modifiedAt=now}
                profiles[dst]=JSON:JSONEncode(data)
            end
        end
        if opts.Store then safe(opts.Store,dst,profiles[dst]) end
        if move and src~=dst then api:DeleteProfile(src) end
    end
    function api:Backup(name) return state.saved[name] end
    function api:Diff(name)
        assert(profiles[name],"Unknown profile")
        local a=JSON:JSONDecode(profiles[name]).values
        local b=JSON:JSONDecode(api:Export()).values
        local list={}
        for k,v in pairs(b) do if JSON:JSONEncode(v)~=JSON:JSONEncode(a[k]) then table.insert(list,k) end end
        return list
    end

