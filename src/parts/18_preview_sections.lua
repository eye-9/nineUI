        function page:PreviewSection(title,parent)
            assert(typeof(parent)=="Instance" and parent:IsA("GuiObject"),"Expected preview container")
            local section=self:Section(title)
            section.InPreview=true
            section.Frame.Parent=parent
            section.Frame.Size=UDim2.new(1,0,0,0)
            section.Frame.Position=UDim2.new()
            section.Frame.AutomaticSize=Enum.AutomaticSize.Y
            if section.ResizeGrip then section.ResizeGrip:Destroy(); section.ResizeGrip=nil end
            if section.StarButton then section.StarButton.Visible=false end
            if section.GripButton then section.GripButton.Visible=false end
            section.Header.Size=UDim2.new(1,0,0,38)
            requestSectionLayout()
            return section
        end
        if active==page then page:Build() end
        translate()
        schedule()
        return page
    end
