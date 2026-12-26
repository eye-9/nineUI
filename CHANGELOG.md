# Changelog

## 0.8.33

- Fixed Core release-note string literals.

## 0.8.32

- Avatar preview background colors have safe fallbacks, and titleless previews fill their frame. Sections can be fixed without resize or drag controls.

## 0.8.31

- Tabs reuse sidebar controls, fades and unchanged card layouts. Home cards and avatar previews follow the window palette. Optional UI timings report navigation and layout costs.

## 0.8.30

- Hidden panels pause decorative animations and timers. Window dragging skips card layout. Resizing reuses grid lines. Search and HUD updates avoid redundant work.

## 0.8.29

- The sidebar arrow follows the active accent in both directions.

## 0.8.28

- Added an optional classic cyan and violet glow for neon labels.

## 0.8.27

- Neon headings and labels follow the active accent, including in static mode. SetNeonAccent lets secondary windows share the glow color.

## 0.8.26

- Dim the parent breadcrumb relative to the active subtab for bright neutral Carbon accents.

## 0.8.25

- Darkened the parent tab in breadcrumbs while keeping the active subtab in the theme accent.

## 0.8.24

- Window disposal detaches configuration drag listeners and isolates cleanup errors so remaining unload hooks can run.

## 0.8.23

- Pages with subtabs show a fixed breadcrumb with an accent marker, active subtab and fading line. It follows sidebar resizing and theme changes.

## 0.8.22

- Added ShowPlayer(player, configure) with retry and a 3D avatar fallback for incomplete characters.

## 0.8.21

- Removed column lines and the duplicate toolbar fill. Added solid avatar cards and image loading feedback with an asset thumbnail fallback.

## 0.8.20

- Made mannequin preview backgrounds consistently visible and added drag-to-rotate interaction.
- Aligned the background pattern and subtab sidebar with the live header and footer bounds; removed the stray sidebar outline.

## 0.8.19

- Rounded only the top corners of the header and only the bottom corners of the footer. Sidebars and preview backgrounds remain square.

## 0.8.18

- Removed corner rounding from the header, footer, preview host and sidebars while preserving individual control shapes.

## 0.8.17

- Made section gradients nearly imperceptible and theme-accent aware. All chrome gradients refresh when the accent changes. Background image inputs accept common Roblox asset URLs as well as IDs.

## 0.8.16

- Extended the grid to the footer edge, added a restrained cool graphite background tint and slightly increased grid-line visibility.

## 0.8.15

- Fixed section cards being darkened by a gradient applied before their base color was initialized. Removed overlapping gradients from the header and footer filler surfaces.

## 0.8.14

- Made the static gradients on the header, subtab sidebar and bottom toolbar slightly more visible, and added matching gradients to section cards.
- Increased the default background image opacity and normalized whitespace around entered asset IDs.

## 0.8.13

- Added subtle static gradients to the primary tab header, subtab sidebar and bottom toolbar. Their colors follow the active theme palette.

## 0.8.12

- Darkened unselected subtab text slightly more and reduced the collapse arrow to 18 × 22 pixels.

## 0.8.11

- Slightly dimmed unselected subtab labels so the selected tab is easier to distinguish.

## 0.8.10

- Favorites uses the full content width. Selected subtabs use larger bold labels and other subtabs scale smoothly on hover. The title has a more visible hover and the collapse arrow is drawn at 20 × 24 pixels.

## 0.8.9

- Preserved collapsed initial size, kept the footer controls fixed across tabs and favorites, and retained smooth text/title hover transitions.

## 0.8.8

- Reduced the collapsed sidebar width, emphasized the selected subtab, lengthened hover transitions, and enlarged the backgroundless directional arrow.
- Made the title hover scale smaller and smoother.

## 0.8.7

- Expanded the sidebar row viewport so collapsed initials remain centered and visible, slightly widened labels, and detached footer alignment from collapse width.
- Removed the collapse button background and increased its arrow size.

## 0.8.6

- Removed the misaligned subtab selection fill, narrowed the sidebar and collapsed width, and added smooth hover and collapse transitions.

## 0.8.5

- Centered subtab labels across the full sidebar, narrowed the expanded sidebar, and aligned the bottom toolbar group beneath its center.

## 0.8.4

- Increased the contrast and hit area of the sidebar collapse button and centered collapsed first-letter labels independently.

## 0.8.3

- Aligned the sidebar below the primary navigation, removed the left gutter, and narrowed it to preserve two content columns.

## 0.8.2

- Removed the selected subtab accent bar that could obscure the first character of its label.

## 0.8.1

- Removed subtab icons, strengthened primary and secondary tab labels, and kept the first letter visible in collapsed mode.
- Removed stacked sidebar and item outlines and centered compact labels within the same navigation track.

## 0.8.0

- Moved secondary tabs into a square, full-height left sidebar with a centered collapse handle and icon-only compact mode.
- Added per-subtab icon names to the page API and kept the sidebar within the main page area before any preview pane.

## 0.7.9

- Centered the secondary tab group inside its full-width strip while keeping the strip within the page area and outside the preview pane.

## 0.7.8

- Aligned secondary tabs in a full-width subtle tray, gave sibling tabs equal widths, and tightened the gap before page content.

## 0.7.7

- Added reusable code-defined secondary tabs with horizontal overflow arrows and optional per-section filtering.

## 0.7.6

- Rounded avatar preview stages with a subtle outline and changed their default backdrop to a static neutral gray gradient.

## 0.7.5

- Converted mouse coordinates into the ScreenGui coordinate space before positioning the dragged config preview, removing the vertical GUI inset offset.

## 0.7.4

- Kept a dragged config row anchored to the exact point where the mouse grabbed it, and restored ordinary row selection when the pointer is released without moving.

## 0.7.3

- Animated the config drag preview and insertion marker, and gave the two avatar preview viewports independent cameras so their rendering does not compete.

## 0.7.2

- Added mouse drag-and-drop reordering to the configuration list, with a scaled floating preview and live insertion position. Integrations can persist ordering through the optional `Reorder` callback. Captures row presses directly and tracks the pointer globally while held.

## 0.7.1

- Passed the shared runtime-environment helper into the Window module so release notices do not fail during startup.
- Refreshed cached module versions when loading the example.

## 0.7.0

- Replaced source fragments with standalone Core, Window, Demo, AvatarPreview, Overlay and Components installer modules.
- Added a small public NineUI.lua bootstrap with pinned module URLs and per-session module caching.
- Removed redundant demo, smoke, showcase and loader scripts; kept `example.lua` as the single client example.

## 0.6.72

- Split the editable library source into ordered parts and added a deterministic builder for the single-file public release.
- Corrected the reusable loader URL to the NineUI repository.

## 0.6.71

- Added four type-specific animated notification icons and a static exclamation fallback when animations are disabled.
- Tied existing and newly rendered notification icons to the window's animation setting.

## 0.6.70

- Centered the bottom toolbar in the full footer strip and aligned its buttons vertically with the footer background.

## 0.6.69

- Increased config-control outline visibility while keeping the borders subtle against the panel.

## 0.6.68

- Aligned config rows with the list width and centered the empty-state message.
- Applied neon styling to selected config names.
- Added outlines to the menu, load, duplicate, delete and restore controls.

## 0.6.67

- Removed the search glyph that overlapped the placeholder and aligned search text inside the outlined field.
- Adjusted the recessed list to a graphite shade and added an outline to the primary load action.

## 0.6.66

- Matched the config manager more closely to the approved split-pane mockup.
- Added visible outlines to search and add controls, darkened the saved-config list, and highlighted the load action.
- Show unknown creation dates clearly when a legacy config has no creation timestamp.

## 0.6.65

- Matched the config manager to the split-list and preview design.
- Moved new-config saving into a compact entry mode and kept restore defaults in a quiet footer.
- Kept rename available from the selected config's extra-actions menu.

## 0.6.64

- Redesigned the config manager with search, a saved-config list, selected-config details and clear actions.
- Kept the neon title styling and preserved save, load, rename, duplicate, delete and restore behavior.

## 0.6.63

- Calculated resize grip placement from the full scaled section position and size.
- Kept the resize grip hidden on the drag preview so the card layout cannot reposition it.

## 0.6.62

- Kept section resize grips outside card content layout and synchronized them to card bounds.

## 0.6.61

- Wrapped long toggle labels and expanded their rows to fit the displayed text.
- Anchored section resize grips inside their cards so they stay at the lower-right corner while cards move.

## 0.6.60

- Matched landing page panels and text to the active theme.
- Expanded the background grid to the full content width and aligned its lower edge with the landing page.
- Replaced the color picker copy, paste and reset glyphs with verified Roblox image assets.

## 0.6.59

- Added a release notice that appears once per library version and remembers the viewed version locally when file APIs are available.
- Refined the compact copy, paste and reset color picker icons.

## 0.6.58

- Added expandable control descriptions, RichText paragraphs and styled callouts.
- Added live player dropdowns, local Roblox asset icons and reusable landing page cards.

## 0.6.57

- Added overflow scrolling for tab navigation.

## 0.6.56

- Synchronized resize grips with rendered section bounds.

## 0.6.55

- Added section-sized drag landing outlines and synchronized resize grips.

## 0.6.46

- Preserved a detached avatar snapshot and restored the preview if its model is removed.
- Disabled humanoid simulation in the static viewport.

## 0.6.45

- Preserved the previous avatar preview until a replacement is ready.
- Measured wrapped labels when text, font or width changes.

## 0.6.44

- Added spacing around preview panels and scrollbars.
- Refined the local health bar illustration.

## 0.6.43

- Restored visible background gradients without multiplying dark colors.
- Aligned tab previews with cards and added a local avatar viewport.
- Expanded preview options for outlines, sizing, highlights, skeletons and bars.

## 0.6.42

- Added a dedicated top-center window drag handle.
- Added static slate and graphite background patterns, including vertical and horizontal modes.
- Added optional tab previews and a static mannequin illustration.

## 0.6.41

- Fixed title drag state scope.
- Recalculated diagonal background lines to cover the full pattern area on resize.

# Changelog

## 0.8.12

- Darkened unselected subtab text slightly more and reduced the collapse arrow to 18 × 22 pixels.

## 0.8.11

- Slightly dimmed unselected subtab labels so the selected tab is easier to distinguish.

## 0.6.40

- Fixed title-bar mouse dragging.
- Moved overlay style, Apply and Cancel controls into a centered panel.

# Changelog

## 0.8.12

- Darkened unselected subtab text slightly more and reduced the collapse arrow to 18 × 22 pixels.

## 0.8.11

- Slightly dimmed unselected subtab labels so the selected tab is easier to distinguish.

## 0.6.39

- Made the overlay style selector explicitly visible during editing and added a shortcut in the editor toolbar.

# Changelog

## 0.8.12

- Darkened unselected subtab text slightly more and reduced the collapse arrow to 18 × 22 pixels.

## 0.8.11

- Slightly dimmed unselected subtab labels so the selected tab is easier to distinguish.

## 0.6.38

- Added responsive scaling, threshold colors and editor safe zones.
- Added grouped movement, centered style selection and a hotkey to leave the editor.

# Changelog

## 0.8.12

- Darkened unselected subtab text slightly more and reduced the collapse arrow to 18 × 22 pixels.

## 0.8.11

- Slightly dimmed unselected subtab labels so the selected tab is easier to distinguish.

## 0.6.36

- Added optional overlays with text, progress bars, grouped layout and an interactive editor.

# 0.6.29 preview

- Added responsive split sections with independently visible detail panes.

# 0.6.28 preview

- Added optional card virtualization and lazy tab builders.
- Added cached fuzzy search, graph rate limits and preset color swatches.
- Added meters, split buttons, developer APIs and profile timestamps.
- Added an optional animated tab indicator.

# 0.6.27 preview

- Balanced landing-page margins and removed the title chevron.
- Smoothed title hover and made project detail rows configurable.

# 0.6.26 preview

- Added optional landing pages opened from the window title.
- Added title hover feedback and configurable project information.

# 0.6.25 preview

- Added disclosure indicators to nested sections.
- Made steppers compact and bounded; Settings columns and notification limits use them.
- Removed the README illustration.

# 0.6.24 preview

- Added nested and tabbed sections, floating sections and responsive controls.
- Added standard buttons, steppers, dials, tags and virtual lists.
- Added optional animated borders and contrast utilities.
- Added an interactive showcase and expanded API documentation.

# 0.6.23 preview

- Wrap long section labels and resize their rows automatically.
- Center notification icons and move the scrollbar toward the right edge.
- Include the latest three releases in the bundled release notes.

# 0.6.22 preview

- Restored the stable initialization path and made notification cards opt-in.
- Kept inline Configs actions, themed previews and custom notification colors.
- Added a fallback to the original notification style if card rendering fails.

# 0.6.21 preview

- Redesigned Configs with inline rename and duplicate, and confirmed defaults restoration.
- Added themed notification cards, type-specific icons, custom colors and centered previews.
- Applied neon styling to dialog titles.

# 0.6.20 preview

- Restored the stable startup path and made notification previews opt-in.
- Refined settings, window controls, config styling and toolbar active states.
- Added collapsible section animation, density presets and theme transitions.
- Added notification volume and an on-demand preview.

# 0.6.18 preview

- Highlight selected section favorites with a white button.
- Simplify the settings icon and match the window button weight.

# 0.6.17 preview

- Updated the About title and subtitle and refined window buttons.
- Corrected vector icon positioning and section header separators.
- Adjusted section action spacing and resize grip alignment.

# 0.6.16 preview

- Balanced section margins and increased spacing below tabs.
- Reworked About with a fixed header, larger close button and scrolling release notes only.
- Added section favorites, live window bounds and animation-aware neon text.

# 0.6.14 preview

- Fixed section spacing and centered toolbar icons.
- Added fixed windows, a neon startup sequence and gentle tab fades.
- Refined About and compact color swatches.
- Removed notification mute in favor of the sound toggle and updated the default cue.

# 0.6.13 preview

- Added a fixed About panel with the library version, release notes and configurable links.
- Added animated white text styling that respects the global animation setting.
- Added settings-window options to hide tabs and toolbar controls.
- Refined close buttons, resize grips and search icon alignment. Added a C config icon.

# Previous releases

# 0.6.12 preview

- Added a reusable config manager and optional background patterns and images.
- Replaced brand glyphs with Simple Icons artwork and added borderless toolbar buttons.
- Centered section controls and refined window resize handles.

# 0.6.11 preview

- Added optional side panes and an appearance snapshot for live previews.
- Added toolbar buttons with GitHub and Discord icons.
- Matched search and favorites controls to tab colors.

# 0.6.10 preview

- Added shaded header and footer bands, separated tabs, and spaced toolbar buttons.
- Softened component outlines and added subtle column dividers.
- Updated the Carbon palette and unified default section corner radii.

# 0.6.9 preview

- Balanced automatic section placement and inset section outlines.
- Added draggable section resizing and animated scroll and slider handles.
- Linked component outlines to the configurable window border.

# 0.6.8 preview

- Added customizable and shareable saved themes, surface opacity, and theme transitions.
- Added section spans, pinning, density controls, and optional left-side tabs.
- Added built-in vector-style UI icons for tabs and buttons.

# 0.6.7 preview

- Added a dedicated bottom toolbar for search and favorites.

# 0.6.6 preview

- Added an optional settings page, reversible theme preview, and high-contrast themes.
- Improved keyboard navigation, keybind conflict handling, hold mode, and cleanup.
- Extended config validation and appearance persistence, and added capability diagnostics.
- Added sortable tables, event logs, and section-wide toggle suspension.

# 0.6.5 preview

- Exposed NineUI release notes for scripts using the library.

# 0.6.4 preview

- Added full-width sections, configurable section corner shapes, dynamic dropdown options, and clearable keybinds.

- Added animated search expansion and optional notification sounds.

# 0.6.3 preview

- Moved search and favorites to the bottom-left corner above the scrolling content.

# 0.6.2 preview

- Fixed the search icon on fonts that lack the magnifying-glass character.

# 0.6.1 preview

- Added compact search, shared section scrolling, and slider handles.
- Clarified Luau instance types and translated the README into English.

# 0.6.0 preview

- Добавлены загрузчик и управление жизненным циклом интеграций через Mount и Unmount.
- Исправлены поиск по текущей вкладке, отпускание горячих клавиш и отмена отложенного автосохранения при смене профиля.

# 0.5.0 preview

Рамка и угол изменения размера, акцентные заголовки, перетаскивание с предпросмотром, сохранение порядка, этапы загрузки и боковые уведомления.

# 0.4.0 preview

- Независимая демонстрация NineUI, 15 тем, пять стилей, плавающие списки и палитра.
- K для открытия, Ctrl+K для поиска, подтверждение перед выгрузкой и OnUnload.
- История значений, профили с адаптером хранения, подключаемые компоненты.
- Сохранена схема профиля 1. Для сохранения прежнего управления явно задайте Key.

# 0.3.0

- Переводы, масштабирование, секции и профили в памяти.
