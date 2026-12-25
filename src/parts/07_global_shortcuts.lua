    -- Global fallback also works when window chrome covers the title button.
        listen(Input.InputBegan,function(e)
            if not win.Visible or state.close or state.modal or state.drop then return end
            if e.UserInputType~=Enum.UserInputType.MouseButton1 then return end
            local p=Input:GetMouseLocation()
            local inset=GuiService:GetGuiInset()
            local a,z=dragStrip.AbsolutePosition,dragStrip.AbsoluteSize
            local function inside(v)
                return v.X>=a.X and v.X<a.X+z.X and v.Y>=a.Y and v.Y<a.Y+z.Y
            end
            if inside(p) or inside(p-inset) then startWindowDrag(e) end
        end)
        listen(Input.InputChanged,function(e)
            local d=windowDrag
            if not d then return end
            local touch=d.Pointer.UserInputType==Enum.UserInputType.Touch
            if (touch and e~=d.Pointer) or (not touch and e.UserInputType~=Enum.UserInputType.MouseMovement) then return end
            local p=touch and Vector2.new(e.Position.X,e.Position.Y) or Input:GetMouseLocation()
            local delta=p-d.Start
            if math.abs(delta.X)+math.abs(delta.Y)>5 then titleDragged=true end
            x,y=d.X+delta.X/scale,d.Y+delta.Y/scale
            if opts.Snap~=false then
                local edge=(root.AbsoluteSize-win.AbsoluteSize)/scale
                if x<9 then x=0 elseif x>edge.X-9 then x=edge.X end
                if y<9 then y=0 elseif y>edge.Y-9 then y=edge.Y end
            end
            layout()
        end)
        listen(Input.InputEnded,function(e)
            if windowDrag and (e==windowDrag.Pointer or
                (e.UserInputType==Enum.UserInputType.MouseButton1 and windowDrag.Pointer.UserInputType==e.UserInputType)) then windowDrag=nil end
        end)
    end
    local grip=block("Frame",win,px(28,28),rect(1,-28,1,-28))
    grip.ZIndex=6
    local edgeX=block("Frame",grip,px(13,2),px(16,19),accent,2)
    local edgeY=block("Frame",grip,px(7,2),px(21,22),accent,2)
    edgeX.AnchorPoint=Vector2.new(.5,.5)
    edgeY.AnchorPoint=Vector2.new(.5,.5)
    edgeX.Rotation=-45; edgeY.Rotation=-45
    local function edgeHover(on)
        for _,obj in ipairs({edgeX,edgeY}) do
            animate(obj,.13,{BackgroundColor3=on and accent or surfaceTextColor(2)})
        end
    end
    grip.MouseEnter:Connect(function() edgeHover(true) end)
    grip.MouseLeave:Connect(function() edgeHover(false) end)
    grip.Visible=not opts.FixedWindow
    if not opts.FixedWindow then handle(grip,function(p)
        local size=win.AbsoluteSize / scale
        return function(t)
            w=math.max(320,size.X+(t.X-p.X)/scale)
            h=math.max(240,size.Y+(t.Y-p.Y)/scale)
            layout()
        end
    end) end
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
        windowDrag=nil
        local drop=state.drop
        local finish=finishPointer
        finishPointer=nil
        state.drop,pointer,drag=nil,nil,nil
        if finish then finish() end
        if drop then drop(commit==true and not dead) end
    end
