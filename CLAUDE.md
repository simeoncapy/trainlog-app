# Trainlog app: notes for Claude

Flutter app for Trainlog, on Android (Material 3) and iOS (Apple HIG, iOS 26 Liquid Glass). The maintainer writes in French: reply in French. Code, comments and commit messages are in English.

## The one principle

The model and the controller are written once; only the view changes per platform.

- **Model**: `lib/core/data` (models, database, `TripsRepository`) and `lib/core/services` (API).
- **Controller**: the app-wide providers in `lib/core/providers`, and one controller per screen (`<screen>_controller.dart`, a `ChangeNotifier`) for that screen's state and actions.
- **View**: one Material view and one iOS view per screen, reading the same controller.

A bug fixed in a controller is fixed on both platforms. A change to the iOS view cannot change Android, because it is not in the same file.

## Structure

```
lib/
  core/
    data/ services/ providers/    shared by both platforms
  features/<screen>/
    <screen>.dart                 entry: picks the view with PlatformView
    <screen>_controller.dart      state + actions (foundation.dart only)
    material/                     the Material 3 view (Android)
    cupertino/                    the iOS view (HIG + Liquid Glass)
  ui/
    design.dart                   DesignLanguage, AppDesign, PlatformView,
                                  PlatformAppBar, byDesign
    tokens/                       AppColors, AppTextSizes (iOS text sizes),
                                  AppTheme (Material + Cupertino), palettes
    adaptive/                     one API, two renderings: AdaptiveDialog,
                                  showAdaptiveContentSheet, AdaptiveSwitch,
                                  AdaptiveSegmentedButton, AdaptivePopup…
    cupertino/                    iOS-only components: liquid_glass.dart,
                                  glass_filter_parts.dart, app_grouped_list.dart,
                                  glass_menu_parts.dart…
    material/                     Material-only components picked by a facade
                                  of adaptive/ (the vehicle filter chips)
    models/                       what the views add to the core models:
                                  labels, icons, images (VehicleTypeView,
                                  TripVisibilityView, country_view, OperatorLogos)
    app_keys.dart                 the root messenger and navigator keys
  navigation/                     MaterialShell / CupertinoShell, picked by PlatformShell
  widgets/                        shared widgets not yet sorted into ui/
  app/                            AppRoot, provider wiring, globals
```

`core/` is not a catch-all: it only holds the former `data/`, `services/` and `providers/` folders, kept apart.

Every screen follows this layout (see "Migration status"). Keep it that way: a new difference between the designs goes in the two views, never in a platform branch.

## Rules

1. **A controller imports `foundation.dart` only** from Flutter: never `material.dart`, `cupertino.dart`, `widgets.dart`, `rendering.dart`, `painting.dart` or `services.dart` (the clipboard, haptics and other platform channels are called by the view, or by a service in `lib/core/services`), nor `dart:ui`. It imports no `l10n/` and holds no translated text: it exposes state and error codes, the view turns them into words. Any `ChangeNotifier` under `features/` is a controller, whatever its file name.
2. **`lib/core` never imports a view** (`features/`, `ui/`, `navigation/`, `widgets/`, `app/`), Cupertino or Liquid Glass. `lib/utils` is no way round rules 1 and 2: what the core or a controller may not import, it may not reach through a `lib/utils` file either (`utils/platform_utils.dart`, for one).
3. **`liquid_glass_widgets` is imported only in `lib/ui/cupertino/` and `lib/ui/adaptive/`** (and `main.dart`, which starts it).
4. **A `material/` folder never imports a `cupertino/` folder**, and the other way round. The same goes for the two shells (`material_shell.dart`, `cupertino_shell.dart`).
5. **Screens do not test the platform.** No `AppPlatform.isApple` (nor `isMaterial`, `isMobile`, `design`, `nativeDesign`, `debugDesignOverride`), `AppDesign.of`, `AdaptiveIcons.isA` and the like, `Platform.isIOS` / `isAndroid` / `isMacOS`, `defaultTargetPlatform`, `TargetPlatform` or `Theme.of(context).platform` in `features/`, `widgets/`, `navigation/` or `app/` (`app_root.dart` excepted: it picks `MaterialApp` or `CupertinoApp`). `lib/utils` does not test the design either; it may ask `Platform` for what is not design (user agent, location settings). The entry file picks the view with `PlatformView`; for what is not a widget (opening a dialog or a sheet) use `byDesign(context, material: …, cupertino: …)`, and for a Scaffold app bar `PlatformAppBar`. A small row or control that differs per design is a facade picking a `Material…` or `Cupertino…` widget with `PlatformView` (see the settings rows, the map controls). A design token used by shared sections comes from an inherited style the iOS view provides (see `TripDetailsStyle`), not from a platform test.
6. **Dialogs, alerts, action sheets and sheets go through `lib/ui/adaptive/`.** On iOS they are the package's Liquid Glass alert, action sheet and menu (`GlassDialog`, `showGlassActionSheet`, `GlassMenu`), which take the app's font from the Cupertino theme; screens never call `showCupertinoDialog`, `showCupertinoModalPopup`, `CupertinoAlertDialog`, `CupertinoActionSheet` or the package's dialogs themselves, not even in a `cupertino/` folder. `showDialog`, `AlertDialog` and `showModalBottomSheet` are written only in a `material/` folder or the Material shell, which iOS never draws (and in `lib/ui/adaptive`).
7. **Use `liquid_glass_widgets` before building an iOS control.** Before writing a glass or iOS component (button, menu, swipe actions, context menu, list tile, sheet, picker, toast, search bar…), look for it in the package (`lib/widgets/` of `liquid_glass_widgets` in the pub cache, or its example app) and wrap it in `lib/ui/cupertino/`. Write one only when the package has none, or when its rendering is wrong for the app (say why in a comment, e.g. the amber-tinted glass).
8. **No raw `fontSize` or `Color(0x…)` in a new view**: take them from `lib/ui/tokens/` or the theme. The iOS views take their text sizes from `AppTextSizes` (Apple's text styles: `body` 17, `subheadline` 15, `footnote` 13…) and their own colours from the `ios…` entries of `AppColors`. The test checks the iOS views (the `cupertino/` folders and `lib/ui/cupertino/`).
9. **Short messages go through `AdaptiveInformationMessage`** (`showInfo`, `showInfoWithIcon` for the package's toast with an icon, or `showUndo` for a message with an "Undo" action): a SnackBar on Android, the Liquid Glass `AppGlassToast` on iOS. Screens never build a `SnackBar` themselves (only a `material/` folder or the Material shell may).

`test/architecture_test.dart` enforces rules 1 to 6, 8 and 9 on every `flutter test` (rule 7 is a matter of judgement). The rules themselves are in `test/architecture_rules.dart`; they read single and double quoted imports and exports, and relative imports as well as `package:` ones. A rule added later may list the files that break it when it is introduced (`known`); that list only shrinks: when a listed file no longer breaks its rule the test fails and says which line to remove. Never add a file to a `known` list. Each rule also has a test on made-up sources (group `checker:`): extend it when a rule changes.

## Design decisions

- **Fonts**: Hanken Grotesk for all interface and body text, on both platforms (iOS included, never San Francisco). Space Grotesk for titles, always bold (`FontWeight.w700`) on both platforms; `AppTheme.displayFont` is already bold. Space Mono for figures.
- **iOS letter spacing**: Hanken Grotesk keeps its own spacing (`letterSpacing: 0`); do not copy San Francisco's tracking.
- **iOS segmented controls** show text only or an icon only, never both (Apple guideline).
- **iOS filter sheets** (map filter, trips search & filter) have no "Show N trips" button: the ✕ closes, the trip count is a live line under the title (`GlassSheetHeader.subtitle`), and closing the trips filter (✕ or swipe down) applies it. Android keeps its button.
- **iOS tab bar**: four tabs only (Map, Trips, Ranking, Statistics); the Trainlog menu ("Home") is the round glass button at the trailing end of the bar, on every page. "New trip" (Map and Trips) is a round clear glass button with an amber icon (`_CupertinoMainActionButton`), floating just above that menu button; on the map the recenter / follow capsule sits above it, on the same line. The pages' top controls stay as they were (map: search and filter capsule, compass; Trips: search, view, clear filter). Android keeps its centre menu button and its FAB.
- **iOS primary button**, where one is needed (`GlassPrimaryButton`, and `GlassIconButton(prominent: true)` for a round one), is the package's solid surface in amber (`GlassSurfaceStyle.solid`, `GlassButtonStyle.prominent`), not tinted glass (tinted glass looks yellow or red), with no drop shadow, and keeps its icon.
- **iOS components, one of each** (`lib/ui/cupertino`), on the package where it has the part:
  - *Grouped list*: `AppGroupedSection` and `AppListTile` (the package's `GlassListTile`) for every inset grouped list. The tile has three looks, because the lists of items, the forms and the settings do not have the same measures: `AppListTile(…)` (16 pt semibold title, subtitle, swipe and context menu), `AppListTile.form` (17 pt title, 48 pt rows) and `AppListTile.settings` (icon square, subtitle, 52 pt rows; `CupertinoSettingsRow` only adds the square). `AppDisclosure` is the grey value and chevron. Do not write another group or row.
  - *Menus*: every Liquid Glass menu is `AppGlassMenu`, its items built by `buildAppMenuItems` from `AppMenuSection` / `AppMenuEntry`. A value with up/down chevrons opening a menu is `GlassPopUpButton` (`GlassFormMenuRow` in a form, the settings menu tile, `AdaptivePopup` on iOS).
  - *Buttons*: `AdaptiveButton`, `AdaptiveFilledIconButton` and `AdaptiveDestructiveButton` draw the package's `GlassButton` on its solid surface on iOS, as `GlassPrimaryButton`.
  - *Filter capsule*: `FilterCapsule` is the package's solid `GlassChip`; its outlined, expanded and trailing-chevron variants are hand-drawn (the chip has none).
  - *Custom dialog*: `AdaptiveDialog.showCustom` lays its child on the package's glass card in a `CupertinoDialogRoute` (`GlassDialog` always adds its own buttons).
  - *Date and time*: the calendar and the time / date-and-time wheels are the package's `GlassDatePicker` in the app's popover (no Cancel / Done; closing gives the value shown). The duration wheel is hand-made (no duration mode in the package).
  - *Search*: `showGlassSearchPage` (`lib/ui/cupertino/glass_search_page.dart`) for a search over a page, on `GlassBlurPanel`, the blurred surface shared with the map's results (hand-made: the package's glass hardly blurs, the page stays readable through it).
  - *Large title*: `AppLargeTitle` (hand-made: the package's large title takes no font family).
  - Kept as they are, each with a comment saying why it is not the package's: `AdaptiveAppBar`, `AppGlassToast`'s text-only pill, `GlassDateButton`, `FilterPageDots`, `AppActionTile`, the menu's `CupertinoSheetRoute`.
- **iOS trip details sheet**: the actions are a row of four tiles pinned under the content, as on Android (icon above label, Apple Maps' place action row): Edit filled amber, Duplicate and Share tinted amber, Delete tinted red. Glass ✕ and glass visibility chip of the same height; duration without pill; distance and speed as captioned stats, not cards, scrolled sideways when they overflow (`TripDetailsStyle`).
- **Titles' capitalisation lives in the ARB**, per language (title case in English, sentence case in French); code never title-cases. iOS shows section titles as written (no all-caps, Space Grotesk bold, amber); Android may upper-case them (trip details: `TripDetailsStyle.capsTitles`).
- **Full-swipe delete** (iOS trips list, Geologs): no confirmation, but an "Undo" message for 5 seconds (`AdaptiveInformationMessage.showUndo`). A Geolog is removed at once and put back on Undo (`PreRecordProvider.restoreRecord`); a trip is only hidden, and deleted on the server once the message is gone, or at once when the list goes away or the app is paused (`PendingTripDeletesController`). The other deletions (Delete button, context menu, delete all, trip details) keep their confirmation and have no Undo.
- **Dialogs never stack**: `AdaptiveDialog` shows nothing while a dialog is already on top of the root navigator (`AdaptiveDialog.isDialogOnTop`). A page or a sheet on top does not count.
- **iOS settings**: one icon colour per section.
- **iOS ranking page**: kept close to Android. Large title with search and sort (↕ Liquid Glass menu) grouped in a glass capsule; categories as `FilterCapsule`s filled with their colour, the vehicles in one capsule opening a menu (`GlassMenuCapsule`); the "Your position" card (rank first, carbon note shown in it, no "gap to the next rank") and the unit segmented control stay in place while the inset grouped list scrolls. The search bar sits above the keyboard, as on the map, and hides the card while it is open. Railway coverage (`RailwayCoverageCupertino`) keeps the same title, sort menu and capsules, then Countries | Regions as a segmented control, the regions' country as a form row opening the picker (a sheet at half height that grows to full height, over the tab bar), and an inset grouped list. A country or region opens its own page (`RailAreaRankingController`): on iOS a glass back button, search and sort in a glass capsule, the flag and name as the large title, the position card (`PositionCardCupertino`) and an inset grouped list. A user's visited countries (`UserCountriesController`) follow the same layout on iOS: back and sort as round glass buttons, the username as the large title with the country count, an inset grouped list. A single toolbar menu is a round `GlassMenuIconButton`, not a one-item `GlassButtonGroup`. Both designs pull to refresh.
- **iOS Geolog page** (Géomémo, `SprCupertinoView`): pushed by the Cupertino shell without its navigation bar (`_ShellBareSubPage`); the page draws a glass back button, ⓘ (the explanation in a `GlassInfoButton` popover, no expansion tile), a red bin (delete all, after confirmation) and ↕ (newest / oldest first only: delete all is not a sort choice) in one glass capsule, and the large title without a count. Geologs in an inset grouped list, one group per day under pinned titles (Today, Yesterday, weekday and date). A tap selects (selection haptic): the row turns amber-soft with a round D (green) / A (red) badge. A trailing round note button (grey outline, solid amber with a note); swipe left for Delete (a full swipe deletes without asking, with an "Undo" toast for a few seconds) and Note; long press for the same. A floating glass bar: "Record", or "Delete (n)" tinted red and "Create a trip" once Geologs are selected; Record and Create a trip are glass with an amber icon and label, not solid amber (an exception to the iOS primary button rule, Siméon's choice); under a glass pill giving `SprPageActions.selectionHint` (red on an error); no error banner. Its questions: picker sheets for the station and the vehicle type, action sheets for train / metro / rail and the note conflicts (`spr_dialogs.dart` dispatches with `byDesign`).
- **Tags and tickets**: grouped lists on both designs, no wallet cards. A trip keeps its own price beside its tickets. In the trip forms, tags are in the Details step and tickets at the top of the Ticket step (`TripTagsField`, `TripTicketsField`), not in the Geolog note. A ticket that fits the trip is suggested, never selected by itself. The next leg keeps the tags and the passes still valid, never a single ticket. Pickers (`showAdaptiveChoiceSheet`) apply each choice as it is made: iOS form sheet with ✕ and the search at the bottom, Android bottom sheet with "Done". Deleting asks first, on both platforms. The trips search and the map filter have a Tags section (hidden while the user has no tag; several tags: the trips with any of them); the trips search's text finds the trips of the tags it names too (`TripsFilterResult.keywordTripIds`). The local trips do not know their tags, so both filters go through the trip ids of `TagsProvider` and follow its changes; the map's choice is not kept between two starts of the app.
- **Friends** (`features/friends`, in the menu's Explore cards with the number of requests to answer): requests received, friends, requests sent, as grouped lists on both designs. Adding someone is a search (`showAdaptiveSearchPick`: FAB on Android, round glass button on iOS) that sends the request on the tap of a result, never on Return. Removing a friend asks first; declining or taking back a request does not. A friend opens their profile, the website's page. A change of the friends refreshes the tags, which hold their names for the invitations.
- **Map theme**: the map has its own light / dark / same-as-app setting; on iOS the map page chrome and its sheets follow it (`MapThemeScope`).
- **Android must not change by accident.** A refactor moves Material code without editing it; compare Android screenshots before and after when a Material file is touched.
- `PastFutureSelector`, `VehicleEnergySelector` and `TripVisibilitySelector` (`lib/widgets/`) are unused but kept on purpose for now.

## Adding or migrating a screen

1. Put the state and actions in `<screen>_controller.dart` (a `ChangeNotifier`, `foundation.dart` only). Calls to the API and to the providers go there, not in a widget.
2. Write `material/<screen>_material_view.dart` and `cupertino/<screen>_cupertino_view.dart`, each reading the controller. Move the existing Material code as is.
3. In `<screen>.dart`, provide the controller and pick the view:

   ```dart
   ChangeNotifierProvider(
     create: (_) => TripsFilterController(repo),
     child: PlatformView(
       material: (_) => const TripsFilterMaterialView(),
       cupertino: (_) => const TripsFilterCupertinoView(),
     ),
   )
   ```
4. Remove the screen from the `known` lists it no longer breaks in `test/architecture_rules.dart`.
5. Add controller unit tests, and widget tests for both views.

## Testing

```sh
flutter test
flutter analyze
```

The app normally draws the design of the device. In a widget test, force one with `AppPlatform.debugDesignOverride = DesignLanguage.cupertino;` (reset it in `tearDown`) to test the iOS view on any machine; see `test/adaptive_dialog_test.dart`. `AppDesign` can also override the design for one subtree.

## Migration status

Done for the whole app (branch `ios-material-adaptation-refactor`). The architecture test was hardened afterwards (relative imports, `lib/utils`, more platform checks, rules 6 and 8): the files it then caught are in the `known` lists of `test/architecture_rules.dart`, to be emptied.

- Foundation: `lib/core`, `lib/ui`, `AppDesign` / `PlatformView` / `PlatformAppBar` / `byDesign`, the architecture test, iOS dialogs through `AdaptiveDialog`, Hanken Grotesk everywhere, bold titles.
- `lib/core` holds no view code and no translated text. It imports no Flutter widgets library (`material.dart`, `cupertino.dart`, `widgets.dart`), no `l10n`, no `lib/ui` and no `utils/platform_utils.dart`: only `foundation.dart` and `dart:ui` types (`Color`, `Locale`). Three imports of `material.dart` remain, each limited with `show` to a value type: `ThemeMode` (`SettingsProvider`) and `TimeOfDay` (`TripFormModel`, `PreRecordProvider`). The architecture test only checks the imports of rule 2; the rest is not enforced yet. What the views need from a model is an extension outside core:
  - shared by `features/`, `widgets/` and `ui/`, in `lib/ui/models`: `VehicleType` label and icon (`VehicleTypeView`), `TripVisibility` label, long label and icon (`TripVisibilityView`), a country's localized name (`countryDetailOf`, `Trips.countryDetails`), the operator logos as images (`OperatorLogos`; `TrainlogProvider` only gives their URLs);
  - for one feature, in that feature: `GraphType` / `GraphUnit` labels and icons and the formatting of the statistics totals (`features/statistics/statistics_labels.dart`), the statistics graph images (`statistics_graph_images.dart`), the country names of the railway coverage (`features/ranking/railway_coverage_names.dart`: the ranking model and `RailwayCoverageProvider` sort by a name the views give). `EnergyType` and `TimeMoment` are plain enums: the widgets that show them name them.
  - `SettingsProvider` is given the supported languages by `main.dart`. Core still imports `lib/utils` (`text_utils`, `number_formatter`, `date_utils`, `map_color_palette`), some of which import Flutter widgets or the translations themselves.
- `lib/ui` imports neither `features/`, `widgets/` nor `app/`: the trip details sheet opener is in its feature (`trips/detail_sheet/show_trip_details_sheet.dart`).
- Screens with a controller and two views: map page (`MapPageController`: position, follow, place search — full-screen overlay on Android, glass search bar above the keyboard with a blurred results panel on iOS; the flutter_map camera stays in the entry, which applies the controller's camera requests; shared `MapCanvas`), trips page (`TripsPageController`; the list is read page by page by `TripsListController` for the Material cards and the iOS grouped list alike, and the table, shown by both designs, by `TripsTableController`), trips search & filter (`TripsFilterController`, When section, country / operator picker), trip details actions (`TripActionsController`), ranking page (`RankingPageController` for the search, around `RankingProvider`; railway coverage has a Material and an iOS view around `RailwayCoverageProvider`; the area drill-down page has `RailAreaRankingController` and the user's countries page `UserCountriesController`, each with two views).
- Screens with an entry picking two views around an existing provider: Smart Prerecorder (`PreRecordProvider`, `SprPageActions`; the Geolog note has `GeologNoteController`, and its station search `GeologStationSearchController` for the Material page and the iOS glass search), trip details sheet (shared `TripDetailsSections`, iOS `TripDetailsStyle`), map filter (`PolylineProvider`).
- Add trip wizard (`AddTripWizardController`): the steps of both designs read the same step controllers, `WhenStepController`, `RouteStepController` (the two `RouteEndpointController`s, their swap, the station search through `DebouncedSearch`), `OperatorStepController` and `CheckRouteStepController`; the ticket defaults come from `AddTripWizardController.prepareTicketDefaults` and a typed price from `TripFormModel.setPriceText`. The Material steps and the widgets only Android draws are in `trips_add/material/steps` and `trips_add/material/widgets`. One rule differs per design, on purpose: the arrival day (`WhenStepController.offersArrivalDay`; Android leaves it empty until a day is picked).
- Tags, tickets and friends (`features/tags`, `features/tickets`, `features/friends`): list, page and form each have a controller and two views; their controllers extend `UserListController` (one change at a time, its failure as a code). `TagsProvider`, `TicketsProvider` and `FriendsProvider` (`UserListProvider`) read the website's own `tag_list` / `ticket_list` / `friends` with `fromApp=true` and keep the last answer for offline reading; a server that predates it gives `ServerTooOldException`, and the pages fall back to the web page. `TripFormModel.ticketIds` / `tagIds` are null when those of a saved trip are not known: the form then hides them, and saving leaves them alone.
- Path editor of the edit form (`EditTripPathController`, a Material and an iOS view, the shared `EditTripPathBody`).
- Facades over Material / iOS renderings: settings rows (`SettingsController`, which also holds the settings that are written in pairs), map controls, trip form app bar and section bar.
- Adaptive components moved to `lib/ui/adaptive`: `AppStepsTabBar`, the bottom sheet picker, `AdaptiveSearchField`, `AdaptiveProgressIndicator`, `AdaptiveSheetHandle`; to `lib/ui/cupertino`: `GlassPopUpButton`, the glass date popover, the glass search page.

Not done, worth doing as screens are redesigned: the trip editor still keeps its state in the widget rather than in a controller. In the add trip wizard: the Material ticket step still keeps a copy of the currency and the purchase date in its State; `OperatorSearchOverlay` (`lib/widgets/trip_form`, Android only, shared with the edit form) searches and commits operators on its own instead of through `OperatorStepController`; the details and vehicle steps write to the form directly in both designs. `edit_trip_when_page.dart`, `edit_trip_vehicle_type_page.dart` and `trips_edit_copy/sections/` are drawn by Android only but are not under `material/` yet. The Material dialogs with custom content (duration picker, relative date and time picker, router help, exit confirmations of the wizard and of the path editor) are built in their `material/` file, not through `AdaptiveDialog`, which cannot draw them the same.

## Branches

- Feature branches merge into `general-improvement`, which merges into `main`.
- iOS redesign: sub-branches merge into `ios-redesign-liquid-glass`.
- Architecture refactor: sub-branches start from and merge into `ios-material-adaptation-refactor`, which merges into `ios-redesign-liquid-glass`.
