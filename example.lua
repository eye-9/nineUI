-- LocalScript, StarterPlayerScripts
local URL = "https://raw.githubusercontent.com/eye-9/nineUI/main/NineUI.lua"
local module = game:GetService("ReplicatedStorage"):FindFirstChild("NineUI")
local env = _G
if type(getgenv)=="function" then
    local ok,sharedEnv=pcall(getgenv)
    if ok and type(sharedEnv)=="table" then env=sharedEnv end
end
local UI
if module and module:IsA("ModuleScript") then
    UI = require(module)
else
    local cache = env.NineUI_Cache
    UI = type(cache)=="table" and cache[URL] or nil
    if type(UI)~="table" or UI.Version~="0.7.1" then UI=nil end
    if not UI then
        -- UI.Load is available only after the first copy of the module is loaded.
        assert(type(loadstring)=="function","Install NineUI in ReplicatedStorage or use a runtime with loadstring")
        local chunk,reason = loadstring(game:HttpGet(URL),URL)
        assert(chunk,reason)
        UI = chunk()
        assert(type(UI)=="table" and type(UI.CreateWindow)=="function","URL did not return a NineUI module")
        if env~=_G then
            if type(env.NineUI_Cache)~="table" then env.NineUI_Cache={} end
            env.NineUI_Cache[URL] = UI
        end
    end
end
local previous = env.ExampleWindow
if previous and not previous:IsDestroyed() then previous:Destroy() end
local window = UI.CreateWindow({
    ID="example", DeferOpen=true, AnimationSpeed=1,
    Notifications={Side="Right",Vertical="Bottom",Limit=3,Duration=4}, Title="Audio Lab", Language="ru", Theme="Midnight",
    Translations={Audio="Звук", Music="Музыка", Volume="Громкость", Enabled="Включить",
        Output="Выход", Speakers="Динамики", Headphones="Наушники", Help="Справка",
        Reset="Сброс", Close="Выгрузить", ["Enable music first"]="Сначала включите музыку"}
})
env.ExampleWindow = window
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
window:OnUnload(function()
    if env.ExampleWindow==window then env.ExampleWindow=nil end
end)

local ready,reason=window:Start()
if ready then window:Notify("NineUI  /  "..UI.Version,3,"Success")
elseif not window:IsDestroyed() then warn(reason) end
