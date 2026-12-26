-- NineUI 0.8.20 | Runtime module bootstrap
-- The installer and every module are pinned to the same immutable release tag.
local VERSION="0.8.20"
local MODULE_ROOT="https://raw.githubusercontent.com/eye-9/nineUI/v0.8.20/src/modules/"
local API_URL="https://raw.githubusercontent.com/eye-9/nineUI/main/NineUI.lua"
local env=_G
if type(getgenv)=="function" then
    local ok,shared=pcall(getgenv)
    if ok and type(shared)=="table" then env=shared end
end
if type(env.NineUI_Cache)~="table" then env.NineUI_Cache={} end
if type(env.NineUI_ModuleCache)~="table" then env.NineUI_ModuleCache={} end
local uiKey="NineUI:"..VERSION
local cached=env.NineUI_Cache[uiKey]
if type(cached)=="table" and cached.Version==VERSION then return cached end
assert(type(loadstring)=="function","NineUI modular loader requires loadstring in this runtime")
local function loadModule(name)
    local key=VERSION..":"..name
    local cachedModule=env.NineUI_ModuleCache[key]
    if type(cachedModule)=="function" then return cachedModule end
    local url=MODULE_ROOT..name..".lua"
    local requested,source=pcall(function() return game:HttpGet(url) end)
    assert(requested and type(source)=="string" and #source>0,
        "NineUI could not download module "..name..": "..tostring(source))
    local compiled,chunk,compileError=pcall(loadstring,source,"@NineUI/"..name)
    assert(compiled and type(chunk)=="function",
        "NineUI could not compile module "..name..": "..tostring(compileError or chunk))
    local ran,installer=pcall(chunk)
    assert(ran and type(installer)=="function",
        "NineUI module "..name.." did not return an installer: "..tostring(installer))
    env.NineUI_ModuleCache[key]=installer
    return installer
end
local core=loadModule("Core")
local created,UI,ctx=pcall(core)
assert(created and type(UI)=="table" and type(ctx)=="table",
    "NineUI Core module failed to initialize: "..tostring(UI))
for _,name in ipairs({"Window","Demo","AvatarPreview","Overlay","Components"}) do
    local installed,reason=pcall(loadModule(name),UI,ctx)
    assert(installed,"NineUI module "..name.." failed to initialize: "..tostring(reason))
end
UI.Version=VERSION
UI.Modules={"Core","Window","Demo","AvatarPreview","Overlay","Components"}
env.NineUI_Cache[uiKey]=UI
env.NineUI_Cache[API_URL]=UI
return UI
