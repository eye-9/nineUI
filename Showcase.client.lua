-- Run as a LocalScript or with a client runtime that supports loadstring.
local UI
local module=game:GetService("ReplicatedStorage"):FindFirstChild("NineUI")
if module and module:IsA("ModuleScript") then
    UI=require(module)
else
    local url="https://raw.githubusercontent.com/eye-9/nineeyes/main/NineUI.lua"
    local chunk,reason=loadstring(game:HttpGet(url),url)
    assert(chunk,reason)
    UI=chunk()
end

local window=UI.CreateWindow({Title="NineUI Showcase",Theme="Carbon",DeferOpen=true})
window:AddStandardButtons({About={Creator="NineUI contributors",Repository="eye-9 / nineeyes"}})
window:SetAnimatedBorders(true)

local main=window:Tab("Overview")
local appearance=main:Section("Appearance",{Responsive=true})
appearance:Toggle("Animations",true,function(v) window:SetAnimations(v) end)
local colors=appearance:Subsection("Colors")
colors:ColorPicker("Accent",Color3.fromRGB(222,222,222),function(v) window:SetAccent(v) end)
colors:Stepper("Columns",1,3,1,3,function(v) window:SetColumns(v) end)

local cards=main:Section("Tabbed section")
local tabs=cards:TabSections({"Controls","Input"})
tabs.Controls:Dial("Volume",0,100,1,35)
tabs.Controls:Slider("Scale",50,150,5,100)
tabs.Input:Tags("Labels",{"Interface","Preview"})
tabs.Input:Input("Name","Example")

local monitor=main:Section("Status"):Floatable()
monitor:Label("This section can be detached and moved independently.")
monitor:Button("Notify",function() window:Notify("Showcase ready",3,"Success") end)

local lists=window:Tab("Lists"):Section("Virtual list")
local entries={}
for i=1,1000 do entries[i]="Item "..i end
lists:VirtualList("Select an item",entries,{Height=240},function(_,index)
    window:Notify("Selected item "..index,2,"Info")
end)
window:Start()
return window
