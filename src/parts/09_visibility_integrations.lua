    -- A separate launcher keeps the game HUD untouched when the window is hidden.
    mini=block("TextButton",root,px(48,48),rect(1,-68,1,-68),panel,10)
    mini.Name="MenuLauncher"; mini.Text=""; mini.Visible=false; mini.ZIndex=30
    make("UIStroke",mini,{Color=accent,Thickness=1,Transparency=.35})
    local miniLabel=block("TextLabel",mini,UDim2.fromScale(1,1))
    miniLabel.Text=string.upper(string.sub(opts.Title or "N",1,1))
    miniLabel.TextColor3=surfaceTextColor(2); miniLabel.Font=Enum.Font.GothamBold
    miniLabel.TextSize=22; miniLabel.ZIndex=31
    miniClose=block("TextButton",root,px(20,20),rect(1,-34,1,-76),field,6)
    miniClose.Text="×"; miniClose.Font=Enum.Font.GothamBold; miniClose.TextSize=21
    miniClose.TextColor3=surfaceTextColor(3); miniClose.Visible=false; miniClose.ZIndex=32
    mini.MouseEnter:Connect(function() miniClose.Visible=true end)
    mini.MouseLeave:Connect(function()
        task.delay(.18,function()
            if mini.Parent and not mini:GetAttribute("CloseHover") then miniClose.Visible=false end
        end)
    end)
    miniClose.MouseEnter:Connect(function() mini:SetAttribute("CloseHover",true) end)
    miniClose.MouseLeave:Connect(function()
        mini:SetAttribute("CloseHover",false); miniClose.Visible=false
    end)
    mini.Activated:Connect(function() api:SetVisible(true) end)
    miniClose.Activated:Connect(function()
        api:SetVisible(false)
        api:Notify((lang=="ru" and "Меню скрыто. Открыть: " or "Menu hidden. Open with: ")..menuKey.Name,4,"Info")
    end)
    local minimize=caption(win,"−",px(34,30),rect(1,-82,0,7),panel,function()
        api:SetVisible(false)
        mini.Visible=true
        api:Notify((lang=="ru" and "Меню свёрнуто. Нажми на значок или " or "Menu minimized. Click the icon or press ")..menuKey.Name,4,"Info")
    end)
    minimize.TextSize=36; minimize.Font=Enum.Font.GothamBold
    minimize.Visible=not opts.FixedWindow
    local windowClose=caption(win,"×",px(34,30),rect(1,-42,0,7),panel,function()
        if type(opts.OnClose)=="function" then opts.OnClose(api) else api:RequestUnload() end
    end)
    windowClose.TextSize=36
    windowClose.Font=Enum.Font.GothamBold
    boldCross(windowClose)
    local integrations,integrationOrder={},{}
    local function detachIntegration(entry)
        entry.active=false
        integrations[entry.id]=nil
        local index=table.find(integrationOrder,entry)
        if index then table.remove(integrationOrder,index) end
        for _,connection in ipairs(entry.connections) do safe(connection.Disconnect,connection) end
        local current=coroutine.running()
        for thread in pairs(entry.tasks) do
        