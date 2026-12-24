// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Tagalog (`tl`).
class AppLocalizationsTl extends AppLocalizations {
  AppLocalizationsTl([String locale = 'tl']) : super(locale);

  @override
  String get appTitle => 'Trainlog';

  @override
  String get language => 'Tagalog';

  @override
  String get languageWithEmoji => '🇵🇭 Tagalog';

  @override
  String get appVersion => 'App version';

  @override
  String get appVersionCopied => 'Nakopya na ang version number';

  @override
  String get filterButton => 'Filter';

  @override
  String get descendingOrder => 'I-ayos Pababa';

  @override
  String get ascendingOrder => 'I-ayos Paakyat';

  @override
  String get deleteAll => 'Ibura lahat';

  @override
  String get deleteAllShort => 'Lahat';

  @override
  String get deleteSelection => 'Ibura ang selection';

  @override
  String get deleteSelectionShort => 'Selection';

  @override
  String get deleteButton => 'Ibura';

  @override
  String get loginButton => 'Login';

  @override
  String get logoutButton => 'Logout';

  @override
  String get loggedOut => 'Na log out na';

  @override
  String get createAccountButton => 'Gumawa ng account';

  @override
  String get createAccountTitle => 'Gumawa ng account';

  @override
  String get emailLabel => 'Email';

  @override
  String get emailHint => 'ikaw@example.com';

  @override
  String get emailHelper =>
      'Ginagamit ang email kung sakaling makalimutan mo ang password';

  @override
  String get emailRequiredLabel => 'Kailangan ang email';

  @override
  String get emailValidLabel => 'Gumamit ng tamang email';

  @override
  String get usernameLabel => 'Username';

  @override
  String get usernameRequiredLabel => 'Kailangan ang username';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordShowLabel => 'Ipakita ang password';

  @override
  String get passwordHideLabel => 'Itago ang password';

  @override
  String get passwordRequiredLabel => 'Kailangan ang password';

  @override
  String get createAccountButtonShort => 'Gumawa';

  @override
  String get createAccountPrivacyPolicy =>
      'Sa pag sign up, sumasang-ayon ka sa aming Privacy Policy.';

  @override
  String get createAccountPrivacyPolicyLink => 'Privacy Policy';

  @override
  String get loginWelcomeBack => 'Maligayang pagbabalik';

  @override
  String get loginSubtitle => 'I-log ang iyong susunod na biyahe';

  @override
  String get loginNewHere => 'Bago dito?';

  @override
  String get changeInstance => 'Baguhin ang instance';

  @override
  String get instanceSelectorLabel => 'Instance';

  @override
  String get errorCreationAccount => 'May mali sa pag gawa ng account.';

  @override
  String get errorCreationAccountUnreachable =>
      'Hindi maabot ang server. Suriin ang iyong koneksyon at subukang muli.';

  @override
  String get errorCreationAccountLogin =>
      'Nagawa ang iyong account, pero hindi ka naka-log in. Mangyaring mag-log in.';

  @override
  String get createAccountVerifying => 'Sinusuri na hindi ka robot…';

  @override
  String get connectionError => 'May mali sa credentials mo';

  @override
  String get refreshCompleted => 'Na refresh na';

  @override
  String get nextButton => 'Sunod';

  @override
  String get previousButton => 'Balik';

  @override
  String get validateButton => 'I-save';

  @override
  String get continueButton => 'Tumuloy';

  @override
  String get nameField => 'Pangalan';

  @override
  String get auto => 'Auto';

  @override
  String get energy => 'Enerhiya';

  @override
  String get energyElectric => 'Kuryente';

  @override
  String get energyElectricShort => 'Elec. ';

  @override
  String get energyThermic => 'Langis';

  @override
  String get energyThermicShort => 'Langis';

  @override
  String get energyHydrogen => 'Hydrogen';

  @override
  String get energyHydrogenShort => 'H2';

  @override
  String get manual => 'manual';

  @override
  String get seat => 'Upuan';

  @override
  String get distance => 'Distansya';

  @override
  String get duration => 'Haba ng byahe';

  @override
  String get noData => 'Walang datos';

  @override
  String get operator => 'Operator';

  @override
  String get material => 'Materyal';

  @override
  String get fillRequiredFields => 'Ipasok ang lahat ng bagay';

  @override
  String get visibility => 'Visibility';

  @override
  String get visibilityPublic => 'Pampubliko';

  @override
  String get visibilityPublicLong => 'Lakbay pampubiklo';

  @override
  String get visibilityFriends => 'Kaibigan';

  @override
  String get visibilityFriendsLong => 'Ipakita sa kaibigan lamang';

  @override
  String get visibilityPrivate => 'Pribado';

  @override
  String get visibilityPrivateLong => 'Lakbay pribado ';

  @override
  String get visibilityRestricted => 'Tago';

  @override
  String get visibilityRestrictedLong => 'Tagong lakbay';

  @override
  String get helpTitle => 'Tulong';

  @override
  String get pageNotImplementedYet =>
      'Hindi pa nagagawa ang page. Maipapakita lamang ang website version. Hindi optimized ang user interface ';

  @override
  String get departureSingleCharacter => 'D';

  @override
  String get arrivalSingleCharacter => 'A';

  @override
  String get locationServicesDisabled =>
      'Hindi available ang location services';

  @override
  String get locationPermissionDenied => 'Bawal pumasok';

  @override
  String get duplicateBtnLabel => 'Idoble ';

  @override
  String get newBadge => 'BAGO';

  @override
  String nbrPassengers(num count) {
    return '$count pasahero';
  }

  @override
  String get dialogueDefaultInfoTitle => 'Impormasyon';

  @override
  String get dialogueChangeInstanceTitle => 'Ibago ang trainlog instance';

  @override
  String get dialogueChangeInstanceButton => 'Ibago';

  @override
  String get dialogueChangeInstanceCustomLabel => 'Custom instance ';

  @override
  String get daySingleCharacter => 'D';

  @override
  String get setBtnLabel => 'Iset';

  @override
  String get appLoading => 'Ina-load ang app, maghintay ng saglit';

  @override
  String get dataLoading => 'Ina-load ang data, maghintay ng saglit';

  @override
  String get settingsAppCategory => 'App Settings';

  @override
  String get settingsMapCategory => 'Map Settings';

  @override
  String get settingsAccountCategory => 'Account Settings';

  @override
  String get settingsDangerZoneCategory => 'Mapanganib na lugar';

  @override
  String get settingsLanguage => 'Lengwahe';

  @override
  String get settingsThemeMode => 'Thema ';

  @override
  String get settingsDark => 'Madilim';

  @override
  String get settingsLight => 'Maliwanag';

  @override
  String get settingsDateFormat => 'Petsa';

  @override
  String get settingsHourFormat12 => '12 oras';

  @override
  String get settingsExampleShort => 'Hal:';

  @override
  String get settingsCurrency => 'Default currency';

  @override
  String get settingsSprRadius =>
      'Pinakamalaking radius para sa paghahanap ng istasyon sa Geolog';

  @override
  String get settingsLandingPage => 'Panimulang pahina';

  @override
  String get settingsSystem => 'Sistema';

  @override
  String get settingsMapTheme => 'Tema ng mapa';

  @override
  String get settingsMapThemeFollowApp => 'Auto';

  @override
  String get settingsMapPathDisplayOrder =>
      'Ayos ng mga ruta ng biyahe sa mapa';

  @override
  String get settingMapPathDisplayOrderByCreation =>
      'Ayusin ayon sa petsa ng paglikha';

  @override
  String get settingMapPathDisplayOrderByTrip =>
      'Ayusin ayon sa petsa ng lakbay';

  @override
  String get settingMapPathDisplayOrderByTripAndPlane =>
      'Ayusin ayon sa petsa ng lakbay (kasama ang flights)';

  @override
  String get settingsMapColorPalette => 'Kulay ng trip';

  @override
  String get settingsMapColorPaletteTrainlogApp => 'Trainlog App';

  @override
  String get settingsMapColorPaletteTrainlogWeb => 'Trainlog Web';

  @override
  String get settingsMapColorPaletteColourBlind => 'Kulay para sa colorblind';

  @override
  String get settingsMapColorPaletteTrainlogRed => 'Pula';

  @override
  String get settingsMapColorPaletteTrainlogGreen => 'Berde';

  @override
  String get settingsMapColorPaletteTrainlogBlue => 'Asul';

  @override
  String get settingsMapColorPaletteVibrantTones => 'Matingkad na kulay';

  @override
  String settingsCache(Object size) {
    return '$size MiB';
  }

  @override
  String get settingsCacheClearButton => 'Ibura';

  @override
  String get settingsCacheTitle => 'Naka-cache na data';

  @override
  String get settingsCacheClearConfirmTitle => 'Ibura ang cache?';

  @override
  String get settingsCacheClearConfirmMessage =>
      'Sigurado ka bang gusto mong tanggalin ang naka-cache na data? Hindi na ito maibabalik. Maaaring mas matagal ang susunod na pag-load ng app.';

  @override
  String get settingsCacheClearGeologsToggle =>
      'Burahin din ang lahat ng Geologs';

  @override
  String get settingsCacheClearedMessage => 'Nabura ang cache';

  @override
  String get settingsDisplayUserMarker => 'Ipakita ang kasalukurang lugar';

  @override
  String get settingsDisplayTripDirection => 'Ipakita ang direksyon ng biyahe';

  @override
  String get settingsDeleteAccount => 'Ibura ang account';

  @override
  String get settingsDeleteAccountButton => 'Ibura';

  @override
  String get deleteAccountDialogTitle => 'Ibura ang iyong account';

  @override
  String get deleteAccountDialogWarning =>
      'Permanenteng buburahin nito ang iyong account at lahat ng laman nito: mga biyahe, plano, tag, tiket, trainset, at setting. Hindi na ito maibabalik.';

  @override
  String get deleteAccountPasswordLabel =>
      'Ilagay ang iyong password para kumpirmahin';

  @override
  String deleteAccountConfirmLabel(Object username) {
    return 'I-type ang iyong username para kumpirmahin: $username';
  }

  @override
  String get deleteAccountConfirmButton =>
      'Permanenteng ibura ang aking account';

  @override
  String get deleteAccountConfirmMismatch =>
      'Hindi tugma ang username na itinype mo. Hindi nabura ang account.';

  @override
  String get deleteAccountWrongPassword =>
      'Mali ang password. Hindi nabura ang account.';

  @override
  String get deleteAccountFailed =>
      'Hindi nabura ang account. Tingnan ang iyong koneksyon at subukang muli.';

  @override
  String get deleteAccountSuccess =>
      'Permanenteng nabura ang iyong account at lahat ng data nito.';

  @override
  String get featureAvailableNextUpdate =>
      'Magiging available sa susunod na update';

  @override
  String get settingsHideWarningMessage => 'Itago ang babala';

  @override
  String get settingsAccountLeaderboard =>
      'Lumabas sa pampublikong leaderboard';

  @override
  String get settingsAccountFriendSearch => 'Lumabas sa friend search';

  @override
  String get settingsAccountAppearGlobal => 'Lumabas sa global live map';

  @override
  String get settingsAccountAppearGlobalSubtitle =>
      '(byaheng pamubliko lamang)';

  @override
  String get settingsAccountVisibility => 'Visibility sa iba';

  @override
  String get settingsAccountVisibilitPrivateHelper =>
      'Ang iyong account ay nananatiling ganap na pribado. Walang sinuman ang maaaring tumingin sa anumang detalye o nilalaman.';

  @override
  String get settingsAccountVisibilitRestrictedHelper =>
      'Maaaring ibahagi ang mga indibidwal na biyahe gamit ang mga trip-ID, na nagtatago ng personal na data. Ngunit ang pampublikong profile ay nananatiling hindi maa-access.';

  @override
  String get settingsAccountVisibilitPublicHelper =>
      'Ang public profile mo ay maa-access gamit ang username mo.';

  @override
  String get settingsInstanceUrl => 'Trainlog instance';

  @override
  String get settingsInstanceMsg =>
      'Maari mo ibago ang path ng Trainlog instance gamit ang application sa login page';

  @override
  String get settingsLicenses => 'Mga lisensya';

  @override
  String get menuHomeLabel => 'Home';

  @override
  String get mapResetOrientation => 'Ituro sa hilaga';

  @override
  String get mapRecenter => 'Bumalik sa aking posisyon';

  @override
  String get mapFollowPosition => 'Sundan ang aking posisyon';

  @override
  String get menuMapTitle => 'Mapa';

  @override
  String get menuTripsTitle => 'Byahe';

  @override
  String get menuRankingTitle => 'Ranking';

  @override
  String get rankingYourPosition => 'Iyong posisyon';

  @override
  String rankingPositionValue(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '#$count',
    );
    return '$_temp0';
  }

  @override
  String get rankingTypeTotal => 'Kabuuan';

  @override
  String get rankingTypeVehicles => 'Sasakyan';

  @override
  String get rankingTypeWorld => 'Mundo';

  @override
  String get rankingTypeRailwayCoverage => 'Saklaw ng riles';

  @override
  String get rankingTypeCountries => 'Mga bansa';

  @override
  String get rankingTypeCarbon => 'CO2e';

  @override
  String get rankingUnitTrips => 'Mga biyahe';

  @override
  String get rankingUnitTotalCarbon => 'Kabuuang CO2e';

  @override
  String get rankingUnitCarbonPerKm => 'CO2e/km';

  @override
  String get rankingCarbonExplanation =>
      'Mas mababang g/km ay mas mabuti — ang pinaka-carbon-efficient na manlalakbay ang nangunguna.';

  @override
  String get rankingSortAlphabetical => 'Ayusin ayon sa alpabeto';

  @override
  String get rankingSortMenu => 'Ayusin';

  @override
  String get rankingSortByValue => 'Ayusin ayon sa halaga';

  @override
  String get rankingOrderAscending => 'Pataas';

  @override
  String get rankingOrderDescending => 'Pababa';

  @override
  String get rankingWorldCovered => 'Na-cover na mga squares sa mundo';

  @override
  String get rankingCountriesVisited => 'Mga bansang nabisita';

  @override
  String rankingCountryCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'mga bansa',
      one: 'bansa',
    );
    return '$_temp0';
  }

  @override
  String get rankingNotRanked => 'Hindi naka-ranggo';

  @override
  String get rankingSearchHint => 'Maghanap ng user…';

  @override
  String get railCoverageCountriesTab => 'Mga bansa';

  @override
  String get railCoverageRegionsTab => 'Mga rehiyon';

  @override
  String get railCoverageSelectRegion => 'Pumili ng bansa';

  @override
  String railCoverageRegionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count na rehiyon',
      one: '$count rehiyon',
    );
    return '$_temp0';
  }

  @override
  String railCoverageAreaSubtitle(String area) {
    return 'Saklaw ng riles ng $area';
  }

  @override
  String get railCoverageYou => 'Ikaw';

  @override
  String get menuStatisticsTitle => 'Istatistika';

  @override
  String get menuDashboardTitle => 'Dashboard';

  @override
  String get menuCoverageTitle => 'Sakop';

  @override
  String get menuTagsTitle => 'Tags';

  @override
  String get menuTicketsTitle => 'Tiket';

  @override
  String get menuFriendsTitle => 'Friends';

  @override
  String get menuSmartPrerecorderTitle => 'Geolog';

  @override
  String get menuSettingsTitle => 'Settings';

  @override
  String get menuAboutTitle => 'Tungkol sa app';

  @override
  String get menuYouTitle => 'Ikaw';

  @override
  String get menuExploreSectionTitle => 'Tuklasin';

  @override
  String get menuMenuSectionTitle => 'Menu';

  @override
  String get menuShareProfile => 'Ibahagi ang profile';

  @override
  String get menuInboxTitle => 'Inbox';

  @override
  String menuTripCountLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'biyahe',
    );
    return '$_temp0';
  }

  @override
  String menuTripCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count biyahe',
      zero: 'Walang biyahe',
    );
    return '$_temp0';
  }

  @override
  String get mapFilterYearsAllBtn => 'Lahat';

  @override
  String get mapFilterYearsNoneBtn => 'Wala';

  @override
  String get mapFilterVehicleTypeAllBtn => 'Lahat';

  @override
  String get mapFilterVehicleTypeNoneBtn => 'Wala';

  @override
  String get filterSelectAll => 'Piliin lahat';

  @override
  String get filterDeselectAll => 'Alisin lahat';

  @override
  String get mapFilterTitle => 'I-filter ang mapa';

  @override
  String get mapFilterReset => 'I-reset';

  @override
  String get mapFilterTimeRange => 'Saklaw ng panahon';

  @override
  String get mapFilterSelectYears => 'Pumili ng mga taon';

  @override
  String get mapFilterUnknownFuture => 'Hindi alam na hinaharap';

  @override
  String get mapFilterUnknownPast => 'Hindi alam na nakaraan';

  @override
  String filterTripCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count byahe',
      one: '1 byahe',
      zero: 'Walang byahe',
    );
    return '$_temp0';
  }

  @override
  String mapFilterShowTrips(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ipakita ang $count byahe',
      zero: 'Walang byahe',
    );
    return '$_temp0';
  }

  @override
  String get tripPathLoading =>
      'Ang byahe mo ay nag loload, mag hintay ng saglit';

  @override
  String get mapLockedOnPosition => 'Sinusundan ng mapa ang iyong posisyon';

  @override
  String get yearTitle => 'Taon';

  @override
  String get yearAllList => 'Lahat';

  @override
  String get yearPastList => 'Nakaraan';

  @override
  String get yearFutureList => 'Future';

  @override
  String get typeTitle => 'Uri ng sasakyan';

  @override
  String get typeTrain => 'Tren';

  @override
  String get typeTram => 'Tramway';

  @override
  String get typeMetro => 'Subway';

  @override
  String get typeBus => 'Bus';

  @override
  String get typeCar => 'Kotse';

  @override
  String get typePlane => 'Eroplano';

  @override
  String get typeFerry => 'Ferry';

  @override
  String get typeAerialway => 'Cable car';

  @override
  String get typeWalk => 'Lakad';

  @override
  String get typePoi => 'Lugar na pinuntahan';

  @override
  String get typeCycle => 'Bisikleta';

  @override
  String get typeHelicopter => 'Helikopter';

  @override
  String get typeEScooter => 'E-Scooter';

  @override
  String get typeFunicular => 'Funicular';

  @override
  String get typeSki => 'Ski';

  @override
  String get typeRail => 'Rail (others)';

  @override
  String get tripsTableHeaderOriginDestination => 'Pinagmulan/Patutunguhan';

  @override
  String get tripsTableHeaderOrigin => 'Pinagmulan';

  @override
  String get tripsTableHeaderDestination => 'Patutunguhan';

  @override
  String get tripsTableHeaderStartTime => 'Oras ng pag alis';

  @override
  String get tripsTableHeaderEndTime => 'Oras ng pagdating';

  @override
  String get tripsTableHeaderLineName => 'Linya';

  @override
  String get tripsTableHeaderTripLength => 'Haba';

  @override
  String get tripsTableHeaderVisibility => 'Bisi.';

  @override
  String tripsDetailTitle(Object vehicle) {
    return 'Ang byahe sa $vehicle';
  }

  @override
  String tripsDetailPurchasedDate(Object date) {
    return 'binili sa $date';
  }

  @override
  String get tripsDetailsSectionDetails => 'Detalye';

  @override
  String get tripsDetailsLabelVehicle => 'Sasakyan';

  @override
  String get tripsDetailsLabelRegistration => 'Rehistrasyon';

  @override
  String tripsDetailsSectionOperator(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Operators',
      one: 'Operator',
    );
    return '$_temp0';
  }

  @override
  String tripsDetailsSectionCountry(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mga bansa',
      one: 'Bansa',
    );
    return '$_temp0';
  }

  @override
  String get tripsDetailsSectionTicket => 'Tiket';

  @override
  String get tripsDetailsSectionNotes => 'Notes';

  @override
  String get tripsDetailsMetricAvgSpeed => 'Karaniwang bilis';

  @override
  String get tripsDetailsNoDate => 'Walang petsa';

  @override
  String get tripsDetailsEditButton => 'Edit';

  @override
  String get tripsDetailsDeleteDialogTitle => 'Ibura ang byahe?';

  @override
  String get tripsDetailsDeleteDialogMessage =>
      'SIgurado ka na gusto mo ibura ang byahe?';

  @override
  String get tripsDetailsDeleteFailed => 'Hindi mabura ang byahe';

  @override
  String get tripsDetailsDeleteSuccess => 'Nabura ang byahe';

  @override
  String get tripsFilterAllYears => 'Lahat ng Taon';

  @override
  String get tripsSearchFilterTitle => 'Maghanap ng biyahe';

  @override
  String get tripsSearchFilterSearchHint => 'Mga istasyon, linya, tag...';

  @override
  String get tripsSearchFilterWhen => 'Kailan';

  @override
  String get tripsSearchFilterAllTime => 'Lahat ng panahon';

  @override
  String get tripsSearchFilterThisYear => 'Ngayong taon';

  @override
  String get tripsSearchFilterPast30Days => 'Nakaraang 30 araw';

  @override
  String get tripsSearchFilterFrom => 'Mula';

  @override
  String get tripsSearchFilterTo => 'Hanggang';

  @override
  String get tripsSearchFilterOn => 'Sa';

  @override
  String get tripsSearchFilterOnHelper =>
      'Mga biyahe lang sa eksaktong araw na ito';

  @override
  String get tripsSearchFilterCustom => 'Custom';

  @override
  String get tripsSearchFilterCustomMenu => 'Custom…';

  @override
  String get tripsSearchFilterAny => 'Lahat';

  @override
  String get tripsSearchFilterNoDate => 'Wala';

  @override
  String get tripsSearchFilterCountries => 'Mga bansa';

  @override
  String get tripsSearchFilterOperators => 'Mga operator';

  @override
  String get tripsSearchFilterAdd => 'Idagdag';

  @override
  String get tripsSearchFilterAllCountriesFromTrips =>
      'Lahat ng bansa mula sa iyong mga biyahe';

  @override
  String get tripsSearchFilterAllOperatorsFromTrips =>
      'Lahat ng operator mula sa iyong mga biyahe';

  @override
  String get tripsSearchFilterSearchCountries => 'Maghanap ng bansa...';

  @override
  String get tripsSearchFilterSearchOperators => 'Maghanap ng operator...';

  @override
  String get tripsSearchFilterDone => 'Tapos na';

  @override
  String get filterClearButton => 'Ibura ang filter';

  @override
  String get tripsAddButton => 'Bag. biyahe';

  @override
  String get tripsTableViewTooltip => 'Talahanayan';

  @override
  String get tripsCardViewTooltip => 'Mga card';

  @override
  String get graphTypeCountry => 'Bansa';

  @override
  String get graphTypeYears => 'Taon';

  @override
  String get graphTypeItinerary => 'Itinerary';

  @override
  String typeStation(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'train': 'Station',
      'plane': 'Airport',
      'bus': 'Hintuan',
      'tram': 'Station',
      'metro': 'Station',
      'ferry': 'Port',
      'helicopter': 'Heliport',
      'aerialway': 'Station',
      'other': 'Location',
    });
    return '$_temp0';
  }

  @override
  String typeStations(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'train': 'Station',
      'plane': 'Airport',
      'bus': 'Hintuan',
      'tram': 'Station',
      'metro': 'Station',
      'ferry': 'Port',
      'helicopter': 'Heliport',
      'aerialway': 'Station',
      'other': 'Location',
    });
    return '$_temp0';
  }

  @override
  String typeStationAddress(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'train': 'Address of the station',
      'plane': 'Address of the airport',
      'bus': 'Address of the stop',
      'tram': 'Address of the station',
      'metro': 'Address of the station',
      'ferry': 'Address of the port',
      'helicopter': 'Address of the heliport',
      'aerialway': 'Address of the station',
      'other': 'Address of the location',
    });
    return '$_temp0';
  }

  @override
  String enterStation(String direction, String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'train': 'Please enter the departure station',
      'plane': 'Please enter the departure airport',
      'bus': 'Please enter the departure stop',
      'tram': 'Please enter the departure station',
      'metro': 'Please enter the departure station',
      'ferry': 'Please enter the departure port',
      'helicopter': 'Please enter the departure heliport',
      'aerialway': 'Please enter the departure station',
      'other': 'Please enter the departure location',
    });
    String _temp1 = intl.Intl.selectLogic(type, {
      'train': 'Please enter the arrival station',
      'plane': 'Please enter the arrival airport',
      'bus': 'Please enter the arrival stop',
      'tram': 'Please enter the arrival station',
      'metro': 'Please enter the arrival station',
      'ferry': 'Please enter the arrival port',
      'helicopter': 'Please enter the arrival heliport',
      'aerialway': 'Please enter the arrival station',
      'other': 'Please enter the arrival location',
    });
    String _temp2 = intl.Intl.selectLogic(type, {
      'train': 'Please enter the station',
      'plane': 'Please enter the airport',
      'bus': 'Please enter the stop',
      'tram': 'Please enter the station',
      'metro': 'Please enter the station',
      'ferry': 'Please enter the port',
      'helicopter': 'Please enter the heliport',
      'aerialway': 'Please enter the station',
      'other': 'Please enter the location',
    });
    String _temp3 = intl.Intl.selectLogic(direction, {
      'departure': '$_temp0',
      'arrival': '$_temp1',
      'other': '$_temp2',
    });
    return '$_temp3';
  }

  @override
  String manualNameStation(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'train': 'Manual name of the station',
      'plane': 'Manual name of the airport',
      'bus': 'Manual name of the stop',
      'tram': 'Manual name of the station',
      'metro': 'Manual name of the station',
      'ferry': 'Manual name of the port',
      'helicopter': 'Manual name of the heliport',
      'aerialway': 'Manual name of the station',
      'other': 'Manual name of the location',
    });
    return '$_temp0';
  }

  @override
  String searchStationHint(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'train': 'Search station...',
      'plane': 'Search airport...',
      'bus': 'Search stop...',
      'tram': 'Search station...',
      'metro': 'Search station...',
      'ferry': 'Search port...',
      'helicopter': 'Search heliport...',
      'aerialway': 'Search station...',
      'other': 'Search location...',
    });
    return '$_temp0';
  }

  @override
  String get statisticsGraphUnitTrips => 'Byahe';

  @override
  String get statisticsGraphUnitDistance => 'Layo';

  @override
  String get statisticsGraphUnitCo2 => 'CO2';

  @override
  String get statisticsTripsUnitBase => 'byahe';

  @override
  String statisticsTripsUnitFor(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'byahe',
    );
    return '$_temp0';
  }

  @override
  String get statisticsTripsUnitKilo => 'isang libong byahe';

  @override
  String get statisticsTripsUnitMega => 'isang milyong byahe';

  @override
  String get statisticsTripsUnitGiga => 'isang bilyong byahe';

  @override
  String get statisticsOtherLabel => 'Other';

  @override
  String get statisticsAllVehicles => 'Lahat ng uri';

  @override
  String statisticsPartialLoadWarning(String types) {
    return 'Hindi ma-load ang statistics para sa: $types';
  }

  @override
  String get statisticsTotalLabel => 'Lahat';

  @override
  String get statisticsUnitLabel => 'Unit:';

  @override
  String get statisticsUnitsTitle => 'Unit';

  @override
  String get statisticsTitle => 'Statistics';

  @override
  String get statisticsFilterYear => 'Taon';

  @override
  String get statisticsFilterMode => 'Moda';

  @override
  String get statisticsFilterUnit => 'Yunit';

  @override
  String get statisticsViewBar => 'Bar';

  @override
  String get statisticsViewPie => 'Pie';

  @override
  String get statisticsViewTable => 'Table';

  @override
  String get internationalWaters => 'Tubig international';

  @override
  String addTripStepProgress(int current, int total) {
    return 'STEP $current / $total';
  }

  @override
  String get addTripVehicleTypeTitle => 'Paano ka bumiyahe?';

  @override
  String get addTripVehicleTypeSubtitle =>
      'Piliin ang uri ng sasakyan para sa biyaheng ito';

  @override
  String get addTripRouteTitle => 'Saan ka nagpunta?';

  @override
  String get addTripRouteSubtitle =>
      'Maghanap gamit ang pangalan, o lumipat sa Manual para maglagay ng pin';

  @override
  String get addTripSwapTooltip => 'Ipagpalit ang departure at arrival';

  @override
  String get addTripModeByName => 'Sa pangalan';

  @override
  String get addTripModeManual => 'Manual';

  @override
  String get addTripOperatorTitle => 'Sino ang nag-operate nito?';

  @override
  String get addTripSelectedOperators => 'Mga napiling operator';

  @override
  String get addTripSuggestedOperators => 'Mungkahi para sa rutang ito';

  @override
  String get addTripSuggestedOperatorsHelper =>
      'Base sa iyong mga nakaraang biyahe sa bansang ito at uri ng sasakyan.';

  @override
  String get addTripAddCustomOperator => 'Idagdag bilang custom na operator';

  @override
  String addTripOperatorTripCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count biyahe',
      one: '1 biyahe',
    );
    return '$_temp0';
  }

  @override
  String get addTripSkipButton => 'Laktawan — hindi ko alam';

  @override
  String get addTripSkipShort => 'Laktawan';

  @override
  String get addTripScheduled => 'Nakaiskedyul';

  @override
  String get addTripDelayMinutes => 'Pagkaantala (min)';

  @override
  String get addTripPlaceOnMap => 'Ilagay sa mapa';

  @override
  String get addTripPlaceDeparture => 'Ilagay ang pag-alis';

  @override
  String get addTripPlaceArrival => 'Ilagay ang pagdating';

  @override
  String get addTripConfirmPoint => 'Gamitin ang puntong ito';

  @override
  String get addTripPlacedOnMap => 'Inilagay sa mapa';

  @override
  String get addTripCurrency => 'Pera';

  @override
  String get addTripExitConfirmationDialogueTitle => 'Gusto mo umexit?';

  @override
  String get addTripExitConfirmationDialogueContent =>
      'Naibago ang data ng byahe, kung umexit ka ng hindi nag sasave mawawala ang data';

  @override
  String get addTripTransportationMode => 'Byahe mode';

  @override
  String get addTripDeparture => 'Departure';

  @override
  String get addTripArrival => 'Arrival';

  @override
  String get addTripLatitudeShort => 'Lat';

  @override
  String get addTripLongitudeShort => 'Long';

  @override
  String get addTripMapUsageHelper =>
      'Sa manual mode, maari mong i pasok ang coordinates o i galaw ang marker sa tamang lugar sa mapa.';

  @override
  String get addTripOperatorHint => 'Hanapin ang operator...';

  @override
  String get addTripDateTypePrecise => 'Tumpak';

  @override
  String get addTripDateTypeUnknown => 'Hindi alam';

  @override
  String get addTripDateTypeDate => 'Petsa';

  @override
  String get addTripRealTime => 'Tamang oras';

  @override
  String get addTripOriginDayLabel => 'Araw ng byahe';

  @override
  String get addTripResetToScheduled => 'Ireset sa scheduled time';

  @override
  String get addTripPast => 'Nakaraan';

  @override
  String get addTripFuture => 'HInaharap';

  @override
  String get timezoneInformation =>
      'Ang time zone ay base sa coordinates ng departure at ng arrival';

  @override
  String get addTripDepartureAfterArrival => 'Departure pagkatapos ng arrival!';

  @override
  String get addTripMissingDate => 'Pumili ng petsa';

  @override
  String get addTripMissingTime => 'Pumili ng oras';

  @override
  String get addTripMissingDateAndTime => 'Pumili ng petsa at oras';

  @override
  String get addTripNotes => 'Note';

  @override
  String get addTripTicketTitle => 'Tiket';

  @override
  String get addTripPurchaseDate => 'Petsa ng pagbili';

  @override
  String get continueTripButton => 'I-save at ituloy ang byahe';

  @override
  String get addTripPathUseNewRouter => 'Gamitin ang bagong router';

  @override
  String get addTripPathHelp =>
      'Ang bagong router ay nasa beta mode at mukang electric ang sasakyan.\n\nAng mga router (luma at bago) ay pareho para sa tren, tram, at subway. Pwede mo i fine-tune ang peg para i tama ang ruta sa ikagugusto mo.';

  @override
  String get addTicketPageTitle => 'Bagong tiket';

  @override
  String get addTagPageTitle => 'Bagong tag';

  @override
  String get addTripPathRoutingErrorBannerMessage =>
      'May mali sa ruta. Paki check ang byahe at i adjust ang peg points kung kailangan.';

  @override
  String get addTripRecordingMsg =>
      'Ang byahe mo ay rinerecord, maghintay ng saglit';

  @override
  String get addTripFinishMsg => 'Na record ang byahe mo';

  @override
  String addTripFinishErrorMsg(String errorCode) {
    return 'Nagka error habang rinerecord ang byahe, pakiulit ulit (error: $errorCode).';
  }

  @override
  String get addTripFinishFeedbackWarning =>
      'Na record ang byahe pero ang feedback galing sa server ay hindi kumpleto. Paki refresh at i check ang detalye ng byahe.';

  @override
  String get addTripPathGeodesic => 'Geodesic path';

  @override
  String get addTripPathFr24 => 'FR24 path';

  @override
  String get addTripWhenTitle => 'Kailan ito nangyari?';

  @override
  String get addTripOnTime => 'Nasa oras';

  @override
  String get addTripDelayed => 'Na-delay';

  @override
  String get addTripRoughlyWhen => 'Mga kailan';

  @override
  String get addTripOptional => 'opsyonal';

  @override
  String get addTripDurationNotSet => 'Hindi nakatakda';

  @override
  String get addTripDateOnlyHelper =>
      'Walang eksaktong oras — ang araw lang ng byahe.';

  @override
  String addTripDurationSummary(String duration) {
    return 'Haba ng byahe: $duration';
  }

  @override
  String addTripDurationSummaryScheduled(String duration, String scheduled) {
    return 'Haba ng byahe: $duration (nakatakda $scheduled)';
  }

  @override
  String get addTripDetailsTitle => 'May iba pang detalye?';

  @override
  String get addTripDetailsSubtitle => 'Lahat opsyonal — ilagay ang alam mo';

  @override
  String get addTripLineName => 'Pangalan ng linya';

  @override
  String get addTripRegistrationNumber => 'Registration number';

  @override
  String get addTripTicketExtrasTitle => 'Ticket at iba pa';

  @override
  String get addTripPrice => 'Presyo';

  @override
  String get addTripSelectScheduledTimeFirst =>
      'Piliin muna ang nakatakdang oras';

  @override
  String get addTripTimezoneLabel => 'Timezone:';

  @override
  String get addTripDelayHelper =>
      'Itakda ang delay o advance gamit ang minuto o ang aktwal na oras.';

  @override
  String get addTripCheckRouteTitle => 'Suriin ang ruta';

  @override
  String get addTripCheckRouteSubtitle =>
      'Ayusin ang ruta sa mapa kung hindi ito tama';

  @override
  String get addTripSummaryTitle => 'Buod';

  @override
  String get addTripSummaryVehicle => 'Sasakyan';

  @override
  String get addTripSummaryTheoreticalDuration => 'Teoretikal na tagal';

  @override
  String get addTripSummaryEstimatedDuration => 'Tinatayang tagal ng ruta';

  @override
  String get addTripTodayButton => 'Ngayon';

  @override
  String get aboutPageAboutSubPageTitle => 'Trainlog';

  @override
  String get aboutPageHowToSubPageTitle => 'Paano gamitin';

  @override
  String get aboutPagePrivacySubPageTitle => 'Privacy';

  @override
  String get supportTrainlogButton => 'Isupport ang Trainlog';

  @override
  String get joinDiscordButton => 'Sumali sa discord community';

  @override
  String get websiteRepoButton => 'Repositoryo ng website';

  @override
  String get applicationRepoButton => 'Repositoryo ng application';

  @override
  String get pageNotAvailableInUserLanguage =>
      'Ang page na ito ay naka display sa English kasi hindi pa sya available sa Tagalog.';

  @override
  String get tableOfContents => 'Talaan ng mga nilalaman';

  @override
  String get prerecorderExplanationTitle => 'Paliwanag';

  @override
  String get prerecorderExplanation =>
      'Ang Geolog tool ay isang matalinong pre-recorder. Kapag pinindot mo ang record button, awtomatiko nitong ise-save ang iyong kasalukuyang coordinate kasama ang petsa at oras. Sa susunod, maaari kang pumili ng dalawang geolog at gamitin ang mga ito upang lumikha ng isang bagong biyahe gamit ang naka-save na data.';

  @override
  String get prerecorderExplanationStation =>
      'Awtomatikong hahanapin ng tool na ito ang pangalan ng istasyon at ipapakita ito kung makita (gumagana lamang ito para sa tren, bus, at ferry). Ipapakita ang pinakamalapit na mga istasyon (maaari mong baguhin ang radius sa mga setting) at maaari mong piliin ang pinakamahusay.';

  @override
  String get prerecorderExplanationDelete =>
      'Pagkatapos malikha ang biyahe, awtomatikong mabubura ang dalawang geolog.';

  @override
  String get prerecorderExplanationPrivacy =>
      'Ang data ay naka-save lamang sa iyong device.';

  @override
  String get prerecorderRecordButton => 'Record';

  @override
  String get prerecorderCreateTripButton => 'Gumawa ng byahe';

  @override
  String get prerecorderNoData => 'Walang data';

  @override
  String get prerecorderHintPickArrival => 'I-tap ang Geolog ng pagdating';

  @override
  String prerecorderPairSummary(
    String departure,
    String arrival,
    String duration,
  ) {
    return '$departure → $arrival · $duration';
  }

  @override
  String get prerecorderEmptyTitle => 'Walang Geolog';

  @override
  String get prerecorderEmptyMessage =>
      'I-tap ang Record sa istasyon para i-save ang lugar at oras. Dalawang Geolog ang bumubuo ng isang byahe.';

  @override
  String get prerecorderSortNewestFirst => 'Pinakabago muna';

  @override
  String get prerecorderSortOldestFirst => 'Pinakaluma muna';

  @override
  String get prerecorderDeleteOneConfirm =>
      'Burahin ang Geolog na ito? Hindi na ito maibabalik.';

  @override
  String get undoButton => 'I-undo';

  @override
  String get tripDeletedMessage => 'Nabura ang byahe';

  @override
  String get prerecorderGeologDeleted => 'Nabura ang Geolog';

  @override
  String get prerecorderDayToday => 'Ngayon';

  @override
  String get prerecorderDayYesterday => 'Kahapon';

  @override
  String get prerecorderNoteAction => 'Tala';

  @override
  String get prerecorderUnknownStation => 'Hindi kilalang station';

  @override
  String get prerecorderDeleteSelectionConfirm =>
      'SIgurado ka na gusto mo ibura ang selection? Hindi ito reversible.';

  @override
  String get prerecorderDeleteAllConfirm =>
      'Sigurado ka na gusto mo ibura ang lahat ng recorded gelogs? Hindi ito reversible.';

  @override
  String get prerecorderSelectStation => 'Pumili ng station';

  @override
  String get prerecorderNoStationReachable => 'Walang station na malapit';

  @override
  String prerecorderAway(String distance) {
    return '$distance m layo';
  }

  @override
  String prerecorderStationsFound(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count station ang natagpuan',
      zero: 'Walang nakitang station',
    );
    return '$_temp0';
  }

  @override
  String get prerecorderErrorLessThanTwoSelected =>
      'Pumili ng dalawang geologs para gumawa ng byahe';

  @override
  String get prerecorderErrorMoreThanTwoSelected =>
      'Pumili ng dalawang geologs lamang para gumawa ng byahe';

  @override
  String get prerecorderErrorDepartureAfterArrival =>
      'Hindi maaaring ang departure ay pagkatapos ng arrival.';

  @override
  String get prerecorderErrorTypeSameForDepartureArrival =>
      'Ang departure at arrival ay dapat parehas ng sasakyan, o unknown type';

  @override
  String get prerecorderErrorFetchingStation =>
      'Nagka error sa pagkuha ng data ng station';

  @override
  String get prerecorderSelectRailType => 'Type of rail transport';

  @override
  String get prerecorderSelectVehicleType => 'Type of transport';

  @override
  String get inboxPageTitle => 'Mga balita at update';

  @override
  String get inboxModified => '(naibago)';

  @override
  String get inboxLoadFailed =>
      'Hindi ma-load ang mga balita. Suriin ang iyong koneksyon at subukang muli.';

  @override
  String get instanceChangeFailed =>
      'Hindi makalipat sa instance na ito. Suriin ang address at ang iyong koneksyon.';

  @override
  String inboxModifiedIndication(String date) {
    return '(naibago sa $date)';
  }

  @override
  String get trainglogStatusPageTitle => 'Trainlog Status';

  @override
  String get onboardingGetStarted => 'Magsimula';

  @override
  String get onboardingPage1Title => 'Biswalisa ang iyong mga paglalakbay';

  @override
  String get onboardingPage1Subtitle =>
      'Madaling subaybayan ang iyong mga biyahe. Makita ang lahat ng iyong biyahe sa tren, bus, barko, at eroplano sa isang mapa.';

  @override
  String get onboardingPage2Title => 'Tuklasin ang iyong mga istatistika';

  @override
  String get onboardingPage2Subtitle =>
      'Tingnan ang estadistikang detalye kung paano, kailan, at saan ka naglakbay.\n\nMakakuha ng kapaki-pakinabang na istatistika tungkol sa mga istasyong pinaka-madalas mong binibisita, mga operator na pinaka-madalas mong ginagamit, at kung gaano karami sa riles ng iyong bansa ang iyong nalakbay.';

  @override
  String get onboardingPage3Title => 'Ibahagi ang iyong mga paglalakbay';

  @override
  String get onboardingPage3Subtitle =>
      'Gumawa ng mga link na maaaring ibahagi para sa iyong mga biyahe upang ibahagi ang iyong mga plano sa paglalakbay sa sinuman.';

  @override
  String get onboardingPage4Title => 'Mga Leaderboard';

  @override
  String get onboardingPage4Subtitle =>
      'Ikaw ba ay madalas maglakbay? Tingnan kung paano ang iyong mga paglalakbay kumpara sa ibang mga miyembro sa buong mundo.';

  @override
  String get onboardingLocationTitle =>
      'Pag-activate ng mga serbisyo ng lokasyon';

  @override
  String get onboardingLocationSubtitle =>
      'Ginamit ng Trainlog ang lokasyon ng iyong device upang i-center ang mapa sa iyong posisyon, o upang i-record ang iyong posisyon kapag ginamit mo ang function na Geolog. Ito ay hindi sapilitan.';

  @override
  String get onboardingLocationActivate => 'I-activate ang lokasyon';

  @override
  String get onboardingLocationSkip => 'Laktawan';

  @override
  String get tapAgainToExit => 'I-tap muli para lumabas';

  @override
  String get tripsEmptyList => 'Wala pang biyahe';

  @override
  String get tripCardDateUndefined => 'Hindi natukoy';

  @override
  String changelogTitle(String version) {
    return 'Changelog v$version';
  }

  @override
  String get changelogTypeFeature => 'Mga bagong feature';

  @override
  String get changelogTypeMinor => 'Mga pagpapahusay';

  @override
  String get changelogTypeOther => 'Iba pang pagbabago';

  @override
  String get changelogTypeFix => 'Mga bug fix';

  @override
  String get editCopyTripRefreshedWarning =>
      'Nabago ang biyaheng ito sa ibang lugar. Na-load ang pinakabagong bersyon mula sa server.';

  @override
  String get editCopyServerUnreachableWarning =>
      'Hindi maabot ang server. Ginagamit ang bersyon ng biyaheng ito na naka-save sa device na ito.';

  @override
  String get editCopyTripUnavailableError =>
      'Hindi ma-load ang biyaheng ito: hindi maabot ang server at walang kopyang naka-save sa device na ito.';

  @override
  String get editTripTitle => 'I-edit ang biyahe';

  @override
  String get duplicateTripTitle => 'I-duplicate ang biyahe';

  @override
  String editTripRouteSummary(String departure, String arrival, String date) {
    return '$departure → $arrival • $date';
  }

  @override
  String get editTripSectionRoute => 'Ruta';

  @override
  String get editTripSectionOperator => 'Operator';

  @override
  String get editTripSectionWhen => 'Kailan';

  @override
  String get editTripSectionDetails => 'Mga detalye';

  @override
  String get editTripSectionTicket => 'Tiket';

  @override
  String get editTripSectionPath => 'Landas';

  @override
  String get editTripVehicleTypeLabel => 'Uri ng sasakyan';

  @override
  String get editTripChangeButton => 'Baguhin';

  @override
  String get editTripChangeVehicleTypeTitle => 'Baguhin ang uri ng sasakyan';

  @override
  String get editTripVehicleTypeCurrent => 'Kasalukuyan';

  @override
  String get editTripStationNameHelper =>
      'Ang ipinapakitang pangalan lang ng istasyon ang mababago, hindi ang posisyon nito';

  @override
  String get editTripAddOperatorButton => 'Magdagdag ng operator';

  @override
  String get editTripModifyPathButton => 'Baguhin ang landas';

  @override
  String get editTripImportGpxButton => 'Mag-import ng GPX';

  @override
  String get editTripSaveButton => 'I-save ang mga pagbabago';

  @override
  String get duplicateTripSaveButton => 'Lumikha ng bagong biyahe';

  @override
  String get editTripComingSoon =>
      'Magiging available ito sa isang susunod na update.';

  @override
  String get editTripSavedMsg => 'Na-save ang biyahe.';

  @override
  String get duplicateTripSavedMsg => 'Nadoble ang biyahe.';

  @override
  String editTripSaveErrorMsg(String error) {
    return 'Hindi na-save ang biyahe: $error';
  }

  @override
  String get editPathTitle => 'Baguhin ang landas';

  @override
  String get editPathTabMap => 'Mapa';

  @override
  String get editPathTabDetails => 'Mga detalye';

  @override
  String get editPathSaveButton => 'I-save';

  @override
  String get editPathExitDialogTitle => 'Itapon ang mga pagbabago sa landas?';

  @override
  String get editPathExitDialogContent =>
      'Nabago ang landas pero hindi pa naise-save. Gusto mo bang lumabas nang hindi nagse-save?';

  @override
  String get editPathExitDialogConfirm => 'Lumabas nang hindi nagse-save';

  @override
  String get editPathRouteNotReady =>
      'Kinakalkula pa ang ruta. Subukan muli mamaya.';

  @override
  String get editPathUnsupported =>
      'Hindi pa sinusuportahan ng server ang pagbabago ng landas mula sa app.';

  @override
  String get editPathModeTitle => 'Paraan ng pagguhit';

  @override
  String get editPathModeRouter => 'Router';

  @override
  String get editPathModeFreehand => 'Malayang guhit';

  @override
  String get editPathRouteTitle => 'Ruta';

  @override
  String get editPathVia => 'Dadaan sa';

  @override
  String get editTripPathEditedNote =>
      'Nabago ang landas. Ise-save ito kasama ng biyahe.';

  @override
  String get mapSearchLocationButton => 'Maghanap ng lugar';

  @override
  String get mapSearchLocationHint => 'Maghanap ng lugar, address, hotel...';

  @override
  String get mapSearchLocationTip =>
      'Kung hindi mo mahanap ang iyong lokasyon, hanapin ang lugar sa lokal na wika o sa Ingles.';

  @override
  String get mapSearchLocationNoResult => 'Walang nahanap na lugar';

  @override
  String mapSearchLocationNoResultFor(String query) {
    return 'Walang resulta para sa “$query”.';
  }

  @override
  String mapSearchLocationCategory(String category) {
    String _temp0 = intl.Intl.selectLogic(category, {
      'railStation': 'Istasyon',
      'metro': 'Metro',
      'tram': 'Hintuan ng tram',
      'busStop': 'Hintuan ng bus',
      'ferry': 'Terminal ng ferry',
      'airport': 'Paliparan',
      'aerialway': 'Cable car',
      'hotel': 'Matutuluyan',
      'food': 'Kainan',
      'shop': 'Tindahan',
      'publicBuilding': 'Pampublikong gusali',
      'health': 'Kalusugan',
      'education': 'Edukasyon',
      'tourism': 'Turismo',
      'religion': 'Lugar ng pagsamba',
      'nature': 'Kalikasan',
      'sport': 'Isports',
      'city': 'Lungsod',
      'district': 'Distrito',
      'region': 'Rehiyon',
      'street': 'Kalye',
      'address': 'Address',
      'other': 'Lugar',
    });
    return '$_temp0';
  }

  @override
  String get sessionExpiredBanner =>
      'Nag-expire ang session: hindi naka-sync ang mga biyahe mo';

  @override
  String get sessionExpiredTitle => 'Nag-expire ang session';

  @override
  String get sessionExpiredMessage =>
      'Mag-login ulit para i-sync ang mga biyahe mo at gamitin ang mga online na feature. Naka-save pa rin ang data mo sa device na ito.';

  @override
  String get sessionExpiredContinueOffline => 'Magpatuloy nang offline';

  @override
  String get sessionExpiredWrongPassword => 'Mali ang password';

  @override
  String get sessionExpiredNetworkError =>
      'Hindi maabot ang server. Tingnan ang koneksyon mo at subukan ulit.';

  @override
  String get sessionExpiredWebPage =>
      'Mag-login ulit para makita ang page na ito';

  @override
  String get refreshFailedOffline =>
      'Hindi ma-refresh: walang koneksyon. Ipinapakita ang mga biyaheng naka-save sa phone na ito.';

  @override
  String get refreshFailed =>
      'Hindi ma-refresh ang mga biyahe. Subukan ulit mamaya.';

  @override
  String get geologNoteSectionStation => 'Istasyon';

  @override
  String get geologNoteAddButton => 'Magdagdag ng tala';

  @override
  String get geologNoteEditButton => 'I-edit ang tala';

  @override
  String get geologNoteHasNoteTooltip => 'May tala ang Geolog na ito';

  @override
  String get geologNoteTitle => 'Tala ng Geolog';

  @override
  String geologNoteSummary(String station, String date) {
    return '$station • $date';
  }

  @override
  String get geologNoteSaveButton => 'I-save ang tala';

  @override
  String get geologNoteDeleteButton => 'Burahin ang tala';

  @override
  String get geologNoteDeleteConfirm =>
      'Burahin ang tala ng Geolog na ito? Mananatili ang Geolog mismo.';

  @override
  String get geologNoteStationHelper =>
      'I-tap para pumili ng ibang istasyon malapit sa posisyon ng Geolog. Susunod sa istasyon ang uri ng sasakyan.';

  @override
  String get geologNoteStationSearchTitle => 'Mga istasyon sa malapit';

  @override
  String get geologNoteStationSearchHint => 'Maghanap ng istasyon';

  @override
  String get geologNoteNoStationFound =>
      'Walang istasyong nakita malapit sa posisyong ito';

  @override
  String get geologNoteDateLabel => 'Petsa';

  @override
  String get geologNoteTimeLabel => 'Oras';

  @override
  String geologNoteRecordedAt(String dateTime) {
    return 'Naitala noong $dateTime';
  }

  @override
  String get geologNoteResetDateTime => 'Gamitin ang naitalang oras';

  @override
  String get geologNoteConflictPriceTitle => 'Aling presyo ng tiket?';

  @override
  String get geologNoteConflictEnergyTitle => 'Aling enerhiya?';

  @override
  String get geologNoteConflictVisibilityTitle => 'Aling visibility?';

  @override
  String get geologNoteConflictMessage =>
      'Magkaiba ang halaga ng Geolog ng pag-alis at pagdating. Piliin ang gagamitin para sa biyahe.';

  @override
  String tripsCountPastLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'nakaraang biyahe',
    );
    return '$_temp0';
  }

  @override
  String tripsCountFutureLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'paparating na biyahe',
    );
    return '$_temp0';
  }

  @override
  String tripsCountLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'biyahe',
    );
    return '$_temp0';
  }

  @override
  String get tripsLoadFailed => 'Hindi ma-load ang mga biyahe.';

  @override
  String get tripsLoadRetry => 'Subukang muli';

  @override
  String get tripsCountFiltered => 'naka-filter';

  @override
  String get discardChangesTitle => 'Itapon ang mga pagbabago?';

  @override
  String get discardChangesMessage =>
      'Hindi mase-save ang mga ginawang pagbabago.';

  @override
  String get discardChangesConfirm => 'Itapon ang mga pagbabago';

  @override
  String get discardChangesKeepEditing => 'Ituloy ang pag-edit';

  @override
  String get editTripChangeVehicle => 'Palitan';

  @override
  String get editTripSoonBadge => 'Malapit na';

  @override
  String get userListOffline =>
      'Kailangan ng koneksyon para sa pagbabagong ito. Walang nai-save.';

  @override
  String get userListChangeFailed =>
      'Hindi nai-save ang pagbabago. Pakisubukang muli.';

  @override
  String get userListShowingSaved =>
      'Hindi na-refresh. Ipinapakita ang naka-save sa teleponong ito.';

  @override
  String get userListLoadFailed => 'Hindi ma-load ang listahan.';

  @override
  String get userListOldServer =>
      'Hindi pa sinusuportahan ng server ang bersyong ito sa app: narito ang web page.';

  @override
  String get tagsEmpty =>
      'Wala pang tag. Gamitin ang mga ito para pagsama-samahin ang mga biyahe ng isang paglalakbay o tema.';

  @override
  String get tagTypeVoyage => 'Paglalakbay';

  @override
  String get tagTypeCollection => 'Koleksyon';

  @override
  String get tagTypeVoyageHelp =>
      'Ang magkakasunod na biyahe ng iisang paglalakbay, magkakaugnay ayon sa pagkakasunod sa mapa.';

  @override
  String get tagTypeCollectionHelp =>
      'Mga biyaheng may pagkakatulad, walang partikular na ayos.';

  @override
  String get tagTypeLabel => 'Uri';

  @override
  String get tagColourLabel => 'Kulay';

  @override
  String get tagColourCustom => 'Sariling kulay';

  @override
  String get tagColourHue => 'Hue';

  @override
  String get tagColourLightness => 'Liwanag';

  @override
  String get tagEditTitle => 'I-edit ang Tag';

  @override
  String tagDeleteTitle(String name) {
    return 'Burahin ang “$name”?';
  }

  @override
  String tagDeleteMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count biyahe ang mawawalan ng tag. Mananatili ang mga biyahe.',
      one: '1 biyahe ang mawawalan ng tag. Mananatili ang biyahe.',
      zero: 'Walang biyaheng may tag na ito.',
    );
    return '$_temp0';
  }

  @override
  String get tagInvitationsTitle => 'Mga imbitasyon';

  @override
  String tagInvitedBy(String owner) {
    return 'Iniimbitahan ka ni $owner';
  }

  @override
  String get tagInviteAccept => 'Tanggapin';

  @override
  String get tagInviteDecline => 'Tanggihan';

  @override
  String tagSharedBy(String owner) {
    return 'Ibinahagi ni $owner';
  }

  @override
  String get tagMembersTitle => 'Mga miyembro';

  @override
  String get tagOwnerLabel => 'May-ari';

  @override
  String get tagInvitePending => 'Nakabinbin';

  @override
  String get tagInviteFriends => 'Mag-imbita ng mga Kaibigan';

  @override
  String get tagNoFriendsToInvite =>
      'Nasa tag na ito o naimbitahan na ang lahat ng iyong kaibigan.';

  @override
  String get tagLeave => 'Umalis sa Tag';

  @override
  String get tagLeaveMessage =>
      'Aalisin ang iyong mga biyahe sa tag na ito. Mananatili ang mga ito sa iyong mga biyahe.';

  @override
  String get tagRemoveMember => 'Alisin';

  @override
  String tagRemoveMemberMessage(String name) {
    return 'Alisin si $name sa tag na ito? Aalisin din ang kanyang mga biyahe.';
  }

  @override
  String get tagInviteSent => 'Naipadala ang imbitasyon';

  @override
  String get tagInviteExists => 'Naimbita na ang user na ito sa tag.';

  @override
  String get tagInviteNotFriend =>
      'Mga kaibigan mo lamang ang maaari mong imbitahan.';

  @override
  String get tagInviteNotFound => 'Wala na ang imbitasyong ito.';

  @override
  String tagOtherTrips(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'At $count biyahe ng ibang miyembro',
      one: 'At 1 biyahe ng ibang miyembro',
    );
    return '$_temp0';
  }

  @override
  String get tagSearchHint => 'Maghanap o gumawa ng tag';

  @override
  String tagCreateNamed(String name) {
    return 'Gawin ang “$name”';
  }

  @override
  String get tripAddTag => 'Magdagdag ng Tag';

  @override
  String get ticketsEmpty =>
      'Wala pang tiket. Magdagdag ng pass, clipping card o single ticket para hatiin ang presyo sa iyong mga biyahe.';

  @override
  String get ticketsCurrentTitle => 'Kasalukuyan';

  @override
  String get ticketsPastTitle => 'Nakaraan';

  @override
  String get ticketKindLabel => 'Uri';

  @override
  String get ticketKindSingle => 'Single';

  @override
  String get ticketKindPass => 'Pass';

  @override
  String get ticketKindCard => 'Clipping card';

  @override
  String get ticketStateValid => 'May bisa';

  @override
  String get ticketStateUpcoming => 'Paparating';

  @override
  String get ticketStateInactive => 'Hindi aktibo';

  @override
  String get ticketStateExpired => 'Nag-expire';

  @override
  String get ticketStateUsed => 'Ubos na';

  @override
  String ticketUntilDate(String date) {
    return 'Hanggang $date';
  }

  @override
  String ticketFromDate(String date) {
    return 'Mula $date';
  }

  @override
  String ticketUsesCount(int used, int uses) {
    return '$used sa $uses nagamit';
  }

  @override
  String get ticketRenew => 'I-renew';

  @override
  String get ticketEditTitle => 'I-edit ang Tiket';

  @override
  String get ticketRenewTitle => 'I-renew ang Tiket';

  @override
  String get ticketEditAll => 'I-edit Lahat';

  @override
  String get ticketEditAllHelp =>
      'Magkakaiba ang mga blangkong field sa bawat tiket: mananatili ang sa bawat isa maliban kung punan mo.';

  @override
  String ticketDeleteTitle(String name) {
    return 'Burahin ang “$name”?';
  }

  @override
  String ticketDeleteMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count biyahe ang mawawalan ng tiket. Mananatili ang mga biyahe.',
      one: '1 biyahe ang mawawalan ng tiket. Mananatili ang biyahe.',
      zero: 'Walang biyaheng gumagamit ng tiket na ito.',
    );
    return '$_temp0';
  }

  @override
  String get ticketSwitchOn => 'Markahang aktibo';

  @override
  String get ticketSwitchOff => 'Markahang hindi aktibo';

  @override
  String get ticketSpent => 'Nagastos';

  @override
  String get ticketPerTrip => 'Bawat biyahe';

  @override
  String get ticketPerKm => 'Bawat km';

  @override
  String get ticketHistoryTitle => 'Mga tiket';

  @override
  String get ticketNoTrips => 'Wala pang biyahe.';

  @override
  String get ticketValidityTitle => 'Bisa';

  @override
  String get ticketValidOn => 'May bisa sa';

  @override
  String get ticketValidFrom => 'May bisa mula';

  @override
  String get ticketValidUntil => 'May bisa hanggang';

  @override
  String get ticketUses => 'Bilang ng gamit';

  @override
  String get ticketUseMinutes => 'Minuto bawat gamit';

  @override
  String get ticketUseMinutesHelp =>
      'Ang mga biyaheng aalis sa loob ng oras na ito ay binibilang na iisang gamit, tulad ng paglipat.';

  @override
  String get ticketAutoRenew => 'Awtomatikong nagre-renew';

  @override
  String get ticketAutoRenewHelp =>
      'Bagong pass sa parehong araw ng bawat panahon, sa parehong presyo, hanggang i-off mo ito sa pinakabago.';

  @override
  String get ticketAutoRenewTooShort =>
      'Para lamang sa mga pass na isang buwan o higit pa.';

  @override
  String ticketNextPeriod(String period) {
    return 'Susunod: $period';
  }

  @override
  String get ticketLength1Day => '1 araw';

  @override
  String get ticketLength7Days => '7 araw';

  @override
  String get ticketLength1Month => '1 buwan';

  @override
  String get ticketLength1Year => '1 taon';

  @override
  String get ticketBrand => 'Brand';

  @override
  String get ticketBrandHelp =>
      'Isang brand tulad ng Interrail: pinagsasama ang mga tiket nito, anuman ang pangalan.';

  @override
  String get ticketAlsoValidWith => 'May bisa rin sa';

  @override
  String get ticketNone => 'Wala';

  @override
  String get ticketErrorName => 'Bigyan ito ng pangalan.';

  @override
  String get ticketErrorPrice => 'Maglagay ng presyo (0 kung libre).';

  @override
  String get ticketErrorPeriod =>
      'Ilagay ang mga petsa; hindi dapat mauna ang huli sa una.';

  @override
  String get ticketErrorUses => 'Maglagay ng bilang ng gamit.';

  @override
  String get ticketSearchHint => 'Maghanap ng tiket';

  @override
  String get ticketPickerThatDay => 'May Bisa sa Araw na Iyon';

  @override
  String get ticketPickerOthers => 'Iba pa';

  @override
  String get ticketPickerShowPast => 'Ipakita ang mga nakaraang tiket';

  @override
  String get ticketPickerSuggested => 'Iminumungkahi';

  @override
  String get tripAddTicket => 'Magdagdag ng Tiket';

  @override
  String get tripTicketsTitle => 'Mga Tiket';

  @override
  String tripTicketShare(String amount) {
    return '$amount para sa biyaheng ito';
  }

  @override
  String get filterSearchTags => 'Maghanap ng mga tag...';

  @override
  String get filterAllTags => 'Lahat ng iyong tag';

  @override
  String get tagNoFriendsYet =>
      'Wala ka pang kaibigan sa Trainlog. Magdagdag para maibahagi ang tag na ito.';

  @override
  String get tagAddFriends => 'Magdagdag ng mga Kaibigan';

  @override
  String get friendsEmpty =>
      'Wala ka pang kaibigan. Maghanap ng tao para padalhan ng friend request.';

  @override
  String get friendsIncomingTitle => 'Mga Friend Request';

  @override
  String get friendsOutgoingTitle => 'Mga Ipinadalang Request';

  @override
  String friendRequestDate(String date) {
    return 'Ipinadala noong $date';
  }

  @override
  String friendsSince(String date) {
    return 'Magkaibigan mula $date';
  }

  @override
  String get friendOnTrip => 'Nasa biyahe';

  @override
  String get friendSearchPlaceholder => 'Maghanap ayon sa username';

  @override
  String get friendSearchHelp =>
      'Mag-type ng hindi bababa sa 2 titik. Ang mga pumayag lang na lumabas sa paghahanap ng kaibigan, at hindi mo pa kaibigan, ang ipapakita.';

  @override
  String get friendSearchFailed =>
      'Kailangan ng koneksyon para maghanap. Pakisubukang muli.';

  @override
  String friendRequestSentTo(String name) {
    return 'Naipadala ang friend request kay $name';
  }

  @override
  String get friendAlreadyFriends => 'Magkaibigan na kayo.';

  @override
  String get friendRequestPending => 'May nakabinbin nang friend request.';

  @override
  String get friendNotSearchable =>
      'Hindi tumatanggap ng friend request ang taong ito.';

  @override
  String get friendNotFound => 'Wala na ang account na ito.';

  @override
  String get friendRequestGone => 'Wala na ang request o pagkakaibigang ito.';

  @override
  String friendRemoveTitle(String name) {
    return 'Alisin si $name?';
  }

  @override
  String get friendRemoveMessage =>
      'Hindi na ninyo makikita ang mga biyaheng para lang sa mga kaibigan ng isa\'t isa.';

  @override
  String friendRequestConfirm(String name) {
    return 'Magpadala ng friend request kay $name?';
  }

  @override
  String get friendRequestSend => 'Ipadala';
}
