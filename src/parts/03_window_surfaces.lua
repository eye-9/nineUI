    -- Clip each y = intercept - x segment to the actual rectangle.
            for intercept=0,width+height,32 do
                local x1=math.max(0,intercept-height)
                local x2=math.min(width,intercept)
                local length=(x2-x1)*math.sqrt(2)
                if length>0 then
                    local mid=(x1+x2)/2
                    line(length+2,1,mid,intercept-mid,-45)
                end
            end
        end
    end
    function api:SetBackgroundPattern(name)
        assert(name=="None" or name=="Grid" or name=="Diagonal" or name=="Vertical" or name=="Horizontal","Unknown background pattern")
        patternName=name
        rebuildPattern()
    end
    patternLayer:GetPropertyChangedSignal("AbsoluteSize"):Connect(rebuildPattern)
