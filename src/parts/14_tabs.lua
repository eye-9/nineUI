    function api:Tab(name,builder,options)
        if type(builder)=="table" then options=builder; builder=nil end
        assert(builder==nil or type(builder)=="function","Expected a tab builder")
        options=options or {}
        if options.Icon~=nil then
            assert(type(options.Icon)=="string" and table.find(UI.Icons,string.lower(options.Icon)),"Unknown tab icon")
        end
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
            api:HideHome()
            state.filter,state.localOnly,state.focus=nil,nil,nil
            local changedPage=page~=active
            if changedPage and state.tabFade then state.tabFade:Destroy(); state.tabFade=nil end
            active=page
            page:Build()
            if layout then layout() end
            stars=false
            search.Text=""
            content.CanvasPosition=Vector2.zero
            refresh()
            if changedPage and motion then
                local fade=createBlock("Frame",body,content.Size,content.Position,palette[1])
                fade.BackgroundTransparency=.88
                fade.ZIndex=35
                fade.Active=false
                state.tabFade=fade
                local tween=Tween:Create(fade,TweenInfo.new(.16,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{BackgroundTransparency=1})
                tween.Completed:Once(function()
                    if state.tabFade==fade then state.tabFade=nil end
                    fade:Destroy()
                end)
                tween:Play()
            end
        end
        function page:SetPreview(builder,width,options)
            assert(builder==nil or type(builder)=="function","Expected preview builder")
            if self.Preview then self.Preview:Destroy(); self.Preview=nil end
            if builder then
                local holder=block("Frame",tabPreviewHost,UDim2.fromScale(1,1))
                holder.Visible=false
                self.Preview=holder
                self.PreviewWidth=math.clamp(width or 180,120,280)
                self.PreviewFullHeight=type(options)=="table" and options.FullHeight==true
                local ok,err=pcall(builder,holder)
                if not ok then holder:Destroy(); self.Preview=nil; warn("NineUI preview: "..tostring(err)) end
            end
            if layout and active==self then layout() end
        end
        page.Button=caption(tabs,name,px(math.max(76,#name*8+22),31),nil,panel,function()
            if page.Moving or os.clock()<(page.IgnoreUntil or 0) then return end
            page:Select()
        end)
        page.Button.LayoutOrder=2*(#pages+1)
        if options.Icon then
            page.Icon=UI.CreateIcon(page.Button,options.Icon,surfaceTextColor(2),16)
            page.Icon.Position=px(7,7)
            page.IconLabel=caption(page.Button,tr(name),rect(1,-31,1,0),px(27,0))
            page.IconLabel.TextXAlignment=Enum.TextXAlignment.Left
            page.Button.Text=""
        end
        handle(page.Button,function(p) return arrange(page,true,p) end)
        table.insert(pages,page)
        active=active or page
