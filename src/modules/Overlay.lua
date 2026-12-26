return function(UI,ctx)
    local Input,GuiService,Players,Tween,JSON,TextService=ctx.Input,ctx.GuiService,ctx.Players,ctx.Tween,ctx.JSON,ctx.TextService
    local px,rect,rgb=ctx.px,ctx.rect,ctx.rgb
    local base,panel,field,ink,muted=ctx.base,ctx.panel,ctx.field,ctx.ink,ctx.muted
    local make,block,caption,boldCross,stack,scroll=ctx.make,ctx.block,ctx.caption,ctx.boldCross,ctx.stack,ctx.scroll
    local luminance,foreground=ctx.luminance,ctx.foreground
    local themes,colorClipboard=ctx.themes,ctx.colorClipboard
function UI.CreateOverlay(options)
    options=options or {}
    local parent=options.Parent or Players.LocalPlayer:WaitForChild("PlayerGui")
    local gui=Instance.new("ScreenGui")
    gui.Name=options.Name or "NineUIOverlay"
    gui.ResetOnSpawn=false
    gui.IgnoreGuiInset=true
    gui.DisplayOrder=options.DisplayOrder or 40
    local groups={}
    local editing,dead=false,false
    local connections={}
    local drag,backup
    local function makeGui(class,p,props)
        local obj=Instance.new(class)
        for k,v in pairs(props) do obj[k]=v end
        obj.Parent=p
        return obj
    end
    local root=makeGui("Frame",gui,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,BorderSizePixel=0})
    local border=makeGui("Frame",root,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,BorderSizePixel=0,Visible=false,ZIndex=20})
    makeGui("UIStroke",border,{Color=Color3.fromRGB(211,76,83),Thickness=2})
    local vx=makeGui("Frame",root,{Size=UDim2.new(0,1,1,0),Position=UDim2.fromScale(.5,0),BackgroundColor3=Color3.fromRGB(100,205,235),BorderSizePixel=0,Visible=false,ZIndex=21})
    local hy=makeGui("Frame",root,{Size=UDim2.new(1,0,0,1),Position=UDim2.fromScale(0,.5),BackgroundColor3=Color3.fromRGB(100,205,235),BorderSizePixel=0,Visible=false,ZIndex=21})
    local function button(p,text,pos,size,fn)
        local b=makeGui("TextButton",p,{Text=text,Position=pos,Size=size,BackgroundColor3=Color3.fromRGB(39,42,49),TextColor3=Color3.fromRGB(240,242,248),Font=Enum.Font.GothamMedium,TextSize=12,BorderSizePixel=0,ZIndex=30})
        b.Activated:Connect(fn)
        return b
    end
    local bar=makeGui("Frame",root,{AnchorPoint=Vector2.new(.5,.5),Size=UDim2.fromOffset(300,40),Position=UDim2.fromScale(.5,.5),BackgroundColor3=Color3.fromRGB(25,27,32),BorderSizePixel=0,Visible=false,ZIndex=30})
    local overlay={}
    local function viewport()
        local v=root.AbsoluteSize
        if not v or v.X<1 or v.Y<1 then return Vector2.new(1920,1080) end
        return v
    end
    local responsive=options.Responsive==true
    local refWidth,refHeight=options.ReferenceWidth or 1920,options.ReferenceHeight or 1080
    local function layout(g)
        local vp=viewport()
        local factor=responsive and math.clamp(math.min(vp.X/math.max(1,refWidth),vp.Y/math.max(1,refHeight)),.65,1.5) or 1
        local sc=g.Scale*factor
        local x,y,w,h=0,0,0,0
        for _,item in ipairs(g.Items) do
            local iw,ih
            if item.Kind=="Text" then
                iw=math.max(18,math.ceil(#item.Text*item.Size*sc*.60))
                ih=math.ceil(item.Size*sc*1.35)
                item.Frame.TextSize=math.clamp(item.Size*sc,8,64)
            else
                iw,ih=math.max(1,item.Width*sc),math.max(1,item.Height*sc)
            end
            item.Frame.Position=UDim2.fromOffset(x+item.X,y+item.Y)
            item.Frame.Size=UDim2.fromOffset(iw,ih)
            item.Frame.Visible=item.Visible or (editing and g.EditWhenHidden)
            if item.Visible then
                w=math.max(w,x+item.X+iw); h=math.max(h,y+item.Y+ih)
                if g.Layout=="Horizontal" then x=x+iw+g.Gap*sc else y=y+ih+g.Gap*sc end
            end
        end
        g.Frame.Size=UDim2.fromOffset(math.max(12,w+10),math.max(12,h+8))
        g.Frame.Position=UDim2.fromScale(g.X,g.Y)
        g.Frame.Visible=g.Visible or (editing and g.EditWhenHidden)
        g.Frame.BackgroundTransparency=editing and .65 or 1-g.Opacity
        g.Outline.Enabled=editing
        g.Handle.Visible=editing
        g.Grip.Visible=editing
        if options.OnLayout then options.OnLayout(g) end
    end
    local function bind(obj,g,item,mode)
        obj.InputBegan:Connect(function(input)
            if not editing or input.UserInputType~=Enum.UserInputType.MouseButton1 then return end
            drag={Group=g,Item=item,Mode=mode,Mouse=game:GetService("UserInputService"):GetMouseLocation(),X=g.X,Y=g.Y,Scale=g.Scale,
                IX=item and item.X or 0,IY=item and item.Y or 0,
                BaseSize=item and item.Size,BaseWidth=item and item.Width,BaseHeight=item and item.Height}
        end)
    end
    function overlay:AddGroup(spec)
        assert(not dead,"Overlay destroyed")
        spec=spec or {}
        local f=makeGui("Frame",root,{BackgroundColor3=Color3.fromRGB(20,22,26),BorderSizePixel=0,Active=true})
        local g={Frame=f,Items={},X=spec.X or .02,Y=spec.Y or .9,Scale=spec.Scale or 1,Layout=spec.Layout or "Horizontal",
            Gap=spec.Gap or 8,Opacity=spec.Opacity or 0,Visible=spec.Visible~=false,EditWhenHidden=spec.EditWhenHidden==true}
        g.Outline=makeGui("UIStroke",f,{Color=Color3.fromRGB(100,205,235),Thickness=1,Enabled=true})
        g.Handle=makeGui("TextButton",f,{Text="Move",Size=UDim2.fromOffset(55,18),Position=UDim2.fromOffset(0,-18),BackgroundColor3=Color3.fromRGB(39,42,49),TextColor3=Color3.new(1,1,1),TextSize=11,ZIndex=25,BorderSizePixel=0})
        g.Grip=makeGui("TextButton",f,{Text="◢",Size=UDim2.fromOffset(17,17),Position=UDim2.new(1,-17,1,-17),BackgroundColor3=Color3.fromRGB(39,42,49),TextColor3=Color3.new(1,1,1),TextSize=12,ZIndex=25,BorderSizePixel=0})
        bind(g.Handle,g,nil,"Move"); bind(g.Grip,g,nil,"Scale")
        function g:SetPosition(x,y) self.X,self.Y=x,y; layout(self) end
        function g:SetScale(v) self.Scale=math.clamp(v,.5,2); layout(self) end
        function g:SetLayout(v) assert(v=="Horizontal" or v=="Vertical"); self.Layout=v; layout(self) end
        function g:SetVisible(v) if self.Visible~=(v==true) then self.Visible=v==true; layout(self) end end
        function g:SetOpacity(v) self.Opacity=math.clamp(v,0,1); layout(self) end
        local function item(kind,text,color,sp)
            sp=sp or {}
            local obj
            if kind=="Text" then
                obj=makeGui("TextLabel",f,{Text=text,TextColor3=color or Color3.new(1,1,1),Font=Enum.Font.Code,BackgroundTransparency=1,BorderSizePixel=0,TextXAlignment=Enum.TextXAlignment.Left,Active=true})
            else
                obj=makeGui("Frame",f,{BackgroundColor3=Color3.fromRGB(35,38,43),BorderSizePixel=0,Active=true})
            end
            local it={Kind=kind,Frame=obj,Text=text or "",Size=sp.Size or 13,Width=sp.Width or 180,Height=sp.Height or 8,X=sp.X or 0,Y=sp.Y or 0,Visible=sp.Visible~=false}
            if kind=="Bar" then
                it.Fill=makeGui("Frame",obj,{Size=UDim2.fromScale(1,1),BackgroundColor3=color or Color3.new(1,1,1),BorderSizePixel=0})
            end
            it.Outline=makeGui("UIStroke",obj,{Color=Color3.fromRGB(115,125,137),Thickness=1,Enabled=editing})
            function it:SetText(v)
                if self.Kind~="Text" then return end
                local text=tostring(v)
                if text==self.Text then return end
                -- Width is estimated from byte length in layout().
                local resize=#text~=#self.Text
                self.Text=text
                self.Frame.Text=text
                if resize then layout(g) end
            end
            function it:SetColor(v) if self.Kind=="Text" then self.Frame.TextColor3=v else self.Fill.BackgroundColor3=v end end
            function it:SetValueColor(value,rules,defaultColor)
                local selected=defaultColor
                for _,rule in ipairs(rules or {}) do
                    if (rule.Below and value<rule.Below) or (rule.Above and value>rule.Above) then
                        selected=rule.Color; break
                    end
                end
                if selected then self:SetColor(selected) end
            end
            function it:SetProgress(v) if self.Fill then self.Fill.Size=UDim2.fromScale(math.clamp(v,0,1),1) end end
            function it:SetVisible(v) if self.Visible~=(v==true) then self.Visible=v==true; layout(g) end end
            function it:SetOffset(x,y) self.X,self.Y=x,y; layout(g) end
            function it:SetSize(w,h)
                if self.Kind=="Text" then self.Size=math.clamp(w,8,64)
                else self.Width=math.max(1,w); self.Height=math.max(1,h or self.Height) end
                layout(g)
            end
            it.Grip=makeGui("TextButton",obj,{Text="◢",Size=UDim2.fromOffset(12,12),Position=UDim2.new(1,-12,1,-12),TextSize=10,BackgroundColor3=Color3.fromRGB(39,42,49),TextColor3=Color3.new(1,1,1),BorderSizePixel=0,ZIndex=25,Visible=editing})
            if options.MoveItems==false then
                bind(obj,g,nil,"Move")
                it.Grip.Visible=false
            else
                bind(obj,g,it,"Item")
                bind(it.Grip,g,it,"Scale")
            end
            table.insert(g.Items,it); layout(g)
            return it
        end
        function g:AddText(text,color,sp) return item("Text",tostring(text),color,sp) end
        function g:AddBar(color,sp) return item("Bar","",color,sp) end
        table.insert(groups,g); layout(g)
        return g
    end
    function overlay:GetLayout()
        local data={}
        for i,g in ipairs(groups) do
            local row={X=g.X,Y=g.Y,Scale=g.Scale,Layout=g.Layout,Opacity=g.Opacity,Items={}}
            for j,it in ipairs(g.Items) do row.Items[j]={X=it.X,Y=it.Y,Size=it.Size,Width=it.Width,Height=it.Height} end
            data[i]=row
        end
        return data
    end
    function overlay:SetLayout(data)
        for i,row in ipairs(data or {}) do
            local g=groups[i]
            if g then
                g.X=row.X or g.X; g.Y=row.Y or g.Y; g.Scale=row.Scale or g.Scale
                g.Layout=row.Layout or g.Layout; g.Opacity=row.Opacity or g.Opacity
                for j,v in ipairs(row.Items or {}) do
                    local it=g.Items[j]
                    if it then it.X=v.X or 0; it.Y=v.Y or 0; it.Size=v.Size or it.Size; it.Width=v.Width or it.Width; it.Height=v.Height or it.Height end
                end
                layout(g)
            end
        end
    end
    local zoneFrames={}
    local function drawZones()
        for _,z in ipairs(zoneFrames) do z:Destroy() end
        table.clear(zoneFrames)
        if not editing or options.ShowSafeZones==false then return end
        for _,z in ipairs(options.SafeZones or {}) do
            local f=makeGui("Frame",root,{Position=UDim2.fromScale(z.X or 0,z.Y or 0),Size=UDim2.fromScale(z.Width or .1,z.Height or .1),
                BackgroundColor3=Color3.fromRGB(228,157,72),BackgroundTransparency=.90,BorderSizePixel=0,ZIndex=15})
            makeGui("UIStroke",f,{Color=Color3.fromRGB(228,157,72),Transparency=.45,Thickness=1})
            makeGui("TextLabel",f,{Text=z.Name or "Safe zone",Size=UDim2.new(1,0,0,18),BackgroundTransparency=1,
                TextColor3=Color3.fromRGB(240,185,112),TextSize=11,Font=Enum.Font.GothamMedium,ZIndex=16})
            table.insert(zoneFrames,f)
        end
    end
    function overlay:SetResponsive(enabled,width,height)
        responsive=enabled==true
        refWidth=width or refWidth; refHeight=height or refHeight
        for _,g in ipairs(groups) do layout(g) end
    end
    function overlay:SetSafeZones(zones,show)
        options.SafeZones=zones or {}
        options.ShowSafeZones=show~=false
        drawZones()
    end
    table.insert(connections,root:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
        if responsive then for _,g in ipairs(groups) do layout(g) end end
    end))
    local styleList,styleButton
    function overlay:SetEditing(value,commit)
        if dead or editing==(value==true) then return end
        editing=value==true
        if editing then backup=self:GetLayout()
        elseif commit==false and backup then self:SetLayout(backup) end
        drag=nil; border.Visible=editing; bar.Visible=editing; vx.Visible=false; hy.Visible=false
        drawZones()
        if styleList then
            styleList.Visible=false
            if editing and options.GetStyle then styleButton.Text="Style: "..tostring(options.GetStyle()) end
        end
        for _,g in ipairs(groups) do
            for _,it in ipairs(g.Items) do it.Outline.Enabled=editing and options.MoveItems~=false; it.Grip.Visible=editing and options.MoveItems~=false end
            layout(g)
        end
        if not editing and options.OnEditFinished then options.OnEditFinished(commit~=false,self:GetLayout()) end
    end
    function overlay:Destroy()
        if dead then return end
        dead=true
        for _,c in ipairs(connections) do c:Disconnect() end
        gui:Destroy()
    end
    local apply=button(bar,"Apply",UDim2.fromOffset(143,5),UDim2.fromOffset(75,30),function() overlay:SetEditing(false,true) end)
    apply.TextColor3=Color3.fromRGB(163,232,255)
    apply.TextStrokeColor3=Color3.fromRGB(60,185,255)
    apply.TextStrokeTransparency=.35
    apply.Font=Enum.Font.GothamBold
    makeGui("UIStroke",apply,{Color=Color3.fromRGB(100,205,235),Transparency=.25,Thickness=1})
    button(bar,"Cancel",UDim2.fromOffset(223,5),UDim2.fromOffset(72,30),function() overlay:SetEditing(false,false) end)
    if options.EditorStyles then
        styleList=makeGui("Frame",root,{AnchorPoint=Vector2.new(.5,0),Position=UDim2.new(.5,0,.5,24),Size=UDim2.fromOffset(140,#options.EditorStyles*32),
            BackgroundColor3=Color3.fromRGB(25,27,32),BorderSizePixel=0,Visible=false,ZIndex=31})
        local current=options.CurrentStyle or options.EditorStyles[1]
        styleButton=button(bar,"Style: "..tostring(current),UDim2.fromOffset(5,5),UDim2.fromOffset(133,30),function()
            styleList.Visible=not styleList.Visible
        end)
        for i,name in ipairs(options.EditorStyles) do
            local b=button(styleList,name,UDim2.fromOffset(0,(i-1)*32),UDim2.fromOffset(140,30),function()
                current=name; styleButton.Text="Style: "..name; styleList.Visible=false
                if options.OnStyleChanged then options.OnStyleChanged(name) end
            end)
            b.ZIndex=32
        end
    end
    if options.ToggleKey then
        local keys=game:GetService("UserInputService")
        table.insert(connections,keys.InputBegan:Connect(function(e,used)
            local key=type(options.ToggleKey)=="function" and options.ToggleKey() or options.ToggleKey
            if editing and not used and e.KeyCode==key then overlay:SetEditing(false,true) end
        end))
    end
    local input=game:GetService("UserInputService")
    table.insert(connections,input.InputChanged:Connect(function(e)
        if not drag or e.UserInputType~=Enum.UserInputType.MouseMovement then return end
        local d=input:GetMouseLocation()-drag.Mouse
        local g,it=drag.Group,drag.Item
        local vp=viewport()
        vx.Visible=false; hy.Visible=false
        if drag.Mode=="Scale" then
            local factor=math.clamp(1+d.X/160,.5,2)
            if it then
                if it.Kind=="Text" then it.Size=math.clamp(drag.BaseSize*factor,8,64)
                else
                    it.Width=math.clamp(drag.BaseWidth*factor,20,600); it.Height=math.clamp(drag.BaseHeight*factor,3,32)
                end
            else g.Scale=math.clamp(drag.Scale*factor,.5,2) end
        elseif it then
            it.X,it.Y=drag.IX+d.X,drag.IY+d.Y
        else
            local x=math.clamp(drag.X+d.X/vp.X,0,.98)
            local y=math.clamp(drag.Y+d.Y/vp.Y,0,.98)
            if options.Snap~=false then
                local threshold=options.SnapDistance or 12
                local sz=g.Frame.AbsoluteSize
                if math.abs(x*vp.X+sz.X/2-vp.X/2)<=threshold then x=(vp.X/2-sz.X/2)/vp.X; vx.Visible=true end
                if math.abs(y*vp.Y+sz.Y/2-vp.Y/2)<=threshold then y=(vp.Y/2-sz.Y/2)/vp.Y; hy.Visible=true end
            end
            g.X,g.Y=x,y
        end
        layout(g)
    end))
    table.insert(connections,input.InputEnded:Connect(function(e)
        if e.UserInputType==Enum.UserInputType.MouseButton1 then
            if drag and drag.Item then drag.Item._baseSize=nil; drag.Item._baseWidth=nil; drag.Item._baseHeight=nil end
            drag=nil; vx.Visible=false; hy.Visible=false
        end
    end))
    parent=parent or game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
    gui.Parent=parent
    overlay.Gui=gui
    return overlay
end
end
