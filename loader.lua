local URL = "https://raw.githubusercontent.com/eye-9/nineUI/main/NineUI.lua"
local env = _G
if type(getgenv)=="function" then
    local ok,sharedEnv=pcall(getgenv)
    if ok and type(sharedEnv)=="table" then env=sharedEnv end
end
assert(type(loadstring)=="function","NineUI loader requires loadstring in this runtime")
if type(env.NineUI_Cache)~="table" then env.NineUI_Cache={} end
local UI=env.NineUI_Cache[URL]
if not UI then
    local chunk,reason=loadstring(game:HttpGet(URL),URL)
    assert(chunk,reason)
    UI=chunk()
    assert(type(UI)=="table" and type(UI.CreateWindow)=="function","URL did not return a NineUI module")
    env.NineUI_Cache[URL]=UI
end

local previous = env.NineUI_Window
if previous and not previous:IsDestroyed() then previous:Destroy() end

local w = UI.CreateWindow({
    ID="loader", Title="NineUI Loader", Key=Enum.KeyCode.RightShift,
    Theme="Midnight", Language="ru", AutoCleanup=true
})
env.NineUI_Window = w
w:OnUnload(function()
    if env.NineUI_Window==w then env.NineUI_Window=nil end
end)
w:Tab("Main"):Section("Demo"):Toggle("Enabled",true,function(v) print(v) end):Id("loader.enabled")

local ok,err = w:Start()
if ok then
    w:Mount("loader.status",function(scope,window)
        scope:Delay(0,function()
            window:Notify("Loaded "..UI.Version,3,"Success")
        end)
    end)
elseif not w:IsDestroyed() then
    warn(err)
end
