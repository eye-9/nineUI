-- LocalScript, StarterPlayerScripts
local UI = require(game:GetService("ReplicatedStorage"):WaitForChild("NineUI"))
local window = UI.CreateWindow({
    ID="example", DeferOpen=true, AnimationSpeed=1,
    Notifications={Side="Right",Vertical="Bottom",Limit=3,Duration=4}, Title="Audio Lab", Language="ru", Theme="Midnight",
    Translations={Audio="Звук", Music="Музыка", Volume="Громкость", Enabled="Включить",
        Output="Выход", Speakers="Динамики", Headphones="Наушники", Help="Справка",
        Reset="Сброс", Close="Выгрузить", ["Enable music first"]="Сначала включите музыку"}
})
local main = window:Tab("Audio")
local music = main:Section("Music")
local enabled = music:Toggle("Enabled",true):Id("music.enabled")
local volume = music:Slider("Volume",0,100,1,65,function(n)
    print("Volume",n)
end):Id("music.volume"):DependsOn(enabled,true)
music:Dropdown("Output",{"Speakers","Headphones"},"Speakers")
music:Button("Reset",function() music:Reset() end)
local ui = main:Section("NineUI")
ui:Segmented("RU / EN",{"RU","EN"},"RU",function(lang)
    window:SetLanguage(string.lower(lang))
end)
ui:Dropdown("Theme",UI.Themes,"Midnight",function(name) window:SetTheme(name) end)
ui:Button("Close",function() window:RequestUnload() end)
window:Tab("Help",function(tab)
    tab:Section("NineUI"):Paragraph("K  /  Ctrl+K  /  Ctrl+Z  /  Ctrl+Y")
end)
local link=script.Destroying:Connect(function() window:Destroy() end)
window:OnUnload(function() link:Disconnect() end)

local ready,reason=window:Start()
if ready then window:Notify("NineUI  /  "..UI.Version,3,"Success")
else warn(reason) end
