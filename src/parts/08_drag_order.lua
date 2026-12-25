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
                slot.BackgroundTransparency=.94
                slot.LayoutOrder=obj.LayoutOrder
                local slotRim=make("UIStroke",slot,{Color=accent,Thickness=1,Transparency=.28})
                if not isTab and subject.ResizeGrip then
                    subject.ResizeGrip.Visible=false
                end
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
                        if v~=subject and node.Visible and ((isTab and node.Parent==target) or (not isTab and v.LayoutColumn==i)) then table.insert(sequence,v) end
                    end
                    local function order(v) return (isTab and v.Button or v.Frame).LayoutOrder end
                    table.sort(sequence,function(l,r) return order(l)<order(r) end)
                    idx=#sequence+1
                    for j,v in ipairs(sequence) do
                        local node=isTab and v.Button or v.Frame
                        local p,d=node.AbsolutePosition,node.AbsoluteSize
                        if (isTab and tabPosition=="Top" and pos.X<p.X+d.X/2)
                            or (isTab and tabPosition=="Left" and pos.Y<p.Y+d.Y/2)
                            or (not isTab and pos.Y<p.Y+d.Y/2) then idx=j break end
                    end
                    local rank=sequence[idx] and order(sequence[idx])-1 or (#sequence>0 and order(sequence[#sequence])+1 or 1)
                    if isTab then
                        if slot.Parent~=target or rank~=slot.LayoutOrder then
                            slot.Parent=target
                            slot.LayoutOrder=rank
                            slot.BackgroundTransparency=.65
                            animate(slot,.16,{BackgroundTransparency=.87})
                        end
                    else
                        slot.Parent=content
                        local reference=sequence[idx] and sequence[idx].Frame
                        local last=sequence[#sequence] and sequence[#sequence].Frame
                        local slotY=reference and reference.Position.Y.Offset
                            or (last and last.Position.Y.Offset+last.AbsoluteSize.Y/scale+math.max(12,state.geometry.gap or 10) or 14)
                        local landingSize=px(size.X/scale,size.Y/scale)
                        local landingPosition=px(target.Position.X.Offset,math.max(0,slotY))
                        if slot.Size~=landingSize or slot.Position~=landingPosition then
                            if motion then
                                animate(slot,.16,{Size=landingSize,Position=landingPosition,BackgroundTransparency=.94})
                            else
                                slot.Size=landingSize
                                slot.Position=landingPosition
                            end
                        end
                        slot.BackgroundTransparency=.94
                        local snap=slot.AbsolutePosition-root.AbsolutePosition
                        local current=Vector2.new(ghost.Position.X.Offset,ghost.Position.Y.Offset)
                        if math.abs(current.X-snap.X)<=12*scale then current=Vector2.new(snap.X,current.Y) end
                        if math.abs(current.Y-snap.Y)<=12*scale then current=Vector2.new(current.X,snap.Y) end
                        ghost.Position=px(current.X,current.Y)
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
            if not isTab and subject.ResizeGrip then
                subject.ResizeGrip.Visible=not state.lock
            end
            if commit and landing then
                if isTab then
                    table.insert(sequence,idx,subject)
                    for j,v in ipairs(sequence) do v.Button.LayoutOrder=2*j end
                else
                    local ordered=table.clone(sections)
                    table.sort(ordered,function(a,b)
                        if a.Frame.LayoutOrder==b.Frame.LayoutOrder then
                            return table.find(sections,a)<table.find(sections,b)
                        end
                        return a.Frame.LayoutOrder<b.Frame.LayoutOrder
                    end)
                    local oldIndex=table.find(ordered,subject)
                    if oldIndex then table.remove(ordered,oldIndex) end
                    local reference=sequence[idx] or sequence[#sequence]
                    local insertAt=reference and table.find(ordered,reference) or (#ordered+1)
                    if reference and not sequence[idx] then insertAt=insertAt+1 end
                    table.insert(ordered,insertAt,subject)
                    subject.Column=landing
                    for j,v in ipairs(ordered) do v.Frame.LayoutOrder=2*j end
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
        if mini then mini.Visible=false end
        if miniClose then miniClose.Visible=false end
        release()
        if capture then capture.Paint() capture=nil end
        closeFloat()
        win.Visible=value
        if not value and GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(win) then
            GuiService.SelectedObject=nil
        end
        tip.Visible=false
    end
    local function selectNextControl(backward,container,direction)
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
        if current and direction then
            local origin=choices[current].AbsolutePosition+choices[current].AbsoluteSize/2
            local best=math.huge
            for i,obj in ipairs(choices) do
                if i~=current then
                    local delta=obj.AbsolutePosition+obj.AbsoluteSize/2-origin
                    local along=direction=="Up" and -delta.Y or direction=="Down" and delta.Y
                        or direction=="Left" and -delta.X or direction=="Right" and delta.X or 0
                    local across=(direction=="Up" or direction=="Down") and math.abs(delta.X) or math.abs(delta.Y)
                    local score=along+across*2
                    if along>1 and score<best then best=score; index=i end
                end
            end
            if not index then return end
        elseif current then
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
        if not used and not Input:GetFocusedTextBox() and
            (e.KeyCode==Enum.KeyCode.Return or e.KeyCode==Enum.KeyCode.KeypadEnter) then
                local action=keyActions[GuiService.SelectedObject]
            if action then safe(action); return end
        end
        if state.drop then
            if e.KeyCode==Enum.KeyCode.Escape then release(false) end
            return
        end
        if state.close then
            if e.KeyCode==Enum.KeyCode.Escape and not state.closeOnly then
                closeFloat()
            elseif not used and e.KeyCode==Enum.KeyCode.Tab and state.popupLayer then
                local focused=Input:GetFocusedTextBox()
                if focused and focused:IsDescendantOf(state.popupLayer) then focused:ReleaseFocus() end
                local backward=Input:IsKeyDown(Enum.KeyCode.LeftShift) or Input:IsKeyDown(Enum.KeyCode.RightShift)
                selectNextControl(backward,state.popupLayer)
            elseif not used and state.popupLayer and
                (e.KeyCode==Enum.KeyCode.Up or e.KeyCode==Enum.KeyCode.Down or e.KeyCode==Enum.KeyCode.Left or e.KeyCode==Enum.KeyCode.Right)
                and not Input:GetFocusedTextBox() then
                selectNextControl(false,state.popupLayer,e.KeyCode.Name)
            elseif state.nav then
                state.nav(e.KeyCode)
            end
            return
        end
        local focused=textFocus()
        if not focused and not used and win.Visible and not collapsed and
            (e.KeyCode==Enum.KeyCode.Up or e.KeyCode==Enum.KeyCode.Down or e.KeyCode==Enum.KeyCode.Left or e.KeyCode==Enum.KeyCode.Right) then
            selectNextControl(false,win,e.KeyCode.Name)
            return
        end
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
