// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Trainlog';

  @override
  String get language => 'English';

  @override
  String get languageWithEmoji => '🇬🇧 English';

  @override
  String get appVersion => 'App version';

  @override
  String get appVersionCopied => 'Version number copied';

  @override
  String get filterButton => 'Filter';

  @override
  String get descendingOrder => 'Descending order';

  @override
  String get ascendingOrder => 'Ascending order';

  @override
  String get deleteAll => 'Delete all';

  @override
  String get deleteAllShort => 'All';

  @override
  String get deleteSelection => 'Delete selection';

  @override
  String get deleteSelectionShort => 'Selection';

  @override
  String get deleteButton => 'Delete';

  @override
  String get loginButton => 'Log in';

  @override
  String get logoutButton => 'Log out';

  @override
  String get loggedOut => 'Logged out';

  @override
  String get createAccountButton => 'Create an account';

  @override
  String get createAccountTitle => 'Create your account';

  @override
  String get emailLabel => 'Email';

  @override
  String get emailHint => 'you@example.com';

  @override
  String get emailHelper =>
      'Your email is used in case you forget your password';

  @override
  String get emailRequiredLabel => 'Email is required';

  @override
  String get emailValidLabel => 'Enter a valid email';

  @override
  String get usernameLabel => 'Username';

  @override
  String get usernameRequiredLabel => 'Username is required';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordShowLabel => 'Show password';

  @override
  String get passwordHideLabel => 'Hide password';

  @override
  String get passwordRequiredLabel => 'Password is required';

  @override
  String get createAccountButtonShort => 'Create';

  @override
  String get createAccountPrivacyPolicy =>
      'By signing up, you agree to our Privacy Policy.';

  @override
  String get createAccountPrivacyPolicyLink => 'Privacy Policy';

  @override
  String get loginWelcomeBack => 'Welcome back';

  @override
  String get loginSubtitle => 'Log your next journey';

  @override
  String get loginNewHere => 'New here?';

  @override
  String get changeInstance => 'Change instance';

  @override
  String get instanceSelectorLabel => 'Instance';

  @override
  String get errorCreationAccount => 'Error while creating account.';

  @override
  String get errorCreationAccountUnreachable =>
      'The server could not be reached. Check your connection and try again.';

  @override
  String get errorCreationAccountLogin =>
      'Your account was created, but you could not be logged in. Please log in.';

  @override
  String get createAccountVerifying => 'Checking that you are not a robot…';

  @override
  String get connectionError => 'Login failed, please check your credentials';

  @override
  String get refreshCompleted => 'Refresh completed';

  @override
  String get nextButton => 'Next';

  @override
  String get previousButton => 'Previous';

  @override
  String get validateButton => 'Save';

  @override
  String get continueButton => 'Continue';

  @override
  String get nameField => 'Name';

  @override
  String get auto => 'Auto';

  @override
  String get energy => 'Energy';

  @override
  String get energyElectric => 'Electric';

  @override
  String get energyElectricShort => 'Elec.';

  @override
  String get energyThermic => 'Fuel';

  @override
  String get energyThermicShort => 'Fuel';

  @override
  String get energyHydrogen => 'Hydrogen';

  @override
  String get energyHydrogenShort => 'H2';

  @override
  String get manual => 'manual';

  @override
  String get seat => 'Seat';

  @override
  String get distance => 'Distance';

  @override
  String get duration => 'Duration';

  @override
  String get noData => 'No data';

  @override
  String get operator => 'Operator';

  @override
  String get material => 'Material';

  @override
  String get fillRequiredFields => 'Please fill the required fields';

  @override
  String get visibility => 'Visibility';

  @override
  String get visibilityPublic => 'Public';

  @override
  String get visibilityPublicLong => 'Public trip';

  @override
  String get visibilityFriends => 'Friends';

  @override
  String get visibilityFriendsLong => 'Trip visible to friends only';

  @override
  String get visibilityPrivate => 'Private';

  @override
  String get visibilityPrivateLong => 'Private trip';

  @override
  String get visibilityRestricted => 'Restricted';

  @override
  String get visibilityRestrictedLong => 'Restricted trip';

  @override
  String get helpTitle => 'Help';

  @override
  String get pageNotImplementedYet =>
      'This page has not been implemented in the application yet. The website version will be displayed instead. The user interface may not be optimal.';

  @override
  String get departureSingleCharacter => 'D';

  @override
  String get arrivalSingleCharacter => 'A';

  @override
  String get locationServicesDisabled => 'Location services are disabled';

  @override
  String get locationPermissionDenied => 'Location permission denied';

  @override
  String get duplicateBtnLabel => 'Duplicate';

  @override
  String get newBadge => 'NEW';

  @override
  String nbrPassengers(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count passengers',
      one: '1 passenger',
      zero: '$count passengers',
    );
    return '$_temp0';
  }

  @override
  String get dialogueDefaultInfoTitle => 'Information';

  @override
  String get dialogueChangeInstanceTitle => 'Change Trainlog instance';

  @override
  String get dialogueChangeInstanceButton => 'Change';

  @override
  String get dialogueChangeInstanceCustomLabel => 'Custom instance';

  @override
  String get daySingleCharacter => 'D';

  @override
  String get setBtnLabel => 'Set';

  @override
  String get appLoading => 'Loading the app, please wait';

  @override
  String get dataLoading => 'Loading your data, please wait';

  @override
  String get settingsAppCategory => 'App Settings';

  @override
  String get settingsMapCategory => 'Map Settings';

  @override
  String get settingsAccountCategory => 'Account Settings';

  @override
  String get settingsDangerZoneCategory => 'Danger Zone';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsThemeMode => 'Theme Mode';

  @override
  String get settingsDark => 'Dark';

  @override
  String get settingsLight => 'Light';

  @override
  String get settingsDateFormat => 'Date Format';

  @override
  String get settingsHourFormat12 => '12-hour format';

  @override
  String get settingsExampleShort => 'Ex:';

  @override
  String get settingsCurrency => 'Default Currency';

  @override
  String get settingsSprRadius => 'Maximum radius for station search in Geolog';

  @override
  String get settingsLandingPage => 'Landing page';

  @override
  String get settingsSystem => 'System';

  @override
  String get settingsMapTheme => 'Map theme';

  @override
  String get settingsMapThemeFollowApp => 'Auto';

  @override
  String get settingsMapPathDisplayOrder => 'Order of trip paths on the map';

  @override
  String get settingMapPathDisplayOrderByCreation => 'By creation date';

  @override
  String get settingMapPathDisplayOrderByTrip => 'By trip date';

  @override
  String get settingMapPathDisplayOrderByTripAndPlane =>
      'By trip date (with flights above)';

  @override
  String get settingsMapColorPalette => 'Colour palette for trips';

  @override
  String get settingsMapColorPaletteTrainlogApp => 'Trainlog App';

  @override
  String get settingsMapColorPaletteTrainlogWeb => 'Trainlog Web';

  @override
  String get settingsMapColorPaletteColourBlind =>
      'Palette for colour blindness';

  @override
  String get settingsMapColorPaletteTrainlogRed => 'Red';

  @override
  String get settingsMapColorPaletteTrainlogGreen => 'Green';

  @override
  String get settingsMapColorPaletteTrainlogBlue => 'Blue';

  @override
  String get settingsMapColorPaletteVibrantTones => 'Vibrant Tones';

  @override
  String settingsCache(Object size) {
    return '$size MiB';
  }

  @override
  String get settingsCacheClearButton => 'Clear';

  @override
  String get settingsCacheTitle => 'Cached data';

  @override
  String get settingsCacheClearConfirmTitle => 'Clear cache?';

  @override
  String get settingsCacheClearConfirmMessage =>
      'Are you sure you want to delete the cached data? This action is irreversible. The next loading of the app might take longer.';

  @override
  String get settingsCacheClearGeologsToggle => 'Also clear all the Geologs';

  @override
  String get settingsCacheClearedMessage => 'Cache cleared successfully.';

  @override
  String get settingsDisplayUserMarker => 'Display current position';

  @override
  String get settingsDisplayTripDirection => 'Display trip direction';

  @override
  String get settingsDeleteAccount => 'Delete my account';

  @override
  String get settingsDeleteAccountButton => 'Delete';

  @override
  String get deleteAccountDialogTitle => 'Delete your account';

  @override
  String get deleteAccountDialogWarning =>
      'This permanently deletes your account and everything in it: trips, plans, tags, tickets, trainsets, and settings. This cannot be undone.';

  @override
  String get deleteAccountPasswordLabel => 'Enter your password to confirm';

  @override
  String deleteAccountConfirmLabel(Object username) {
    return 'Type your username to confirm: $username';
  }

  @override
  String get deleteAccountConfirmButton => 'Permanently delete my account';

  @override
  String get deleteAccountConfirmMismatch =>
      'The username you typed doesn\'t match. Account not deleted.';

  @override
  String get deleteAccountWrongPassword =>
      'Incorrect password. Account not deleted.';

  @override
  String get deleteAccountFailed =>
      'The account could not be deleted. Check your connection and try again.';

  @override
  String get deleteAccountSuccess =>
      'Your account and all its data have been permanently deleted.';

  @override
  String get featureAvailableNextUpdate => 'Available in the next update';

  @override
  String get settingsHideWarningMessage => 'Hide warning messages';

  @override
  String get settingsAccountLeaderboard => 'Appear in the public leaderboard';

  @override
  String get settingsAccountFriendSearch => 'Appear in friend search';

  @override
  String get settingsAccountAppearGlobal => 'Appear on the global live map';

  @override
  String get settingsAccountAppearGlobalSubtitle => '(public trips only)';

  @override
  String get settingsAccountVisibility => 'Visibility to others';

  @override
  String get settingsAccountVisibilitPrivateHelper =>
      'Your account remains entirely private. No one can view any details or content.';

  @override
  String get settingsAccountVisibilitRestrictedHelper =>
      'Individual trips can be shared using trip-IDs, hiding personal data. But the public profile remains inaccessible.';

  @override
  String get settingsAccountVisibilitPublicHelper =>
      'Your public profile can be accessed via your username.';

  @override
  String get settingsInstanceUrl => 'Trainlog instance';

  @override
  String get settingsInstanceMsg =>
      'You can change the path of the Trainlog instance used by the application on the login page.';

  @override
  String get settingsLicenses => 'Licenses';

  @override
  String get menuHomeLabel => 'Home';

  @override
  String get mapResetOrientation => 'Point north';

  @override
  String get mapRecenter => 'Recenter on my position';

  @override
  String get mapFollowPosition => 'Follow my position';

  @override
  String get menuMapTitle => 'Map';

  @override
  String get menuTripsTitle => 'Trips';

  @override
  String get menuRankingTitle => 'Ranking';

  @override
  String get rankingYourPosition => 'Your position';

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
  String get rankingTypeTotal => 'Total';

  @override
  String get rankingTypeVehicles => 'Vehicle';

  @override
  String get rankingTypeWorld => 'World';

  @override
  String get rankingTypeRailwayCoverage => 'Railway coverage';

  @override
  String get rankingTypeCountries => 'Countries';

  @override
  String get rankingTypeCarbon => 'CO2e';

  @override
  String get rankingUnitTrips => 'Trips';

  @override
  String get rankingUnitTotalCarbon => 'Total CO2e';

  @override
  String get rankingUnitCarbonPerKm => 'CO2e/km';

  @override
  String get rankingCarbonExplanation =>
      'Lower g/km is better — most carbon-efficient travellers rank first.';

  @override
  String get rankingSortAlphabetical => 'Sort alphabetically';

  @override
  String get rankingSortMenu => 'Sort';

  @override
  String get rankingSortByValue => 'Sort by value';

  @override
  String get rankingOrderAscending => 'Ascending';

  @override
  String get rankingOrderDescending => 'Descending';

  @override
  String get rankingWorldCovered => 'World squares covered';

  @override
  String get rankingCountriesVisited => 'Countries visited';

  @override
  String rankingCountryCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'countries',
      one: 'country',
    );
    return '$_temp0';
  }

  @override
  String get rankingNotRanked => 'Not ranked';

  @override
  String get rankingSearchHint => 'Search users…';

  @override
  String get railCoverageCountriesTab => 'Countries';

  @override
  String get railCoverageRegionsTab => 'Regions';

  @override
  String get railCoverageSelectRegion => 'Select a country';

  @override
  String railCoverageRegionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count regions',
      one: '$count region',
    );
    return '$_temp0';
  }

  @override
  String railCoverageAreaSubtitle(String area) {
    return '$area railway coverage';
  }

  @override
  String get railCoverageYou => 'You';

  @override
  String get menuStatisticsTitle => 'Statistics';

  @override
  String get menuDashboardTitle => 'Dashboard';

  @override
  String get menuCoverageTitle => 'Coverage';

  @override
  String get menuTagsTitle => 'Tags';

  @override
  String get menuTicketsTitle => 'Tickets';

  @override
  String get menuFriendsTitle => 'Friends';

  @override
  String get menuSmartPrerecorderTitle => 'Geolog';

  @override
  String get menuSettingsTitle => 'Settings';

  @override
  String get menuAboutTitle => 'About';

  @override
  String get menuYouTitle => 'You';

  @override
  String get menuExploreSectionTitle => 'Explore';

  @override
  String get menuMenuSectionTitle => 'Menu';

  @override
  String get menuShareProfile => 'Share profile';

  @override
  String get menuInboxTitle => 'Inbox';

  @override
  String menuTripCountLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'trips',
      one: 'trip',
      zero: 'trips',
    );
    return '$_temp0';
  }

  @override
  String menuTripCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trips',
      one: '1 trip',
      zero: 'No trips yet',
    );
    return '$_temp0';
  }

  @override
  String get mapFilterYearsAllBtn => 'All';

  @override
  String get mapFilterYearsNoneBtn => 'None';

  @override
  String get mapFilterVehicleTypeAllBtn => 'All';

  @override
  String get mapFilterVehicleTypeNoneBtn => 'None';

  @override
  String get filterSelectAll => 'Select All';

  @override
  String get filterDeselectAll => 'Deselect All';

  @override
  String get mapFilterTitle => 'Filter map';

  @override
  String get mapFilterReset => 'Reset';

  @override
  String get mapFilterTimeRange => 'Time range';

  @override
  String get mapFilterSelectYears => 'Select years';

  @override
  String get mapFilterUnknownFuture => 'Unknown future';

  @override
  String get mapFilterUnknownPast => 'Unknown past';

  @override
  String filterTripCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trips',
      one: '1 trip',
      zero: 'No matching trips',
    );
    return '$_temp0';
  }

  @override
  String mapFilterShowTrips(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count trips',
      one: 'Show 1 trip',
      zero: 'Show no trips',
    );
    return '$_temp0';
  }

  @override
  String get tripPathLoading => 'Trips\' path loading, please wait';

  @override
  String get mapLockedOnPosition => 'Map following your position';

  @override
  String get yearTitle => 'Years';

  @override
  String get yearAllList => 'All';

  @override
  String get yearPastList => 'Past';

  @override
  String get yearFutureList => 'Future';

  @override
  String get typeTitle => 'Vehicle Types';

  @override
  String get typeTrain => 'Train';

  @override
  String get typeTram => 'Tramway';

  @override
  String get typeMetro => 'Metro';

  @override
  String get typeBus => 'Bus';

  @override
  String get typeCar => 'Car';

  @override
  String get typePlane => 'Plane';

  @override
  String get typeFerry => 'Ferry';

  @override
  String get typeAerialway => 'Aerialway';

  @override
  String get typeWalk => 'Walk';

  @override
  String get typePoi => 'Point of interest';

  @override
  String get typeCycle => 'Bicycle';

  @override
  String get typeHelicopter => 'Helicopter';

  @override
  String get typeEScooter => 'E-Scooter';

  @override
  String get typeFunicular => 'Funicular';

  @override
  String get typeSki => 'Ski';

  @override
  String get typeRail => 'Rail (others)';

  @override
  String get tripsTableHeaderOriginDestination => 'Origin/Destination';

  @override
  String get tripsTableHeaderOrigin => 'Origin';

  @override
  String get tripsTableHeaderDestination => 'Destination';

  @override
  String get tripsTableHeaderStartTime => 'Departure Time';

  @override
  String get tripsTableHeaderEndTime => 'Arrival Time';

  @override
  String get tripsTableHeaderLineName => 'Line';

  @override
  String get tripsTableHeaderTripLength => 'Length';

  @override
  String get tripsTableHeaderVisibility => 'Visi.';

  @override
  String tripsDetailTitle(Object vehicle) {
    return 'Trip in $vehicle';
  }

  @override
  String tripsDetailPurchasedDate(Object date) {
    return 'purchased on $date';
  }

  @override
  String get tripsDetailsSectionDetails => 'Details';

  @override
  String get tripsDetailsLabelVehicle => 'Vehicle';

  @override
  String get tripsDetailsLabelRegistration => 'Registration';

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
      other: 'Countries',
      one: 'Country',
    );
    return '$_temp0';
  }

  @override
  String get tripsDetailsSectionTicket => 'Ticket';

  @override
  String get tripsDetailsSectionNotes => 'Notes';

  @override
  String get tripsDetailsMetricAvgSpeed => 'Avg speed';

  @override
  String get tripsDetailsNoDate => 'No date set';

  @override
  String get tripsDetailsEditButton => 'Edit';

  @override
  String get tripsDetailsDeleteDialogTitle => 'Delete this trip?';

  @override
  String get tripsDetailsDeleteDialogMessage =>
      'Are you sure you want to delete this trip?';

  @override
  String get tripsDetailsDeleteFailed => 'Failed to delete trip';

  @override
  String get tripsDetailsDeleteSuccess => 'Trip deleted successfully';

  @override
  String get tripsFilterAllYears => 'All Years';

  @override
  String get tripsSearchFilterTitle => 'Search trips';

  @override
  String get tripsSearchFilterSearchHint => 'Stations, lines, tags...';

  @override
  String get tripsSearchFilterWhen => 'When';

  @override
  String get tripsSearchFilterAllTime => 'All time';

  @override
  String get tripsSearchFilterThisYear => 'This year';

  @override
  String get tripsSearchFilterPast30Days => 'Past 30 days';

  @override
  String get tripsSearchFilterFrom => 'From';

  @override
  String get tripsSearchFilterTo => 'To';

  @override
  String get tripsSearchFilterOn => 'On';

  @override
  String get tripsSearchFilterOnHelper => 'Only trips on this exact day';

  @override
  String get tripsSearchFilterCustom => 'Custom';

  @override
  String get tripsSearchFilterCustomMenu => 'Custom…';

  @override
  String get tripsSearchFilterAny => 'All';

  @override
  String get tripsSearchFilterNoDate => 'None';

  @override
  String get tripsSearchFilterCountries => 'Countries';

  @override
  String get tripsSearchFilterOperators => 'Operators';

  @override
  String get tripsSearchFilterAdd => 'Add';

  @override
  String get tripsSearchFilterAllCountriesFromTrips =>
      'All countries from your trips';

  @override
  String get tripsSearchFilterAllOperatorsFromTrips =>
      'All operators from your trips';

  @override
  String get tripsSearchFilterSearchCountries => 'Search countries...';

  @override
  String get tripsSearchFilterSearchOperators => 'Search operators...';

  @override
  String get tripsSearchFilterDone => 'Done';

  @override
  String get filterClearButton => 'Clear filter';

  @override
  String get tripsAddButton => 'New trip';

  @override
  String get tripsTableViewTooltip => 'Table view';

  @override
  String get tripsCardViewTooltip => 'Card view';

  @override
  String get graphTypeCountry => 'Country';

  @override
  String get graphTypeYears => 'Years';

  @override
  String get graphTypeItinerary => 'Itinerary';

  @override
  String typeStation(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'train': 'Station',
      'plane': 'Airport',
      'bus': 'Stop',
      'tram': 'Station',
      'metro': 'Station',
      'ferry': 'Port',
      'helicopter': 'Heliport',
      'aerialway': 'Station',
      'funicular': 'Station',
      'rail': 'Station',
      'other': 'Location',
    });
    return '$_temp0';
  }

  @override
  String typeStations(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'train': 'Stations',
      'plane': 'Airports',
      'bus': 'Stops',
      'tram': 'Stations',
      'metro': 'Stations',
      'ferry': 'Ports',
      'helicopter': 'Heliports',
      'aerialway': 'Stations',
      'funicular': 'Stations',
      'rail': 'Stations',
      'other': 'Locations',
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
      'funicular': 'Address of the station',
      'rail': 'Address of the station',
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
      'funicular': 'Please enter the departure station',
      'rail': 'Please enter the departure station',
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
      'funicular': 'Please enter the arrival station',
      'rail': 'Please enter the arrival station',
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
      'funicular': 'Please enter the station',
      'rail': 'Please enter the station',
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
      'funicular': 'Manual name of the station',
      'rail': 'Manual name of the station',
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
      'funicular': 'Search station...',
      'rail': 'Search station...',
      'other': 'Search location...',
    });
    return '$_temp0';
  }

  @override
  String get statisticsGraphUnitTrips => 'Trips';

  @override
  String get statisticsGraphUnitDistance => 'Distance';

  @override
  String get statisticsGraphUnitCo2 => 'CO2';

  @override
  String get statisticsTripsUnitBase => 'trips';

  @override
  String statisticsTripsUnitFor(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'trips',
      one: 'trip',
    );
    return '$_temp0';
  }

  @override
  String get statisticsTripsUnitKilo => 'thousand trips';

  @override
  String get statisticsTripsUnitMega => 'million trips';

  @override
  String get statisticsTripsUnitGiga => 'billion trips';

  @override
  String get statisticsOtherLabel => 'Other';

  @override
  String get statisticsAllVehicles => 'All modes';

  @override
  String statisticsPartialLoadWarning(String types) {
    return 'Statistics could not be loaded for: $types';
  }

  @override
  String get statisticsTotalLabel => 'Total';

  @override
  String get statisticsUnitLabel => 'Unit:';

  @override
  String get statisticsUnitsTitle => 'Unit';

  @override
  String get statisticsTitle => 'Statistics';

  @override
  String get statisticsFilterYear => 'Year';

  @override
  String get statisticsFilterMode => 'Mode';

  @override
  String get statisticsFilterUnit => 'Unit';

  @override
  String get statisticsViewBar => 'Bar';

  @override
  String get statisticsViewPie => 'Pie';

  @override
  String get statisticsViewTable => 'Table';

  @override
  String get internationalWaters => 'International waters';

  @override
  String addTripStepProgress(int current, int total) {
    return 'STEP $current / $total';
  }

  @override
  String get addTripVehicleTypeTitle => 'How did you travel?';

  @override
  String get addTripVehicleTypeSubtitle =>
      'Pick the vehicle type for this trip';

  @override
  String get addTripRouteTitle => 'Where did you go?';

  @override
  String get addTripRouteSubtitle =>
      'Search by name, or switch to Manual to drop a pin';

  @override
  String get addTripSwapTooltip => 'Swap departure and arrival';

  @override
  String get addTripModeByName => 'By name';

  @override
  String get addTripModeManual => 'Manual';

  @override
  String get addTripOperatorTitle => 'Who operated it?';

  @override
  String get addTripSelectedOperators => 'Selected operators';

  @override
  String get addTripSuggestedOperators => 'Suggested for this route';

  @override
  String get addTripSuggestedOperatorsHelper =>
      'Based on your previous trips in this country and vehicle type.';

  @override
  String get addTripAddCustomOperator => 'Add as a custom operator';

  @override
  String addTripOperatorTripCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trips',
      one: '1 trip',
    );
    return '$_temp0';
  }

  @override
  String get addTripSkipButton => 'Skip — I don\'t know';

  @override
  String get addTripSkipShort => 'Skip';

  @override
  String get addTripScheduled => 'Scheduled';

  @override
  String get addTripDelayMinutes => 'Delay (min)';

  @override
  String get addTripPlaceOnMap => 'Place on the map';

  @override
  String get addTripPlaceDeparture => 'Place the departure';

  @override
  String get addTripPlaceArrival => 'Place the arrival';

  @override
  String get addTripConfirmPoint => 'Use this point';

  @override
  String get addTripPlacedOnMap => 'Placed on the map';

  @override
  String get addTripCurrency => 'Currency';

  @override
  String get addTripExitConfirmationDialogueTitle => 'Do you want to exit?';

  @override
  String get addTripExitConfirmationDialogueContent =>
      'The trip data have been modified, they will be lost. Do you really want to exit the creation of the trip?';

  @override
  String get addTripTransportationMode => 'Transportation mode';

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
      'In manual mode you can enter the coordinates directly or move the marker to the desired position after expanding the map.';

  @override
  String get addTripOperatorHint => 'Search operator...';

  @override
  String get addTripDateTypePrecise => 'Precise';

  @override
  String get addTripDateTypeUnknown => 'Unknown';

  @override
  String get addTripDateTypeDate => 'Date';

  @override
  String get addTripRealTime => 'Real time';

  @override
  String get addTripOriginDayLabel => 'Scheduled day';

  @override
  String get addTripResetToScheduled => 'Reset to scheduled time';

  @override
  String get addTripPast => 'Past';

  @override
  String get addTripFuture => 'Future';

  @override
  String get timezoneInformation =>
      'The time zones are based on the coordinates of the departure and the arrival.';

  @override
  String get addTripDepartureAfterArrival => 'Departure after arrival!';

  @override
  String get addTripMissingDate => 'Select the date';

  @override
  String get addTripMissingTime => 'Select the time';

  @override
  String get addTripMissingDateAndTime => 'Select the date and time';

  @override
  String get addTripNotes => 'Note';

  @override
  String get addTripTicketTitle => 'Ticket';

  @override
  String get addTripPurchaseDate => 'Purchase date';

  @override
  String get continueTripButton => 'Save and continue the journey';

  @override
  String get addTripPathUseNewRouter => 'Use the new router';

  @override
  String get addTripPathHelp =>
      'The new router is in beta and shows electrification.\n\nThe routers (old and new) are the same for train, tram, and metro. You may need to fine-tune the peg placement to get it to route on the desired path.';

  @override
  String get addTicketPageTitle => 'New Ticket';

  @override
  String get addTagPageTitle => 'New Tag';

  @override
  String get addTripPathRoutingErrorBannerMessage =>
      'Routing error detected. Please check the trip path and adjust the peg points if necessary.';

  @override
  String get addTripRecordingMsg => 'Your trip is being recorded, please wait';

  @override
  String get addTripFinishMsg => 'Your trip has been added successfully';

  @override
  String addTripFinishErrorMsg(String errorCode) {
    return 'An error occurred while adding your trip, please try again (error: $errorCode).';
  }

  @override
  String get addTripFinishFeedbackWarning =>
      'The trip has been added but the feedback from the server is incomplete. Please refresh and verify the trip details.';

  @override
  String get addTripPathGeodesic => 'Geodesic path';

  @override
  String get addTripPathFr24 => 'FR24 path';

  @override
  String get addTripWhenTitle => 'When was it?';

  @override
  String get addTripOnTime => 'On time';

  @override
  String get addTripDelayed => 'Delayed';

  @override
  String get addTripRoughlyWhen => 'Roughly when';

  @override
  String get addTripOptional => 'optional';

  @override
  String get addTripDurationNotSet => 'Not set';

  @override
  String get addTripDateOnlyHelper =>
      'No exact times — just the day it happened.';

  @override
  String addTripDurationSummary(String duration) {
    return 'Duration: $duration';
  }

  @override
  String addTripDurationSummaryScheduled(String duration, String scheduled) {
    return 'Duration: $duration (scheduled $scheduled)';
  }

  @override
  String get addTripDetailsTitle => 'Any more details?';

  @override
  String get addTripDetailsSubtitle => 'All optional — add what you know';

  @override
  String get addTripLineName => 'Line name';

  @override
  String get addTripRegistrationNumber => 'Registration number';

  @override
  String get addTripTicketExtrasTitle => 'Ticket & extras';

  @override
  String get addTripPrice => 'Price';

  @override
  String get addTripSelectScheduledTimeFirst =>
      'Select the scheduled time first';

  @override
  String get addTripTimezoneLabel => 'Timezone:';

  @override
  String get addTripDelayHelper =>
      'Set the delay or advance using minutes or the actual time.';

  @override
  String get addTripCheckRouteTitle => 'Check the route';

  @override
  String get addTripCheckRouteSubtitle =>
      'Adjust the path on the map if it isn\'t quite right';

  @override
  String get addTripSummaryTitle => 'Summary';

  @override
  String get addTripSummaryVehicle => 'Vehicle';

  @override
  String get addTripSummaryTheoreticalDuration => 'Theoretical duration';

  @override
  String get addTripSummaryEstimatedDuration => 'Estimated route duration';

  @override
  String get addTripTodayButton => 'Today';

  @override
  String get aboutPageAboutSubPageTitle => 'Trainlog';

  @override
  String get aboutPageHowToSubPageTitle => 'How To';

  @override
  String get aboutPagePrivacySubPageTitle => 'Privacy';

  @override
  String get supportTrainlogButton => 'Support Trainlog';

  @override
  String get joinDiscordButton => 'Join the community on Discord';

  @override
  String get websiteRepoButton => 'Repository of the website';

  @override
  String get applicationRepoButton => 'Repository of the application';

  @override
  String get pageNotAvailableInUserLanguage =>
      'This page is currently displayed in English because it is not yet available in **your language**.';

  @override
  String get tableOfContents => 'Table of content';

  @override
  String get prerecorderExplanationTitle => 'Explanation';

  @override
  String get prerecorderExplanation =>
      'The Geolog tool is a smart pre-recorder. When you click on the record button, it will automatically save your current coordinate with the date and time. Later on, you could select two geologs and use them to create a new trip with the saved data.';

  @override
  String get prerecorderExplanationStation =>
      'This tool will automatically look for the station name and display it if found (this works only for rail, bus, and ferry). The closest stations (you can change the radius in settings) will be displayed and you can select the best one.';

  @override
  String get prerecorderExplanationDelete =>
      'After the trip has been created, the two geologs are automatically deleted.';

  @override
  String get prerecorderExplanationPrivacy =>
      'The data are saved on your device only.';

  @override
  String get prerecorderRecordButton => 'Record';

  @override
  String get prerecorderCreateTripButton => 'Create a trip';

  @override
  String get prerecorderNoData => 'No data recorded';

  @override
  String get prerecorderHintPickArrival => 'Tap the arrival Geolog';

  @override
  String prerecorderPairSummary(
    String departure,
    String arrival,
    String duration,
  ) {
    return '$departure → $arrival · $duration';
  }

  @override
  String get prerecorderEmptyTitle => 'No Geologs';

  @override
  String get prerecorderEmptyMessage =>
      'Tap Record at a station to save the place and time. Two Geologs make a trip.';

  @override
  String get prerecorderSortNewestFirst => 'Newest first';

  @override
  String get prerecorderSortOldestFirst => 'Oldest first';

  @override
  String get prerecorderDeleteOneConfirm =>
      'Delete this Geolog? This cannot be undone.';

  @override
  String get undoButton => 'Undo';

  @override
  String get tripDeletedMessage => 'Trip deleted';

  @override
  String get prerecorderGeologDeleted => 'Geolog deleted';

  @override
  String get prerecorderDayToday => 'Today';

  @override
  String get prerecorderDayYesterday => 'Yesterday';

  @override
  String get prerecorderNoteAction => 'Note';

  @override
  String get prerecorderUnknownStation => 'Unknown station';

  @override
  String get prerecorderDeleteSelectionConfirm =>
      'Are you sure to delete the selection? This action is irreversible.';

  @override
  String get prerecorderDeleteAllConfirm =>
      'Are you sure to delete all the recorded geologs? This action is irreversible.';

  @override
  String get prerecorderSelectStation => 'Select a station';

  @override
  String get prerecorderNoStationReachable => 'No station reachable';

  @override
  String prerecorderAway(String distance) {
    return '$distance m away';
  }

  @override
  String prerecorderStationsFound(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stations found',
      one: '1 station found',
      zero: 'No stations found',
    );
    return '$_temp0';
  }

  @override
  String get prerecorderErrorLessThanTwoSelected =>
      'Please select two geologs to create a trip';

  @override
  String get prerecorderErrorMoreThanTwoSelected =>
      'Please select only two geologs to create a trip';

  @override
  String get prerecorderErrorDepartureAfterArrival =>
      'The departure cannot be after the arrival';

  @override
  String get prerecorderErrorTypeSameForDepartureArrival =>
      'The departure and arrival must be of the same vehicle type, or unknown type';

  @override
  String get prerecorderErrorFetchingStation =>
      'Error while fetching the stations';

  @override
  String get prerecorderSelectRailType => 'Type of rail transport';

  @override
  String get prerecorderSelectVehicleType => 'Type of transport';

  @override
  String get inboxPageTitle => 'News & Updates';

  @override
  String get inboxModified => '(modified)';

  @override
  String get inboxLoadFailed =>
      'Couldn\'t load the news. Check your connection and try again.';

  @override
  String get instanceChangeFailed =>
      'Couldn\'t switch to this instance. Check the address and your connection.';

  @override
  String inboxModifiedIndication(String date) {
    return '(modified on $date)';
  }

  @override
  String get trainglogStatusPageTitle => 'Trainlog Status';

  @override
  String get onboardingGetStarted => 'Get started';

  @override
  String get onboardingPage1Title => 'Visualise your travels';

  @override
  String get onboardingPage1Subtitle =>
      'Keeping track of your journeys made easy. See all your train, bus, ferry, and aeroplane journeys neatly on a map.';

  @override
  String get onboardingPage2Title => 'Explore your statistics';

  @override
  String get onboardingPage2Subtitle =>
      'See a statistical breakdown of how, when, and where you have travelled.\n\nGet useful statistics on your most frequently visited stations, most frequently used operators, and how much of your country\'s railway network you have been on.';

  @override
  String get onboardingPage3Title => 'Share your travels';

  @override
  String get onboardingPage3Subtitle =>
      'Create shareable links about your trips to share your travel plans with anyone.';

  @override
  String get onboardingPage4Title => 'Leaderboards';

  @override
  String get onboardingPage4Subtitle =>
      'Are you a frequent traveller? See how your travels stack up against other members worldwide.';

  @override
  String get onboardingLocationTitle => 'Activation of location services';

  @override
  String get onboardingLocationSubtitle =>
      'Trainlog uses the location of your device to centre the map on your position, or to record your position when you use the Geolog function. This is not mandatory.';

  @override
  String get onboardingLocationActivate => 'Activate location';

  @override
  String get onboardingLocationSkip => 'Skip';

  @override
  String get tapAgainToExit => 'Tap again to exit';

  @override
  String get tripsEmptyList => 'No trips yet';

  @override
  String get tripCardDateUndefined => 'Undefined';

  @override
  String changelogTitle(String version) {
    return 'Changelog v$version';
  }

  @override
  String get changelogTypeFeature => 'New features';

  @override
  String get changelogTypeMinor => 'Improvements';

  @override
  String get changelogTypeOther => 'Other changes';

  @override
  String get changelogTypeFix => 'Bug fixes';

  @override
  String get editCopyTripRefreshedWarning =>
      'This trip has been modified elsewhere. The latest version from the server has been loaded.';

  @override
  String get editCopyServerUnreachableWarning =>
      'The server could not be reached. The version of this trip saved on this device is being used.';

  @override
  String get editCopyTripUnavailableError =>
      'This trip could not be loaded: the server could not be reached and no copy is saved on this device.';

  @override
  String get editTripTitle => 'Edit trip';

  @override
  String get duplicateTripTitle => 'Duplicate trip';

  @override
  String editTripRouteSummary(String departure, String arrival, String date) {
    return '$departure → $arrival • $date';
  }

  @override
  String get editTripSectionRoute => 'Route';

  @override
  String get editTripSectionOperator => 'Operator';

  @override
  String get editTripSectionWhen => 'When';

  @override
  String get editTripSectionDetails => 'Details';

  @override
  String get editTripSectionTicket => 'Ticket';

  @override
  String get editTripSectionPath => 'Path';

  @override
  String get editTripVehicleTypeLabel => 'Vehicle type';

  @override
  String get editTripChangeButton => 'Change';

  @override
  String get editTripChangeVehicleTypeTitle => 'Change vehicle type';

  @override
  String get editTripVehicleTypeCurrent => 'Current';

  @override
  String get editTripStationNameHelper =>
      'Only the station displayed name will be changed, not its position';

  @override
  String get editTripAddOperatorButton => 'Add operator';

  @override
  String get editTripModifyPathButton => 'Modify the path';

  @override
  String get editTripImportGpxButton => 'Import GPX';

  @override
  String get editTripSaveButton => 'Save changes';

  @override
  String get duplicateTripSaveButton => 'Create a new trip';

  @override
  String get editTripComingSoon => 'This will be available in a future update.';

  @override
  String get editTripSavedMsg => 'Trip saved.';

  @override
  String get duplicateTripSavedMsg => 'Trip duplicated.';

  @override
  String editTripSaveErrorMsg(String error) {
    return 'The trip could not be saved: $error';
  }

  @override
  String get editPathTitle => 'Edit the path';

  @override
  String get editPathTabMap => 'Map';

  @override
  String get editPathTabDetails => 'Details';

  @override
  String get editPathSaveButton => 'Save';

  @override
  String get editPathExitDialogTitle => 'Discard the path changes?';

  @override
  String get editPathExitDialogContent =>
      'The path has been modified but not saved. Do you want to exit without saving?';

  @override
  String get editPathExitDialogConfirm => 'Exit without saving';

  @override
  String get editPathRouteNotReady =>
      'The route is still being computed. Try again in a moment.';

  @override
  String get editPathUnsupported =>
      'The server does not support editing the path from the app yet.';

  @override
  String get editPathModeTitle => 'Drawing mode';

  @override
  String get editPathModeRouter => 'Router';

  @override
  String get editPathModeFreehand => 'Freehand';

  @override
  String get editPathRouteTitle => 'Route';

  @override
  String get editPathVia => 'Via';

  @override
  String get editTripPathEditedNote =>
      'Path modified. It will be saved with the trip.';

  @override
  String get mapSearchLocationButton => 'Search a place';

  @override
  String get mapSearchLocationHint => 'Search a place, an address, a hotel...';

  @override
  String get mapSearchLocationTip =>
      'If you cannot find your location, search for the place in the local language.';

  @override
  String get mapSearchLocationNoResult => 'No place found';

  @override
  String mapSearchLocationNoResultFor(String query) {
    return 'No results for “$query”.';
  }

  @override
  String mapSearchLocationCategory(String category) {
    String _temp0 = intl.Intl.selectLogic(category, {
      'railStation': 'Station',
      'metro': 'Metro',
      'tram': 'Tram stop',
      'busStop': 'Bus stop',
      'ferry': 'Ferry terminal',
      'airport': 'Airport',
      'aerialway': 'Cable car',
      'hotel': 'Accommodation',
      'food': 'Food & drink',
      'shop': 'Shop',
      'publicBuilding': 'Public building',
      'health': 'Health',
      'education': 'Education',
      'tourism': 'Tourism',
      'religion': 'Place of worship',
      'nature': 'Nature',
      'sport': 'Sport',
      'city': 'City',
      'district': 'District',
      'region': 'Region',
      'street': 'Street',
      'address': 'Address',
      'other': 'Place',
    });
    return '$_temp0';
  }

  @override
  String get sessionExpiredBanner =>
      'Session expired: your trips are not synced';

  @override
  String get sessionExpiredTitle => 'Session expired';

  @override
  String get sessionExpiredMessage =>
      'Log in again to sync your trips and use online features. Your data on this device is kept.';

  @override
  String get sessionExpiredContinueOffline => 'Continue offline';

  @override
  String get sessionExpiredWrongPassword => 'Incorrect password';

  @override
  String get sessionExpiredNetworkError =>
      'Couldn\'t reach the server. Check your connection and try again.';

  @override
  String get sessionExpiredWebPage => 'Log in again to view this page';

  @override
  String get refreshFailedOffline =>
      'Couldn\'t refresh: no connection. Showing the trips saved on this phone.';

  @override
  String get refreshFailed =>
      'Couldn\'t refresh the trips. Please try again later.';

  @override
  String get geologNoteSectionStation => 'Station';

  @override
  String get geologNoteAddButton => 'Add note';

  @override
  String get geologNoteEditButton => 'Edit note';

  @override
  String get geologNoteHasNoteTooltip => 'This Geolog has a note';

  @override
  String get geologNoteTitle => 'Geolog note';

  @override
  String geologNoteSummary(String station, String date) {
    return '$station • $date';
  }

  @override
  String get geologNoteSaveButton => 'Save note';

  @override
  String get geologNoteDeleteButton => 'Delete note';

  @override
  String get geologNoteDeleteConfirm =>
      'Delete the note of this Geolog? The Geolog itself is kept.';

  @override
  String get geologNoteStationHelper =>
      'Tap to pick another station around the Geolog position. The vehicle type follows the station.';

  @override
  String get geologNoteStationSearchTitle => 'Stations nearby';

  @override
  String get geologNoteStationSearchHint => 'Search a station';

  @override
  String get geologNoteNoStationFound =>
      'No station found around this position';

  @override
  String get geologNoteDateLabel => 'Date';

  @override
  String get geologNoteTimeLabel => 'Time';

  @override
  String geologNoteRecordedAt(String dateTime) {
    return 'Recorded on $dateTime';
  }

  @override
  String get geologNoteResetDateTime => 'Use recorded time';

  @override
  String get geologNoteConflictPriceTitle => 'Which ticket price?';

  @override
  String get geologNoteConflictEnergyTitle => 'Which energy?';

  @override
  String get geologNoteConflictVisibilityTitle => 'Which visibility?';

  @override
  String get geologNoteConflictMessage =>
      'The departure and arrival Geologs have different values. Choose the one to use for the trip.';

  @override
  String tripsCountPastLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'past trips',
      one: 'past trip',
    );
    return '$_temp0';
  }

  @override
  String tripsCountFutureLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'upcoming trips',
      one: 'upcoming trip',
    );
    return '$_temp0';
  }

  @override
  String tripsCountLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'trips',
      one: 'trip',
    );
    return '$_temp0';
  }

  @override
  String get tripsLoadFailed => 'Couldn\'t load the trips.';

  @override
  String get tripsLoadRetry => 'Try again';

  @override
  String get tripsCountFiltered => 'filtered';

  @override
  String get discardChangesTitle => 'Discard the changes?';

  @override
  String get discardChangesMessage => 'The changes you made will not be saved.';

  @override
  String get discardChangesConfirm => 'Discard changes';

  @override
  String get discardChangesKeepEditing => 'Keep editing';

  @override
  String get editTripChangeVehicle => 'Change';

  @override
  String get editTripSoonBadge => 'Soon';

  @override
  String get userListOffline =>
      'This change needs a connection. Nothing was saved.';

  @override
  String get userListChangeFailed =>
      'The change could not be saved. Please try again.';

  @override
  String get userListShowingSaved =>
      'Couldn\'t refresh. Showing what is saved on this phone.';

  @override
  String get userListLoadFailed => 'The list could not be loaded.';

  @override
  String get userListOldServer =>
      'This server does not offer the app version of this page yet: here is the web page.';

  @override
  String get tagsEmpty =>
      'No tags yet. Use them to gather the trips of a journey, or around a theme.';

  @override
  String get tagTypeVoyage => 'Voyage';

  @override
  String get tagTypeCollection => 'Collection';

  @override
  String get tagTypeVoyageHelp =>
      'The successive trips of one journey, linked in order on the map.';

  @override
  String get tagTypeCollectionHelp =>
      'Trips with something in common, in no particular order.';

  @override
  String get tagTypeLabel => 'Type';

  @override
  String get tagColourLabel => 'Colour';

  @override
  String get tagColourCustom => 'Custom colour';

  @override
  String get tagColourHue => 'Hue';

  @override
  String get tagColourLightness => 'Lightness';

  @override
  String get tagEditTitle => 'Edit Tag';

  @override
  String tagDeleteTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String tagDeleteMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trips lose this tag. The trips are kept.',
      one: '1 trip loses this tag. The trip is kept.',
      zero: 'No trip has this tag.',
    );
    return '$_temp0';
  }

  @override
  String get tagInvitationsTitle => 'Invitations';

  @override
  String tagInvitedBy(String owner) {
    return '$owner invites you';
  }

  @override
  String get tagInviteAccept => 'Accept';

  @override
  String get tagInviteDecline => 'Decline';

  @override
  String tagSharedBy(String owner) {
    return 'Shared by $owner';
  }

  @override
  String get tagMembersTitle => 'Members';

  @override
  String get tagOwnerLabel => 'Owner';

  @override
  String get tagInvitePending => 'Pending';

  @override
  String get tagInviteFriends => 'Invite Friends';

  @override
  String get tagNoFriendsToInvite =>
      'All your friends are already in this tag or invited.';

  @override
  String get tagLeave => 'Leave Tag';

  @override
  String get tagLeaveMessage =>
      'Your trips are taken off this tag. They are kept in your trips.';

  @override
  String get tagRemoveMember => 'Remove';

  @override
  String tagRemoveMemberMessage(String name) {
    return 'Remove $name from this tag? Their trips are taken off it too.';
  }

  @override
  String get tagInviteSent => 'Invitation sent';

  @override
  String get tagInviteExists => 'This user is already invited to this tag.';

  @override
  String get tagInviteNotFriend => 'You can only invite your friends.';

  @override
  String get tagInviteNotFound => 'This invitation no longer exists.';

  @override
  String tagOtherTrips(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'And $count trips from other members',
      one: 'And 1 trip from other members',
    );
    return '$_temp0';
  }

  @override
  String get tagSearchHint => 'Search or create a tag';

  @override
  String tagCreateNamed(String name) {
    return 'Create “$name”';
  }

  @override
  String get tripAddTag => 'Add Tag';

  @override
  String get ticketsEmpty =>
      'No tickets yet. Add a pass, a clipping card or a single ticket to share its price between your trips.';

  @override
  String get ticketsCurrentTitle => 'Current';

  @override
  String get ticketsPastTitle => 'Past';

  @override
  String get ticketKindLabel => 'Kind';

  @override
  String get ticketKindSingle => 'Single';

  @override
  String get ticketKindPass => 'Pass';

  @override
  String get ticketKindCard => 'Clipping card';

  @override
  String get ticketStateValid => 'Valid';

  @override
  String get ticketStateUpcoming => 'Upcoming';

  @override
  String get ticketStateInactive => 'Inactive';

  @override
  String get ticketStateExpired => 'Expired';

  @override
  String get ticketStateUsed => 'Used up';

  @override
  String ticketUntilDate(String date) {
    return 'Until $date';
  }

  @override
  String ticketFromDate(String date) {
    return 'From $date';
  }

  @override
  String ticketUsesCount(int used, int uses) {
    return '$used of $uses used';
  }

  @override
  String get ticketRenew => 'Renew';

  @override
  String get ticketEditTitle => 'Edit Ticket';

  @override
  String get ticketRenewTitle => 'Renew Ticket';

  @override
  String get ticketEditAll => 'Edit All';

  @override
  String get ticketEditAllHelp =>
      'The fields left empty differ between the tickets: each keeps its own, unless you fill them in.';

  @override
  String ticketDeleteTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String ticketDeleteMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trips lose this ticket. The trips are kept.',
      one: '1 trip loses this ticket. The trip is kept.',
      zero: 'No trip uses this ticket.',
    );
    return '$_temp0';
  }

  @override
  String get ticketSwitchOn => 'Mark as active';

  @override
  String get ticketSwitchOff => 'Mark as inactive';

  @override
  String get ticketSpent => 'Spent';

  @override
  String get ticketPerTrip => 'Per trip';

  @override
  String get ticketPerKm => 'Per km';

  @override
  String get ticketHistoryTitle => 'Tickets';

  @override
  String get ticketNoTrips => 'No trips yet.';

  @override
  String get ticketValidityTitle => 'Validity';

  @override
  String get ticketValidOn => 'Valid on';

  @override
  String get ticketValidFrom => 'Valid from';

  @override
  String get ticketValidUntil => 'Valid until';

  @override
  String get ticketUses => 'Number of uses';

  @override
  String get ticketUseMinutes => 'Minutes per use';

  @override
  String get ticketUseMinutesHelp =>
      'Trips leaving within this time of a use count as the same use, like a transfer.';

  @override
  String get ticketAutoRenew => 'Renews automatically';

  @override
  String get ticketAutoRenewHelp =>
      'A new pass on the same day of each period, at the same price, until you switch it off on the latest one.';

  @override
  String get ticketAutoRenewTooShort => 'Only for passes of a month or more.';

  @override
  String ticketNextPeriod(String period) {
    return 'Next: $period';
  }

  @override
  String get ticketLength1Day => '1 day';

  @override
  String get ticketLength7Days => '7 days';

  @override
  String get ticketLength1Month => '1 month';

  @override
  String get ticketLength1Year => '1 year';

  @override
  String get ticketBrand => 'Brand';

  @override
  String get ticketBrandHelp =>
      'A brand such as Interrail: its tickets are grouped, whatever their names.';

  @override
  String get ticketAlsoValidWith => 'Also valid with';

  @override
  String get ticketNone => 'None';

  @override
  String get ticketErrorName => 'Give it a name.';

  @override
  String get ticketErrorPrice => 'Enter a price (0 if it was free).';

  @override
  String get ticketErrorPeriod =>
      'Enter its dates, the last one not before the first.';

  @override
  String get ticketErrorUses => 'Enter a number of uses.';

  @override
  String get ticketSearchHint => 'Search a ticket';

  @override
  String get ticketPickerThatDay => 'Valid That Day';

  @override
  String get ticketPickerOthers => 'Others';

  @override
  String get ticketPickerShowPast => 'Show past tickets';

  @override
  String get ticketPickerSuggested => 'Suggested';

  @override
  String get tripAddTicket => 'Add Ticket';

  @override
  String get tripTicketsTitle => 'Tickets';

  @override
  String tripTicketShare(String amount) {
    return '$amount for this trip';
  }

  @override
  String get filterSearchTags => 'Search tags...';

  @override
  String get filterAllTags => 'All your tags';

  @override
  String get tagNoFriendsYet =>
      'You have no friends on Trainlog yet. Add some to share this tag.';

  @override
  String get tagAddFriends => 'Add Friends';

  @override
  String get friendsEmpty =>
      'No friends yet. Search for someone to send them a friend request.';

  @override
  String get friendsIncomingTitle => 'Friend Requests';

  @override
  String get friendsOutgoingTitle => 'Sent Requests';

  @override
  String friendRequestDate(String date) {
    return 'Sent $date';
  }

  @override
  String friendsSince(String date) {
    return 'Friends since $date';
  }

  @override
  String get friendOnTrip => 'On a trip';

  @override
  String get friendSearchPlaceholder => 'Search by username';

  @override
  String get friendSearchHelp =>
      'Type at least 2 letters. Only people who chose to appear in friend search, and who are not your friends already, are listed.';

  @override
  String get friendSearchFailed =>
      'The search needs a connection. Please try again.';

  @override
  String friendRequestSentTo(String name) {
    return 'Friend request sent to $name';
  }

  @override
  String get friendAlreadyFriends => 'You are already friends.';

  @override
  String get friendRequestPending => 'A friend request is already pending.';

  @override
  String get friendNotSearchable =>
      'This person does not accept friend requests.';

  @override
  String get friendNotFound => 'This account no longer exists.';

  @override
  String get friendRequestGone =>
      'This request or friendship no longer exists.';

  @override
  String friendRemoveTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get friendRemoveMessage =>
      'You will no longer see the trips you each share with friends only.';

  @override
  String friendRequestConfirm(String name) {
    return 'Send a friend request to $name?';
  }

  @override
  String get friendRequestSend => 'Send';
}
