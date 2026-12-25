return function(UI,ctx)
    local Input,GuiService,Players,Tween,JSON,TextService=ctx.Input,ctx.GuiService,ctx.Players,ctx.Tween,ctx.JSON,ctx.TextService
    local px,rect,rgb=ctx.px,ctx.rect,ctx.rgb
    local base,panel,field,ink,muted=ctx.base,ctx.panel,ctx.field,ctx.ink,ctx.muted
    local make,block,caption,boldCross,stack,scroll=ctx.make,ctx.block,ctx.caption,ctx.boldCross,ctx.stack,ctx.scroll
    local luminance,foreground=ctx.luminance,ctx.foreground
    local themes,colorClipboard=ctx.themes,ctx.colorClipboard
-- Optional component factories. All returned handles support :Destroy().
local function component(parent,kind,size,pos,color)
    return block(kind,parent,size or UDim2.fromScale(1,1),pos,color,6)
end
local function labelFor(parent,value,size,pos,click)
    return caption(parent,tostring(value),size,pos,click and field or nil,click)
end
local function handleFor(root)
    local h={Root=root}
    function h:Destroy() root:Destroy() end
    return h
end
function UI.CreateSplitView(parent,options)
    options=options or {}
    local root=component(parent,"Frame")
    local left=component(root,"Frame",UDim2.fromScale(.5,1))
    local right=component(root,"Frame",UDim2.fromScale(.5,1))
    local grip=component(root,"TextButton",px(6,1),nil,field)
    grip.Text=""; grip.Size=UDim2.new(0,6,1,0)
    local ratio=math.clamp(options.Ratio or .5,.15,.85)
    local function layout()
        left.Size=UDim2.new(ratio,-3,1,0)
        right.Position=UDim2.new(ratio,3,0,0)
        right.Size=UDim2.new(1-ratio,-3,1,0)
        grip.Position=UDim2.new(ratio,-3,0,0)
    end
    local dragging=false
    grip.InputBegan:Connect(function(e) if e.UserInputType==Enum.UserInputType.MouseButton1 then dragging=true end end)
    local c=Input.InputChanged:Connect(function(e)
        if dragging and e.UserInputType==Enum.UserInputType.MouseMovement and root.AbsoluteSize.X>0 then
            ratio=math.clamp((e.Position.X-root.AbsolutePosition.X)/root.AbsoluteSize.X,.15,.85); layout()
        end
    end)
    local endC=Input.InputEnded:Connect(function(e) if e.UserInputType==Enum.UserInputType.MouseButton1 then dragging=false end end)
    root.Destroying:Connect(function() c:Disconnect(); endC:Disconnect() end)
    layout()
    local h=handleFor(root); h.Left=left; h.Right=right
    function h:GetRatio() return ratio end
    return h
end
function UI.CreateBreadcrumbs(parent,items,onSelect)
    local root=component(parent,"Frame")
    local h=handleFor(root)
    function h:Set(values)
        root:ClearAllChildren()
        local row=component(root,"Frame")
        stack(row,true,6)
        for i,value in ipairs(values) do
            local b=labelFor(row,value,px(math.max(48,#tostring(value)*8+16),28),nil,function() if onSelect then onSelect(i,value) end end)
            b.TextXAlignment=Enum.TextXAlignment.Center
        end
    end
    h:Set(items or {}); return h
end
function UI.CreateVirtualKeyboard(parent,options)
    options=options or {}
    local root=component(parent,"Frame")
    local h=handleFor(root)
    local keys=options.Keys or {"1 2 3 4 5 6 7 8 9 0","Q W E R T Y U I O P","A S D F G H J K L","Z X C V B N M","Space Backspace"}
    local target=options.Target
    for r,line in ipairs(keys) do
        local row=component(root,"Frame",UDim2.new(1,0,1/#keys,0),UDim2.fromScale(0,(r-1)/#keys))
        local letters={}
        for key in line:gmatch("%S+") do table.insert(letters,key) end
        for i,key in ipairs(letters) do
            local b=labelFor(row,key,UDim2.new(1/#letters,-3,1,-3),UDim2.fromScale((i-1)/#letters,0),function()
                if not target or not target:IsA("TextBox") then return end
                if key=="Backspace" then target.Text=target.Text:sub(1,-2)
                else target.Text=target.Text..(key=="Space" and " " or key) end
            end)
            b.TextXAlignment=Enum.TextXAlignment.Center
        end
    end
    function h:SetTarget(box) target=box end
    return h
end
function UI.CreateNumberInput(parent,options)
    options=options or {}
    local root=component(parent,"Frame",UDim2.new(1,0,0,30))
    local box=component(root,"TextBox",UDim2.fromScale(1,1),nil,field)
    box.ClearTextOnFocus=false; box.TextColor3=ink; box.Font=Enum.Font.GothamMedium; box.TextSize=13
    local value
    local h=handleFor(root)
    function h:Set(v,silent)
        v=tonumber(v)
        if not v or v~=v or math.abs(v)==math.huge then box.Text=tostring(value or 0); return false end
        value=math.clamp(v,options.Min or -1e9,options.Max or 1e9)
        box.Text=tostring(value)..(options.Unit and (" "..options.Unit) or "")
        if not silent and options.Changed then options.Changed(value) end
        return true
    end
    function h:Get() return value end
    box.FocusLost:Connect(function()
        local raw=box.Text
        if options.Unit then raw=raw:gsub("%s*"..options.Unit:gsub("(%W)","%%%1").."$","") end
        h:Set(raw)
    end)
    h:Set(options.Value or 0,true); return h
end
function UI.CreateTimeInput(parent,options)
    options=options or {}
    local root=component(parent,"Frame",UDim2.new(1,0,0,30))
    local box=component(root,"TextBox",UDim2.fromScale(1,1),nil,field)
    box.ClearTextOnFocus=false; box.TextColor3=ink; box.Font=Enum.Font.GothamMedium; box.TextSize=13
    local h=handleFor(root); local seconds=0
    function h:Set(v,silent)
        seconds=math.clamp(math.floor(tonumber(v) or seconds),0,86399)
        box.Text=string.format("%02d:%02d:%02d",math.floor(seconds/3600),math.floor(seconds/60)%60,seconds%60)
        if not silent and options.Changed then options.Changed(seconds) end
    end
    function h:Get() return seconds end
    box.FocusLost:Connect(function()
        local a,b,c=box.Text:match("^(%d%d?):(%d%d?):(%d%d?)$")
        if a and tonumber(a)<24 and tonumber(b)<60 and tonumber(c)<60 then
            h:Set(tonumber(a)*3600+tonumber(b)*60+tonumber(c))
        else h:Set(seconds,true) end
    end)
    h:Set(options.Value or 0,true); return h
end
function UI.CreateAsyncButton(parent,title,action)
    local busy=false
    local b
    b=labelFor(parent,title,UDim2.new(1,0,0,30),nil,function()
        if busy then return end
        busy=true
        local obj=b
        if obj then obj.Text="…" end
        task.spawn(function()
            local ok,err=pcall(action)
            busy=false
            if obj and obj.Parent then obj.Text=title end
            if not ok then warn(err) end
        end)
    end)
    b.Name="NineUIAsyncButton"; b.TextXAlignment=Enum.TextXAlignment.Center
    return handleFor(b)
end
function UI.MigrateConfig(data,target,steps)
    assert(type(data)=="table","Expected config table")
    local function clone(v,seen)
        if type(v)~="table" then return v end
        seen=seen or {}; if seen[v] then return seen[v] end
        local out={}; seen[v]=out
        for k,x in pairs(v) do out[k]=clone(x,seen) end
        return out
    end
    local result=clone(data)
    local version=tonumber(result.__version) or 1
    assert(version<=target,"Config is newer than target")
    while version<target do
        local step=steps and steps[version]
        if step then local updated=step(result); if updated then result=updated end end
        version=version+1; result.__version=version
    end
    return result
end

local focusOrder=0
local modalStacks=setmetatable({},{__mode="k"})
function UI.FocusWindow(window)
    if not window or not window.Gui or not window.Gui.Parent then return end
    focusOrder+=1
    window.Gui.DisplayOrder=20+focusOrder
end
function UI.PushModal(window,title,size)
    assert(window and window.Gui,"Expected NineUI window")
    local stackList=modalStacks[window] or {}; modalStacks[window]=stackList
    local gui=window.Gui
    local layer=component(gui,"Frame",UDim2.fromScale(1,1),nil,base)
    layer.BackgroundTransparency=.35; layer.ZIndex=80+#stackList*2; layer.Active=true
    local card=component(layer,"Frame",size or px(360,220),UDim2.fromScale(.5,.5),panel)
    card.AnchorPoint=Vector2.new(.5,.5); card.ZIndex=layer.ZIndex+1
    labelFor(card,title,UDim2.new(1,-48,0,32),px(12,6))
    local h=handleFor(layer); h.Body=card
    local destroy=h.Destroy
    function h:Destroy()
        local index=table.find(stackList,self)
        if index then table.remove(stackList,index) end
        destroy(self)
    end
    local close=labelFor(card,"×",px(30,28),UDim2.new(1,-38,0,8),function() h:Destroy() end)
    close.TextXAlignment=Enum.TextXAlignment.Center
    table.insert(stackList,h)
    layer.Destroying:Connect(function()
        local index=table.find(stackList,h); if index then table.remove(stackList,index) end
    end)
    return h
end
function UI.ShowCommandPalette(window,commands)
    local modal=UI.PushModal(window,"Commands",px(380,320))
    local box=component(modal.Body,"TextBox",UDim2.new(1,-24,0,30),px(12,44),field)
    box.ClearTextOnFocus=false; box.PlaceholderText="Search commands"; box.Text=""; box.TextColor3=ink
    local list=component(modal.Body,"ScrollingFrame",UDim2.new(1,-24,1,-86),px(12,82))
    list.ScrollBarThickness=4
    local function render()
        list:ClearAllChildren()
        local n=0
        for _,cmd in ipairs(commands or {}) do
            if tostring(cmd.Name):lower():find(box.Text:lower(),1,true) then
                local b=labelFor(list,cmd.Name,UDim2.new(1,-6,0,28),px(0,n*32),function()
                    modal:Destroy(); if cmd.Run then task.spawn(cmd.Run) end
                end)
                n+=1
            end
        end
        list.CanvasSize=px(0,n*32)
    end
    box:GetPropertyChangedSignal("Text"):Connect(render); render(); return modal
end
function UI.CreateTestHarness(window)
    local modal=UI.PushModal(window,"Component test",px(400,330))
    local area=component(modal.Body,"Frame",UDim2.new(1,-24,1,-48),px(12,40))
    local number=UI.CreateNumberInput(area,{Value=5,Min=0,Max=10})
    local time=UI.CreateTimeInput(component(area,"Frame",UDim2.new(1,0,0,30),px(0,38)),{Value=3600})
    local action=UI.CreateAsyncButton(component(area,"Frame",UDim2.new(1,0,0,30),px(0,76)),"Test action",function() task.wait(.5) end)
    local crumbs=UI.CreateBreadcrumbs(component(area,"Frame",UDim2.new(1,0,0,30),px(0,114)),{"Home","Test"})
    return modal
end
-- SetLanguage on each window updates registered translations in place.
function UI.SetWindowLanguage(window,code) return window:SetLanguage(code) end
end
