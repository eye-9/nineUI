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
        neonMotion(false)
        if state.borderTween then safe(state.borderTween.Cancel,state.borderTween) end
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
    local function popup(anchor,width,height,onClose,closeOnly)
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
        state.closeOnly=closeOnly==true
        if not closeOnly then layer.Activated:Connect(closeFloat) end
        state.close=function()
            if onClose then onClose() end
            layer:Destroy()
        end
        return box
    end
