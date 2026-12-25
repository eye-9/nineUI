function UI.CreateWindow(opts)
    opts=opts or {}
    local initialTheme=opts.Theme or "Carbon"
    assert(themes[initialTheme],"Unknown theme")
    local id=opts.ID
    local parent=opts.Parent
    if not parent then
        local player=assert(Players.LocalPlayer,"NineUI requires a local player or opts.Parent")
        parent=player:WaitForChild("PlayerGui")
    end
    local guiName=id and ("NineUI_"..id) or "NineUI"
    if id and instances[id] then instances[id]:Destroy() end
    if opts.AutoCleanup==true or (id and opts.AutoCleanup~=false) then
        for _,previous in ipairs(parent:GetChildren()) do
            if previous.Name==guiName and previous:IsA("ScreenGui") then previous:Destroy() end
        end
    end
    local menuKey=opts.Key or Enum.KeyCode.K
    local lang=opts.Language or "ru"
    local words=table.clone(opts.Translations or {})
    local function tr(k)
        return lang=="ru" and words[k] or k
    end
    local fonts,scale,history,profiles={},1,{},{}
    local face=Enum.Font.GothamMedium
    local theme="Iris"
    local palette={base,panel,field}
    local surfaceOpacity={1,1,1}
    local textOverride
    local customTextSize
    local function surfaceTextColor(index)
        return textOverride or foreground(palette[index])
    end
    local border,updateChrome,patternLayer,rebuildPattern
    local surfaces={}
    local componentBorders=setmetatable({},{__mode="k"})
    local function remember(obj,color)
        for i,col in ipairs({base,panel,field}) do
            if color==col or color==palette[i] then
                surfaces[obj]=i
                obj.BackgroundColor3=palette[i]
                obj.BackgroundTransparency=1-surfaceOpacity[i]
                local stroke=make("UIStroke",obj,{Color=border.Color,Thickness=border.Thickness,
                    Transparency=.68,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
                componentBorders[stroke]=true
                break
            end
        end
        return obj
    end
    local createBlock,createCaption=block,caption
    local block=function(kind,parent,size,pos,color,r)
        return remember(createBlock(kind,parent,size,pos,color,r),color)
    end
    local keyActions=setmetatable({},{__mode="k"})
    local caption=function(parent,title,size,pos,color,fn)
        local obj=remember(createCaption(parent,title,size,pos,color,fn),color)
        if fn then
            keyActions[obj]=fn
        end
        fonts[obj]=true
        obj.Font=face
        if customTextSize then obj.TextSize=customTextSize end
        obj.TextColor3=surfaceTextColor(surfaces[obj] or 2)
        return obj
    end
    local shortcuts,capture={},nil
    local heldShortcuts={}
    local motion=opts.Animations~=false
    local compact=opts.Compact~=false
    local capacity=math.clamp(math.floor(opts.Columns or 3),1,3)
    local gui=make("ScreenGui",parent,
        {Name=guiName,ResetOnSpawn=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
    local root=block("Frame",gui,UDim2.fromScale(1,1))
    gui.DisplayOrder=20
    local win=createBlock("Frame",root,px(640,420),nil,base,12)
    border=make("UIStroke",win,{Color=opts.BorderColor or rgb(90,96,102),Thickness=opts.BorderWidth or 1})
    surfaces[win]=1
    win.Visible=opts.DeferOpen~=true
    local api={Gui=gui,Version=UI.Version}
    if id then instances[id]=api end
    local zoom=make("UIScale",win,{Scale=1})
    local tip=caption(root,"",px(282,48),nil,field)
    tip.Visible=false
    tip.TextWrapped=true
    tip.ZIndex=20
    tip.TextXAlignment=Enum.TextXAlignment.Center
    local mark=caption(root,"NineUI   /   "..UI.Version,px(248,28),rect(1,-258,1,-36),panel)
    mark.TextXAlignment=Enum.TextXAlignment.Center
    mark.Visible=false
    mark.ZIndex=6
    local pages,sections,controls,connections={},{},{},{}
    local active,drag,pointer,dead,finishPointer
    local state={undo={},redo={},hooks={},logs={},errors={},changes={},recent={},saved={},started=os.clock(),style="Modern",performance="Balanced",geometry={},customThemes={},themeTransitions=opts.ThemeTransitions==true}
    state.speed=math.clamp(opts.AnimationSpeed or 1,.5,2)
    local activeAnimations={}
    local notificationIconStates
    local function animate(obj,duration,props)
        if motion then
            local tween=Tween:Create(obj,TweenInfo.new(duration/state.speed,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),props)
            activeAnimations[tween]={object=obj,properties=props}
            tween.Completed:Once(function() activeAnimations[tween]=nil end)
            tween:Play()
        else
            for k,v in pairs(props) do obj[k]=v end
        end
    end
    function api:SetAnimationSpeed(v) state.speed=math.clamp(v,.5,2) end
    function api:SetBorder(color,width)
        border.Color=color
        if width then
            border.Thickness=math.clamp(width,0,5)
            state.geometry.border=nil
        end
        for stroke in pairs(componentBorders) do
            if stroke.Parent then stroke.Color=border.Color; stroke.Thickness=border.Thickness
            else componentBorders[stroke]=nil end
        end
        if updateChrome then updateChrome() end
        if rebuildPattern then rebuildPattern() end
    end
    local function bounded(t,v)
        table.insert(t,v)
        if #t>80 then table.remove(t,1) end
    end
    local function safe(fn,...)
        local ok,err=pcall(fn,...)
        if not ok then bounded(state.errors,tostring(err)) warn(err) end
    end
    local function closeFloat()
        local last=state.close
        if state.activeToolbar then
            local entry=state.activeToolbar
            state.activeToolbar=nil
            entry.Button.BackgroundColor3=palette[2]
            UI.SetIconColor(entry.Icon,surfaceTextColor(2))
        end
        local layer=state.popupLayer
        if layer and GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(layer) then
            GuiService.SelectedObject=nil
        end
        state.close,state.modal,state.nav,state.popupLayer,state.closeOnly=nil,nil,nil,nil,nil
        if last then last() end
        tip.Visible=false
    end
    local accent=opts.Accent or rgb(181,163,255)
    local w,h=opts.Width or 1280,opts.Height or 720
    local x,y
    local collapsed,stars=false,false
    local mini,miniClose
    patternLayer=createBlock("Frame",win,rect(1,0,1,-166),px(0,100))
    patternLayer.Name="BackgroundPattern"
    patternLayer.ClipsDescendants=true
    local patternName="None"
    local patternLines={}
    local backgroundAsset,backgroundOpacity="",.08
    local backgroundImage=createBlock("ImageLabel",patternLayer,UDim2.fromScale(1,1))
    backgroundImage.BackgroundTransparency=1
    backgroundImage.ScaleType=Enum.ScaleType.Crop
    backgroundImage.Visible=false
    function api:SetBackgroundImage(asset,opacity)
        assert(type(asset)=="string","Expected a Roblox asset ID")
        local id=asset:match("^rbxassetid://(%d+)$") or asset:match("^(%d+)$")
        assert(asset=="" or id,"Invalid Roblox asset ID")
        assert(opacity==nil or (type(opacity)=="number" and opacity>=0 and opacity<=1),"Invalid image opacity")
        backgroundAsset=id and ("rbxassetid://"..id) or ""
        backgroundOpacity=opacity or backgroundOpacity
        backgroundImage.Image=backgroundAsset
        backgroundImage.ImageTransparency=1-backgroundOpacity
        backgroundImage.Visible=backgroundAsset~=""
        patternLayer.Visible=(patternName~="None" or backgroundAsset~="") and not collapsed
    end
    rebuildPattern=function()
        for _,obj in ipairs(patternLines) do obj:Destroy() end
        table.clear(patternLines)
        patternLayer.Visible=(patternName~="None" or backgroundAsset~="") and not collapsed
        if patternName=="None" then return end
        local size=patternLayer.AbsoluteSize
        local width=math.max(1,size.X/math.max(.01,scale))
        local height=math.max(1,size.Y/math.max(.01,scale))
        if width<2 or height<2 then return end
        local function line(w,h,x,y,rotation)
            local obj=createBlock("Frame",patternLayer,px(w,h),px(x,y),Color3.new(1,1,1))
            obj.AnchorPoint=Vector2.new(.5,.5)
            obj.Rotation=rotation or 0
            obj.BackgroundTransparency=.72
            local slate=patternName=="Grid" or patternName=="Vertical"
            local c1=border.Color:Lerp(slate and rgb(85,115,130) or rgb(105,110,125),.65)
            local c2=border.Color:Lerp(slate and rgb(105,125,140) or rgb(120,113,138),.70)
            make("UIGradient",obj,{Rotation=h>w and 90 or 0,Color=ColorSequence.new({
                ColorSequenceKeypoint.new(0,c1),ColorSequenceKeypoint.new(.52,c2),ColorSequenceKeypoint.new(1,c1)
            })})
            table.insert(patternLines,obj)
        end
        if patternName=="Grid" or patternName=="Vertical" or patternName=="Horizontal" then
            if patternName~="Horizontal" then
                for x=0,width,32 do line(1,height,x,height/2) end
            end
            if patternName~="Vertical" then
                for y=0,height,32 do line(width,1,width/2,y) end
            end
        elseif patternName=="Diagonal" then
        