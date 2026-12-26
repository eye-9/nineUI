return function(UI,ctx)
    local Input,GuiService,Players,Tween,JSON,TextService=ctx.Input,ctx.GuiService,ctx.Players,ctx.Tween,ctx.JSON,ctx.TextService
    local px,rect,rgb=ctx.px,ctx.rect,ctx.rgb
    local base,panel,field,ink,muted=ctx.base,ctx.panel,ctx.field,ctx.ink,ctx.muted
    local make,block,caption,boldCross,stack,scroll=ctx.make,ctx.block,ctx.caption,ctx.boldCross,ctx.stack,ctx.scroll
    local luminance,foreground=ctx.luminance,ctx.foreground
    local themes,colorClipboard=ctx.themes,ctx.colorClipboard
function UI.PreviewColors(colors)
    if type(colors)~="table" or typeof(colors[2])~="Color3" or typeof(colors[3])~="Color3"
        or typeof(colors[4])~="Color3" then
        return rgb(59,61,64),rgb(49,51,54),rgb(39,41,44)
    end
    if colors[2]==rgb(29,31,33) and colors[3]==rgb(41,43,45)
        and colors[4].R==colors[4].G and colors[4].G==colors[4].B then
        return rgb(59,61,64),rgb(49,51,54),rgb(39,41,44)
    end
    local mid=colors[3]:Lerp(colors[4],.08)
    return mid:Lerp(Color3.new(1,1,1),.08),mid,mid:Lerp(colors[2],.65)
end
function UI.CreateMannequinPreview(parent)
    local stage
    local function frame(p,color)
        local f=Instance.new("Frame")
        f.BorderSizePixel=0; f.BackgroundColor3=color or Color3.new(1,1,1)
        if p==stage then f.ZIndex=3 end
        f.Parent=p
        return f
    end
    local function label(p,text)
        local f=Instance.new("TextLabel")
        f.BorderSizePixel=0; f.BackgroundTransparency=1; f.Text=text
        f.TextColor3=Color3.new(1,1,1); f.Font=Enum.Font.GothamMedium
        f.TextSize=12
        if p==stage then f.ZIndex=3 end
        f.Parent=p
        return f
    end
    local card=frame(parent,rgb(35,37,39))
    card.Size=UDim2.fromScale(1,1)
    make("UICorner",card,{CornerRadius=UDim.new(0,10)})
    local cardStroke=make("UIStroke",card,{Color=rgb(65,69,74),Transparency=.35,Thickness=1})
    local title=label(card,"Avatar Preview")
    title.Font=Enum.Font.GothamBold
    title.TextSize=15
    title.TextColor3=ink
    local marker=frame(card,ink)
    marker.Position=px(10,9); marker.Size=px(3,16)
    local rule=frame(card,rgb(60,64,69))
    rule.Position=px(10,32); rule.Size=rect(1,-20,0,1)
    title.Position=px(24,5); title.Size=rect(1,-34,0,24)
    title.TextXAlignment=Enum.TextXAlignment.Left
    stage=frame(card,Color3.new(1,1,1))
    stage.Position=px(8,40); stage.Size=rect(1,-16,1,-48); stage.ClipsDescendants=true
    local stageCorner=Instance.new("UICorner")
    stageCorner.CornerRadius=UDim.new(0,8); stageCorner.Parent=stage
    local stageStroke=Instance.new("UIStroke")
    stageStroke.Color=rgb(66,69,73); stageStroke.Transparency=.45; stageStroke.Thickness=1; stageStroke.Parent=stage
    local gradient=Instance.new("UIGradient")
    gradient.Rotation=90
    gradient.Parent=stage
    local top,middle,bottom=UI.PreviewColors()
    local lastTop,lastMiddle,lastBottom
    local function paintStage(a,b,c)
        if a==lastTop and b==lastMiddle and c==lastBottom then return end
        if typeof(a)~="Color3" then a=rgb(59,61,64) end
        if typeof(b)~="Color3" then b=rgb(49,51,54) end
        if typeof(c)~="Color3" then c=rgb(39,41,44) end
        lastTop,lastMiddle,lastBottom=a,b,c
        gradient.Color=ColorSequence.new({
            ColorSequenceKeypoint.new(0,a),ColorSequenceKeypoint.new(.48,b),ColorSequenceKeypoint.new(1,c)})
    end
    local owner=ctx.windowOwners and ctx.windowOwners[parent:FindFirstAncestorOfClass("ScreenGui")]
    if owner then
        local function applyTheme()
            if not card.Parent then return end
            local colors=owner:ThemeSnapshot()
            local panelColor,accent=colors[2],colors[4]
            card.BackgroundColor3=panelColor:Lerp(accent,.025)
            marker.BackgroundColor3=accent
            title.TextColor3=foreground(panelColor)
            rule.BackgroundColor3=panelColor:Lerp(title.TextColor3,.16)
            cardStroke.Color=panelColor:Lerp(title.TextColor3,.19)
            stageStroke.Color=cardStroke.Color
            top,middle,bottom=UI.PreviewColors(colors)
            paintStage(top,middle,bottom)
        end
        applyTheme()
        card.Destroying:Once(owner:OnAppearanceChanged(applyTheme))
    else
        paintStage(top,middle,bottom)
    end
    local view=Instance.new("ViewportFrame")
    view.Size=UDim2.fromScale(1,1); view.BackgroundTransparency=1
    view.Ambient=rgb(215,215,220); view.LightColor=rgb(255,255,255)
    view.LightDirection=Vector3.new(-1,-1,-1)
    view.Parent=stage
    local outlineView=Instance.new("ViewportFrame")
    outlineView.Size=UDim2.fromScale(1,1); outlineView.BackgroundTransparency=1
    outlineView.Ambient=Color3.new(1,1,1); outlineView.LightColor=Color3.new(0,0,0)
    outlineView.Parent=stage
    view.ZIndex=outlineView.ZIndex+1
    local outlineWorld=Instance.new("WorldModel"); outlineWorld.Parent=outlineView
    local world=Instance.new("WorldModel"); world.Parent=view
    local camera=Instance.new("Camera"); camera.FieldOfView=35; camera.Parent=view
    local outlineCamera=Instance.new("Camera"); outlineCamera.FieldOfView=camera.FieldOfView; outlineCamera.Parent=outlineView
    view.CurrentCamera=camera; outlineView.CurrentCamera=outlineCamera
    local fallback=label(stage,"Loading avatar…")
    fallback.Size=UDim2.fromScale(1,1)
    local fill=frame(stage); fill.BackgroundTransparency=1
    local fillStroke=Instance.new("UIStroke"); fillStroke.Parent=fill
    local edges={}
    for i=1,8 do edges[i]=frame(stage) end
    local bones={}
    local pairsOfParts={
        {"Head","UpperTorso"},{"UpperTorso","LowerTorso"},
        {"UpperTorso","LeftUpperArm"},{"LeftUpperArm","LeftLowerArm"},{"LeftLowerArm","LeftHand"},
        {"UpperTorso","RightUpperArm"},{"RightUpperArm","RightLowerArm"},{"RightLowerArm","RightHand"},
        {"LowerTorso","LeftUpperLeg"},{"LeftUpperLeg","LeftLowerLeg"},{"LeftLowerLeg","LeftFoot"},
        {"LowerTorso","RightUpperLeg"},{"RightUpperLeg","RightLowerLeg"},{"RightLowerLeg","RightFoot"},
        {"Head","Torso"},{"Torso","Left Arm"},{"Torso","Right Arm"},{"Torso","Left Leg"},{"Torso","Right Leg"}
    }
    for i=1,#pairsOfParts do bones[i]=frame(stage) end
    local tracer=frame(stage)
    local healthBorder=frame(stage,rgb(12,14,16))
    local healthBack=frame(stage,rgb(12,14,16))
    local health=frame(stage,rgb(0,255,0))
    local dividers={}
    for i=1,4 do dividers[i]=frame(stage,rgb(12,14,16)) end
    local name=label(stage,"Sample")
    local distance=label(stage,"24 m")
    local healthText=label(stage,"100 HP")
    local dragSurface=frame(stage)
    dragSurface.Name="AvatarPreviewDragSurface"
    dragSurface.Size=UDim2.fromScale(1,1)
    dragSurface.BackgroundTransparency=1
    dragSurface.Active=true
    dragSurface.ZIndex=10
    local model,bounds,boundsSize,original=nil,nil,nil,{}
    local snapshot,disposed=nil,false
    local visualOverrides={}
    local opts={}
    local api={}
    local render
    local rotation,dragging,lastX=0,false,0
    local dragConnections={}
    dragConnections[#dragConnections+1]=dragSurface.InputBegan:Connect(function(input)
        if input.UserInputType==Enum.UserInputType.MouseButton1 then
            dragging=true
            lastX=input.Position.X
        end
    end)
    dragConnections[#dragConnections+1]=Input.InputChanged:Connect(function(input)
        if not dragging or input.UserInputType~=Enum.UserInputType.MouseMovement then return end
        local delta=input.Position.X-lastX
        lastX=input.Position.X
        rotation=(rotation+math.rad(delta*.7))%(math.pi*2)
        if not disposed then render() end
    end)
    dragConnections[#dragConnections+1]=Input.InputEnded:Connect(function(input)
        if input.UserInputType==Enum.UserInputType.MouseButton1 then dragging=false end
    end)
    local function place(obj,x,y,w,h)
        local size=stage.AbsoluteSize
        local sw,sh=math.max(1,size.X),math.max(1,size.Y)
        obj.Position=UDim2.fromScale(x/sw,y/sh)
        obj.Size=UDim2.fromScale(w/sw,h/sh)
    end
    local function segment(obj,x1,y1,x2,y2,thickness,color,alpha)
        local dx,dy=x2-x1,y2-y1
        obj.AnchorPoint=Vector2.new(.5,.5)
        local size=stage.AbsoluteSize
        obj.Position=UDim2.fromScale((x1+x2)/2/math.max(1,size.X),(y1+y2)/2/math.max(1,size.Y))
        obj.Size=UDim2.fromScale(math.sqrt(dx*dx+dy*dy)/math.max(1,size.X),thickness/math.max(1,size.Y))
        obj.Rotation=math.deg(math.atan2(dy,dx))
        obj.BackgroundColor3=color; obj.BackgroundTransparency=alpha or 0
        obj.Visible=true
    end
    local function restoreVisuals()
        for i=#visualOverrides,1,-1 do
            local entry=visualOverrides[i]
            pcall(function() entry[1][entry[2]]=entry[3] end)
        end
        table.clear(visualOverrides)
    end
    local function override(obj,key,value)
        local ok,old=pcall(function() return obj[key] end)
        if not ok then return end
        if pcall(function() obj[key]=value end) then
            table.insert(visualOverrides,{obj,key,old})
        end
    end
    render=function()
        local w,h=stage.AbsoluteSize.X,stage.AbsoluteSize.Y
        if w<2 or h<2 then return end
        local left,top,right,bottom=w*.11,h*.14,w*.89,h*.93
        local function project(point)
            local v=camera.CFrame:PointToObjectSpace(point)
            local factor=h/(2*math.tan(math.rad(camera.FieldOfView/2))*math.max(.01,-v.Z))
            return w/2+v.X*factor,h/2-v.Y*factor
        end
        if model and bounds and boundsSize then
            local aspect=w/h
            local tangent=math.tan(math.rad(camera.FieldOfView/2))
            local d=(math.max(boundsSize.Y/(2*tangent),boundsSize.X/(2*tangent*aspect))+boundsSize.Z/2)*1.06
            local center=bounds.Position
            d=d*math.max(1,opts.PreviewScale or 1)
            camera.CFrame=CFrame.lookAt(center+Vector3.new(math.sin(rotation)*d,0,-math.cos(rotation)*d),center)
            outlineCamera.CFrame=camera.CFrame
            outlineCamera.FieldOfView=camera.FieldOfView
            left,top,right,bottom=w,h,0,0
            for _,x in ipairs({-1,1}) do for _,y in ipairs({-1,1}) do for _,z in ipairs({-1,1}) do
                local point=bounds:PointToWorldSpace(Vector3.new(boundsSize.X*x/2,boundsSize.Y*y/2,boundsSize.Z*z/2))
                local a,b=project(point)
                left=math.min(left,a); right=math.max(right,a); top=math.min(top,b); bottom=math.max(bottom,b)
            end end end
        end
        local cx,cy=(left+right)/2,(top+bottom)/2
        local bw,bh=(right-left)*(opts.BoxSize or 1),(bottom-top)*(opts.BoxSize or 1)
        local l,r,t,b=cx-bw/2,cx+bw/2,cy-bh/2,cy+bh/2
        for _,e in ipairs(edges) do e.Visible=false end
        if opts.Outline then
            local c=opts.OutlineColor or Color3.new(1,1,1)
            local thick=math.clamp(opts.Thickness or 1,1,6)
            local alpha=math.clamp(opts.Transparency or 0,0,1)
            if opts.BoxStyle=="Corners" then
                local dx,dy=bw*math.clamp(opts.CornerLength or .28,.05,.5),bh*math.clamp(opts.CornerLength or .28,.05,.5)
                local coords={{l,t,l+dx,t},{l,t,l,t+dy},{r,t,r-dx,t},{r,t,r,t+dy},
                    {l,b,l+dx,b},{l,b,l,b-dy},{r,b,r-dx,b},{r,b,r,b-dy}}
                for i,q in ipairs(coords) do segment(edges[i],q[1],q[2],q[3],q[4],thick,c,alpha) end
            else
                local coords={{l,t,r,t},{r,t,r,b},{r,b,l,b},{l,b,l,t}}
                for i,q in ipairs(coords) do segment(edges[i],q[1],q[2],q[3],q[4],thick,c,alpha) end
            end
        end
        paintStage(opts.PreviewBackgroundTop or top,opts.PreviewBackgroundMiddle or middle,
            opts.PreviewBackgroundBottom or bottom)
        title.Text=opts.PreviewTitle or "Avatar Preview"
        local showTitle=opts.ShowTitle~=false and opts.PreviewTitle~=""
        title.Visible=showTitle; marker.Visible=showTitle; rule.Visible=showTitle
        stage.Position=showTitle and px(8,40) or px(8,8)
        stage.Size=showTitle and rect(1,-16,1,-48) or rect(1,-16,1,-16)
        restoreVisuals()
        fill.Visible=false
        outlineView.Visible=opts.Highlight==true and (opts.HighlightOutlineOpacity or 1)>0
        outlineView.ImageTransparency=1-math.clamp(opts.HighlightOutlineOpacity or 1,0,1)
        local outlineColor=opts.HighlightOutline or rgb(255,60,60)
        for _,part in ipairs(outlineWorld:GetDescendants()) do
            if part:IsA("BasePart") then part.Color=outlineColor end
        end
        for part,col in pairs(original) do
            if part.Parent then
                part.Color=col
            end
        end
        if model and opts.ChamsEnabled and (opts.ChamsMode=="Solid" or opts.ChamsMode=="Original") then
            local color=opts.ChamsColor or Color3.new(1,1,1)
            local material=Enum.Material[opts.ChamsMaterial or "SmoothPlastic"] or Enum.Material.SmoothPlastic
            local opacity=math.clamp(opts.ChamsOpacity or 1,0,1)
            for _,obj in ipairs(model:GetDescendants()) do
                if obj:IsA("BasePart") and obj.Name~="HumanoidRootPart" and obj.Transparency<1 then
                    override(obj,"Color",color); override(obj,"Material",material)
                    override(obj,"Transparency",1-(1-obj.Transparency)*opacity)
                    if opts.ChamsMode=="Solid" and obj:IsA("MeshPart") and not (obj.Name=="Head" and opts.ChamsKeepHead) and not (obj.Name~="Head" and opts.ChamsKeepClothing) then override(obj,"TextureID","") end
                elseif obj:IsA("SpecialMesh") then
                    if opts.ChamsMode=="Solid" and not opts.ChamsKeepHead then override(obj,"TextureId","") end
                elseif obj:IsA("Decal") or obj:IsA("Texture") then
                    if opts.ChamsMode=="Solid" and not opts.ChamsKeepHead then override(obj,"Transparency",1) end
                elseif obj:IsA("SurfaceAppearance") then
                    if opts.ChamsMode=="Solid" and not opts.ChamsKeepClothing then override(obj,"Parent",nil) end
                elseif obj:IsA("Shirt") or obj:IsA("Pants") or obj:IsA("ShirtGraphic") then
                    if opts.ChamsMode=="Solid" and not opts.ChamsKeepClothing then override(obj,"Parent",nil) end
                end
            end
        end
        name.Visible=opts.Name==true
        local nameText=opts.NameText or "Sample"
        local format=opts.NameFormat or "Name"
        if format:find("HP",1,true) then nameText=nameText.." [100 HP]" end
        if format:find("Dist",1,true) then nameText=nameText.." ["..(opts.DistanceText or "24 m").."]" end
        name.Text=nameText; name.TextColor3=opts.NameColor or Color3.new(1,1,1)
        name.TextStrokeTransparency=opts.NameOutline and .2 or 1
        name.TextSize=math.clamp(opts.NameSize or 13,8,24)
        place(name,left-20+(opts.NameX or 0),top-22-(opts.NameY or 0),right-left+40,20)
        distance.Visible=opts.Distance==true
        distance.Text=opts.DistanceText or "24 m"; distance.TextColor3=opts.DistanceColor or Color3.new(1,1,1)
        distance.TextSize=math.clamp(opts.DistanceSize or 12,8,24)
        place(distance,left-20,bottom+1,right-left+40,20)
        health.Visible=opts.Health==true
        local hw=math.clamp(opts.HealthWidth or 3,1,8)
        local hl=opts.HealthOrientation=="Horizontal" and right-left or bottom-top
        local hx,hy,barW,barH
        if opts.HealthOrientation=="Horizontal" then
            hx=cx-hl/2+(opts.HealthX or 0); hy=bottom+(opts.HealthY or 0)
            barW,barH=hl,hw
        else
            hx=left+(opts.HealthX or 0); hy=bottom+(opts.HealthY or 0)-hl
            barW,barH=hw,hl
        end
        local border=math.clamp(opts.HealthBorderWidth or 0,0,5)
        local pct=math.clamp(opts.HealthPercent or 1,0,1)
        healthBorder.Visible=health.Visible and border>0
        healthBorder.BackgroundColor3=opts.HealthBorderColor or rgb(12,14,16)
        place(healthBorder,hx-border,hy-border,barW+2*border,barH+2*border)
        healthBack.Visible=health.Visible
        healthBack.BackgroundColor3=opts.HealthBackground or rgb(12,14,16)
        place(healthBack,hx,hy,barW,barH)
        health.BackgroundColor3=(opts.HealthLowColor or rgb(245,75,75)):Lerp(opts.HealthHighColor or rgb(80,220,130),pct)
        health.Visible=health.Visible and pct>0
        if opts.HealthOrientation=="Horizontal" then place(health,hx,hy,barW*pct,barH)
        else place(health,hx,hy+barH*(1-pct),barW,barH*pct) end
        for i,d in ipairs(dividers) do
            d.Visible=opts.Health==true and opts.HealthSegmented==true and hl>=20
            local gap=math.min(2,hw*.6)
            if opts.HealthOrientation=="Horizontal" then place(d,hx+barW*i/5-gap/2,hy-.75,gap,barH+1.5)
            else place(d,hx-.75,hy+barH*i/5-gap/2,barW+1.5,gap) end
        end
        healthText.Visible=opts.Health==true and opts.HealthText==true
        local hp=math.floor(pct*100+0.5)
        healthText.Text=opts.HealthFormat=="PERCENT" and (tostring(hp).."%") or (opts.HealthFormat=="HP/MAX" and (tostring(hp).."/100") or (tostring(hp).." HP"))
        local hpPos,hpSize=health.Position,health.Size
        place(healthText,hpPos.X.Scale*w-25,hpPos.Y.Scale*h-19,math.max(50,hpSize.X.Scale*w),18)
        tracer.Visible=false
        if opts.Tracer then
            segment(tracer,w/2,opts.TracerOrigin=="Middle" and h/2 or h,cx,b,
                opts.TracerThickness or 1,opts.TracerColor or rgb(255,60,60))
        end
        for _,bone in ipairs(bones) do bone.Visible=false end
        if opts.Skeleton and model then
            for i,pair in ipairs(pairsOfParts) do
                local a,bp=model:FindFirstChild(pair[1]),model:FindFirstChild(pair[2])
                if a and bp and a:IsA("BasePart") and bp:IsA("BasePart") then
                    local x1,y1=project(a.Position); local x2,y2=project(bp.Position)
                    segment(bones[i],x1,y1,x2,y2,opts.SkeletonThickness or 1,opts.SkeletonColor or Color3.new(1,1,1))
                end
            end
        end
    end
    local function prepare(copy)
        for _,obj in ipairs(copy:GetDescendants()) do
            if obj:IsA("LuaSourceContainer") or obj:IsA("Tool") or obj:IsA("Animator") then
                obj:Destroy()
            elseif obj:IsA("Humanoid") then
                -- A viewport is a static illustration and must not enter the death state.
                obj.BreakJointsOnDeath=false
                obj.RequiresNeck=false
                obj.EvaluateStateMachine=false
                obj.Health=obj.MaxHealth
                obj.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
            elseif obj:IsA("BasePart") then
                obj.LocalTransparencyModifier=0
                obj.Anchored=true; obj.CanCollide=false; obj.CanTouch=false; obj.CanQuery=false
            end
        end
        assert(copy:FindFirstChild("Head"),"Incomplete avatar")
        copy:PivotTo(CFrame.new())
    end
    local function install(copy)
        local newBounds,newSize=copy:GetBoundingBox()
        assert(newSize.Y>0,"Empty avatar")
        local colors={}
        for _,obj in ipairs(copy:GetDescendants()) do
            if obj:IsA("BasePart") then colors[obj]=obj.Color end
        end
        restoreVisuals()
        local silhouette=copy:Clone()
        if silhouette then
            for _,obj in ipairs(silhouette:GetDescendants()) do
                if obj:IsA("Decal") or obj:IsA("Texture") or obj:IsA("SurfaceAppearance") then obj:Destroy()
                elseif obj:IsA("BasePart") then
                    obj.Size=obj.Size+Vector3.new(.06,.06,.06)
                    obj.Material=Enum.Material.SmoothPlastic
                    if obj:IsA("MeshPart") then pcall(function() obj.TextureID="" end) end
                end
            end
        end
        copy.Parent=world
        outlineWorld:ClearAllChildren()
        if silhouette then silhouette.Parent=outlineWorld end
        local previous=model
        model,bounds,boundsSize,original=copy,newBounds,newSize,colors
        if previous then previous:Destroy() end
        view.Visible=true; fallback.Visible=false
        copy.AncestryChanged:Connect(function()
            if disposed or model~=copy or copy.Parent==world then return end
            task.defer(function()
                if disposed or model~=copy or not world.Parent or not snapshot then return end
                local ok,replacement=pcall(function() return snapshot:Clone() end)
                if ok and replacement then
                    local installed=pcall(install,replacement)
                    if installed then render() else replacement:Destroy() end
                end
            end)
        end)
    end
    function api:SetCharacter(character,configure)
        if disposed or not character then return false end
        local humanoid=character:FindFirstChildOfClass("Humanoid")
        if humanoid and humanoid.Health<=0 then return false end
        local arch=character.Archivable
        local ok,copy=pcall(function() character.Archivable=true; return character:Clone() end)
        pcall(function() character.Archivable=arch end)
        if not ok or not copy then return false end
        local ready,backup=pcall(function()
            prepare(copy)
            if configure then configure(copy) end
            copy.Archivable=true
            return copy:Clone()
        end)
        if not ready or not backup then copy:Destroy(); return false,backup end
        local installed,reason=pcall(install,copy)
        if not installed then backup:Destroy(); copy:Destroy(); return false,reason end
        local old=snapshot
        snapshot=backup
        if old then old:Destroy() end
        render()
        return true
    end
    local pending=0
    function api:ShowPlayer(player,configure)
        pending+=1
        local ticket=pending
        local function current()
            return not disposed and ticket==pending and stage.Parent~=nil
        end
        task.spawn(function()
            local reason
            for _,delay in ipairs({0,.15,.4,1,2}) do
                if delay>0 then task.wait(delay) end
                if not current() then return end
                local char=player.Character
                if char and char:FindFirstChild("Head") and char:FindFirstChildWhichIsA("Humanoid") and
                    (char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso")) then
                    local ok
                    ok,reason=self:SetCharacter(char,configure)
                    if ok then return end
                end
            end
            if not current() then return end
            local ok,rig=pcall(function() return Players:CreateHumanoidModelFromUserIdAsync(player.UserId) end)
            if ok and rig then
                local shown=false
                if current() then shown,reason=self:SetCharacter(rig,configure) end
                rig:Destroy()
                if shown then return end
            end
            if current() then
                fallback.Text="Avatar unavailable"
                warn("NineUI avatar: "..tostring(reason or rig or "missing character"))
            end
        end)
    end
    if view.Destroying then
        view.Destroying:Connect(function()
            disposed=true
            dragging=false
            for _,connection in ipairs(dragConnections) do connection:Disconnect() end
            table.clear(dragConnections)
            restoreVisuals()
            if snapshot then snapshot:Destroy(); snapshot=nil end
        end)
    end
    function api:SetOptions(options)
        local nextOptions=table.clone(opts)
        for key,value in pairs(options or {}) do nextOptions[key]=value end
        opts=nextOptions; render()
    end
    function api:SetRotation(value)
        rotation=tonumber(value) or 0
        render()
    end
    local pendingSize=false
    stage:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
        if owner and not owner:IsShowing(card) then pendingSize=true; return end
        pendingSize=false
        render()
    end)
    if owner then
        owner:WatchVisibility(card,function(shown)
            if not shown then dragging=false
            elseif pendingSize and not disposed then pendingSize=false; render() end
        end)
    end
    view.Visible=false
    return api
end

-- Overlay API. Instances are created only on request; ordinary windows do not depend on it.
end
