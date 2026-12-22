# NineUI 0.6.0 · preview

Клиентская UI-библиотека для Roblox-скриптов на Luau. NineUI.lua можно загрузить через экзекутор или подключить как ModuleScript. Файлы примера и проверки используются отдельно.

## Возможности интерфейса

Зажмите вкладку или ручку с точками в секции. Перенос начинается после движения на 6 пикселей. Подсвеченная область показывает место вставки. Отпустите кнопку для подтверждения. Esc, потеря фокуса и отпускание за пределами допустимой зоны отменяют перенос. Перенос секций временно отключён в поиске, избранном и фильтрах. Порядок записывается в Export. Используйте уникальные имена вкладок и секций. Угол изменения размера выделен двумя линиями, активна вся область 28 × 28.

Для предварительной сборки передайте DeferOpen=true и вызовите Start после описания вкладок. Без Start библиотека по умолчанию сохраняет отложенное создание вкладок. Демо само вызывает Start. Круг и полоса показываются после создания каркаса. Каждый этап имеет одинаковый вес. Паузы для показа фиктивного прогресса нет. За ожидание ресурсов приложения отвечают функции этапов. Они могут приостанавливаться и должны завершиться или вызвать error. Если этап завершился с ошибкой, Start возвращает false и причину, окно остаётся скрытым. Уничтожьте его перед повторным созданием.

```lua
local w = UI.CreateWindow({
    Title="Settings", DeferOpen=true, AnimationSpeed=1.15,
    BorderColor=Color3.fromRGB(142,150,178), BorderWidth=2,
    Notifications={Side="Left",Vertical="Top",Limit=3,Duration=4,Width=340,Margin=16}
})
local group=w:Tab("Main"):Section("Display")
group:Toggle("Motion",true,function(v) w:SetAnimations(v) end)
local ready,err=w:Start({
    {"Profile",function() --[[ загрузите данные проекта здесь ]] end}
})
if ready then w:Notify("Ready",3,"Success") else warn(err) end
w:SetNotifications({Side="Right",Vertical="Bottom"})
```

SetAnimationSpeed принимает 0.5–2. SetBorder(color,width) меняет цвет и толщину контура. SetNotifications обновляет только переданные поля. Side — Left или Right, Vertical — Top или Bottom, Limit — 1–6, Duration в секундах. Старая функция NotificationPosition остаётся доступной.

## Запуск через экзекутор

Вставь этот пример в скрипт экзекутора. Обработчики кнопок и переключателей вызывают твои функции.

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
    DeferOpen = true
})
local section = window:Tab("Main"):Section("Controls")

local function setFeature(enabled)
    print("Feature enabled:", enabled)
    -- Добавь здесь свою логику.
end

section:Toggle("Feature", false, setFeature)
section:Button("Run", function()
    print("Button pressed")
    -- Добавь здесь свою функцию.
end)

local ok, reason = window:Start()
if not ok then warn(reason) end
```

Экзекутор должен поддерживать `game:HttpGet`, `loadstring` и клиентский Roblox API. K открывает и скрывает окно. Для очистки собственных соединений и задач используй `window:Mount` и `window:OnUnload`, описанные ниже. `loader.lua` содержит готовый пример запуска.

## Запуск в Roblox Studio

Для быстрого просмотра вызовите `UI.Demo()` явно после загрузки библиотеки.

Для своего проекта создайте ModuleScript NineUI в ReplicatedStorage. Вставьте в него содержимое NineUI.lua, а Example.client.lua поместите в отдельный LocalScript в StarterPlayerScripts. Не запускайте обе демонстрации одновременно. Пример выводит значение громкости и не управляет игровым звуком.

```lua
local UI = require(game.ReplicatedStorage:WaitForChild("NineUI"))
local w = UI.CreateWindow({ID="sample",Title="Settings",Language="ru",Theme="Iris",
    Translations={Audio="Аудио",Volume="Громкость"}})
local section = w:Tab("Audio"):Section("Audio")
section:Slider("Volume",0,100,1,50,print):Id("audio.volume")
```

Повторное создание окна с тем же ID выгружает прежнее. При загрузке новой копии модуля автоматически удаляется одноимённый ScreenGui. Для отключения этой очистки в новой копии передайте `AutoCleanup=false`. Для окон без ID очистка по имени включается через `AutoCleanup=true`. Для нескольких окон назначьте разные Key. K переключает видимость. Кнопка с лупой раскрывает поиск, вкладки прокручиваются горизонтально и остаются в пределах своей области. Ctrl+K открывает поиск, Ctrl+F ограничивает его текущей вкладкой. Enter запускает единственное найденное действие. Esc закрывает всплывающую панель или отменяет фильтр. Ctrl+Z и Ctrl+Y управляют историей. Ctrl+S сохраняет выбранный профиль либо 01. F1 открывает вкладку Help при её наличии. ПКМ по полю открывает сброс и избранное. Кнопка закрытия запрашивает подтверждение. После выгрузки потребуется повторный запуск. Передайте Key=Enum.KeyCode.RightShift для прежней клавиши. Если компоненту нужна K, задайте окну другую Key. Клавиша меню зарезервирована.

## Подключение проекта

- CreateWindow принимает Parent, ID, Title, Width, Height, Key, Accent, Columns, Compact, Animations, Theme, Language, Translations, Snap, Store и Fetch. Подписи хранятся по постоянному английскому ключу. Русские переводы передавайте в Translations. При отсутствии перевода отображается ключ.
- Tab(name, builder) возвращает вкладку с Select(), Build(), Section(name). Отложенный builder получает вкладку. Первая вкладка создаётся сразу. Поиск, избранное и экспорт могут построить все вкладки.
- Section поддерживает Toggle, Checkbox, Slider, RangeSlider, NumberInput, Dropdown, MultiDropdown, Segmented, RadioGroup, SubTabs, Input, TextArea, ColorPicker, Keybind, Button, ConfirmButton, ButtonGroup, DualToggle, InlineColorPicker, InlineKeybind. Для диапазона передавайте {min,max}. Для выбора передавайте массив строк и начальное значение. Для множественного выбора нужно передать массив выбранных строк. Зависимые элементы связываются через :DependsOn(control,expected). Несколько условий объединяются через И.
- Label, Paragraph, CodeBox, ProgressBar, Graph, List, Table, Image, Avatar, Spinner, Separator, Status, Badge и Breadcrumbs показывают данные. Table выводит строки с интервалами. SubTabs и RadioGroup используют Segmented. Для показа зависимых содержимых примените DependsOn. Custom(label,height,builder) передаёт контейнер и контрол. Функция, возвращённая builder, вызывается при выгрузке.
- Вызовы Get(), Set(value,silent), Id(key), Reset(), Transient() доступны у контролов со значением. Не изменяйте массив из Get() на месте. Передавайте новый массив в Set(). Tooltip(message) добавляет описание. ColorPicker принимает Color3. Методы OnAlpha(fn) и SetAlpha(0..1) управляют непрозрачностью. Секции поддерживают Pin, Focus, Accordion и Reset.
- SetTheme, SetAccent, Surface, SetFont, SetScale, SetGeometry, SetStyle, SetPerformance, Gradient, PreviewTheme. Последний возвращает функцию отката. Режимы Quality, Balanced, Potato меняют частоту Every и включение анимаций. Every(fn) возвращает функцию остановки. Не делайте тяжёлых операций в обработчике движения.
- Watermark(enabled,text), DynamicWatermark(provider,seconds) и SetWatermarkStyle(spec) позволяют показывать собственные метрики. Notify(text,seconds,kind,action) поддерживает Info, Warning, Error, Success. Confirm(title,body,callback,yes), RequestUnload(), Destroy(), OnUnload(fn), Diagnostics(), IsDestroyed(). Освобождайте ресурсы приложения через OnUnload.

## Профили и обновление

Export() возвращает JSON схемы 1. Import(json,true) подавляет обычные обработчики значений. Загружайте только проверенные данные. Импорт не атомарен. Обрабатывайте ошибки через pcall. Сохраняйте резервную копию перед обновлением. Названия вкладки, секции и поля образуют ID по умолчанию. При смене названий укажите старый ключ через Id(). Для несовместимых изменений типа значения потребуется миграция приложения.

SaveProfile(name), LoadProfile(name), DeleteProfile(name), Profiles(), CopyProfile(from,to,move), Diff(name), Backup(name), AutoSave(name). По умолчанию профили существуют только в памяти окна. Для внешнего хранения задайте Store(name,jsonOrNil) и Fetch(name) при создании. nil при записи означает удаление. За права доступа, обработку сбоев и постоянное хранение отвечает приложение. Не храните конфиденциальные данные в полях.

Разместите файлы в корне репозитория. До обновления проверьте Smoke.client.lua в своём проекте, сравните копию старого профиля и зафиксируйте проверенную версию тегом. Автоматического обновления нет.

## Проверка и ограничения

В среде разработки выполнены проверки Lua 5.4 с имитацией API, включая перенос структуры профиля 0.3.0. В этой имитации JSON передавался таблицами. Реальный JSON, шрифты, события ввода, цвета, касания, масштабирование и производительность требуют проверки в Roblox. Smoke.client.lua запускается отдельно от демо и проверяет в том числе реальную сериализацию.

Проверьте при 1, 2 и 3 колонках открытие списка возле нижней границы, выбор цвета, русские подписи, смену темы и отмену выгрузки. Убедитесь, что после подтверждения K не возвращает окно. Для проверки очистки повторите создание и удаление окна несколько раз.

В выпуске нет полного редактора всех отдельных цветов и состояний, библиотеки графических значков, автоматического сбора игровых метрик, полной навигации с клавиатуры, полного перевода пользовательских компонентов и измерений FPS. Часть свойств оформления задаётся только через API. Изменения внешних обработчиков не отменяются автоматически.


## Загрузка из строки и интеграции

В рантайме с HTTP и `loadstring` запусти `loader.lua`. В нём уже указан адрес опубликованной библиотеки.
Загрузчик выполняет свежий исходник при каждом запуске. Для последующих загрузок
`UI.Load(url)` использует кэш `getgenv().NineUI_Cache`, когда доступен `getgenv`.
В обычном Roblox LocalScript подключай библиотеку через `require`.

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

`Mount(id, init)` возвращает scope. ID уникален в пределах окна. Ошибка
`init` освобождает уже зарегистрированные ресурсы и передаётся вызывающему коду.
Регистрируй соединения через `scope:Connect`, задачи через `scope:Spawn` и
`scope:Delay`, а остальные ресурсы через `scope:OnCleanup`. Длительную
инициализацию запускай через `scope:Spawn`. Код, который сам выгружает свою
интеграцию, завершает текущий вызов. Для кооперативной остановки внутри него
доступен `scope:IsMounted()`.

`Unmount(id)` возвращает `true` при выгрузке и `false`, если ID уже отсутствует.
При уничтожении окна все соединения и задачи освобождаются перед вызовами
очистки, затем интеграции выгружаются в обратном порядке регистрации.
Колбэки `OnUnload` окна выполняются последними.
