-- NineUI 0.6.7 | Client ModuleScript
local Input = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Players=game:GetService("Players")
local Tween=game:GetService("TweenService")
local JSON=game:GetService("HttpService")
local UI = {
    Version="0.6.7",
    ReleaseNotes="• Added a separate bottom toolbar for search and favorites.\n• Kept controls visible without covering the scrolling sections."
}
local function sharedEnvironment()
    if type(getgenv)~="function" then return nil end
    local ok,env=pcall(getgenv)
    if ok and type(env)=="table" then return env end
end
function UI.IsDynamic()
    return script==nil or sharedEnvironment()~=nil
end
function UI.GetCapabilities()
    local ok,httpGet=pcall(function() return game.HttpGet end)
    return {
        http=ok and type(httpGet)=="function",
        dynamicCode=type(loadstring)=="function",
        sharedEnvironment=sharedEnvironment()~=nil,
        fileRead=type(readfile)=="function",
        fileWrite=type(writefile)=="function",
        drawing=type(Drawing)=="table" and type(Drawing.new)=="function",
        fpsCap=type(setfpscap)=="function",
    }
end
function UI.Load(url)
    assert(type(url)=="string" and url~="","Expected a NineUI URL")
    local env=sharedEnvironment()
    local cache
    if env then
        if type(env.NineUI_Cache)~="table" then env.NineUI_Cache={} end
        cache=env.NineUI_Cache
        if cache[url] then return cache[url] end
    end
    assert(type(loadstring)=="function","NineUI.Load requires loadstring in this runtime")
    local chunk,reason=loadstring(game:HttpGet(url),url)
    assert(chunk,reason)
    if cache and cache[url] then return cache[url] end
    local module=chunk()
    assert(type(module)=="table" and type(module.CreateWindow)=="function","URL did not return a NineUI module")
    if cache then cache[url]=cache[url] or module return cache[url] end
    return module
end
local px, rect, rgb = UDim2.fromOffset, UDim2.new, Color3.fromRGB
local base, panel, field = rgb(17,18,23), rgb(28,30,37), rgb(42,45,55)
local ink, muted = rgb(238,240,249), rgb(171,177,196)
local function make(class,parent,props): any
    local obj = Instance.new(class)
    for k,v in pairs(props) do obj[k]=v end
    obj.Parent=parent
    return obj
end
local function block(class,parent,size,pos,color,radius)
    local obj=make(class,parent,{Size=size,Position=pos or px(0,0),BorderSizePixel=0,
        BackgroundColor3=color or base,BackgroundTransparency=color and 0 or 1})
    if radius then make("UICorner",obj,{CornerRadius=UDim.new(0,radius)}) end
    if class=="TextBox" then obj.Selectable=true end
    return obj
end
local function caption(parent,title,size,pos,color,fn)
    local obj=block(fn and "TextButton" or "TextLabel",parent,size,pos,color,color and 6)
    obj.Text=title
    obj.TextColor3=ink
    obj.Font=Enum.Font.GothamMedium
    obj.TextSize=13
    obj.TextTruncate=Enum.TextTruncate.AtEnd
    if fn then
        obj.Selectable=true
        obj.Activated:Connect(fn)
    else
        obj.TextXAlignment=Enum.TextXAlignment.Left
    end
    return obj
end
local function stack(parent,horizontal,gap)
    return make("UIListLayout",parent,{Padding=UDim.new(0,gap),SortOrder=Enum.SortOrder.LayoutOrder,
        FillDirection=horizontal and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical})
end
local function scroll(parent,size,pos,horizontal)
    return make("ScrollingFrame",parent,{Size=size,Position=pos,BorderSizePixel=0,BackgroundTransparency=1,
        CanvasSize=px(0,0),AutomaticCanvasSize=horizontal and Enum.AutomaticSize.X or Enum.AutomaticSize.Y,
        ScrollingDirection=horizontal and Enum.ScrollingDirection.X or Enum.ScrollingDirection.Y,
        ScrollBarThickness=5,ScrollBarImageColor3=muted})
end

local themes={
    Crimson={"150E11","26171B","40242C","FF526B"},
    Midnight={"0B0B14","171727","29293B","886BFF"},
    Sakura={"181216","291F26","42313C","FFB6D5"},
    Toxic={"10140D","1C2717","324326","ADFF57"},
    Gold={"16140E","272417","403821","F5C45A"},
    OLED={"000000","0D0D0D","212121","FFFFFF"},
    Ocean={"08131D","112437","20394D","36BFFF"},
    Snow={"F4F5F8","FFFFFF","DFE3EB","5865F2"},
    Espresso={"191410","2C221B","433429","D5AA82"},
    Amethyst={"130F1C","251934","3E2956","CB91FF"},
    Iris={"111217","1C1E25","2A2D37","B5A3FF"},
    Carbon={"101010","1D1D1D","303030","EEEEEE"},
    Graphite={"101318","1B2028","29313B","9CC4E8"},
    Lagoon={"071718","11292A","203F40","68E5CC"},
    Ember={"1A1213","291E20","403034","FFAC84"},
    Arctic={"0C1523","14253A","243B57","8FCBFF"},
    ContrastDark={"000000","111111","262626","FFFF00"},
    ContrastLight={"FFFFFF","F5F5F5","DEDEDE","003B99"}
}
local function foreground(v)
    return v.R*.299+v.G*.587+v.B*.114>.56 and rgb(15,16,20) or ink
end
UI.Themes={"Iris","Lagoon","Ember","Arctic","Carbon","Crimson","Midnight","Sakura","Toxic","Gold","OLED","Ocean","Snow","Espresso","Amethyst","Graphite","ContrastDark","ContrastLight"}
local instances={}
function UI.CreateWindow(opts)
    opts=opts or {}
    local initialTheme=opts.Theme or "Iris"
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
    local surfaces={}
    local function remember(obj,color)
        for i,col in ipairs({base,panel,field}) do
            if color==col then
                surfaces[obj]=i
                obj.BackgroundColor3=palette[i]
                break
            end
        end
        return obj
    end
    local createBlock,createCaption=block,caption
    local block=function(kind,parent,size,pos,color,r)
        return remember(createBlock(kind,parent,size,pos,color,r),color)
    end
    local caption=function(parent,title,size,pos,color,fn)
        local obj=remember(createCaption(parent,title,size,pos,color,fn),color)
        fonts[obj]=true
        obj.Font=face
        obj.TextColor3=foreground(palette[surfaces[obj] or 2])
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
    local win=block("Frame",root,px(640,420),nil,base,12)
    local border=make("UIStroke",win,{Color=opts.BorderColor or rgb(126,132,156),Thickness=opts.BorderWidth or 2})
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
    local active,drag,pointer,dead
    local state={undo={},redo={},hooks={},logs={},errors={},changes={},recent={},saved={},started=os.clock(),style="Modern",performance="Balanced",geometry={}}
    state.speed=math.clamp(opts.AnimationSpeed or 1,.5,2)
    local activeAnimations={}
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
        local layer=state.popupLayer
        if layer and GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(layer) then
            GuiService.SelectedObject=nil
        end
        state.close,state.modal,state.nav,state.popupLayer=nil,nil,nil,nil
        if last then last() end
        tip.Visible=false
    end
    local accent=opts.Accent or rgb(181,163,255)
    local w,h=opts.Width or 1280,opts.Height or 720
    local x,y
    local collapsed,stars=false,false
    local bar=caption(win,opts.Title or "NineUI",rect(1,-196,0,44),px(16,0))
    bar.TextSize=17
    bar.Active=true
    local body=block("Frame",win,rect(1,-24,1,-62),px(12,44))
    local tabs=scroll(body,rect(0.58,-6,0,36),px(0,0),true)
    stack(tabs,true,5)
    tabs.ClipsDescendants=true
    local toolbar=block("Frame",body,rect(1,0,0,42),rect(0,0,1,-42),base,6)
    toolbar.Name="BottomToolbar"
    toolbar.ZIndex=15
    local search=block("TextBox",toolbar,px(0,31),px(80,5),field,6)
    search.PlaceholderText="Search all tabs"
    search.ClearTextOnFocus=false
    search.Text=""
    search.TextColor3=ink
    search.TextSize=13
    search.Font=Enum.Font.Gotham
    search.Visible=false
    local searchOpen=false
    local searchTween
    local layout
    search.ClipsDescendants=true
    local function setSearchOpen(open)
        if searchTween then searchTween:Cancel(); searchTween=nil end
        searchOpen=open
        if not open then search.Text=""; search:ReleaseFocus() end
        search.Visible=true
        local width=math.min(230,math.floor(win.AbsoluteSize.X/scale*.36))
        local target=px(open and width or 0,31)
        if motion then
            local tween=Tween:Create(search,TweenInfo.new(.2/state.speed,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{Size=target})
            searchTween=tween
            tween.Completed:Once(function(playback)
                if searchTween~=tween then return end
                searchTween=nil
                if playback==Enum.PlaybackState.Completed and not searchOpen then search.Visible=false end
            end)
            tween:Play()
        else
            search.Size=target
            search.Visible=open
        end
        if open then search:CaptureFocus() end
    end
    local searchButton=caption(toolbar,"",px(34,31),px(40,5),field,function()
        setSearchOpen(not searchOpen)
    end)
    searchButton.ZIndex=20
    search.ZIndex=20
    local lens=block("Frame",searchButton,px(12,12),px(9,7),nil,6)
    local lensStroke=make("UIStroke",lens,{Color=ink,Thickness=1.5})
    local lensHandle=block("Frame",searchButton,px(7,2),px(19,19),ink,1)
    lensHandle.Rotation=45
    local content=scroll(body,rect(1,0,1,-92),px(0,46))
    content.AutomaticCanvasSize=Enum.AutomaticSize.None
    content.VerticalScrollBarPosition=Enum.VerticalScrollBarPosition.Right
    local cols,columnLayouts={},{}
    local wideColumn=block("Frame",content,rect(1,-6,0,0))
    local wideLayout=stack(wideColumn,false,10)
    local function updateContentHeight()
        local height=0
        for i,col in ipairs(cols) do
            if col.Visible and columnLayouts[i] then height=math.max(height,columnLayouts[i].AbsoluteContentSize.Y) end
        end
        local wideHeight=wideLayout.AbsoluteContentSize.Y
        local offset=wideHeight>0 and wideHeight+10 or 0
        wideColumn.Size=rect(1,-6,0,wideHeight)
        content.CanvasSize=px(0,offset+height+10)
        for _,col in ipairs(cols) do
            col.Size=UDim2.new(col.Size.X.Scale,col.Size.X.Offset,0,math.max(height,content.AbsoluteSize.Y-offset))
            col.Position=UDim2.new(col.Position.X.Scale,col.Position.X.Offset,0,offset)
        end
    end
    wideLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(updateContentHeight)
    for i=1,3 do
        cols[i]=block("Frame",content,px(0,0))
        columnLayouts[i]=stack(cols[i],false,10)
        columnLayouts[i]:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(updateContentHeight)
    end
    content:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateContentHeight)
    local empty=caption(body,"No matches",rect(1,0,0,36),px(8,50))
    empty.Visible=false
    local count=1
    local favorite
    local function fold(text)
        local result={}
        for _,n in utf8.codes(string.lower(text)) do
            if n>=1040 and n<=1071 then n=n+32 elseif n==1025 then n=1105 end
            result[#result+1]=utf8.char(n)
        end
        return table.concat(result)
    end
    local function translate()
        search.PlaceholderText=lang=="ru" and "Поиск   Ctrl+K" or "Search   Ctrl+K"
        for _,p in ipairs(pages) do
            p.Button.Text=tr(p.Name)
            p.Button.Size=px(math.max(76,(utf8.len(tr(p.Name)) or 10)*9+24),31)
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
    local function refresh()
        local q=fold(search.Text)
        local swapped=state.swap(q)
        local global=stars or q~="" or state.filter~=nil
        favorite.TextColor3=stars and accent or muted
        for _,p in ipairs(pages) do
            local selected=p==active and not global
            p.Button.BackgroundColor3=selected and accent or palette[2]
            p.Button.TextColor3=selected and foreground(accent) or foreground(palette[2])
        end
        local n,columnCount=0,0
        for _,s in ipairs(sections) do
            local found=false
            for _,c in ipairs(s.Items) do
                local show=(not state.focus or state.focus==s) and (not state.filter or state.filter(c)) and (not state.localOnly or s.Page==active) and (not c.Condition or c.Condition()) and (global or active==s.Page) and (not stars or c.Favorite)
                    and (string.find(c.Index,q,1,true)~=nil or string.find(c.LocalIndex,q,1,true)~=nil or string.find(c.Hint or "",q,1,true)~=nil or string.find(c.Index,swapped,1,true)~=nil or c.RU:find(swapped,1,true)~=nil or c.RU:find(q,1,true)~=nil)
                c.Row.Visible=show and (global or not s.Closed)
                c.Star.Visible=c.Favorite==true or c.Hover==true
                c.Star.TextColor3=c.Favorite and accent or muted
                found=found or show
            end
            s.Frame.Visible=found and not s.Moving
            if found then
                n=n+1
                local target
                if s.FullWidth then
                    target=wideColumn
                else
                    columnCount=columnCount+1
                    target=cols[s.Column and math.min(count,s.Column) or (columnCount-1)%count+1]
                end
                if s.Frame.Parent~=target then s.Frame.Parent=target end
                s.Header.Text=(s.Closed and not global and "    +  " or "    ")..
                    (global and tr(s.Page.Name).." / " or "")..tr(s.Name)
                s.Header.TextColor3=foreground(palette[2])
                s.Header.TextSize=state.titleSize or 16
                s.Header.Font=Enum.Font.GothamBold
            end
        end
        empty.Visible=n==0
        empty.Text=lang=="ru" and (stars and "Нет избранного" or "Нет совпадений") or (stars and "No favorites found" or "No matches")
    end
    local queued=false
    local function schedule()
        if queued then return end
        queued=true
        task.defer(function()
            queued=false
            if not dead then refresh() end
        end)
    end
    favorite=caption(toolbar,"★",px(34,31),px(0,5),field,function()
        api:BuildAll()
        stars=not stars
        refresh()
    end)
    favorite.ZIndex=20
    search:GetPropertyChangedSignal("Text"):Connect(function() if search.Text~="" then api:BuildAll() end schedule() end)
    layout=function()
        local v=root.AbsoluteSize / scale
        if v.X<1 or v.Y<1 then return end
        local a,b=math.min(w,math.max(1,v.X-12)),math.min(h,math.max(1,v.Y-12))
        local sw=math.min(230,math.floor(a*.36))
        tabs.Size=rect(1,0,0,31)
        if not searchTween then search.Size=px(searchOpen and sw or 0,31) end
        search.Position=px(80,5)
        if collapsed then b=44 end
        x=math.clamp(x or (v.X-a)/2,0,v.X-a)
        y=math.clamp(y or (v.Y-b)/2,0,math.max(0,v.Y-b))
        win.Position,win.Size=px(x,y),px(a,b)
        local k=math.clamp(math.floor((a-14)/342),1,capacity)
        for i,col in ipairs(cols) do
            col.Visible=i<=k
            col.Size=rect(1/k,-10+4/k,0,math.max(1,content.AbsoluteSize.Y))
            col.Position=rect((i-1)/k,10*(i-1)/k,0,0)
        end
        updateContentHeight()
        if count~=k then count=k schedule() end
    end
    root:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
    layout()
    task.defer(function() if not dead then layout() end end)
    local function listen(signal,fn)
        table.insert(connections,signal:Connect(fn))
    end
    local function handle(obj,start)
        obj.Active=true
        obj.InputBegan:Connect(function(e)
            if pointer or (e.UserInputType~=Enum.UserInputType.MouseButton1 and
                e.UserInputType~=Enum.UserInputType.Touch) then return end
            pointer=e
            drag=start(e.Position)
            drag(e.Position)
        end)
    end
    handle(bar,function(p)
        local left,top=x or 0,y or 0
        return function(t)
            x,y=left+(t.X-p.X)/scale,top+(t.Y-p.Y)/scale
            if opts.Snap~=false then
                local edge=(root.AbsoluteSize-win.AbsoluteSize)/scale
                if x<9 then x=0 elseif x>edge.X-9 then x=edge.X end
                if y<9 then y=0 elseif y>edge.Y-9 then y=edge.Y end
            end
            layout()
        end
    end)
    local grip=block("Frame",win,px(28,28),rect(1,-28,1,-28))
    grip.ZIndex=6
    local edgeX=block("Frame",grip,px(18,3),px(6,25),accent,2)
    local edgeY=block("Frame",grip,px(3,18),px(25,6),accent,2)
    local corner=block("Frame",grip,px(6,6),px(22,22),accent,2)
    local function edgeHover(on)
        for _,obj in ipairs({edgeX,edgeY,corner}) do
            animate(obj,.13,{BackgroundColor3=on and ink or accent})
        end
    end
    grip.MouseEnter:Connect(function() edgeHover(true) end)
    grip.MouseLeave:Connect(function() edgeHover(false) end)
    handle(grip,function(p)
        local size=win.AbsoluteSize / scale
        return function(t)
            w=math.max(320,size.X+(t.X-p.X)/scale)
            h=math.max(240,size.Y+(t.Y-p.Y)/scale)
            layout()
        end
    end)
    local lastTextInput=-math.huge
    local focusedTextBox
    listen(Input.TextBoxFocused,function(box) focusedTextBox=box end)
    listen(Input.TextBoxFocusReleased,function(box)
        if focusedTextBox==box then focusedTextBox=nil end
    end)
    local function textFocus()
        return Input:GetFocusedTextBox() or (focusedTextBox and focusedTextBox.Parent and focusedTextBox)
    end
    local function recentTextInput()
        return os.clock()-lastTextInput<.2
    end
    listen(Input.InputChanged,function(e,used)
        if e.UserInputType==Enum.UserInputType.Keyboard and (used or textFocus()) then
            lastTextInput=os.clock()
        end
        if drag and (e==pointer or (pointer.UserInputType==Enum.UserInputType.MouseButton1
            and e.UserInputType==Enum.UserInputType.MouseMovement)) then drag(e.Position) end
    end)
    local function release(commit)
        local drop=state.drop
        state.drop,pointer,drag=nil,nil,nil
        if drop then drop(commit==true and not dead) end
    end
    -- Keep model order unchanged throughout the gesture. Only a drop commits it.
    local function arrange(subject,isTab,start)
        if state.lock or (not isTab and (stars or search.Text~="" or state.filter)) then
            return function() end
        end
        local obj=isTab and subject.Button or subject.Frame
        local origin,size=obj.AbsolutePosition,obj.AbsoluteSize
        local ghost,slot,landing,sequence,idx
        local function update(pos)
            if not ghost then
                if math.abs(pos.X-start.X)+math.abs(pos.Y-start.Y)<6 then return end
                tip.Visible=false
                subject.Moving=true
                ghost=obj:Clone()
                ghost.AutomaticSize=Enum.AutomaticSize.None
                ghost.Size=px(size.X/scale,size.Y/scale)
                ghost.ZIndex=42
                ghost.BackgroundTransparency=.08
                make("UIScale",ghost,{Scale=scale})
                ghost.Parent=root
                local rim=ghost:FindFirstChildOfClass("UIStroke") or make("UIStroke",ghost,{})
                rim.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
                rim.Color=accent
                rim.Thickness=2
                rim.Transparency=0
                slot=createBlock("Frame",obj.Parent,px(size.X/scale,size.Y/scale),nil,accent,5)
                slot.BackgroundTransparency=.87
                slot.LayoutOrder=obj.LayoutOrder
                make("UIStroke",slot,{Color=accent,Thickness=1})
                obj.Visible=false
            end
            ghost.Position=px(origin.X-root.AbsolutePosition.X+pos.X-start.X,origin.Y-root.AbsolutePosition.Y+pos.Y-start.Y-3)
            landing=nil
            for i=1,(isTab and 1 or count) do
                local target=isTab and tabs or cols[i]
                local a,b=target.AbsolutePosition,target.AbsoluteSize
                if pos.X>=a.X-4 and pos.X<=a.X+b.X+4 and pos.Y>=a.Y-8 and pos.Y<=a.Y+b.Y+8 then
                    landing=i
                    sequence={}
                    for _,v in ipairs(isTab and pages or sections) do
                        local node=isTab and v.Button or v.Frame
                        if v~=subject and node.Visible and node.Parent==target then table.insert(sequence,v) end
                    end
                    local function order(v) return (isTab and v.Button or v.Frame).LayoutOrder end
                    table.sort(sequence,function(l,r) return order(l)<order(r) end)
                    idx=#sequence+1
                    for j,v in ipairs(sequence) do
                        local node=isTab and v.Button or v.Frame
                        local p,d=node.AbsolutePosition,node.AbsoluteSize
                        if (isTab and pos.X<p.X+d.X/2) or (not isTab and pos.Y<p.Y+d.Y/2) then idx=j break end
                    end
                    local rank=sequence[idx] and order(sequence[idx])-1 or (#sequence>0 and order(sequence[#sequence])+1 or 1)
                    if slot.Parent~=target or rank~=slot.LayoutOrder then
                        slot.Parent=target
                        slot.LayoutOrder=rank
                        slot.BackgroundTransparency=.65
                        animate(slot,.16,{BackgroundTransparency=.87})
                    end
                    break
                end
            end
            slot.Visible=landing~=nil
        end
        state.drop=function(commit)
            if not ghost then return end
            slot:Destroy()
            subject.Moving=nil
            subject.IgnoreUntil=os.clock()+.18
            obj.Visible=true
            if commit and landing then
                table.insert(sequence,idx,subject)
                for j,v in ipairs(sequence) do
                    (isTab and v.Button or v.Frame).LayoutOrder=2*j
                    if not isTab then v.Column=landing end
                end
                refresh()
                if motion then
                    obj.Visible=true
                    task.defer(function()
                        if dead or not ghost.Parent then return end
                        local p=obj.AbsolutePosition
                        animate(ghost,.14,{Position=px(p.X-root.AbsolutePosition.X,p.Y-root.AbsolutePosition.Y),BackgroundTransparency=.48})
                        task.delay(.16/state.speed,function() ghost:Destroy() end)
                    end)
                    return
                end
            end
            ghost:Destroy()
        end
        return update
    end

    local function releaseHeldKeybinds(key)
        for _,control in ipairs(shortcuts) do
            if control.Pressed and (not key or control.Pressed==key) then
                local released=control.Pressed
                control.Pressed=nil
                if control.Action then task.spawn(safe,control.Action,false,released) end
            end
        end
    end
    listen(Input.InputEnded,function(e)
        if e==pointer or (pointer and e.UserInputType==Enum.UserInputType.MouseButton1 and pointer.UserInputType==e.UserInputType) then release(true) end
        releaseHeldKeybinds(e.KeyCode)
    end)
    listen(Input.WindowFocusReleased,function()
        release()
        releaseHeldKeybinds()
    end)
    function api:SetVisible(value)
        release()
        if capture then capture.Paint() capture=nil end
        closeFloat()
        win.Visible=value
        if not value and GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(win) then
            GuiService.SelectedObject=nil
        end
        tip.Visible=false
    end
    local function selectNextControl(backward,container)
        container=container or win
        local choices={}
        for _,object in ipairs(container:GetDescendants()) do
            if (object:IsA("GuiButton") or object:IsA("TextBox")) and object.Selectable then
                local visible=true
                local node=object
                while node and node~=container do
                    if node:IsA("GuiObject") and not node.Visible then visible=false; break end
                    node=node.Parent
                end
                if visible and node==container then table.insert(choices,object) end
            end
        end
        if #choices==0 then return end
        local current=table.find(choices,GuiService.SelectedObject)
        local index
        if current then
            index=((current-1+(backward and -1 or 1)) % #choices)+1
        else
            index=backward and #choices or 1
        end
        local selected=choices[index]
        GuiService.SelectedObject=selected
        if selected:IsDescendantOf(content) then
            local top=selected.AbsolutePosition.Y-content.AbsolutePosition.Y
            local bottom=top+selected.AbsoluteSize.Y
            local delta=top<0 and top or (bottom>content.AbsoluteSize.Y and bottom-content.AbsoluteSize.Y or 0)
            if delta~=0 then
                content.CanvasPosition=Vector2.new(content.CanvasPosition.X,math.max(0,content.CanvasPosition.Y+delta))
            end
        end
    end
    listen(Input.InputBegan,function(e,used)
        if dead or gui.Parent==nil then return end
        if state.loading or e.UserInputType~=Enum.UserInputType.Keyboard then return end
        if state.drop then
            if e.KeyCode==Enum.KeyCode.Escape then release(false) end
            return
        end
        if state.close then
            if e.KeyCode==Enum.KeyCode.Escape then
                closeFloat()
            elseif not used and e.KeyCode==Enum.KeyCode.Tab and state.popupLayer then
                local focused=Input:GetFocusedTextBox()
                if focused and focused:IsDescendantOf(state.popupLayer) then focused:ReleaseFocus() end
                local backward=Input:IsKeyDown(Enum.KeyCode.LeftShift) or Input:IsKeyDown(Enum.KeyCode.RightShift)
                selectNextControl(backward,state.popupLayer)
            elseif state.nav then
                state.nav(e.KeyCode)
            end
            return
        end
        local focused=textFocus()
        if not used and e.KeyCode==Enum.KeyCode.Tab and win.Visible and not collapsed and not state.close then
            if focused then focused:ReleaseFocus() end
            local backward=Input:IsKeyDown(Enum.KeyCode.LeftShift) or Input:IsKeyDown(Enum.KeyCode.RightShift)
            selectNextControl(backward)
            return
        end
        if focused then
            if focused==search and e.KeyCode==Enum.KeyCode.Escape then search.Text="" search:ReleaseFocus() end
            return
        end
        local key=e.KeyCode
        if used or recentTextInput() then return end
        if capture then
            local c=capture
            capture=nil
            if key==menuKey then
                api:Notify((lang=="ru" and "Клавиша меню: " or "Menu key: ")..menuKey.Name,2,"Warning")
            elseif key==Enum.KeyCode.Backspace then
                c:Set("None")
            elseif key~=Enum.KeyCode.Escape and key~=Enum.KeyCode.Unknown then
                for _,other in ipairs(shortcuts) do
                    if other~=c and other:Get()==key.Name then
                        api:Notify(lang=="ru" and "Клавиша уже занята" or "Key in use",2,"Warning")
                        c.Paint()
                        return
                    end
                end
                c:Set(key.Name)
            end
            c.Paint()
            return
        end
        if Input:IsKeyDown(Enum.KeyCode.LeftControl) or Input:IsKeyDown(Enum.KeyCode.RightControl) then
            if key==Enum.KeyCode.K or key==Enum.KeyCode.F then api:Palette(key==Enum.KeyCode.F)
            elseif win.Visible and (key==Enum.KeyCode.PageUp or key==Enum.KeyCode.PageDown) and #pages>0 then
                local current=table.find(pages,active) or 1
                local direction=key==Enum.KeyCode.PageUp and -1 or 1
                pages[((current-1+direction)%#pages)+1]:Select()
            elseif win.Visible and key==Enum.KeyCode.Z then api:Undo()
            elseif win.Visible and key==Enum.KeyCode.Y then api:Redo()
            elseif win.Visible and key==Enum.KeyCode.S then api:SaveProfile(state.profile or "01") end
            return
        end
        if key==Enum.KeyCode.Escape and win.Visible then
            search.Text=""
            state.filter,state.focus,state.localOnly=nil,nil,nil
            stars=false
            refresh()
            return
        end
        if key==Enum.KeyCode.F1 and win.Visible then
            for _,p in ipairs(pages) do if p.Name=="Help" then p:Select() return end end
        end
        if key==menuKey then
            api:SetVisible(not win.Visible)
            return
        end
        for _,c in ipairs(shortcuts) do
            if c.Action and key.Name==c:Get() then
                if c.Hold then
                    if not c.Pressed then
                        c.Pressed=key
                        task.spawn(safe,c.Action,true,key)
                    end
                else
                    task.spawn(safe,c.Action,key)
                end
            end
        end
    end)
    caption(win,"−",px(34,28),rect(1,-82,0,8),panel,function()
        collapsed=not collapsed
        body.Visible,grip.Visible=not collapsed,not collapsed
        layout()
    end)
    caption(win,"×",px(34,28),rect(1,-42,0,8),panel,function() api:RequestUnload() end)
    local integrations,integrationOrder={},{}
    local function detachIntegration(entry)
        entry.active=false
        integrations[entry.id]=nil
        local index=table.find(integrationOrder,entry)
        if index then table.remove(integrationOrder,index) end
        for _,connection in ipairs(entry.connections) do safe(connection.Disconnect,connection) end
        local current=coroutine.running()
        for thread in pairs(entry.tasks) do
            -- A task may unload its own window. Let that call finish.
            if thread~=current and coroutine.status(thread)~="dead" then safe(task.cancel,thread) end
        end
        table.clear(entry.connections)
        table.clear(entry.tasks)
    end
    local function runIntegrationCleanups(entry)
        for i=#entry.cleanups,1,-1 do safe(entry.cleanups[i]) end
        table.clear(entry.cleanups)
    end
    function api:Mount(integrationId,init)
        assert(not dead,"Window unavailable")
        assert(type(integrationId)=="string" and integrationId~="","Expected an integration ID")
        assert(type(init)=="function","Expected an integration initializer")
        assert(not integrations[integrationId],"Integration already mounted: "..integrationId)
        local entry={id=integrationId,active=true,connections={},tasks={},cleanups={}}
        local scope={}
        function scope:IsMounted()
            return entry.active and not dead and gui.Parent~=nil
        end
        local function newTask(fn)
            assert(scope:IsMounted(),"Integration is unmounted: "..integrationId)
            assert(type(fn)=="function","Expected a task callback")
            local thread=coroutine.create(function(...)
                if scope:IsMounted() then safe(fn,...) end
                entry.tasks[coroutine.running()]=nil
            end)
            entry.tasks[thread]=true
            return thread
        end
        function scope:Spawn(fn,...)
            return task.spawn(newTask(fn),...)
        end
        function scope:Delay(seconds,fn,...)
            assert(type(seconds)=="number","Expected a delay in seconds")
            return task.delay(seconds,newTask(fn),...)
        end
        function scope:Connect(signal,fn)
            assert(scope:IsMounted(),"Integration is unmounted: "..integrationId)
            assert(type(fn)=="function","Expected a signal callback")
            local connection=signal:Connect(function(...)
                if scope:IsMounted() then scope:Spawn(fn,...) end
            end)
            table.insert(entry.connections,connection)
            return connection
        end
        function scope:OnCleanup(fn)
            assert(scope:IsMounted(),"Integration is unmounted: "..integrationId)
            assert(type(fn)=="function","Expected a cleanup callback")
            table.insert(entry.cleanups,fn)
        end
        integrations[integrationId]=entry
        table.insert(integrationOrder,entry)
        local ok,reason=pcall(init,scope,self)
        if not ok then
            if entry.active then
                detachIntegration(entry)
                runIntegrationCleanups(entry)
            end
            error(reason,0)
        end
        if not scope:IsMounted() then return nil,"Integration was unmounted during initialization" end
        return scope
    end
    function api:Unmount(integrationId)
        local entry=integrations[integrationId]
        if not entry then return false end
        detachIntegration(entry)
        runIntegrationCleanups(entry)
        return true
    end
    local function cleanup(guiDestroying)
        if dead then return end
        dead=true
        releaseHeldKeybinds()
        for _,releaseShortcut in ipairs(heldShortcuts) do safe(releaseShortcut) end
        table.clear(heldShortcuts)
        safe(closeFloat)
        if id and instances[id]==api then instances[id]=nil end
        for _,c in ipairs(controls) do if c.Tween then safe(c.Tween.Cancel,c.Tween) end end
        for tween in pairs(table.clone(activeAnimations)) do safe(tween.Cancel,tween) end
        table.clear(activeAnimations)
        safe(release)
        for _,conn in ipairs(connections) do safe(conn.Disconnect,conn) end
        if not guiDestroying then gui:Destroy() end
        local mounted=table.clone(integrationOrder)
        for i=#mounted,1,-1 do detachIntegration(mounted[i]) end
        for i=#mounted,1,-1 do runIntegrationCleanups(mounted[i]) end
        for i=#state.hooks,1,-1 do safe(state.hooks[i]) end
        table.clear(state.hooks)
    end
    gui.Destroying:Once(function() cleanup(true) end)
    function api:Destroy()
        if dead then return end
        cleanup()
    end
    function api:OnUnload(fn)
        assert(not dead,"Window unavailable")
        assert(type(fn)=="function","Expected an unload callback")
        table.insert(state.hooks,fn)
    end
    function api:IsDestroyed() return dead==true end
    local function popup(anchor,width,height,onClose)
        closeFloat()
        local layer=createBlock("TextButton",root,UDim2.fromScale(1,1),nil,base)
        state.popupLayer=layer
        layer.Text=""
        layer.AutoButtonColor=false
        layer.BackgroundTransparency=anchor and 1 or .35
        layer.ZIndex=50
        local bounds=root.AbsoluteSize
        width=math.min(width,bounds.X-12)
        height=math.min(height,bounds.Y-12)
        local left,top=(bounds.X-width)/2,(bounds.Y-height)/2
        if anchor then
            local pos,size=anchor.AbsolutePosition,anchor.AbsoluteSize
            left=pos.X-root.AbsolutePosition.X+size.X-width
            top=pos.Y-root.AbsolutePosition.Y+size.Y+4
            if top+height>bounds.Y then top=top-size.Y-height-8 end
        end
        local box=createBlock("Frame",layer,px(width,height),px(math.clamp(left,0,math.max(0,bounds.X-width)),math.clamp(top,0,math.max(0,bounds.Y-height))),palette[2],9)
        box.Active=true
        if motion then
            local dest=box.Position
            box.Position=px(dest.X.Offset,dest.Y.Offset+5)
            animate(box,.14,{Position=dest})
        end
        make("UIStroke",box,{Color=accent,Thickness=1,Transparency=.45})
        layer.Activated:Connect(closeFloat)
        state.close=function()
            if onClose then onClose() end
            layer:Destroy()
        end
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
        header.TextColor3=foreground(palette[2])
        info.TextColor3=header.TextColor3
        createCaption(box,lang=="ru" and "Отмена" or "Cancel",rect(.5,-24,0,34),px(16,151),field,closeFloat)
        createCaption(box,yes or "OK",rect(.5,-24,0,34),rect(.5,8,0,151),rgb(170,53,71),function()
            closeFloat()
            fn()
        end)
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
        edgeHover(false)
        if stars then favorite.TextColor3=accent end
        if active and not stars and search.Text=="" then
            active.Button.BackgroundColor3=accent
            active.Button.TextColor3=foreground(accent)
        end
        for _,s in ipairs(sections) do s.Header.TextColor3=foreground(palette[2]) s.Rail.BackgroundColor3=accent end
        for _,c in ipairs(controls) do
            if c.Favorite then c.Star.TextColor3=accent end
            if c.Tinted then c.Paint() end
        end
    end
    function api:SetTheme(name)
        local t=assert(themes[name],"Unknown theme")
        theme=name
        for i=1,3 do palette[i]=Color3.fromHex(t[i]) end
        for obj,i in pairs(surfaces) do obj.BackgroundColor3=palette[i] end
        for obj in pairs(fonts) do obj.TextColor3=foreground(palette[surfaces[obj] or 2]) end
        for obj,i in pairs(surfaces) do if obj:IsA("TextBox") then obj.TextColor3=foreground(palette[i]) end end
        for _,c in ipairs(controls) do if c.Alpha then c.Paint() end end
        search.TextColor3=foreground(palette[3])
        lensStroke.Color=foreground(palette[3])
        lensHandle.BackgroundColor3=foreground(palette[3])
        api:SetAccent(Color3.fromHex(t[4]))
        refresh()
    end
    function api:SetCompact(enabled)
        state.geometry.gap=nil
        compact=enabled
        for _,s in ipairs(sections) do s.Stack.Padding=UDim.new(0,compact and 3 or 9) end
    end
    function api:SetColumns(n)
        capacity=math.clamp(math.floor(n),1,3)
        layout()
    end
    function api:SetAnimations(enabled)
        motion=enabled
        if not motion then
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
        SoundEnabled=false,SoundId="rbxasset://sounds/electronicpingshort.wav",SoundVolume=0.4}
    local notificationSound=make("Sound",gui,{Name="NineUINotification"})
    function api:SetNotifications(config)
        for k,v in pairs(config) do notices[k]=v end
        local right=notices.Side~="Left"
        local bottom=notices.Vertical~="Top"
        notices.Limit=math.clamp(math.floor(notices.Limit),1,6)
        local height=notices.Limit*55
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
        local node=createBlock("Frame",holder,rect(1,0,0,48),px(notices.Side=="Left" and -65 or 65,0),panel,6)
        make("UIStroke",node,{Color=colors[n.kind] or accent,Transparency=.35})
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
        createCaption(node,n.text,rect(1,-42,1,-4),px(6,0),nil,function()
            if done or dead then return end
            finish()
            if n.action then safe(n.action) end
        end)
        createCaption(node,"x",px(30,34),rect(1,-34,0,4),nil,finish)
        local line=createBlock("Frame",node,rect(1,0,0,2),rect(0,0,1,-2),colors[n.kind] or accent)
        node.MouseEnter:Connect(function() paused=true end)
        node.MouseLeave:Connect(function() paused=false end)
        local remaining=n.duration
        local function tickNotice()
            if done or dead or gui.Parent==nil then return end
            if not paused then remaining=remaining-.1 end
            if remaining<=0 then finish() return end
            if motion then line.Size=rect(remaining/n.duration,0,0,2) end
            task.delay(.1,tickNotice)
        end
        task.delay(.1,tickNotice)
    end
    function api:Notify(message,seconds,kind,action)
        if dead or gui.Parent==nil or state.muted then return end
        local last=state.logs[#state.logs]
        if last and last.text==tostring(message) and os.clock()-last.at<.5 then return end
        local n={text=tostring(message),duration=seconds or notices.Duration,kind=kind or "Info",at=os.clock(),action=action}
        bounded(state.logs,n)
        bounded(queue,n)
        pump()
    end
    function api:NotificationPosition(position,anchor)
        feed.Position=position
        feed.AnchorPoint=anchor or Vector2.zero
    end
    function api:Mute(v) state.muted=v end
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
        title.TextColor3=foreground(palette[2])
        local details=scroll(box,rect(1,-36,1,-108),px(18,52))
        local label=createCaption(details,text,rect(1,-10,0,0),px(0,0))
        label.AutomaticSize=Enum.AutomaticSize.Y
        label.TextWrapped=true
        label.TextTruncate=Enum.TextTruncate.None
        label.TextYAlignment=Enum.TextYAlignment.Top
        label.TextColor3=foreground(palette[2])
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
        for i,s in ipairs(sections) do s.Column=nil s.Closed=false s.Frame.LayoutOrder=2*i end
        for i,p in ipairs(pages) do p.Button.LayoutOrder=2*i end
        layout()
        refresh()
    end
    function api:Filter(predicate)
        api:BuildAll()
        state.filter=predicate
        refresh()
    end
    function api:LockLayout(v) state.lock=v end
    function api:SetStyle(name)
        local spec=assert(({Modern={8,13,5},Classic={1,13,4},Minimal={4,13,3},Compact={4,12,1},Soft={12,14,9}})[name])
        state.style=name
        state.geometry.radius=nil
        state.geometry.text=nil
        state.geometry.gap=nil
        state.titleSize=nil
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

    -- Explicit startup barrier. A project can append yielding initializers.
    function api:Start(jobs)
        assert(not dead and not state.loading,"Window unavailable")
        state.loading=true
        win.Visible=false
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
        title.TextSize=17
        title.TextXAlignment=Enum.TextXAlignment.Center
        title.TextColor3=foreground(palette[2])
        local label=createCaption(card,"",rect(1,-40,0,22),px(20,101))
        label.TextColor3=title.TextColor3
        local track=createBlock("Frame",card,rect(1,-40,0,5),px(20,134),palette[3],3)
        local fill=createBlock("Frame",track,px(0,5),nil,accent,3)
        local stages={}
        for _,page in ipairs(pages) do
            table.insert(stages,{page.Name,function() page:Build() end})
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
            local final=win.Position
            win.Position=px(x,y+10)
            animate(win,.21,{Position=final})
        end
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
        setSearchOpen(true)
        state.localOnly,state.filter,state.focus=localOnly,nil,nil
        api:SetVisible(true)
        collapsed=false
        body.Visible=true
        grip.Visible=true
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
        for obj in pairs(fonts) do obj.Font=face end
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
    function api:Surface(index,color)
        palette[index]=color
        for obj,i in pairs(surfaces) do
            if i==index then
                obj.BackgroundColor3=color
                if obj:IsA("TextBox") or obj:IsA("TextButton") then obj.TextColor3=foreground(color) end
            end
        end
        if index==2 then
            for obj in pairs(fonts) do if not surfaces[obj] then obj.TextColor3=foreground(color) end end
        elseif index==3 then
            search.TextColor3=foreground(color)
            lensStroke.Color=foreground(color)
            lensHandle.BackgroundColor3=foreground(color)
        end
        api:SetAccent(accent)
        refresh()
    end
    function api:ThemeSnapshot()
        return {palette[1],palette[2],palette[3],accent}
    end
    function api:ApplyPalette(colors)
        for i=1,3 do api:Surface(i,colors[i]) end
        api:SetAccent(colors[4])
    end
    function api:PreviewTheme(name)
        local old,colors=theme,api:ThemeSnapshot()
        api:SetTheme(name)
        return function() api:SetTheme(old) api:ApplyPalette(colors) end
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
        title.TextColor3=foreground(palette[2])
        local info=createCaption(box,lang=="ru" and "Сохранить эту тему?" or "Keep this theme?",rect(1,-36,0,80),px(18,45))
        info.TextWrapped=true
        info.TextColor3=foreground(palette[2])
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
        if spec.gap then for _,s in ipairs(sections) do s.Stack.Padding=UDim.new(0,spec.gap) end end
        if spec.radius then
            for obj in pairs(surfaces) do
                local corner=obj:FindFirstChildOfClass("UICorner")
                if corner then corner.CornerRadius=UDim.new(0,corner:GetAttribute("NineUISectionShape") or spec.radius) end
            end
        end
        if spec.text then for obj in pairs(fonts) do obj.TextSize=spec.text end end
        if spec.text then state.titleSize=math.max(16,spec.text+3) end
        for _,s in ipairs(sections) do s.Header.TextSize=state.titleSize or 16 end
        if spec.stripe then stripe.Size=rect(1,-30,0,spec.stripe) end
        if spec.opacity then win.BackgroundTransparency=1-spec.opacity end
        if spec.border then win:FindFirstChildOfClass("UIStroke").Thickness=spec.border end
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
        profiles[name]=api:Export()
        if opts.Store then safe(opts.Store,name,profiles[name]) end
        api:Notify((lang=="ru" and "Сохранено · " or "Saved · ")..name)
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
    function api:Export()
        api:BuildAll()
        local data={borderWidth=border.Thickness,borderColor=border.Color:ToHex(),notifications=notices,tabOrder={},speed=state.speed,opacity={},style=state.style,position={x,y},layout={},colors={palette[1]:ToHex(),palette[2]:ToHex(),palette[3]:ToHex()},language=lang,scale=scale,schema=1,theme=theme,accent=accent:ToHex(),compact=compact,
            motion=motion,columns=capacity,width=w,height=h,values={},favorites={},font=face.Name,
            geometry=table.clone(state.geometry),gradient=state.gradient,performance=state.performance,
            locked=state.lock==true,muted=state.muted==true,menuKey=menuKey.Name,
            watermark={enabled=mark.Visible,text=mark.Text,
                color=mark.TextColor3:ToHex(),opacity=1-mark.BackgroundTransparency,
                fontSize=mark.TextSize,width=mark.Size.X.Offset,
                position={mark.Position.X.Scale,mark.Position.X.Offset,mark.Position.Y.Scale,mark.Position.Y.Offset},
                anchor={mark.AnchorPoint.X,mark.AnchorPoint.Y}}}
        for _,c in ipairs(controls) do
            if c.Alpha and not c.Skip then data.opacity[c.ID]=c.Alpha end
            if c.Favorite then data.favorites[c.ID]=true end
            if c.Get and not c.Skip then
                assert(data.values[c.ID]==nil,"Duplicate id "..c.ID)
                local v=c:Get()
                data.values[c.ID]=typeof(v)=="Color3" and v:ToHex() or v
            end
        end
        for _,p in ipairs(pages) do data.tabOrder[p.Name]=p.Button.LayoutOrder end
        for _,s in ipairs(sections) do data.layout[s.Page.Name.."/"..s.Name]={s.Column or 0,s.Closed or false,s.Frame.LayoutOrder} end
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
        local styles={Modern=true,Classic=true,Minimal=true,Compact=true,Soft=true}
        assert(d.style==nil or styles[d.style],"Invalid style")
        assert(d.font==nil or (type(d.font)=="string" and Enum.Font[d.font]),"Invalid font")
        local performances={Quality=true,Balanced=true,Potato=true}
        assert(d.performance==nil or performances[d.performance],"Invalid performance")
        assert(d.locked==nil or type(d.locked)=="boolean","Invalid layout lock")
        assert(d.muted==nil or type(d.muted)=="boolean","Invalid mute setting")
        local tint=hex(d.accent,"accent")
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
        api:SetTheme(d.theme)
        if d.font then api:SetFont(d.font) end
        for _,c in ipairs(controls) do
            if c.Alpha and not c.Skip and d.opacity and d.opacity[c.ID]~=nil then c:SetAlpha(d.opacity[c.ID],silent) end
            c.Favorite=d.favorites[c.ID]==true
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
            local sectionLayout=d.layout and d.layout[section.Page.Name.."/"..section.Name]
            if sectionLayout then
                section.Column=sectionLayout[1]>0 and sectionLayout[1] or nil
                section.Closed=sectionLayout[2]
                section.Frame.LayoutOrder=sectionLayout[3] or section.Frame.LayoutOrder
            end
        end
        api:SetSize(d.width,d.height)
        api:SetColumns(d.columns)
        api:SetCompact(d.compact)
        if d.geometry then api:SetGeometry(d.geometry) end
        api:SetTheme(d.theme)
        if decodedColors then for i=1,3 do api:Surface(i,decodedColors[i]) end end
        api:SetAccent(tint)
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
        if d.muted~=nil then api:Mute(d.muted) end
        if newKey then api:SetHotkey(newKey) end
        if state.settingsRefresh then state.settingsRefresh() end
    end

    function api:Tab(name,builder)
        local page={Name=name}
        function page:Build()
            if self.BuildError then error(self.BuildError) end
            if builder then
                local fn=builder
                builder=nil
                local success,reason=pcall(fn,self)
                if not success then
                    self.BuildError=reason
                    error(reason)
                end
                translate()
            end
        end
        function page:Select()
            state.filter,state.localOnly,state.focus=nil,nil,nil
            if page~=active and motion then
                body.Position=px(12,49)
                animate(body,.17,{Position=px(12,44)})
            end
            active=page
            page:Build()
            stars=false
            search.Text=""
            content.CanvasPosition=Vector2.zero
            refresh()
        end
        page.Button=caption(tabs,name,px(math.max(76,#name*8+22),31),nil,panel,function()
            if page.Moving or os.clock()<(page.IgnoreUntil or 0) then return end
            page:Select()
        end)
        page.Button.LayoutOrder=2*(#pages+1)
        handle(page.Button,function(p) return arrange(page,true,p) end)
        table.insert(pages,page)
        active=active or page
        function page:Section(title,options)
            options=options or {}
            local radii={Square=0,Soft=9,Round=18}
            local radius=assert(radii[options.Shape or "Soft"],"Unknown section shape")
            assert(options.Width==nil or options.Width=="Column" or options.Width=="Full","Unknown section width")
            local s={Page=page,Name=title,Items={},FullWidth=options.Width=="Full"}
            table.insert(sections,s)
            local f=block("Frame",s.FullWidth and wideColumn or cols[1],rect(1,-6,0,0),nil,panel,radius)
            s.Frame=f
            local shapeCorner=f:FindFirstChildOfClass("UICorner")
            if shapeCorner and options.Shape then shapeCorner:SetAttribute("NineUISectionShape",radius) end
            f.LayoutOrder=2*#sections
            s.Outline=make("UIStroke",f,{Color=rgb(90,95,115),Thickness=1,Transparency=.28})
            f.MouseEnter:Connect(function() animate(s.Outline,.15,{Transparency=0}) end)
            f.MouseLeave:Connect(function() animate(s.Outline,.16,{Transparency=.28}) end)
            f.AutomaticSize=Enum.AutomaticSize.Y
            s.Stack=stack(f,false,compact and 3 or 9)
            make("UIPadding",f,{PaddingLeft=UDim.new(0,9),PaddingRight=UDim.new(0,9),
                PaddingBottom=UDim.new(0,9),PaddingTop=UDim.new(0,5)})
            s.Header=caption(f,title,rect(1,0,0,30),nil,nil,function()
                if not stars and search.Text=="" then s.Closed=not s.Closed refresh() end
            end)
            s.Header.TextXAlignment=Enum.TextXAlignment.Left
            s.Header.Size=rect(1,-34,0,38)
            s.Rail=block("Frame",s.Header,px(3,18),px(0,9),accent,2)
            block("Frame",s.Header,rect(1,33,0,1),rect(0,0,1,-1),rgb(96,102,121)).BackgroundTransparency=.45
            local gripButton=caption(s.Header,"",px(30,28),rect(1,3,0,0),field)
            gripButton.TextXAlignment=Enum.TextXAlignment.Center
            for i=0,5 do block("Frame",gripButton,px(3,3),px(10+i%2*7,6+math.floor(i/2)*6),muted,2) end
            if s.FullWidth then
                gripButton.Visible=false
            else
                handle(gripButton,function(p) return arrange(s,false,p) end)
            end
            local function item(label,height)
                local c={ID=name.."/"..title.."/"..label,Index=string.lower(name.." "..title.." "..label)}
                c.Row=block("Frame",f,rect(1,0,0,height or 32))
                c.Star=caption(c.Row,"★",px(22,30),nil,nil,function()
                    c.Favorite=not c.Favorite
                    refresh()
                end)
                c.Label=caption(c.Row,label,rect(.56,-24,0,30),px(24,0))
                c.Star.Visible=false
                c.Row.MouseEnter:Connect(function() c.Hover=true c.Star.Visible=true end)
                c.Row.MouseLeave:Connect(function()
                    c.Hover=false
                    c.Star.Visible=c.Favorite==true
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
                function c:Tooltip(message)
                    self.Hint=fold(message.." "..tr(message))
                    self.Row.MouseMoved:Connect(function(mx,my)
                        if state.close then return end
                        tip.Text=tr(message)
                        tip.Position=px(math.clamp(mx+10,0,math.max(0,root.AbsoluteSize.X-284)),math.max(0,my-70))
                        tip.Visible=true
                    end)
                    self.Row.MouseLeave:Connect(function() tip.Visible=false end)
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
                function c:Transient() c.Skip=true return c end
                function c:Reset() c:Set(c.Default) end
                c.Row.InputBegan:Connect(function(e)
                    if e.UserInputType==Enum.UserInputType.MouseButton2 then
                        api:ContextMenu(c.Row,{{lang=="ru" and "Сбросить" or "Reset",function() c:Reset() end},
                        {lang=="ru" and "Избранное" or "Favorite",function() c.Favorite=not c.Favorite refresh() end}})
                    end
                end)
                c.Paint=function() paint(value) end
                function c:Id(id)
                    assert(type(id)=="string" and id~="")
                    self.ID=id
                    return self
                end
                function c:Get() return value end
                function c:Set(nextValue,silent,keyOverride,skipKeyConflicts)
                    nextValue=normalize(nextValue,keyOverride,skipKeyConflicts)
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
                return c
            end
            function s:Toggle(label,initial,callback)
                local c=item(label)
                c.Tinted=true
                c.Run=function() c:Set(not c:Get()) end
                local switch=caption(c.Row,"",px(40,22),rect(1,-42,0,4),field,function() c:Set(not c:Get()) end)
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
                local hit=block("Frame",c.Row,rect(1,-28,0,19),px(24,28))
                local track=block("Frame",hit,rect(1,0,0,5),px(0,7),field,3)
                local fill=block("Frame",track,px(0,5),nil,accent,3)
                local knob=block("Frame",track,px(14,14),nil,accent,7)
                knob.AnchorPoint=Vector2.new(.5,.5)
                handle(hit,function()
                    return function(p)
                        local t=math.clamp((p.X-hit.AbsolutePosition.X)/math.max(1,hit.AbsoluteSize.X),0,1)
                        c:Set(lo+t*(hi-lo))
                    end
                end)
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
                        input.TextColor3=foreground(palette[3])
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
            function s:MultiDropdown(label,options,initial,callback)
                return choice(label,options,initial,callback,true)
            end

            function s:Input(label,initial,callback)
                local c=item(label)
                local box=block("TextBox",c.Row,rect(.44,0,0,28),rect(.56,0,0,1),field,5)
                box.ClearTextOnFocus=false
                box.TextColor3=foreground(palette[3])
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
                local editor=block("Frame",c.Row,rect(1,-24,0,292),px(12,10))
                editor.Visible=false
                local previous=initial
                local btn
                btn=caption(c.Row,"",rect(.44,0,0,28),rect(.56,0,0,1),nil,function()
                    previous=c:Get()
                    local box=popup(btn,326,318,function()
                        editor.Visible=false
                        editor.Parent=c.Row
                        local v=c:Get()
                        table.insert(history,1,v)
                        if #history>12 then table.remove(history) end
                    end)
                    editor.Parent=box
                    editor.Visible=true
                    c.ShowHistory()
                    c.Paint()
                end)
                btn.BackgroundTransparency=0
                make("UICorner",btn,{CornerRadius=UDim.new(0,6)})
                local white,black=rgb(255,255,255),rgb(0,0,0)
                local sv=block("Frame",editor,rect(1,0,0,106),nil,white)
                local gradient=make("UIGradient",sv,{})
                local shade=block("Frame",sv,UDim2.fromScale(1,1),nil,black)
                make("UIGradient",shade,{Rotation=90,Transparency=NumberSequence.new(1,0)})
                local hue=block("Frame",editor,rect(1,0,0,15),px(0,116),white)
                local keys={}
                for i=0,6 do keys[i+1]=ColorSequenceKeypoint.new(i/6,Color3.fromHSV(i/6,1,1)) end
                make("UIGradient",hue,{Color=ColorSequence.new(keys)})
                local function marker(parent,width,height)
                    local dot=block("Frame",parent,px(width,height),nil,white,6)
                    dot.AnchorPoint=Vector2.new(.5,.5)
                    make("UIStroke",dot,{Color=black,Thickness=1})
                    return dot
                end
                local cursor=marker(shade,9,9)
                local tick=marker(hue,5,19)
                local hex=block("TextBox",editor,rect(.39,0,0,29),px(0,142),field,5)
                hex.TextColor3=foreground(palette[3])
                hex.Font=Enum.Font.Code
                hex.TextSize=13
                hex.ClearTextOnFocus=false
                local values={}
                for i=1,3 do
                    local box=block("TextBox",editor,rect(.2,-4,0,29),rect(.4+.2*(i-1),4,0,142),field,5)
                    box.TextColor3=foreground(palette[3])
                    box.TextSize=13
                    box.Font=Enum.Font.Code
                    values[i]=box
                    box.FocusLost:Connect(function()
                        local n=tonumber(box.Text)
                        if n then
                            local v=c:Get()
                            local channels={v.R*255,v.G*255,v.B*255}
                            channels[i]=math.clamp(math.floor(n+.5),0,255)
                            c:Set(rgb(channels[1],channels[2],channels[3]))
                        end
                        c.Paint()
                    end)
                end
                hex.FocusLost:Connect(function()
                    if hex.Text:match("^#?%x%x%x%x%x%x$") then c:Set(Color3.fromHex((hex.Text:gsub("#","")))) end
                    c.Paint()
                end)
                local recent={}
                for i=1,12 do
                    recent[i]=caption(editor,"",rect(1/12,-2,0,21),rect((i-1)/12,0,0,179),nil,function()
                        if history[i] then c:Set(history[i]) end
                    end)
                    recent[i].BackgroundTransparency=0
                end
                function c.ShowHistory()
                    for i,b in ipairs(recent) do
                        b.Visible=history[i]~=nil
                        b.BackgroundColor3=history[i] or palette[3]
                    end
                end
                local H,S,V=initial:ToHSV()
                local hsv={}
                local before=caption(editor,"",rect(.23,0,0,26),px(0,242),nil,function() c:Set(previous) end)
                before.BackgroundTransparency=0
                local resetColor=caption(editor,"Reset",rect(.23,0,0,26),rect(.26,0,0,242),field,function() c:Reset() end)
                caption(editor,"+ / -",rect(.23,0,0,26),rect(.52,0,0,242),field,function()
                    c:Set(Color3.fromHSV((H+.5)%1,S,V))
                end)
                caption(editor,"OK",rect(.22,0,0,26),rect(.78,0,0,242),field,closeFloat)
                for i,key in ipairs({"H","S","V"}) do
                    local box=block("TextBox",editor,rect(1/3,-22,0,25),rect((i-1)/3,18,0,210),field,4)
                    caption(editor,key,px(16,25),rect((i-1)/3,0,0,210))
                    hsv[i]=box
                    box.TextSize=12
                    box.TextColor3=foreground(palette[3])
                    box.FocusLost:Connect(function()
                        local n=tonumber(box.Text)
                        if n then
                            local v={H,S,V}
                            v[i]=math.clamp(n/(i==1 and 360 or 100),0,1)
                            c:Set(Color3.fromHSV(table.unpack(v)))
                        end
                        c.Paint()
                    end)
                end
                local alpha=block("Frame",editor,rect(1,0,0,14),px(0,278),field,5)
                local opacity=block("Frame",alpha,UDim2.fromScale(1,1),nil,initial,5)
                c.Alpha=1
                function c:OnAlpha(fn) c.AlphaCallback=fn return c end
                function c:SetAlpha(v,silent)
                    self.Alpha=math.clamp(v,0,1)
                    opacity.Size=UDim2.fromScale(self.Alpha,1)
                    if self.AlphaCallback and not silent then
                        local ok,err=pcall(self.AlphaCallback,self.Alpha)
                        if not ok then
                            bounded(state.errors,tostring(err))
                            error(err,0)
                        end
                    end
                end
                handle(alpha,function() return function(p)
                    c:SetAlpha((p.X-alpha.AbsolutePosition.X)/math.max(1,alpha.AbsoluteSize.X))
                end end)
                local editing=false
                local function draw(v)
                    resetColor.Text=lang=="ru" and "Сброс" or "Reset"
                    if not editing then
                        local nh,ns,nv=v:ToHSV()
                        if ns>0 then H=nh end
                        if nv>0 then S=ns end
                        V=nv
                    end
                    before.BackgroundColor3=previous
                    opacity.BackgroundColor3=v
                    for i,n in ipairs({H*360,S*100,V*100}) do hsv[i].Text=tostring(math.floor(n+.5)) end
                    gradient.Color=ColorSequence.new(white,Color3.fromHSV(H,1,1))
                    cursor.Position=UDim2.fromScale(S,1-V)
                    tick.Position=UDim2.fromScale(H,.5)
                    btn.BackgroundColor3=v
                    btn.TextColor3=foreground(v)
                    btn.Text="#"..v:ToHex():upper()
                    hex.Text=btn.Text
                    for i,n in ipairs({v.R,v.G,v.B}) do values[i].Text=tostring(math.floor(n*255+.5)) end
                end
                local function plane(obj,isHue)
                    handle(obj,function()
                        return function(p)
                            local point,size=p-Vector3.new(obj.AbsolutePosition.X,obj.AbsolutePosition.Y,0),obj.AbsoluteSize
                            local u=math.clamp(point.X/math.max(1,size.X),0,1)
                            if isHue then H=u else S=u V=1-math.clamp(point.Y/math.max(1,size.Y),0,1) end
                            editing=true
                            local color=Color3.fromHSV(H,S,V)
                            if color==c:Get() then draw(color) else c:Set(color) end
                            editing=false
                        end
                    end)
                end
                plane(hue,true)
                plane(shade,false)
                return bind(c,initial,draw,callback,function(v) assert(typeof(v)=="Color3") return v end)
            end

            function s:Button(label,callback)
                local c=item(label)
                c.Label.Visible=false
                if callback then
                    c.Run=function(...) safe(callback,...) end
                end
                c.Caption=caption(c.Row,tr(label),rect(1,-24,0,30),px(24,0),field,c.Run)
                return c
            end
            function s:Label(label)
                local c=item(label)
                c.Label.Size=rect(1,-24,0,30)
                function c:Set(v) c.Caption=nil c.Label.Text=tostring(v) end
                return c
            end
            function s:Custom(label,height,build)
                local c=item(label,height)
                c.Caption=nil
                c.Label.Visible=false
                local holder=block("Frame",c.Row,rect(1,-24,1,0),px(24,0))
                local fn=build(holder,c)
                if fn then api:OnUnload(fn) end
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
            function s:Pin(on) self.Frame.LayoutOrder=on and -2 or 2*table.find(sections,self) end
            function s:Accordion(closed) self.Closed=closed refresh() end
            function s:ConfirmButton(label,description,fn)
                local c=self:Button(label,function() api:Confirm(tr(label),tr(description),fn) end)
                c.Run=nil
                return c
            end
            function s:Checkbox(label,initial,callback)
                local c=item(label)
                c.Run=function() c:Set(not c:Get()) end
                local box=caption(c.Row,"",px(26,26),rect(1,-28,0,2),field,c.Run)
                return bind(c,initial,function(v) box.Text=v and "X" or "" end,callback,function(v) return v==true end)
            end
            function s:NumberInput(label,lo,hi,step,initial,callback)
                local c=item(label)
                local v=block("TextBox",c.Row,rect(.44,-56,0,28),rect(.56,28,0,1),field,4)
                v.TextColor3=foreground(palette[3])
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
                local rail=block("Frame",c.Row,rect(1,-30,0,12),px(24,33),field,5)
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
                    buttons[i]=caption(c.Row,v[1],rect(.5,-16,0,28),rect((i-1)/2,i==1 and 24 or 14,0,1),field,function()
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
                local fill=block("Frame",c.Row,px(0,5),px(24,31),accent,3)
                function c:Set(v) fill.Size=rect(math.clamp(v,0,1),-24*math.clamp(v,0,1),0,5) end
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
                c.Row.Size=rect(1,0,0,height or 62)
                c.Label.Size=rect(1,-24,1,0)
                c.Label.TextWrapped=true
                c.Label.TextTruncate=Enum.TextTruncate.None
                return c
            end
            function s:TextArea(label,initial,callback)
                local c=item(label,118)
                local box=block("TextBox",c.Row,rect(1,-24,0,84),px(24,30),field,4)
                box.MultiLine=true
                box.ClearTextOnFocus=false
                box.TextWrapped=true
                box.ClipsDescendants=true
                box.TextSize=13
                box.TextColor3=foreground(palette[3])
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
                block("Frame",c.Row,rect(1,-24,0,1),px(24,30),field)
                return c
            end
            function s:Image(label,url,height)
                local c=item(label,32+height)
                local img=block("ImageLabel",c.Row,rect(1,-24,0,height),px(24,31))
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
                function c:Set(values)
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
                c:Set(data)
                return c
            end
            function s:List(label,data)
                local c=item(label,156)
                local list=scroll(c.Row,rect(1,-24,0,122),px(24,32))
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
                local header=block("Frame",c.Row,rect(1,-24,0,26),px(24,30))
                local list=scroll(c.Row,rect(1,-24,0,122),px(24,58))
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
                picker.Star.Size=px(0,0)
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
                binding.Star.Size=px(0,0)
                return toggle,binding
            end

            return s
        end
        if active==page then page:Build() end
        translate()
        schedule()
        return page
    end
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
        local preview=appearance:Dropdown("Preview theme",UI.Themes,theme):Transient()
        appearance:Button("Try theme",function() self:PreviewThemeWithConfirmation(preview:Get()) end)
        values.style=appearance:Dropdown("Style",{"Modern","Classic","Soft","Compact","Minimal"},state.style,function(v) self:SetStyle(v); sync() end):Transient()
        local fontNames={"GothamMedium","Gotham","Code","SourceSans","Arial"}
        if not table.find(fontNames,face.Name) then table.insert(fontNames,face.Name) end
        values.font=appearance:Dropdown("Font",fontNames,face.Name,function(v) self:SetFont(v) end):Transient()
        values.scale=appearance:Slider("Scale",70,140,5,math.floor(scale*100+.5),function(v) self:SetScale(v/100) end):Transient()
        values.columns=appearance:Slider("Columns",1,3,1,capacity,function(v) self:SetColumns(v) end):Transient()
        values.width=appearance:Slider("Window width",320,2000,10,w,function(v) self:SetSize(v,h) end):Transient()
        values.height=appearance:Slider("Window height",240,1400,10,h,function(v) self:SetSize(w,v) end):Transient()
        values.lock=appearance:Toggle("Lock layout",state.lock==true,function(v) self:LockLayout(v) end):Transient()
        values.compact=appearance:Toggle("Compact",compact,function(v) self:SetCompact(v) end):Transient()
        values.animations=appearance:Toggle("Animations",motion,function(v) self:SetAnimations(v) end):Transient()
        values.performance=appearance:Dropdown("Performance",{"Quality","Balanced","Potato"},state.performance,function(v) self:SetPerformance(v); sync() end):Transient()
        values.speed=appearance:Slider("Animation speed",50,200,5,math.floor(state.speed*100+.5),function(v) self:SetAnimationSpeed(v/100) end):Transient()
        values.textSize=appearance:Slider("Text size",11,24,1,state.geometry.text or styleTextSizes[state.style],function(v) self:SetGeometry({text=v}) end):Transient()
        values.radius=appearance:Slider("Corner radius",0,24,1,state.geometry.radius or styleRadii[state.style],function(v) self:SetGeometry({radius=v}) end):Transient()
        values.border=appearance:Slider("Border thickness",0,5,1,border.Thickness,function(v) self:SetGeometry({border=v}) end):Transient()
        values.gap=appearance:Slider("Spacing",0,20,1,state.geometry.gap or appearance.Stack.Padding.Offset,function(v) self:SetGeometry({gap=v}) end):Transient()
        values.opacity=appearance:Slider("Opacity",30,100,1,math.floor((1-win.BackgroundTransparency)*100+.5),function(v) self:SetGeometry({opacity=v/100}) end):Transient()
        values.accent=appearance:ColorPicker("Accent",accent,function(v) self:SetAccent(v) end):Transient()
        local names={"Canvas","Panels","Inputs"}
        for i,key in ipairs(names) do
            values[key]=appearance:ColorPicker(key,palette[i],function(v) self:Surface(i,v) end):Transient()
        end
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
        values.limit=notifications:Slider("Limit",1,6,1,notices.Limit,function(v) self:SetNotifications({Limit=v}) end):Transient()
        values.duration=notifications:Slider("Duration",1,15,1,notices.Duration,function(v) self:SetNotifications({Duration=v}) end):Transient()
        values.sound=notifications:Toggle("Notification sound",notices.SoundEnabled==true,function(v) self:SetNotifications({SoundEnabled=v}) end):Transient()
        values.soundId=notifications:Input("Sound ID",type(notices.SoundId)=="string" and notices.SoundId or "",function(v) self:SetNotifications({SoundId=v}) end):Transient()
        values.volume=notifications:Slider("Volume",0,100,5,math.floor((tonumber(notices.SoundVolume) or .4)*100+.5),function(v) self:SetNotifications({SoundVolume=v/100}) end):Transient()
        values.mute=notifications:Toggle("Mute",state.muted==true,function(v) self:Mute(v) end):Transient()
        notifications:Button("Diagnostics",function() self:ShowDiagnostics() end)
        sync=function()
            values.language:Set(lang,true)
            values.theme:Set(theme,true)
            values.style:Set(state.style,true)
            if not table.find(fontNames,face.Name) then
                table.insert(fontNames,face.Name)
                values.font:SetOptions(fontNames,true)
            end
            values.font:Set(face.Name,true)
            values.scale:Set(scale*100,true)
            values.columns:Set(capacity,true)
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
            for i,key in ipairs(names) do values[key]:Set(palette[i],true) end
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
            values.mute:Set(state.muted==true,true)
        end
        page.Refresh=sync
        state.settingsRefresh=sync
        sync()
        return page
    end

    translate()
    api:SetTheme(initialTheme)
    if opts.Accent then api:SetAccent(opts.Accent) end
    return api
end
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
        a:Toggle("Mute",false,function(v) w:Mute(v) end)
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

return UI
