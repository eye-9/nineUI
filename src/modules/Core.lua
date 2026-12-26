return function()
-- NineUI 0.8.33 | Core module
local Input = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Players=game:GetService("Players")
local Tween=game:GetService("TweenService")
local JSON=game:GetService("HttpService")
local TextService=game:GetService("TextService")
local UI = {
    Version="0.8.33",
    ReleaseNotes="0.8.33\nAvatar preview gradients validate colors and titleless previews use the full stage. Sections support fixed layouts.\n\n0.8.31\nTabs reuse sidebar controls, fades and unchanged card layouts. Home cards and avatar previews follow the window palette. Optional UI timings report navigation and layout costs.\n\n0.8.30\nHidden panels pause decorative animations and timers. Window dragging skips card layout. Resizing reuses grid lines. Search and HUD updates avoid redundant work.\n\n0.8.29\nThe sidebar arrow follows the active accent in both directions.\n\n0.8.28\nAdded an optional classic cyan and violet glow for neon labels.\n\n0.8.27\nNeon headings and labels follow the active accent, including in static mode. SetNeonAccent lets secondary windows share the glow color.\n\n0.8.26\nDim the parent breadcrumb relative to the active subtab for bright neutral Carbon accents.\n\n0.8.25\nDarkened the parent tab in breadcrumbs while keeping the active subtab in the theme accent.\n\n0.8.24\nWindow disposal detaches configuration drag listeners and isolates cleanup errors so remaining unload hooks can run.\n\n0.8.23\nPages with subtabs show a fixed breadcrumb with an accent marker, active subtab and fading line. It follows sidebar resizing and theme changes.\n\n0.8.22\nAdded ShowPlayer(player, configure) with retry and a 3D avatar fallback for incomplete characters.\n\n0.8.21\nRemoved column lines and the duplicate toolbar fill. Added solid avatar cards and image loading feedback with an asset thumbnail fallback.\n\n0.8.20\nMade avatar preview backgrounds consistently visible and added drag-to-rotate to mannequin previews. Aligned the backdrop and subtab sidebar with the live header and footer bounds, and removed the stray sidebar outline.\n\n0.8.19\nRounded only the top corners of the header and only the bottom corners of the footer. Sidebars and preview backgrounds remain square.\n\n0.8.18\nRemoved rounded corners from the header, footer, preview host and sidebars while keeping individual controls unchanged.\n\n0.8.17\nMade section gradients nearly imperceptible and theme-accent aware; all chrome gradients now refresh on accent changes. Background image inputs accept Roblox asset URLs as well as IDs.\n\n0.8.16\nExtended the grid to the footer edge, added a restrained cool graphite background tint, and slightly increased grid-line visibility.\n\n0.8.15\nFixed section cards using a gradient before their base surface was initialized, and removed overlapping gradients from header and footer fillers.\n\n0.8.14\nMade the static gradients slightly more visible and added them to section cards. Increased the default background image opacity and normalized whitespace around entered asset IDs.\n\n0.8.13\nAdded subtle static gradients to the tab header, subtab sidebar and bottom toolbar.\n\n0.8.12\nSlightly darkened unselected subtab text and reduced the collapse arrow to 18 × 22 pixels.\n\n0.8.11\nUnselected subtab labels are slightly dimmer so the selected tab stands out more clearly.\n\n0.8.10\nFavorites uses the full content width. Selected subtabs use larger bold labels and other subtabs scale smoothly on hover. The title has a more visible hover and the collapse arrow is drawn at 20 × 24 pixels.\n\n0.8.9\nCentered full and collapsed subtab labels across the sidebar, narrowed it, and aligned the bottom toolbar beneath it.\n\n0.8.4\nMade the collapse button more visible and centered the first-letter labels reliably.\n\n0.8.3\nAligned the sidebar below primary navigation, removed the left gutter, and narrowed it to preserve two columns.\n\n0.8.2\nRemoved the selected subtab accent bar that could obscure its first character.\n\n0.8.1\nRemoved subtab icons, strengthened tab labels, and kept first letters visible in collapsed mode.\n\n0.8.0\nMoved secondary navigation to a full-height left sidebar with icon-only collapse.\n\n0.7.9\nCentered secondary tab groups inside the page-width strip, clear of preview panes.\n\n0.7.8\nAligned secondary tabs in a full-width tray and tightened the spacing before content.\n\n0.7.7\nAdded reusable code-defined secondary tabs with overflow arrows and section filtering.\n\n0.7.6\nRounded avatar preview stages and gave them a static neutral gray gradient with a subtle outline.\n\n0.7.5\nConverted pointer coordinates into ScreenGui space to remove the mouse-to-preview vertical offset.\n\n0.7.4\nConfig rows stay anchored to the exact mouse grab point; regular clicks still select configs.\n\n0.7.3\nAnimated the config drag preview and insertion marker. Avatar preview viewports now use independent cameras for reliable rendering.\n\n0.7.2\nAdded drag-to-reorder config rows with a floating preview and insertion marker. Row presses are captured directly and pointer tracking continues while held. Integrations can persist order through the Reorder callback.\n\n0.7.1\nFixed release-notice startup in the modular Window installer.\n\n0.7.0\nSplit NineUI into standalone runtime modules loaded by the small NineUI.lua entry point.\n\n0.6.72\nSplit the source into ordered development parts with a deterministic single-file release build.\n\n0.6.71\nAdded type-specific animated notification icons. They become static exclamation marks when animations are disabled.\n\n0.6.70\nCentered the bottom toolbar buttons vertically in the full footer strip.\n\n0.6.69\nImproved subtle outlines on config actions so their edges remain visible against the panel.\n\n0.6.68\nAligned config rows and empty-state text, applied neon styling to the selected config name, and outlined all primary config actions.\n\n0.6.67\nFixed config search alignment and refined the recessed list and primary load action to match the intended layout.\n\n0.6.66\nRefined the config manager with outlined search and add controls, a recessed config list and an accent-colored load action.\n\n0.6.65\nMatched the config manager to the split-list and preview design, with compact new-config and restore actions.\n\n0.6.64\nRedesigned the config manager with search, a saved-config list, selected-config details and clear actions.\n\n0.6.63\nCalculated resize grip placement from the full scaled section position and size.\n\n0.6.62\nKept section resize grips outside card content layout and synchronized them to card bounds.\n\n0.6.61\nWrapped long toggle labels and kept section resize grips attached during drag.\n\n0.6.60\nFixed home page surface colors, margins and background grid bounds; switched picker icons to verified Roblox assets.\n\n0.6.59\nAdded a one-time release notice for each new library version and refined compact picker icons.\n\n0.6.58\nAdded richer reusable controls, player pickers, dashboard cards and local icon assets.\n\n0.6.57\nAdded overflow scrolling for tab navigation.\n\n0.6.56\nSynchronized resize grips with rendered section bounds.\n\n0.6.55\nAdded section-sized drag landing outlines and synchronized resize grips.\n\n0.6.54\nAdded optional footer hiding and custom close actions for fixed utility windows.\n\n0.6.53\nAdded configurable preview backgrounds, health styling and Chams texture preservation.\n\n0.6.52\nIsolated preview construction errors from window startup.\n\n0.6.51\nAdded solid avatar preview materials and layout-only exports.\n\n0.6.50\nSimplified the avatar preview background.\n\n0.6.49\nAdded native preview sections and a grid background for avatar previews.\n\n0.6.48\nAdded full-height tab previews and configurable avatar highlights.\n\n0.6.46\nStabilized the local avatar preview across respawns.\n\n0.6.45\nRestored visible background patterns and expanded local avatar previews.\n\n0.6.42\nAdded static tinted patterns, a top-center drag handle and tab previews.\n\n0.6.41\nFixed title dragging scope and edge-to-edge diagonal backgrounds.\n\n0.6.40\nFixed title-bar dragging and centered overlay editor controls.\n\n0.6.39\nFixed overlay style selector visibility in the editor.\n\n0.6.38\nRefined overlay editing with grouped movement and a centered style selector.\n\n0.6.37\nAdded responsive overlay scaling, safe zones and threshold colors.\n\n0.6.36\nAdded optional overlay groups and an interactive layout editor.\n\n0.6.35\nAdded a compact menu launcher and improved picker and close icons.\n\n0.6.34\nAdded HEX entry, color copy and paste, and Lucide-inspired picker icons.\n\n0.6.33\nRestored visibility of section color swatches.\n\n0.6.32\nSimplified the shared color picker with an integrated palette and explicit close button.\n\n0.6.31\nFixed paragraph height feedback, section placement and drag previews.\n\n0.6.28\nAdded optional card culling, lazy tabs, cached fuzzy search, graph throttling and color swatches."
}
UI.ReleaseNotesRU="0.8.33\nГрадиент превью проверяет цвета, превью без заголовка занимает всю рамку, а разделы можно зафиксировать.\n\n0.8.31\nБоковые кнопки, переходы и раскладка вкладок используются повторно. Карточки главной страницы и превью аватара учитывают тему окна. Добавлены замеры времени навигации и раскладки.\n\n0.8.30\nСкрытые панели приостанавливают анимации и таймеры. При перемещении окна сохраняется раскладка карточек. Сетка переиспользует линии. Убраны лишние вычисления при поиске и обновлении HUD.\n\n0.8.29\nСтрелка боковой панели меняет цвет вместе с акцентом темы.\n\n0.8.28\nДобавлен выбор классической голубой и фиолетовой подсветки текста.\n\n0.8.27\nНеоновая подсветка текста меняет цвет вместе с темой.\n\n0.8.26\nВ монохромной палитре название вкладки теперь темнее подвкладки.\n\n0.8.25\nНазвание вкладки в строке навигации стало темнее. Подвкладка сохраняет цвет темы.\n\n0.8.24\nПри закрытии окна отключаются обработчики перетаскивания. Ошибка одного этапа очистки не блокирует остальные.\n\n0.8.23\nНад разделами отображается путь к подвкладке. Цвет выделения меняется вместе с темой.\n\n0.8.22\nПовторная загрузка 3D-аватара и настройка копии персонажа.\n\n0.8.21\nУбраны линии колонок и дублирующий фон нижней панели. Добавлены карточки аватара и резервная загрузка миниатюры фона.\n\n0.8.20\nФон предпросмотра аватара стал стабильно видимым; манекен можно вращать перетаскиванием. Фон и сайдбар подвкладок выровнены по текущим границам шапки и нижней панели, лишний контур сайдбара удалён.\n\n0.8.19\nСкруглены только верхние углы шапки и нижние углы футера. Сайдбары и фон предпросмотра остаются прямоугольными.\n\n0.8.18\nУбраны скругления верхней и нижней панелей, области предпросмотра и боковых панелей; скругления отдельных кнопок сохранены.\n\n0.8.17\nГрадиент карточек стал почти незаметным и меняет оттенок вместе с темой; все градиенты обновляются при смене акцента. Поле фонового изображения принимает ID и ссылки Roblox.\n\n0.8.16\nСетка доведена до нижней панели, добавлен мягкий холодный графитовый оттенок и немного усилена видимость линий.\n\n0.8.15\nИсправлена заливка карточек градиентом до установки базового цвета; убраны накладывающиеся градиенты у внутренних заливок шапки и нижней панели.\n\n0.8.14\nСтатичные градиенты стали немного заметнее и добавлены к карточкам разделов. Повышена начальная видимость фонового изображения и добавлена очистка пробелов в ID.\n\n0.8.13\nДобавлены статичные градиенты для верхней панели, сайдбара подвкладок и нижней панели.\n\n0.8.12\nТекст невыбранных подвкладок затемнён ещё немного, а стрелка уменьшена до 18 × 22 пикселей.\n\n0.8.11\nТекст невыбранных подвкладок стал немного темнее, чтобы выбранная вкладка выделялась лучше.\n\n0.8.10\nИзбранное занимает всю ширину области содержимого. Выбранная подвкладка выделена крупным жирным текстом, остальные плавно увеличиваются при наведении. Увеличены масштаб наведения заголовка и размер стрелки.\n\n0.8.9\nРазмер букв в свёрнутом сайдбаре сохранён; нижние кнопки закреплены на месте для всех вкладок и избранного.\n\n0.8.8\nСвёрнутый сайдбар стал уже, выбранная подвкладка выделена жирнее, а наведение и стрелка стали плавнее и заметнее. Уменьшен масштаб hover у заголовка.\n\n0.8.7\nБуквы центрированы по сайдбару, область текста немного расширена, нижние кнопки не смещаются при сворачивании; стрелка увеличена и без фона.\n\n0.8.6\nУбрана смещённая заливка выбранной подвкладки, сайдбар стал уже, добавлены плавные анимации наведения и сворачивания.\n\n0.8.5\nНазвания и первые буквы подвкладок центрированы по панели; боковая панель стала уже, нижние кнопки выровнены под её центром.\n\n0.8.4\nСтрелка сворачивания стала заметнее; первая буква подвкладки центрируется отдельно от текста.\n\n0.8.3\nПанель выровнена ниже основных вкладок, прижата к левому краю и сужена для двух колонок.\n\n0.8.2\nУбран акцентный маркер выбранной подвкладки, который мог закрывать первую букву.\n\n0.8.1\nУбраны иконки подвкладок, усилен шрифт названий, в свёрнутой панели остаются первые буквы.\n\n0.8.0\nПодвкладки перенесены в боковую панель на всю высоту; стрелка сворачивает её до иконок.\n\n0.7.9\nГруппа подвкладок выровнена по центру полосы, не заходящей на предпросмотр.\n\n0.7.8\nПодвкладки собраны в общую полосу, выровнены и получили более компактный отступ до содержимого.\n\n0.7.7\nДобавлена переиспользуемая система подвкладок, задаваемых в коде, с прокруткой и фильтрацией разделов.\n\n0.7.6\nОкруглены края предпросмотра аватара; добавлены тонкий контур и статичный нейтральный серый градиент.\n\n0.7.5\nКоординаты указателя переведены в пространство ScreenGui, чтобы убрать вертикальный сдвиг строки.\n\n0.7.4\nСтрока конфига привязана к точке захвата мышью; обычный щелчок по-прежнему выбирает конфиг.\n\n0.7.3\nДобавлена анимация предпросмотра перетаскивания и маркера позиции. У камер предпросмотра аватара теперь независимая настройка для надёжного рендеринга.\n\n0.7.2\nДобавлено перетаскивание конфигов со свободным предпросмотром и маркером позиции. Нажатие строки захватывается напрямую, а указатель отслеживается во время удержания. Порядок можно сохранять через callback Reorder.\n\n0.7.1\nИсправлена ошибка запуска уведомления об обновлении в модульном Window.\n\n0.7.0\nNineUI разделена на самостоятельные runtime-модули; NineUI.lua загружает их и собирает API.\n\n0.6.72\nИсходный код разделён на упорядоченные части; сборщик создаёт единый файл для запуска.\n\n0.6.71\nДобавлены разные анимированные значки уведомлений. При отключённых анимациях они заменяются статичным восклицательным знаком.\n\n0.6.70\nКнопки нижней панели выровнены по вертикальному центру всей полосы footer.\n\n0.6.69\nКонтуры элементов менеджера конфигураций стали немного заметнее на фоне, сохранив спокойный вид.\n\n0.6.68\nСтроки конфигов и пустое состояние выровнены, выбранное имя получило неоновый стиль, основные элементы управления обведены.\n\n0.6.67\nИсправлено выравнивание поиска и уточнены фон списка и основная кнопка загрузки в менеджере конфигураций.\n\n0.6.66\nВ менеджере конфигураций добавлены контуры поиска и кнопки добавления, затемнён список и выделена кнопка загрузки.\n\n0.6.65\nМенеджер конфигураций приведён к макету со списком, предпросмотром и компактными действиями сохранения и сброса.\n\n0.6.64\nМенеджер конфигураций получил поиск, список сохранений, сведения о выбранном конфиге и отдельные действия.\n\n0.6.63\nПозиция ручки рассчитывается с учётом масштаба, положения и размера секции.\n\n0.6.62\nРучка изменения размера вынесена из раскладки содержимого и синхронизируется с границами карточки.\n\n0.6.61\nДлинные подписи переключателей переносятся и увеличивают высоту строки. Ручки изменения размера остаются привязаны к карточке при перемещении.\n\n0.6.60\nИсправлены цвета и отступы фона главной страницы. Иконки color picker переведены на проверенные Roblox assets.\n\n0.6.59\nДобавлено окно последних изменений, которое появляется один раз для каждой новой версии. Улучшены маленькие иконки выбора цвета.\n\n0.6.58\nДобавлены описания контролов, RichText, уведомления, список игроков, локальные иконки и карточки главной страницы."
local function sharedEnvironment()
    if type(getgenv)~="function" then return nil end
    local ok,env=pcall(getgenv)
    if ok and type(env)=="table" then return env end
end
function UI.IsDynamic()
    return script==nil or sharedEnvironment()~=nil
end
function UI.GetCapabilities()
    local ok,httpGet=pcall(function() return game.HttpGet end)
    return {
        http=ok and type(httpGet)=="function",
        dynamicCode=type(loadstring)=="function",
        sharedEnvironment=sharedEnvironment()~=nil,
        fileRead=type(readfile)=="function",
        fileWrite=type(writefile)=="function",
        drawing=type(Drawing)=="table" and type(Drawing.new)=="function",
        fpsCap=type(setfpscap)=="function",
    }
end
function UI.Load(url)
    assert(type(url)=="string" and url~="","Expected a NineUI URL")
    local env=sharedEnvironment()
    local cache
    if env then
        if type(env.NineUI_Cache)~="table" then env.NineUI_Cache={} end
        cache=env.NineUI_Cache
        if cache[url] then return cache[url] end
    end
    assert(type(loadstring)=="function","NineUI.Load requires loadstring in this runtime")
    local chunk,reason=loadstring(game:HttpGet(url),url)
    assert(chunk,reason)
    if cache and cache[url] then return cache[url] end
    local module=chunk()
    assert(type(module)=="table" and type(module.CreateWindow)=="function","URL did not return a NineUI module")
    if cache then cache[url]=cache[url] or module return cache[url] end
    return module
end
local px, rect, rgb = UDim2.fromOffset, UDim2.new, Color3.fromRGB
local base, panel, field = rgb(17,18,23), rgb(28,30,37), rgb(42,45,55)
local ink, muted = rgb(238,240,249), rgb(171,177,196)
local function make(class,parent,props): any
    local obj = Instance.new(class)
    for k,v in pairs(props) do obj[k]=v end
    obj.Parent=parent
    return obj
end
local function block(class,parent,size,pos,color,radius)
    local obj=make(class,parent,{Size=size,Position=pos or px(0,0),BorderSizePixel=0,
        BackgroundColor3=color or base,BackgroundTransparency=color and 0 or 1})
    if radius then make("UICorner",obj,{CornerRadius=UDim.new(0,radius)}) end
    if class=="TextBox" then obj.Selectable=true end
    return obj
end
local function caption(parent,title,size,pos,color,fn)
    local obj=block(fn and "TextButton" or "TextLabel",parent,size,pos,color,color and 6)
    obj.Text=title
    obj.TextColor3=ink
    obj.Font=Enum.Font.GothamMedium
    obj.TextSize=title=="×" and 24 or 13
    if title=="×" then obj.TextXAlignment=Enum.TextXAlignment.Center end
    obj.TextTruncate=Enum.TextTruncate.AtEnd
    if fn then
        obj.Selectable=true
        obj.Activated:Connect(fn)
    else
        obj.TextXAlignment=Enum.TextXAlignment.Left
    end
    return obj
end
local function boldCross(button)
    button.Text=""
    for _,angle in ipairs({45,-45}) do
        local bar=block("Frame",button,px(15,3),rect(.5,0,.5,0),button.TextColor3,2)
        bar.AnchorPoint=Vector2.new(.5,.5)
        bar.Rotation=angle
        bar.ZIndex=(button.ZIndex or 1)+1
    end
end
local function stack(parent,horizontal,gap)
    return make("UIListLayout",parent,{Padding=UDim.new(0,gap),SortOrder=Enum.SortOrder.LayoutOrder,
        FillDirection=horizontal and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical})
end
local function scroll(parent,size,pos,horizontal)
    return make("ScrollingFrame",parent,{Size=size,Position=pos,BorderSizePixel=0,BackgroundTransparency=1,
        CanvasSize=px(0,0),AutomaticCanvasSize=horizontal and Enum.AutomaticSize.X or Enum.AutomaticSize.Y,
        ScrollingDirection=horizontal and Enum.ScrollingDirection.X or Enum.ScrollingDirection.Y,
        ScrollBarThickness=5,ScrollBarImageColor3=muted})
end

-- Brand glyphs derived from Simple Icons 14.0.0, CC0-1.0.
local brandRects={
    github={{14,0,4,1},{10,1,12,1},{8,2,16,1},{7,3,18,1},{5,4,22,1},{4,5,24,1},{3,6,26,1},{3,7,5,1},{10,7,12,1},{24,7,5,1},{2,8,5,2},{12,8,1,1},{19,8,1,1},{25,8,5,2},{1,10,6,2},{25,10,6,2},{0,12,7,1},{25,12,7,1},{0,13,6,6},{26,13,6,6},{0,19,7,2},{25,19,7,2},{1,21,7,1},{24,21,7,1},{1,22,9,1},{22,22,9,1},{2,23,3,1},{7,23,6,1},{19,23,11,1},{2,24,4,1},{7,24,5,1},{20,24,10,1},{3,25,3,1},{8,25,4,1},{20,25,9,1},{4,26,3,1},{20,26,8,1},{4,27,4,1},{20,27,7,1},{6,28,6,1},{20,28,6,1},{7,29,5,1},{20,29,5,1},{8,30,4,1},{20,30,4,1},{11,31,1,1},{20,31,1,1}},
    discord={{8,4,4,1},{20,4,4,1},{6,5,20,1},{4,6,24,2},{3,8,26,2},{2,10,28,2},{1,12,30,2},{1,14,8,1},{12,14,8,1},{23,14,8,1},{1,15,7,1},{13,15,6,5},{24,15,7,1},{0,16,8,3},{24,16,8,3},{0,19,9,1},{23,19,9,1},{0,20,32,4},{1,24,7,1},{10,24,12,1},{24,24,7,1},{2,25,8,1},{22,25,8,1},{4,26,5,1},{23,26,5,1},{6,27,3,1},{23,27,3,1}},
}
local colorClipboard=nil
UI.Icons={"copy","clipboard-paste","rotate-ccw","home","user","settings","search","star","info","folder","sliders","chart","eye","close","github","discord","config","users","server","globe","heart","clock","shield","bell","check","plus","minus","refresh","download","upload","play","pause","stop","external-link","target","sparkles"}
function UI.CreateIcon(parent,name,color,size)
    assert(typeof(parent)=="Instance","Expected icon parent")
    assert(type(name)=="string","Expected icon name")
    name=string.lower(name)
    assert(table.find(UI.Icons,name),"Unknown icon: "..name)
    assert(color==nil or typeof(color)=="Color3","Expected icon color")
    size=math.clamp(tonumber(size) or 16,10,64)
    color=color or ink
    local icon=make("Frame",parent,{Name="NineUIIcon",Size=px(size,size),BackgroundTransparency=1,BorderSizePixel=0})
    local function fill(x,y,w,h,round)
        local part=make("Frame",icon,{Position=px(x*size,y*size),Size=px(w*size,h*size),BackgroundColor3=color,BorderSizePixel=0})
        part:SetAttribute("NineUIIconFill",true)
        if round then make("UICorner",part,{CornerRadius=UDim.new(1,0)}) end
        return part
    end
    local function line(x1,y1,x2,y2)
        local dx,dy=(x2-x1)*size,(y2-y1)*size
        local part=fill((x1+x2)/2,(y1+y2)/2,math.sqrt(dx*dx+dy*dy)/size,.09,true)
        part.AnchorPoint=Vector2.new(.5,.5)
        part.Rotation=math.deg(math.atan2(dy,dx))
        return part
    end
    local function outline(x,y,w,h,round)
        local part=make("Frame",icon,{Position=px(x*size,y*size),Size=px(w*size,h*size),BackgroundTransparency=1,BorderSizePixel=0})
        if round then make("UICorner",part,{CornerRadius=UDim.new(1,0)}) end
        local stroke=make("UIStroke",part,{Color=color,Thickness=math.max(1,size*.08)})
        stroke:SetAttribute("NineUIIconStroke",true)
        return part
    end
    local function roundedRect(x,y,w,h,r)
        local part=make("Frame",icon,{Position=rect(x,0,y,0),Size=rect(w,0,h,0),BackgroundTransparency=1,BorderSizePixel=0})
        make("UICorner",part,{CornerRadius=UDim.new(r,0)})
        local stroke=make("UIStroke",part,{Color=color,Thickness=math.max(1,size*.08)})
        stroke:SetAttribute("NineUIIconStroke",true)
    end
    -- Native UI adaptations of Lucide copy, clipboard-paste and rotate-ccw.
    -- Source SVGs and ISC license are in assets/lucide.
    if name=="copy" then
        roundedRect(.34,.34,.50,.50,.09)
        roundedRect(.15,.15,.50,.50,.09)
    elseif name=="clipboard-paste" then
        roundedRect(.18,.16,.64,.68,.08)
        line(.38,.13,.62,.13); line(.62,.13,.62,.28); line(.62,.28,.38,.28); line(.38,.28,.38,.13)
        line(.50,.40,.50,.70); line(.50,.70,.34,.55); line(.50,.70,.66,.55)
    elseif name=="rotate-ccw" then
        local lastX,lastY
        for i=0,20 do
            local angle=math.rad(35+i*14)
            local x,y=.5+.33*math.cos(angle),.5+.33*math.sin(angle)
            if lastX then line(lastX,lastY,x,y) end
            lastX,lastY=x,y
        end
        line(.68,.21,.83,.16); line(.83,.16,.83,.34)
    elseif name=="home" then
        line(.12,.47,.5,.13); line(.5,.13,.88,.47); line(.23,.41,.23,.84)
        line(.23,.84,.77,.84); line(.77,.84,.77,.41)
        line(.43,.84,.43,.61); line(.43,.61,.58,.61); line(.58,.61,.58,.84)
    elseif name=="user" then
        outline(.34,.10,.32,.32,true)
        line(.18,.84,.22,.68); line(.22,.68,.36,.56); line(.36,.56,.64,.56)
        line(.64,.56,.78,.68); line(.78,.68,.82,.84)
    elseif name=="users" then
        outline(.15,.16,.27,.27,true); outline(.58,.16,.27,.27,true)
        line(.05,.84,.09,.67); line(.09,.67,.22,.55); line(.22,.55,.39,.55); line(.39,.55,.47,.64)
        line(.53,.64,.61,.55); line(.61,.55,.78,.55); line(.78,.55,.91,.67); line(.91,.67,.95,.84)
    elseif name=="server" then
        for _,y in ipairs({.13,.40,.67}) do roundedRect(.16,y,.68,.20,.12); fill(.25,y+.075,.07,.07,true); fill(.39,y+.075,.31,.05,true) end
    elseif name=="globe" then
        outline(.12,.12,.76,.76,true); line(.5,.13,.5,.87); line(.13,.5,.87,.5)
        line(.34,.18,.27,.32); line(.27,.32,.25,.5); line(.25,.5,.30,.68); line(.30,.68,.38,.82)
        line(.66,.18,.73,.32); line(.73,.32,.75,.5); line(.75,.5,.70,.68); line(.70,.68,.62,.82)
    elseif name=="heart" then
        line(.5,.83,.16,.49); line(.16,.49,.14,.34); line(.14,.34,.22,.21); line(.22,.21,.36,.19)
        line(.36,.19,.5,.34); line(.5,.34,.64,.19); line(.64,.19,.78,.21); line(.78,.21,.86,.34)
        line(.86,.34,.84,.49); line(.84,.49,.5,.83)
    elseif name=="clock" then
        outline(.12,.12,.76,.76,true); line(.5,.25,.5,.52); line(.5,.52,.69,.63)
    elseif name=="bell" then
        line(.25,.67,.25,.43); line(.25,.43,.31,.27); line(.31,.27,.42,.19); line(.42,.19,.58,.19)
        line(.58,.19,.69,.27); line(.69,.27,.75,.43); line(.75,.43,.75,.67); line(.18,.70,.82,.70)
        line(.41,.78,.46,.84); line(.46,.84,.54,.84); line(.54,.84,.59,.78)
    elseif name=="check" then line(.18,.51,.39,.72); line(.39,.72,.83,.27)
    elseif name=="plus" then line(.5,.18,.5,.82); line(.18,.5,.82,.5)
    elseif name=="minus" then line(.18,.5,.82,.5)
    elseif name=="refresh" then
        line(.78,.36,.78,.17); line(.78,.17,.59,.17); line(.78,.19,.68,.30); line(.68,.30,.50,.23)
        line(.50,.23,.31,.29); line(.31,.29,.21,.46); line(.21,.46,.23,.64); line(.23,.64,.38,.77)
        line(.38,.77,.57,.79); line(.57,.79,.74,.66); line(.74,.66,.80,.52)
    elseif name=="download" then
        line(.5,.14,.5,.61); line(.5,.61,.30,.42); line(.5,.61,.70,.42)
        line(.19,.67,.19,.83); line(.19,.83,.81,.83); line(.81,.83,.81,.67)
    elseif name=="upload" then
        line(.5,.67,.5,.20); line(.5,.20,.30,.39); line(.5,.20,.70,.39)
        line(.19,.59,.19,.81); line(.19,.81,.81,.81); line(.81,.81,.81,.59)
    elseif name=="play" then line(.30,.17,.30,.83); line(.30,.17,.78,.50); line(.78,.50,.30,.83)
    elseif name=="pause" then line(.35,.20,.35,.80); line(.65,.20,.65,.80)
    elseif name=="stop" then roundedRect(.23,.23,.54,.54,.12)
    elseif name=="external-link" then
        line(.48,.20,.80,.20); line(.80,.20,.80,.52); line(.80,.20,.48,.52)
        line(.66,.48,.66,.80); line(.66,.80,.20,.80); line(.20,.80,.20,.34); line(.20,.34,.52,.34)
    elseif name=="target" then
        outline(.10,.10,.80,.80,true); outline(.28,.28,.44,.44,true); fill(.46,.46,.08,.08,true)
    elseif name=="sparkles" then
        line(.48,.12,.48,.55); line(.27,.33,.69,.33); line(.34,.19,.62,.47); line(.62,.19,.34,.47)
        line(.79,.60,.79,.86); line(.66,.73,.92,.73)
    elseif name=="shield" then
        line(.50,.12,.82,.24); line(.82,.24,.78,.62); line(.78,.62,.50,.86); line(.50,.86,.22,.62)
        line(.22,.62,.18,.24); line(.18,.24,.50,.12); line(.35,.48,.46,.59); line(.46,.59,.67,.37)
    elseif name=="settings" then
        -- Adapted from Lucide Settings (ISC), assets/lucide/settings.svg.
        local pixels={{10,1,4,1},{9,2,6,1},{9,3,2,1},{13,3,2,1},{8,4,3,1},{13,4,3,1},{3,5,7,1},{14,5,7,1},{3,6,6,1},{14,6,7,1},{2,7,2,1},{20,7,2,1},{2,8,2,1},{10,8,4,1},{20,8,2,1},{2,9,3,1},{9,9,6,1},{19,9,3,1},{3,10,3,1},{8,10,3,1},{13,10,3,1},{18,10,3,1},{4,11,2,1},{8,11,2,1},{14,11,2,1},{18,11,2,1},{4,12,2,1},{8,12,2,1},{14,12,2,1},{18,12,2,1},{3,13,3,1},{8,13,3,1},{13,13,3,1},{18,13,3,1},{2,14,3,1},{9,14,6,1},{19,14,3,1},{2,15,2,1},{10,15,4,1},{20,15,2,1},{2,16,2,1},{20,16,2,1},{3,17,7,1},{14,17,7,1},{3,18,7,1},{14,18,6,1},{8,19,3,1},{13,19,3,1},{9,20,2,1},{13,20,2,1},{9,21,6,1},{10,22,3,1}}
        for _,r in ipairs(pixels) do
            local part=make("Frame",icon,{Position=rect(r[1]/24,0,r[2]/24,0),
                Size=rect(r[3]/24,0,r[4]/24,0),BackgroundColor3=color,BorderSizePixel=0})
            part:SetAttribute("NineUIIconFill",true)
        end
    elseif name=="search" then
        outline(.16,.16,.52,.52,true); line(.62,.62,.86,.86)
    elseif name=="star" then
        local points={{.5,.1},{.61,.38},{.91,.39},{.68,.58},{.76,.88},{.5,.71},{.24,.88},{.32,.58},{.09,.39},{.39,.38},{.5,.1}}
        for i=1,#points-1 do line(points[i][1],points[i][2],points[i+1][1],points[i+1][2]) end
    elseif name=="info" then
        outline(.1,.1,.8,.8,true); fill(.46,.25,.08,.08,true); line(.5,.45,.5,.72)
    elseif name=="config" then
        local label=make("TextLabel",icon,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,
            Text="C",TextColor3=color,Font=Enum.Font.GothamBold,TextSize=size})
        label:SetAttribute("NineUIIconText",true)
    elseif name=="folder" then
        line(.12,.3,.38,.3); line(.38,.3,.46,.4); line(.46,.4,.88,.4)
        line(.88,.4,.82,.82); line(.82,.82,.12,.82); line(.12,.82,.12,.3)
    elseif name=="sliders" then
        line(.18,.25,.82,.25); line(.18,.5,.82,.5); line(.18,.75,.82,.75)
        fill(.35,.17,.1,.16,true); fill(.62,.42,.1,.16,true); fill(.42,.67,.1,.16,true)
    elseif name=="chart" then
        line(.15,.14,.15,.85); line(.15,.85,.88,.85)
        fill(.26,.55,.12,.23); fill(.45,.39,.12,.39); fill(.64,.20,.12,.58)
    elseif name=="eye" then
        line(.08,.5,.25,.30); line(.25,.30,.5,.22); line(.5,.22,.75,.30)
        line(.75,.30,.92,.5); line(.92,.5,.75,.70); line(.75,.70,.5,.78)
        line(.5,.78,.25,.70); line(.25,.70,.08,.5); outline(.39,.39,.22,.22,true)
    elseif brandRects[name] then
        for _,r in ipairs(brandRects[name]) do
            local part=make("Frame",icon,{Position=rect(r[1]/32,0,r[2]/32,0),
                Size=rect(r[3]/32,0,r[4]/32,0),BackgroundColor3=color,BorderSizePixel=0})
            part:SetAttribute("NineUIIconFill",true)
        end
    else
        line(.2,.2,.8,.8); line(.8,.2,.2,.8)
    end
    return icon
end
function UI.SetIconColor(icon,color)
    assert(typeof(icon)=="Instance" and typeof(color)=="Color3","Expected icon and color")
    if icon:GetAttribute("NineUIAssetId") then icon.ImageColor3=color end
    for _,part in ipairs(icon:GetDescendants()) do
        if part:GetAttribute("NineUIIconText") then part.TextColor3=color end
        if part:GetAttribute("NineUIAssetId") then part.ImageColor3=color end
        if part:GetAttribute("NineUIIconFill") then part.BackgroundColor3=color end
        if part:GetAttribute("NineUIIconStroke") then part.Color=color end
    end
end
-- User supplied Roblox image IDs are rendered locally by ImageLabel. This API
-- never downloads executable code or makes an HTTP request from the script.
function UI.CreateAssetIcon(parent,assetId,color,size)
    assert(typeof(parent)=="Instance","Expected icon parent")
    assert(color==nil or typeof(color)=="Color3","Expected icon color")
    local raw=tostring(assetId or "")
    local numeric=raw:match("^(%d+)$")
    local source=numeric and ("rbxassetid://"..numeric) or raw
    assert(source:match("^rbxassetid://%d+$"),"Expected a Roblox asset ID")
    local icon=make("ImageLabel",parent,{Name="NineUIAssetIcon",Size=px(math.clamp(tonumber(size) or 18,10,96),math.clamp(tonumber(size) or 18,10,96)),BackgroundTransparency=1,BorderSizePixel=0,Image=source,ImageColor3=color or ink,ScaleType=Enum.ScaleType.Fit})
    icon:SetAttribute("NineUIAssetId",numeric or source:match("rbxassetid://(%d+)"))
    return icon
end

local themes={
    Crimson={"150E11","26171B","40242C","FF526B"},
    Midnight={"0B0B14","171727","29293B","886BFF"},
    Sakura={"181216","291F26","42313C","FFB6D5"},
    Toxic={"10140D","1C2717","324326","ADFF57"},
    Gold={"16140E","272417","403821","F5C45A"},
    OLED={"000000","0D0D0D","212121","FFFFFF"},
    Ocean={"08131D","112437","20394D","36BFFF"},
    Snow={"F4F5F8","FFFFFF","DFE3EB","5865F2"},
    Espresso={"191410","2C221B","433429","D5AA82"},
    Amethyst={"130F1C","251934","3E2956","CB91FF"},
    Iris={"111217","1C1E25","2A2D37","B5A3FF"},
    Carbon={"151719","1D1F21","292B2D","DEDEDE"},
    Graphite={"101318","1B2028","29313B","9CC4E8"},
    Lagoon={"071718","11292A","203F40","68E5CC"},
    Ember={"1A1213","291E20","403034","FFAC84"},
    Arctic={"0C1523","14253A","243B57","8FCBFF"},
    ContrastDark={"000000","111111","262626","FFFF00"},
    ContrastLight={"FFFFFF","F5F5F5","DEDEDE","003B99"}
}
local function luminance(v)
    local function linear(n) return n<=.04045 and n/12.92 or ((n+.055)/1.055)^2.4 end
    return .2126*linear(v.R)+.7152*linear(v.G)+.0722*linear(v.B)
end
function UI.ContrastRatio(a,b)
    local x,y=luminance(a),luminance(b)
    return (math.max(x,y)+.05)/(math.min(x,y)+.05)
end
local darkInk=rgb(15,16,20)
local darkLum,lightLum=luminance(darkInk),luminance(ink)
local function foreground(v)
    local l=luminance(v)+.05
    local dark=(l/(darkLum+.05))
    local light=(lightLum+.05)/l
    return dark>light and darkInk or ink
end
UI.Themes={"Iris","Lagoon","Ember","Arctic","Carbon","Crimson","Midnight","Sakura","Toxic","Gold","OLED","Ocean","Snow","Espresso","Amethyst","Graphite","ContrastDark","ContrastLight"}
local instances={}
    local context={
        Input=Input,GuiService=GuiService,Players=Players,Tween=Tween,JSON=JSON,TextService=TextService,
        px=px,rect=rect,rgb=rgb,base=base,panel=panel,field=field,ink=ink,muted=muted,
        make=make,block=block,caption=caption,boldCross=boldCross,stack=stack,scroll=scroll,
        luminance=luminance,foreground=foreground,themes=themes,colorClipboard=colorClipboard,instances=instances,
        sharedEnvironment=sharedEnvironment,
    }
    return UI,context
end
