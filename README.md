# NineUI

A reusable Luau interface library for Roblox scripts.

Current version: **0.8.32**. Mannequin preview panels use a theme-aware gradient and can be rotated by dragging. The page backdrop and subtab sidebar align to the current header and footer edges. The top tab header, full-height subtab sidebar, lower toolbar and section cards use a more visible static vertical gradient that follows the active palette. The cool graphite content background and grid extend to the top edge of the footer. Section cards retain their normal panel color underneath the gradient, and the header and footer gradients render as continuous surfaces. Background image fields accept numeric IDs, `rbxassetid://` values and common Roblox asset URLs; the default opacity is 30%. Section gradients are very subtle and follow the selected accent. Header backgrounds round only the upper corners and footer backgrounds round only the lower corners. Preview host and sidebar surfaces remain square; individual controls keep their own shapes. Code-defined secondary tabs use a square, full-height sidebar on the left. A center-edge arrow collapses it to centered first-letter labels; primary and secondary tab text uses a stronger weight, with no tab icons or stacked outlines. Unselected subtab labels use a dimmer text while the selected label keeps its accent emphasis. Favorites uses the full content width. Selected subtabs use larger bold labels and other subtabs scale smoothly on hover. The title has a more visible hover and the collapse arrow is drawn at 18 × 22 pixels. The sidebar stops before any page preview pane. Pages add these tabs with `page:SubTabs(...)`; optional `SetSubTabFilter` callbacks show only sections assigned to the active subtab. There is no runtime tab creation control. Avatar preview stages have rounded corners, a subtle outline and a static gradient derived from the palette. Dragged config previews use ScreenGui-relative mouse coordinates, so the grabbed point stays under the cursor. Ordinary clicks still select rows. Drag previews animate and show a live insertion marker. Pass `Reorder = function(names) ... end` in the config manager options to persist order in an external store. Avatar preview viewports use independent cameras for reliable rendering. Toggle labels wrap to the available width and grow their rows when needed. Section resize grips stay attached to the card's lower-right corner during drag and layout changes. Bottom toolbar actions are centered vertically in the footer strip. Notification icons animate by type and become static exclamation marks when animations are disabled. The config manager uses a searchable, recessed config list and a right preview panel, with neon selected names, aligned list states and subtle outlined actions.

## Navigation and appearance

- Set `{Fixed=true}` in `page:Section(title, options)` to remove resize and drag controls from a section.
- Use `page:SetPreviewVisible(false)` to hide a preview and release its column. Pass `true` to restore it with its existing content.
- `window:OnAppearanceChanged(callback)` coalesces appearance changes and returns an unsubscribe function. Read `window:GetAppearance()` inside the callback.
- `UI.ThemeColors(name)` returns a fresh array of background, panel, input and accent colors. Pass an optional palette and classic neon flag as the third and fourth arguments of `window:SetTheme(name, transition, colors, classic)`.
- `window:GetUITimings()` reports synchronous elapsed milliseconds for opening, home, tabs, subtabs, refresh and layout. Pass `true` to reset after reading. These nested timings exclude deferred work and GPU rendering. Set `Diagnostics=true` in the window options to print samples.

## Visibility and background work

- `window:IsShowing(guiObject)` checks the object and its ancestors, including the screen GUI. Omit the argument for the window. It does not test clipping or overlap.
- `window:WatchVisibility(guiObject, callback)` calls the callback immediately with a boolean, then on visibility changes. Call the returned function to unsubscribe.
- `window:Every(callback, guiObject)` pauses while the object or one of its parents is hidden. The owner defaults to the window.
- Overlay options accept an optional `OnLayout(group)` callback to invalidate cached bounds.

## Section layout

Use ordinary sections for independently movable cards. Their heights follow their contents.
For custom controls, use `control:SetHeight(pixels)` to update the row height.

## Secondary tabs

Secondary tabs are declared in code. Assign section identifiers before creating the strip, then use a filter to control which cards are visible:

```lua
local page = window:Tab("Customization")
local localPlayer = page:Section("Avatar visibility")
local world = page:Section("Lighting / Skybox")
local tabs = page:SubTabs({
    {Id="Local Player", Label="Local Player"},
    {Id="World", Label="World"},
})
tabs:SetCollapsed(false)
page:SetSubTabFilter(function(section)
    return section == localPlayer or section == world
end)
tabs:OnChanged(function(id, previous)
    print("Secondary tab:", previous, "->", id)
end)
```

## Performance and developer tools

```lua
local window = UI.CreateWindow({
    Title = "Example", DeferOpen = true, LazyTabs = true, TabIndicator = true,
})
window:SetCardVirtualization(true, 180) -- optional overscan in pixels
window:Tab("Main", function(page)
    local section = page:Section("Status")
    local level = section:Stepper("Level", 0, 10, 1, 3)
    level:Aliases({"strength", "уровень"}):Tooltip("Current level")
    level:Validate(function(v) return v <= 8, "Maximum is 8" end)
    level:OnChanged(print)
    section:Meter("Memory", 62, 0, 100, {Unit = "%"})
    section:Chart("History", {1, 3, 2}):SetUpdateRate(15)
    section:ColorPicker("Accent", Color3.fromRGB(90, 160, 240))
    section:SplitButton("Run", function() print("Run") end, {
        {"Details", function() print("Details") end},
    })
end)
window:Start()
```

LazyTabs defers **builder functions** until a tab is selected. Controls
created directly on a page remain eager. Searching all tabs and exporting or
importing a config build all tabs. Use BuildAll() to prewarm them.
Card virtualization parks off-screen sections under a hidden parent. It keeps
their instances and values in memory, and restores them on scroll. Nested and
floating sections follow their parent or remain floating. Test with your own
custom controls before enabling it in production.

Graphs update at up to 30 Hz by default. SetUpdateRate(0) disables throttling.
Search caches results per query and supports approximate spelling and
per-control Aliases(). Tooltip() includes the control's default value when
available. SetPalette({Color3, ...}) on a color picker replaces its preset
swatches (up to 12 colors).

Bound controls support OnChanged(fn), OnHover(fn), OnFocus(fn), Validate(fn),
SetState("Enabled" | "Disabled" | "Loading") and Destroy(). A validator returns
false and an optional error message to reject a value. Silent sets can update
disabled controls. Window:Batch(fn) groups layout refreshes. Inspect(),
ShowInspector(), CheckKeybind(key) and GetPerformanceStats() expose diagnostics.
RegisterComponent(name, factory) adds a factory callable as
section:Component(name, ...). Prompt(title, initial, callback) and
CommandPalette({{label, callback}, ...}) open input and command dialogs.

Profiles saved with SaveProfile retain creation and modification timestamps
in their JSON metadata. GetProfileMetadata(name) returns these Unix times.
For a custom config backend, pass Metadata = function(name) return
{createdAt = unixTime, modifiedAt = unixTime} end to ShowConfigManager.
Existing profiles acquire timestamps on their next save.

## Interface showcase

Run `Showcase.client.lua` in a Roblox client environment to explore the
components interactively.

## Optional landing page

Configure a landing page before starting the window. It opens first and can
be reopened by clicking the window title. Normal tabs remain available.

```lua
local window = UI.CreateWindow({Title = "My menu", DeferOpen = true})
window:ConfigureHome({
    Title = "My menu",
    Subtitle = "A customizable interface",
    Description = "A short description of this project.",
    Creator = "Your name",
    Version = "1.0",
    OpenTab = "Main",
    ActionText = "Open Main",
})
window:Tab("Main"):Section("General"):Toggle("Enabled", false)
window:Start()
```

Set `OpenOnStart = false` to keep the current tab on startup. Use
`window:ShowHome()` to reopen the page and `window:HideHome()` to hide it.
The page shows the script creator and version by default. Pass `Details = {{"Project", "Example"}, {"Status", "Ready"}}` to supply your own rows.

Optional `Cards` add compact two-column information cards below the details.
Each card has a stable ID and rows, and can be refreshed without rebuilding the
window:

```lua
window:ConfigureHome({
    Title = "My menu",
    Cards = {
        {ID = "server", Title = "Server", Rows = {{"Region", "EU"}, {"Players", "12"}}},
        {ID = "session", Title = "Session", Rows = {{"FPS", "144"}}},
    },
})
window:SetHomeCard("server", {{"Region", "US"}, {"Players", "18"}})
```

An optional `OnAction` callback overrides the OpenTab action. Title hover
respects the global animations setting. The page is opt-in.

## Standard buttons

One call adds the common About, Settings and Configs controls. This saves
repeating toolbar wiring in every project. Pass `false` to omit a button,
a callback to replace its action, or an options table for About and Configs.

```lua
local window = UI.CreateWindow({Title = "My interface", DeferOpen = true})
window:AddStandardButtons({
    About = {Creator = "Your name", Repository = "owner / project"},
    Settings = true,
    Configs = true,
})
local page = window:Tab("Main")
local section = page:Section("General", {Responsive = true})
section:Toggle("Enabled", false, function(value) print(value) end)
window:Start()
```

Settings opens the existing Settings page or creates one on demand. Configs
opens the config manager. To use your own handlers, pass functions instead.
Call this once per window to avoid duplicate buttons.

## Building layouts

Create windows with `UI.CreateWindow`, pages with `window:Tab`, and cards
with `page:Section`. Controls are created on the section. Existing layout
options such as Span, Width and Shape remain available.

```lua
local section = page:Section("Appearance", {Responsive = true})
local colors = section:Subsection("Colors")
colors:ColorPicker("Accent", Color3.fromRGB(180, 210, 255), print)

local groups = section:TabSections({"General", "Advanced"})
groups.General:Toggle("Enabled", true, print)
groups.Advanced:Stepper("Count", 1, 10, 1, 3, print)

local monitor = page:Section("Monitor"):Floatable()
monitor:Label("Session status")
-- monitor:Float() detaches it; monitor:Dock() returns it to the page.
```

Nested sections stay inside their parent. Section tabs show one child at a
time. Only top-level sections can float. Responsive controls stack their
labels and inputs when space is limited. For an individual control use
`control:Responsive(breakpoint)`, where the breakpoint is in pixels.

## Controls and navigation

```lua
section:Stepper("Count", 0, 20, 1, 5, print)
section:Dial("Volume", 0, 100, 1, 35, print)
section:Tags("Labels", {"Audio", "UI"}, print)
local list = section:VirtualList("Items", {"One", "Two"}, {
    Height = 140, RowHeight = 28,
}, function(value, index) print(value, index) end)
list:SetItems({"Three", "Four"})
window:SetAnimatedBorders(true)
```

The virtual list reuses visible rows for large collections. Use the arrow
keys or Tab to move among registered controls and Enter to activate buttons.
Animated borders are optional and respect `window:SetAnimations(false)`.
Use `UI.ContrastRatio(colorA, colorB)` to measure the contrast of two
Color3 values. The library chooses contrasting text for its own surfaces.

The complete runnable example is [Showcase.client.lua](Showcase.client.lua).
It includes nested sections, section tabs, floating cards and a 1,000-row list.
Use `require` with a ModuleScript in Studio. In a runtime that supports HTTP
and loadstring, the example can load the published library directly.

## About and appearance

Use window:ShowAbout({Creator="Your name", Repository="owner / project",
OnGitHub=function() end, OnDiscord=function() end}) to open a fixed About panel.
The panel displays the loaded library's version and release notes automatically.

By default, Start opens a compact release notice once for each new library version. The notice uses a local version marker when file APIs are available and falls back to the shared executor environment. Set ReleaseNotice = false for utility windows that should not show it.
Set HideTabs=true and HideToolbarControls=true when creating a settings window.
Use window:StyleNeonText(label) for a white animated text highlight. Global
animations can be disabled with SetAnimations(false). Use the config icon for
a letter C. SetBackgroundPattern("Grid") enables the grid pattern.

## Fixed windows and startup

Set FixedWindow=true to prevent moving or resizing a window. Set StartupSound=true
to play the startup cue. SetAnimations(false) also disables animated tab fades.
The default notification cue uses the Roblox Creator Store audio asset 12221990.

## Interface

Drag a tab or a section's dotted handle to reorder it. Dragging begins after six pixels of movement and the highlighted area shows the insertion point. Escape, losing focus, or releasing outside the allowed area cancels the move. Section dragging is disabled while search, favorites, or filters are active. Export saves the order. Use unique tab and section names. The resize grip has a 28 by 28 pixel hit area.

Use `DeferOpen=true` and call `Start` after defining tabs to build the interface before opening it. Without Start, tab builders remain lazy by default. The demo calls Start itself. A spinner and progress bar appear after the window frame is created. Each stage has equal weight. Initialization functions can yield and must return or raise an error. On failure Start returns false and the error, and the window remains hidden. Destroy it before creating another one.

```lua
local w = UI.CreateWindow({
    Title="Settings", DeferOpen=true, AnimationSpeed=1.15,
    BorderColor=Color3.fromRGB(142,150,178), BorderWidth=2,
    Notifications={Side="Left",Vertical="Top",Limit=3,Duration=4,Width=340,Margin=16}
})
local group=w:Tab("Main"):Section("Display")
group:Toggle("Motion",true,function(v) w:SetAnimations(v) end)
local ready,err=w:Start({
    {"Profile",function() --[[ Load project data here. ]] end}
})
if ready then w:Notify("Ready",3,"Success") else warn(err) end
w:SetNotifications({Side="Right",Vertical="Bottom"})
```

SetAnimationSpeed accepts values from 0.5 to 2. SetBorder(color,width) changes the border color and thickness. SetNotifications updates only the fields supplied. Side is Left or Right, Vertical is Top or Bottom, Limit is 1–6, and Duration is in seconds. NotificationPosition is also available. Set Notifications.SoundEnabled to true to play a notification sound. SoundId and SoundVolume can be supplied to customize it. SoundEnabled controls notification audio and defaults to true.

## Loading in an executor

Paste this example into an executor script. Replace the callback bodies with your own functions.

```lua
local url = "https://raw.githubusercontent.com/eye-9/nineeyes/main/NineUI.lua"
local source = game:HttpGet(url)
local chunk, err = loadstring(source, url)
assert(chunk, err)
local UI = chunk()

local window = UI.CreateWindow({
    ID = "my-script",
    Title = "My Script",
    Theme = "Midnight",
    Language = "en",
    DeferOpen = true
})
local section = window:Tab("Main"):Section("Controls")

local function setFeature(enabled)
    print("Feature enabled:", enabled)
    -- Add your own logic here.
end

section:Toggle("Feature", false, setFeature)
section:Button("Run", function()
    print("Button pressed")
    -- Add your own function here.
end)

local ok, reason = window:Start()
if not ok then warn(reason) end
```

The executor must support `game:HttpGet`, `loadstring`, and the Roblox client API. K shows or hides the window. Use `window:Mount` and `window:OnUnload`, described below, to clean up your own connections and tasks. See loader.lua for another runnable example.

## Loading in Roblox Studio

Call `UI.Demo()` explicitly after loading the library to see the demo.

For your own project, create a NineUI ModuleScript in ReplicatedStorage and paste the contents of NineUI.lua into it. Place Example.client.lua in a separate LocalScript in StarterPlayerScripts. The example prints the volume value and does not control game audio.

```lua
local UI = require(game.ReplicatedStorage:WaitForChild("NineUI"))
local w = UI.CreateWindow({ID="sample",Title="Settings",Language="en",Theme="Iris"})
local section = w:Tab("Audio"):Section("Audio")
section:Slider("Volume",0,100,1,50,print):Id("audio.volume")
```

Creating another window with the same ID destroys the previous one. When another copy of the module is loaded, it also removes the matching ScreenGui by default. Pass `AutoCleanup=false` to disable that behavior, or `AutoCleanup=true` to enable name-based cleanup for a window without an ID. Give multiple windows different keys.

K toggles visibility. The search and favorites buttons sit in a separate bottom toolbar beneath the scrolling content. The magnifying-glass button opens search, and tabs scroll horizontally within their strip. Ctrl+K searches all tabs and Ctrl+F limits the search to the current tab. Enter runs a single matching action. Escape closes a popup or clears a filter. Ctrl+Z and Ctrl+Y navigate history. Tab and Shift+Tab select controls, and Ctrl+Page Up or Ctrl+Page Down changes tabs. Ctrl+S saves the selected profile or 01. F1 opens a Help tab when present. Right-click a control to reset or favorite it. Closing the window requests confirmation. To use Right Shift for the menu, pass `Key=Enum.KeyCode.RightShift`. The menu key is reserved.

## Project integration

- CreateWindow accepts Parent, ID, Title, Width, Height, Key, Accent, Columns, Compact, Animations, Theme, Language, Translations, Snap, Store, and Fetch. Labels use stable English keys. Supply Russian translations through Translations. Missing translations fall back to the key.
- Tab(name, builder) returns a tab with Select(), Build(), and Section(name). The lazy builder receives the tab. The first tab is created immediately. Search, favorites, and export can build all tabs.
- Create a section with `tab:Section("Title", {Width="Full", Shape="Round"})` to span the content width. Width also accepts Column, while Shape accepts Square, Soft, or Round. Use `Span=2` for two columns and `MinHeight=120` for a minimum height. Sections share one scroll area and may appear anywhere in the layout. `section:SetLayout(options)` updates these properties, and `section:Pin(true)` places a section before unpinned sections.
- Drag the lower-right section grip to adjust its width and minimum height. Automatic placement fills available columns and balances their heights. Lock layout to disable dragging and resizing. The scrollbar thumb and slider handles expand while held.
- The window border color and width also apply to component outlines. Change them with `SetBorder(color, width)` or the appearance settings.
- Section supports Toggle, Checkbox, Slider, RangeSlider, NumberInput, Dropdown, MultiDropdown, Segmented, RadioGroup, SubTabs, Input, TextArea, ColorPicker, Keybind, Button, ConfirmButton, ButtonGroup, DualToggle, InlineColorPicker, and InlineKeybind. Pass a {min,max} table for ranges, string arrays for choices, and an array of selected strings for multiple selection. Use :DependsOn(control,expected) for conditional controls. Multiple conditions are combined with AND.
- Label, Paragraph, CodeBox, ProgressBar, Graph, List, Table, Image, Avatar, Spinner, Separator, Status, Badge, and Breadcrumbs display data. Table spaces its rows. SubTabs and RadioGroup use Segmented. Use DependsOn for conditional content. Custom(label,height,builder) passes a container and control to the builder. A function returned by the builder runs on unload.
- Dropdown and MultiDropdown support SetOptions(options, silent) to replace available choices. Keybind accepts nil or "None" for an unbound key and rejects conflicts when assigning keys. Existing configs with duplicate keys still load and report a warning. Press Backspace while assigning a key to clear it. Pass {Hold=true} as the fourth argument to receive (pressed,key) on press and release.
- Value controls support Get(), Set(value,silent), Id(key), Reset(), and Transient(). Do not modify the array returned by Get() in place. Pass a new array to Set(). Tooltip(message) adds a description. ColorPicker accepts Color3. OnAlpha(fn) and SetAlpha(0..1) control opacity. Sections support Pin, Focus, Accordion, and Reset.
- Appearance methods include SetTheme, SetAccent, Surface, SetFont, SetScale, SetGeometry, SetStyle, SetPerformance, Gradient, and PreviewTheme. PreviewTheme returns a rollback function. Quality, Balanced, and Potato affect the frequency of Every and animation behavior. Every(fn) returns a stop function. Avoid heavy work in pointer-movement handlers.
- SortableTable(label,columns,rows) supports SortBy(column,ascending) and GetRows(). EventLog(label,limit) supports Append, Clear, and GetEvents. Section:DisableToggles() returns a function that restores toggles it disabled.
- AddSettingsPage(name) adds an optional page for appearance, language, gradients, watermark, notifications, and diagnostics. Call page:Refresh() after changing these values externally. PreviewThemeWithConfirmation(name) displays a temporary theme with Keep and Revert actions.
- UI.GetCapabilities() reports whether HTTP, dynamic code, shared environment, file, drawing, and FPS APIs are present. Presence does not guarantee that the runtime permits each operation. Window:ShowDiagnostics() displays counters and recent recorded callback errors.
- Watermark(enabled,text), DynamicWatermark(provider,seconds), and SetWatermarkStyle(spec) display custom metrics. Notify(text,seconds,kind,action) supports Info, Warning, Error, and Success. Other window methods include Confirm(title,body,callback,yes), RequestUnload(), Destroy(), OnUnload(fn), Diagnostics(), and IsDestroyed(). Release application resources through OnUnload.

## Appearance and layout

Use `SetBackgroundPattern("None" | "Grid" | "Diagonal")` for subtle procedural backgrounds. `SetBackgroundImage("123456", 0.08)` accepts a Roblox image asset ID and opacity from 0 to 1. Pass an empty string to remove it. Both settings are included in window configs. The sample backgrounds are in `assets/backgrounds`.

Use `ShowConfigManager({List=list, Save=save, Load=load, Delete=delete, Rename=rename, Duplicate=duplicate})` to connect a config popup to your own storage. Callbacks return false and an error on failure. Omit options to use the window's in-memory profiles.

GitHub and Discord glyphs are derived from [Simple Icons 14.0.0](https://github.com/simple-icons/simple-icons/tree/14.0.0). The [CC0 license](assets/brands/LICENSE.md) and original SVGs are included. Brand marks remain trademarks of their owners.

Toolbar buttons accept `{Side="Left"}` or `{Plain=true}` as their fourth argument.

Use `window:SetSidePane(350)` to reserve a left pane and return its Frame. Pass 0 to hide it. `window:GetAppearance()` returns the current colors, font, border, radius, opacity and scale for a preview. `window:AddToolbarButton(name, icon, callback)` adds a button to the right of the bottom toolbar. Built-in icons include `github` and `discord`.

```lua
local w = UI.CreateWindow({Title="Example", TabPosition="Left"})
local tab = w:Tab("Overview", {Icon="home"})
local summary = tab:Section("Summary", {Span=2, Shape="Round", MinHeight=100})
summary:Pin(true)
summary:Button("Open", function() end, {Icon="folder"})
w:SetDensity("Relaxed") -- Compact, Normal, Relaxed
w:SetThemeTransitions(true) -- also respects SetAnimations(false)
w:Surface(1, Color3.fromRGB(18, 19, 24))
w:SetTextColor(Color3.fromRGB(235, 237, 245)) -- nil restores automatic colors
w:SetSurfaceOpacity(2, 0.9) -- 1 background, 2 panels, 3 inputs
w:SaveTheme("Graphite custom")
w:ApplySavedTheme("Graphite custom")
```

SetTabPosition accepts Top or Left. SetLayout accepts Span, Width, Shape and MinHeight. Section width is capped by the available columns. `UI.Icons` lists built-in vector icons. `UI.CreateIcon(parent,name,color,size)` and `UI.SetIconColor(icon,color)` also work independently. `UI.CreateAssetIcon(parent,assetId,color,size)` displays a Roblox image asset ID directly. It does not fetch or execute code; Roblox handles the image asset.

Controls can attach compact helper text with `control:Description("A short hint")`.
Sections also provide `RichParagraph(markup, height)` for RichText copy and
`Callout(title, message, "Info" | "Success" | "Warning" | "Error")` for a
styled notice. RichParagraph accepts Roblox RichText markup from the caller.

`section:PlayerDropdown(label, initialUsername, callback, options)` uses the
existing searchable dropdown and keeps its list in sync with players joining
or leaving. The callback receives the selected username; call
`control:GetPlayer()` to resolve the current Player instance. Set
`options.IncludeLocal = true` to include the local player. The selected value
is a username string, so it remains compatible with ordinary config storage.

The built-in vector icon set includes common navigation, status, server,
player, media and action symbols such as `users`, `server`, `globe`, `heart`,
`clock`, `shield`, `bell`, `check`, `refresh`, `download`, `upload`, `play`,
`pause`, `stop`, `external-link`, `target` and `sparkles`. User supplied image
IDs can be shown with `UI.CreateAssetIcon` without adding a network code loader.

SaveTheme, ApplySavedTheme, DeleteTheme, SavedThemes, ExportTheme and ImportTheme manage custom themes. Themes are saved to the executor's filesystem when supported, otherwise they last for the current window. Optional ThemeStore(name,jsonOrNil), ThemeFetch(name), and ThemeList() window options provide custom storage. ExportTheme() exports the current theme; ExportTheme(name) exports a saved one. ImportTheme(json,name) saves an imported theme. The settings page exposes these controls. Window configs include appearance and saved theme definitions.

## Profiles and updates

Export() returns JSON using schema 1, including control values, appearance, hotkey, layout, notifications, gradient, and watermark settings. Import(json,true) suppresses ordinary value callbacks. Import validates supported fields before applying them. A callback can still fail during application, so handle errors with pcall and keep a backup before updating. Tab, section, and control names form the default ID. Preserve an old key with Id() when renaming controls. Incompatible value type changes require an application migration.

SaveProfile(name), LoadProfile(name), DeleteProfile(name), Profiles(), CopyProfile(from,to,move), Diff(name), Backup(name), and AutoSave(name) manage profiles. Profiles are kept in the window's memory by default. Supply Store(name,jsonOrNil) and Fetch(name) at window creation for persistent storage. A nil value passed to Store means deletion. The application handles storage permissions and failures. Avoid storing secrets in fields.

ShowConfigManager(options) opens the built-in profile manager. It accepts optional List, Save, Load, Delete, Rename, Duplicate, Metadata and Restore callbacks. The manager includes config search, profile metadata, and explicit load, rename, duplicate and delete actions.

Keep the files in the repository root. Before an update, run Smoke.client.lua in your project, compare a copy of an old profile, and tag a verified version. Automatic updates are not provided.

## Verification and limitations

Previous development checks used a Lua 5.4 Roblox API mock and included a profile migration from version 0.3.0. The mock passed JSON as tables. Actual JSON, fonts, input events, colors, touch, scaling, and performance require Roblox testing. Run Smoke.client.lua separately from the demo to check real serialization.

Test one, two, and three columns, dropdowns near the lower edge, color selection, Russian labels, theme changes, and unload cancellation. After confirming unload, verify that K cannot reopen the window. Repeat window creation and destruction to check cleanup.

The release does not provide automatic game metrics, complete translation of user components, or FPS measurement. External callbacks are not automatically undone.

## Dynamic loading and integrations

In a runtime with HTTP and `loadstring`, run loader.lua. It already points to the published library. The loader executes fresh source on each run. Subsequent `UI.Load(url)` calls use `getgenv().NineUI_Cache` when `getgenv` is available. In a regular Roblox LocalScript, use `require`.

```lua
local RunService = game:GetService("RunService")

local scope = window:Mount("audio", function(scope, w)
    scope:Connect(RunService.Heartbeat, updateMeter)
    scope:Spawn(watchPlayback)
    scope:Delay(1, function() w:Notify("Audio ready") end)
    scope:OnCleanup(releaseAudio)
end)

window:Unmount("audio")
```

Mount(id, init) returns a scope. IDs are unique within a window. An error in init releases registered resources and propagates to the caller. Register connections with scope:Connect, tasks with scope:Spawn and scope:Delay, and other resources with scope:OnCleanup. Use scope:Spawn for long initialization. Code that unmounts its own integration finishes its current call and can use scope:IsMounted() for cooperative cancellation.

Unmount(id) returns true when an integration is removed and false if it is already absent. When the window is destroyed, all connections and tasks are released before cleanup callbacks. Integrations are cleaned up in reverse registration order, followed by the window's OnUnload callbacks.

## Color picker

Use `window:PickColor(initialColor, onChanged, {Title = "Color"})` for the shared picker. Changes apply immediately. Close it with the top-right button. An optional `Palette` accepts up to 14 Color3 values and `OnClose` runs on dismissal. Section ColorPicker controls use the same editor.

Picker action icons are adapted from Lucide 0.468.0. Original SVGs and ISC license are in `assets/lucide`. Copy and paste use the internal color buffer, with system clipboard support when available.


## Overlays

Create an optional screen overlay independently of a window. Groups support horizontal or vertical layouts, position, scale and opacity. Text and bars can be updated independently. The editor provides drag handles, resize handles, center guides, Apply and Cancel.

```lua
local overlay = NineUI.CreateOverlay({
    Name = "MyOverlay",
    Snap = true,
    SnapDistance = 12,
    OnEditFinished = function(applied, layout)
        if applied then print(layout[1].X, layout[1].Y) end
    end,
})
local stats = overlay:AddGroup({X = .02, Y = .9, Layout = "Horizontal", Opacity = .3})
local fps = stats:AddText("FPS: 60", Color3.new(1,1,1), {Size = 13})
local hp = overlay:AddGroup({X = .45, Y = .87})
local bar = hp:AddBar(Color3.fromRGB(80,220,130), {Width = 180, Height = 8})
bar:SetProgress(.75)
fps:SetText("FPS: 75")
overlay:SetEditing(true)
-- When no longer needed:
-- overlay:Destroy()
```

Use `GetLayout()` and `SetLayout(layout)` to save and restore positions. Set `EditWhenHidden = true` on a group to make it available in the editor even when hidden. The editor's red border and guides are only shown while editing.


Overlay options include `Responsive`, `ReferenceWidth`, `ReferenceHeight`, `MoveItems`, `SafeZones` and `ShowSafeZones`. Safe zones use normalized screen coordinates and appear in the editor. Set `MoveItems = false` to move each group as a unit. `EditorStyles`, `GetStyle` and `OnStyleChanged` provide a centered style selector. `ToggleKey` accepts a key or a function returning one.

```lua
fps:SetValueColor(42, {
    {Below = 25, Color = Color3.fromRGB(245,75,75)},
    {Below = 45, Color = Color3.fromRGB(245,190,70)},
}, Color3.new(1,1,1))
```

### Optional tab previews

Use `page:SetPreview(function(parent) ... end, 180)` to reserve a right-side preview on wide windows. Pass nil to remove it. On narrow windows the preview is hidden. `UI.CreateMannequinPreview(parent)` returns a static illustration controller with `SetOptions` for sample outline, name, distance and health display. Call SetCharacter(character) to display a sanitized local avatar clone. SetOptions controls the illustrative overlays.

Background patterns include None, Grid, Vertical, Horizontal and Diagonal. Pattern colors are subtle static gradients. Drag the window using the small handle at the top center.

## Tab previews

`page:SetPreview(builder, width, {FullHeight=true})` lets the preview host use the available window height. The third argument is optional.

`CreateMannequinPreview(parent):SetOptions(options)` accepts `HighlightFill`, `HighlightOpacity` (0–1), `HighlightOutline`, `HighlightOutlineOpacity` (0–1), and `PreviewScale` (camera distance multiplier, at least 1).

## Native preview controls

Use `page:PreviewSection(title, parent)` to mount a section in a preview container. It supports the same controls and theme as `page:Section`, including `Toggle` and `Slider`. Give the parent a vertical layout to position the section below the avatar.

The mannequin preview includes a soft, unadorned gradient background.

## Layout exports and avatar materials

`window:Export({LayoutOnly=true})` exports window appearance and layout without control values. It can be passed to `window:Import`.

Mannequin preview options include `ChamsEnabled`, `ChamsMode` (`Solid`, `Original`, `Outline`), `ChamsColor`, `ChamsMaterial` and `ChamsOpacity` (0–1). Outline mode uses the highlight options.


## Runtime modules

`NineUI.lua` is the public entry point and preserves the existing API. It loads six standalone installer modules from the pinned `v0.7.1` tag, caches them per executor session and returns the assembled `UI` table. NineEyes and other client scripts still need only one request for `NineUI.lua`.

- `src/modules/Core.lua` creates the shared UI context and common helpers.
- `src/modules/Window.lua` installs window, tab, section, control, theme and notification APIs.
- `src/modules/Demo.lua` installs the demo window.
- `src/modules/AvatarPreview.lua` installs the local avatar preview.
- `src/modules/Overlay.lua` installs overlay editing.
- `src/modules/Components.lua` installs reusable component factories.

The entry point requires a client runtime with `loadstring` and `game:HttpGet`. Release module files together under a version tag, then pin NineEyes to the commit containing the entry point. `example.lua` shows loading and using the public API.

`window:SetBackgroundImage(asset, opacity, onResult)` optionally reports loaded, thumbnail, hidden, cleared or failed. Replacing an image cancels the previous request.

Added ShowPlayer(player, configure) with retry and a 3D avatar fallback for incomplete characters.

Pages with subtabs show a fixed breadcrumb with an accent marker, active subtab and fading line. It follows sidebar resizing and theme changes.
