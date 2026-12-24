// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Trainlog';

  @override
  String get language => 'Français';

  @override
  String get languageWithEmoji => '🇫🇷 Français';

  @override
  String get appVersion => 'Version de l\'application';

  @override
  String get appVersionCopied => 'Numéro de version copié';

  @override
  String get filterButton => 'Filtrer';

  @override
  String get descendingOrder => 'Ordre décroissant';

  @override
  String get ascendingOrder => 'Ordre croissant';

  @override
  String get deleteAll => 'Tout supprimer';

  @override
  String get deleteAllShort => 'Tout';

  @override
  String get deleteSelection => 'Supprimer la sélection';

  @override
  String get deleteSelectionShort => 'Sélection';

  @override
  String get deleteButton => 'Supprimer';

  @override
  String get loginButton => 'Connexion';

  @override
  String get logoutButton => 'Déconnexion';

  @override
  String get loggedOut => 'Déconnecté';

  @override
  String get createAccountButton => 'Créer un compte';

  @override
  String get createAccountTitle => 'Créez votre compte';

  @override
  String get emailLabel => 'Courriel';

  @override
  String get emailHint => 'vous@example.com';

  @override
  String get emailHelper =>
      'Le courriel est utilisé en cas d\'oubli du mot de passe';

  @override
  String get emailRequiredLabel => 'Le courriel est obligatoire';

  @override
  String get emailValidLabel => 'Saisissez une adresse e-mail valide';

  @override
  String get usernameLabel => 'Nom d\'utilisateur';

  @override
  String get usernameRequiredLabel => 'Le nom d\'utilisateur est obligatoire';

  @override
  String get passwordLabel => 'Mot de passe';

  @override
  String get passwordShowLabel => 'Afficher le mot de passe';

  @override
  String get passwordHideLabel => 'Masquer le mot de passe';

  @override
  String get passwordRequiredLabel => 'Le mot de passe est obligatoire';

  @override
  String get createAccountButtonShort => 'Créer';

  @override
  String get createAccountPrivacyPolicy =>
      'En vous inscrivant, vous acceptez notre Politique de confidentialité.';

  @override
  String get createAccountPrivacyPolicyLink => 'Politique de confidentialité';

  @override
  String get loginWelcomeBack => 'Bon retour';

  @override
  String get loginSubtitle => 'Enregistrez votre prochain trajet';

  @override
  String get loginNewHere => 'Nouveau ici ?';

  @override
  String get changeInstance => 'Changer d\'instance';

  @override
  String get instanceSelectorLabel => 'Instance';

  @override
  String get errorCreationAccount => 'Erreur lors de la création du compte.';

  @override
  String get errorCreationAccountUnreachable =>
      'Le serveur n\'a pas pu être contacté. Vérifiez votre connexion et réessayez.';

  @override
  String get errorCreationAccountLogin =>
      'Votre compte a été créé, mais la connexion a échoué. Veuillez vous connecter.';

  @override
  String get createAccountVerifying =>
      'Vérification que vous n\'êtes pas un robot…';

  @override
  String get connectionError =>
      'Echec de la connexion, vérifiez vos identifiants';

  @override
  String get refreshCompleted => 'Actualisation terminée';

  @override
  String get nextButton => 'Suivant';

  @override
  String get previousButton => 'Précédent';

  @override
  String get validateButton => 'Enregistrer';

  @override
  String get continueButton => 'Continuer';

  @override
  String get nameField => 'Nom';

  @override
  String get auto => 'Auto';

  @override
  String get energy => 'Énergie';

  @override
  String get energyElectric => 'Électrique';

  @override
  String get energyElectricShort => 'Élec.';

  @override
  String get energyThermic => 'Thermique';

  @override
  String get energyThermicShort => 'Therm.';

  @override
  String get energyHydrogen => 'Hydrogène';

  @override
  String get energyHydrogenShort => 'H2';

  @override
  String get manual => 'manuel';

  @override
  String get seat => 'Siège';

  @override
  String get distance => 'Distance';

  @override
  String get duration => 'Durée';

  @override
  String get noData => 'Aucune donnée';

  @override
  String get operator => 'Transporteur';

  @override
  String get material => 'Matériel';

  @override
  String get fillRequiredFields => 'Veuillez remplir les champs obligatoires';

  @override
  String get visibility => 'Visibilité';

  @override
  String get visibilityPublic => 'Public';

  @override
  String get visibilityPublicLong => 'Trajet public';

  @override
  String get visibilityFriends => 'Amis';

  @override
  String get visibilityFriendsLong => 'Trajet visible par les amis uniquement';

  @override
  String get visibilityPrivate => 'Privé';

  @override
  String get visibilityPrivateLong => 'Trajet privé';

  @override
  String get visibilityRestricted => 'Restreint';

  @override
  String get visibilityRestrictedLong => 'Trajet restreint';

  @override
  String get helpTitle => 'Aide';

  @override
  String get pageNotImplementedYet =>
      'Cette page n’est pas encore disponible dans l’application. La version web est affichée à la place, et l’interface utilisateur peut être moins adaptée.';

  @override
  String get departureSingleCharacter => 'D';

  @override
  String get arrivalSingleCharacter => 'A';

  @override
  String get locationServicesDisabled => 'Services de location désactivés';

  @override
  String get locationPermissionDenied => 'Partage de la localisation refusé';

  @override
  String get duplicateBtnLabel => 'Dupliquer';

  @override
  String get newBadge => 'NOUVEAU';

  @override
  String nbrPassengers(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count passagers',
      one: '1 passager',
      zero: '$count passager',
    );
    return '$_temp0';
  }

  @override
  String get dialogueDefaultInfoTitle => 'Information';

  @override
  String get dialogueChangeInstanceTitle => 'Changer d\'instance Trainlog';

  @override
  String get dialogueChangeInstanceButton => 'Changer';

  @override
  String get dialogueChangeInstanceCustomLabel => 'Instance personnalisée';

  @override
  String get daySingleCharacter => 'J';

  @override
  String get setBtnLabel => 'Valider';

  @override
  String get appLoading => 'Chargement de l\'application, veuillez patienter';

  @override
  String get dataLoading => 'Chargement de vos données, veuillez patienter';

  @override
  String get settingsAppCategory => 'Paramètres de l\'application';

  @override
  String get settingsMapCategory => 'Paramètres de la carte';

  @override
  String get settingsAccountCategory => 'Paramètres du compte';

  @override
  String get settingsDangerZoneCategory => 'Paramètres sensibles';

  @override
  String get settingsLanguage => 'Langue';

  @override
  String get settingsThemeMode => 'Thème';

  @override
  String get settingsDark => 'Sombre';

  @override
  String get settingsLight => 'Clair';

  @override
  String get settingsDateFormat => 'Format de la date';

  @override
  String get settingsHourFormat12 => 'Format 12 heures';

  @override
  String get settingsExampleShort => 'Ex :';

  @override
  String get settingsCurrency => 'Devise par défaut';

  @override
  String get settingsSprRadius =>
      'Rayon maximum pour la recherche de gare dans Géomémo';

  @override
  String get settingsLandingPage => 'Page de démarrage';

  @override
  String get settingsSystem => 'Système';

  @override
  String get settingsMapTheme => 'Thème de la carte';

  @override
  String get settingsMapThemeFollowApp => 'Auto';

  @override
  String get settingsMapPathDisplayOrder => 'Ordre des trajets sur la carte';

  @override
  String get settingMapPathDisplayOrderByCreation => 'Par date de création';

  @override
  String get settingMapPathDisplayOrderByTrip => 'Par date du trajet';

  @override
  String get settingMapPathDisplayOrderByTripAndPlane =>
      'Par date du trajet (avec les vols au-dessus)';

  @override
  String get settingsMapColorPalette => 'Palette de couleurs des trajets';

  @override
  String get settingsMapColorPaletteTrainlogApp => 'Trainlog App';

  @override
  String get settingsMapColorPaletteTrainlogWeb => 'Trainlog Web';

  @override
  String get settingsMapColorPaletteColourBlind => 'Palette pour daltonien';

  @override
  String get settingsMapColorPaletteTrainlogRed => 'Rouge';

  @override
  String get settingsMapColorPaletteTrainlogGreen => 'Vert';

  @override
  String get settingsMapColorPaletteTrainlogBlue => 'Bleu';

  @override
  String get settingsMapColorPaletteVibrantTones => 'Couleurs vives';

  @override
  String settingsCache(Object size) {
    return '$size Mio';
  }

  @override
  String get settingsCacheClearButton => 'Vider';

  @override
  String get settingsCacheTitle => 'Données en cache';

  @override
  String get settingsCacheClearConfirmTitle => 'Vider le cache ?';

  @override
  String get settingsCacheClearConfirmMessage =>
      'Êtes-vous sûr de vouloir supprimer les données en cache ? Cette action est irréversible. Le prochain chargement de l\'application pourra être plus long.';

  @override
  String get settingsCacheClearGeologsToggle =>
      'Supprimer aussi tous les Géomémo';

  @override
  String get settingsCacheClearedMessage => 'Cache vidé avec succès.';

  @override
  String get settingsDisplayUserMarker => 'Afficher votre position';

  @override
  String get settingsDisplayTripDirection =>
      'Afficher la direction des trajets';

  @override
  String get settingsDeleteAccount => 'Supprimer mon compte';

  @override
  String get settingsDeleteAccountButton => 'Supprimer';

  @override
  String get deleteAccountDialogTitle => 'Supprimer votre compte';

  @override
  String get deleteAccountDialogWarning =>
      'Cette action supprime définitivement votre compte et tout son contenu : voyages, plans, tags, billets, rames, et paramètres. Cette action est irréversible.';

  @override
  String get deleteAccountPasswordLabel =>
      'Entrez votre mot de passe pour confirmer';

  @override
  String deleteAccountConfirmLabel(Object username) {
    return 'Tapez votre nom d\'utilisateur pour confirmer : $username';
  }

  @override
  String get deleteAccountConfirmButton =>
      'Supprimer définitivement mon compte';

  @override
  String get deleteAccountConfirmMismatch =>
      'Le nom d\'utilisateur saisi ne correspond pas. Compte non supprimé.';

  @override
  String get deleteAccountWrongPassword =>
      'Mot de passe incorrect. Compte non supprimé.';

  @override
  String get deleteAccountFailed =>
      'Le compte n\'a pas pu être supprimé. Vérifiez votre connexion et réessayez.';

  @override
  String get deleteAccountSuccess =>
      'Votre compte et toutes ses données ont été définitivement supprimés.';

  @override
  String get featureAvailableNextUpdate =>
      'Disponible dans la prochaine mise à jour';

  @override
  String get settingsHideWarningMessage =>
      'Ne plus afficher les messages d\'avertissement';

  @override
  String get settingsAccountLeaderboard =>
      'Apparaître dans le classement public';

  @override
  String get settingsAccountFriendSearch =>
      'Apparaître dans la recherche d\'amis';

  @override
  String get settingsAccountAppearGlobal =>
      'Apparaître sur la carte mondiale en direct';

  @override
  String get settingsAccountAppearGlobalSubtitle =>
      '(trajets publics uniquement)';

  @override
  String get settingsAccountVisibility => 'Visibilité du compte';

  @override
  String get settingsAccountVisibilitPrivateHelper =>
      'Votre compte reste entièrement privé. Personne ne peut voir aucun détail ou contenu.';

  @override
  String get settingsAccountVisibilitRestrictedHelper =>
      'Les voyages sont visibles via leur identifiant, sans les données personnelles de l\'utilisateur. Le profil public reste inaccessible.';

  @override
  String get settingsAccountVisibilitPublicHelper =>
      'Votre profil public est accessible via votre nom d\'utilisateur.';

  @override
  String get settingsInstanceUrl => 'Instance Trainlog';

  @override
  String get settingsInstanceMsg =>
      'Vous pouvez modifier l\'URL de l\'instance Trainlog utilisée par l\'application sur la page de connexion.';

  @override
  String get settingsLicenses => 'Licences';

  @override
  String get menuHomeLabel => 'Accueil';

  @override
  String get mapResetOrientation => 'Orienter au nord';

  @override
  String get mapRecenter => 'Recentrer sur ma position';

  @override
  String get mapFollowPosition => 'Suivre ma position';

  @override
  String get menuMapTitle => 'Carte';

  @override
  String get menuTripsTitle => 'Trajets';

  @override
  String get menuRankingTitle => 'Classement';

  @override
  String get rankingYourPosition => 'Votre position';

  @override
  String rankingPositionValue(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '${count}e',
      one: '1r',
    );
    return '$_temp0';
  }

  @override
  String get rankingTypeTotal => 'Total';

  @override
  String get rankingTypeVehicles => 'Véhicule';

  @override
  String get rankingTypeWorld => 'Monde';

  @override
  String get rankingTypeRailwayCoverage => 'Couverture ferroviaire';

  @override
  String get rankingTypeCountries => 'Pays';

  @override
  String get rankingTypeCarbon => 'CO2e';

  @override
  String get rankingUnitTrips => 'Trajets';

  @override
  String get rankingUnitTotalCarbon => 'CO2e total';

  @override
  String get rankingUnitCarbonPerKm => 'CO2e/km';

  @override
  String get rankingCarbonExplanation =>
      'Un g/km plus bas est meilleur — les voyageurs les plus sobres en carbone arrivent en tête.';

  @override
  String get rankingSortAlphabetical => 'Trier par ordre alphabétique';

  @override
  String get rankingSortMenu => 'Trier';

  @override
  String get rankingSortByValue => 'Trier par valeur';

  @override
  String get rankingOrderAscending => 'Croissant';

  @override
  String get rankingOrderDescending => 'Décroissant';

  @override
  String get rankingWorldCovered => 'Cases du monde couvertes';

  @override
  String get rankingCountriesVisited => 'Pays visités';

  @override
  String rankingCountryCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pays',
      one: 'pays',
    );
    return '$_temp0';
  }

  @override
  String get rankingNotRanked => 'Non classé';

  @override
  String get rankingSearchHint => 'Rechercher des utilisateurs…';

  @override
  String get railCoverageCountriesTab => 'Pays';

  @override
  String get railCoverageRegionsTab => 'Régions';

  @override
  String get railCoverageSelectRegion => 'Sélectionner un pays';

  @override
  String railCoverageRegionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count régions',
      one: '$count région',
    );
    return '$_temp0';
  }

  @override
  String railCoverageAreaSubtitle(String area) {
    return 'Couverture ferroviaire de $area';
  }

  @override
  String get railCoverageYou => 'Vous';

  @override
  String get menuStatisticsTitle => 'Stat.';

  @override
  String get menuDashboardTitle => 'Tableau de bord';

  @override
  String get menuCoverageTitle => 'Couverture';

  @override
  String get menuTagsTitle => 'Tags';

  @override
  String get menuTicketsTitle => 'Tickets';

  @override
  String get menuFriendsTitle => 'Amis';

  @override
  String get menuSmartPrerecorderTitle => 'Géomémo';

  @override
  String get menuSettingsTitle => 'Paramètres';

  @override
  String get menuAboutTitle => 'À propos';

  @override
  String get menuYouTitle => 'Vous';

  @override
  String get menuExploreSectionTitle => 'Explorer';

  @override
  String get menuMenuSectionTitle => 'Menu';

  @override
  String get menuShareProfile => 'Partager le profil';

  @override
  String get menuInboxTitle => 'Boîte de réception';

  @override
  String menuTripCountLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'trajets',
      one: 'trajet',
      zero: 'trajet',
    );
    return '$_temp0';
  }

  @override
  String menuTripCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trajets',
      one: '1 trajet',
      zero: 'Aucun trajet',
    );
    return '$_temp0';
  }

  @override
  String get mapFilterYearsAllBtn => 'Toutes';

  @override
  String get mapFilterYearsNoneBtn => 'Aucune';

  @override
  String get mapFilterVehicleTypeAllBtn => 'Tous';

  @override
  String get mapFilterVehicleTypeNoneBtn => 'Aucun';

  @override
  String get filterSelectAll => 'Tout sélectionner';

  @override
  String get filterDeselectAll => 'Tout désélectionner';

  @override
  String get mapFilterTitle => 'Filtrer la carte';

  @override
  String get mapFilterReset => 'Réinitialiser';

  @override
  String get mapFilterTimeRange => 'Période';

  @override
  String get mapFilterSelectYears => 'Choisir les années';

  @override
  String get mapFilterUnknownFuture => 'Futur inconnu';

  @override
  String get mapFilterUnknownPast => 'Passé inconnu';

  @override
  String filterTripCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trajets',
      one: '1 trajet',
      zero: 'Aucun trajet',
    );
    return '$_temp0';
  }

  @override
  String mapFilterShowTrips(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Afficher $count trajets',
      one: 'Afficher 1 trajet',
      zero: 'Aucun trajet',
    );
    return '$_temp0';
  }

  @override
  String get tripPathLoading =>
      'Trajets en cours de chargement, veuillez patienter';

  @override
  String get mapLockedOnPosition => 'La carte suit votre position';

  @override
  String get yearTitle => 'Années';

  @override
  String get yearAllList => 'Tout';

  @override
  String get yearPastList => 'Passé';

  @override
  String get yearFutureList => 'Futur';

  @override
  String get typeTitle => 'Types de véhicule';

  @override
  String get typeTrain => 'Train';

  @override
  String get typeTram => 'Tramway';

  @override
  String get typeMetro => 'Métro';

  @override
  String get typeBus => 'Bus';

  @override
  String get typeCar => 'Voiture';

  @override
  String get typePlane => 'Avion';

  @override
  String get typeFerry => 'Ferry';

  @override
  String get typeAerialway => 'Téléphérique';

  @override
  String get typeWalk => 'Marche';

  @override
  String get typePoi => 'Point d\'intéret';

  @override
  String get typeCycle => 'Vélo';

  @override
  String get typeHelicopter => 'Hélicoptère';

  @override
  String get typeEScooter => 'Trottinette électrique';

  @override
  String get typeFunicular => 'Funiculaire';

  @override
  String get typeSki => 'Ski';

  @override
  String get typeRail => 'Rail (autres)';

  @override
  String get tripsTableHeaderOriginDestination => 'Origine/Destination';

  @override
  String get tripsTableHeaderOrigin => 'Origine';

  @override
  String get tripsTableHeaderDestination => 'Destination';

  @override
  String get tripsTableHeaderStartTime => 'Heure de départ';

  @override
  String get tripsTableHeaderEndTime => 'Heure d\'arrivée';

  @override
  String get tripsTableHeaderLineName => 'Ligne';

  @override
  String get tripsTableHeaderTripLength => 'Distance';

  @override
  String get tripsTableHeaderVisibility => 'Visi.';

  @override
  String tripsDetailTitle(Object vehicle) {
    return 'Trajet en $vehicle';
  }

  @override
  String tripsDetailPurchasedDate(Object date) {
    return 'acheté le $date';
  }

  @override
  String get tripsDetailsSectionDetails => 'Détails';

  @override
  String get tripsDetailsLabelVehicle => 'Véhicule';

  @override
  String get tripsDetailsLabelRegistration => 'Immatriculation';

  @override
  String tripsDetailsSectionOperator(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Transporteurs',
      one: 'Transporteur',
    );
    return '$_temp0';
  }

  @override
  String tripsDetailsSectionCountry(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pays',
      one: 'Pays',
    );
    return '$_temp0';
  }

  @override
  String get tripsDetailsSectionTicket => 'Billet';

  @override
  String get tripsDetailsSectionNotes => 'Notes';

  @override
  String get tripsDetailsMetricAvgSpeed => 'Vitesse moy.';

  @override
  String get tripsDetailsNoDate => 'Aucune date';

  @override
  String get tripsDetailsEditButton => 'Modifier';

  @override
  String get tripsDetailsDeleteDialogTitle => 'Supprimer ce trajet ?';

  @override
  String get tripsDetailsDeleteDialogMessage =>
      'Êtes-vous sûr de vouloir supprimer ce trajet ?';

  @override
  String get tripsDetailsDeleteFailed => 'Échec de la suppression du trajet';

  @override
  String get tripsDetailsDeleteSuccess => 'Trajet supprimé avec succès';

  @override
  String get tripsFilterAllYears => 'Toutes les années';

  @override
  String get tripsSearchFilterTitle => 'Rechercher des trajets';

  @override
  String get tripsSearchFilterSearchHint => 'Gares, lignes, tags...';

  @override
  String get tripsSearchFilterWhen => 'Quand';

  @override
  String get tripsSearchFilterAllTime => 'Toute la période';

  @override
  String get tripsSearchFilterThisYear => 'Cette année';

  @override
  String get tripsSearchFilterPast30Days => '30 derniers jours';

  @override
  String get tripsSearchFilterFrom => 'Du';

  @override
  String get tripsSearchFilterTo => 'Au';

  @override
  String get tripsSearchFilterOn => 'Le';

  @override
  String get tripsSearchFilterOnHelper =>
      'Uniquement les trajets de ce jour précis';

  @override
  String get tripsSearchFilterCustom => 'Personnalisée';

  @override
  String get tripsSearchFilterCustomMenu => 'Personnalisée…';

  @override
  String get tripsSearchFilterAny => 'Tous';

  @override
  String get tripsSearchFilterNoDate => 'Aucune';

  @override
  String get tripsSearchFilterCountries => 'Pays';

  @override
  String get tripsSearchFilterOperators => 'Transporteurs';

  @override
  String get tripsSearchFilterAdd => 'Ajouter';

  @override
  String get tripsSearchFilterAllCountriesFromTrips =>
      'Tous les pays de vos trajets';

  @override
  String get tripsSearchFilterAllOperatorsFromTrips =>
      'Tous les transporteurs de vos trajets';

  @override
  String get tripsSearchFilterSearchCountries => 'Rechercher un pays...';

  @override
  String get tripsSearchFilterSearchOperators =>
      'Rechercher un transporteur...';

  @override
  String get tripsSearchFilterDone => 'Terminé';

  @override
  String get filterClearButton => 'Supprimer les filtres';

  @override
  String get tripsAddButton => 'Nouv. trajet';

  @override
  String get tripsTableViewTooltip => 'Vue tableau';

  @override
  String get tripsCardViewTooltip => 'Vue cartes';

  @override
  String get graphTypeCountry => 'Pays';

  @override
  String get graphTypeYears => 'Années';

  @override
  String get graphTypeItinerary => 'Itinéraire';

  @override
  String typeStation(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'train': 'Gare',
      'plane': 'Aéroport',
      'bus': 'Arrêts',
      'tram': 'Arrêt',
      'metro': 'Station',
      'ferry': 'Port',
      'helicopter': 'Héliport',
      'aerialway': 'Station',
      'funicular': 'Gare',
      'rail': 'Gare',
      'other': 'Lieu',
    });
    return '$_temp0';
  }

  @override
  String typeStations(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'train': 'Gares',
      'plane': 'Aéroports',
      'bus': 'Arrêts',
      'tram': 'Arrêts',
      'metro': 'Stations',
      'ferry': 'Ports',
      'helicopter': 'Héliports',
      'aerialway': 'Stations',
      'funicular': 'Gares',
      'rail': 'Gares',
      'other': 'Lieux',
    });
    return '$_temp0';
  }

  @override
  String typeStationAddress(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'train': 'Adresse de la gare',
      'plane': 'Adresse de l\'aéroport',
      'bus': 'Adresse de l\'arrêt',
      'tram': 'Adresse de l\'arrêt',
      'metro': 'Adresse de la station',
      'ferry': 'Adresse du port',
      'helicopter': 'Adresse de l\'héliport',
      'aerialway': 'Adresse de la station',
      'funicular': 'Adresse de la gare',
      'rail': 'Adresse de la gare',
      'other': 'Adresse du lieu',
    });
    return '$_temp0';
  }

  @override
  String enterStation(String direction, String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'train': 'Veuillez saisir la gare de départ',
      'plane': 'Veuillez saisir l\'aéroport de départ',
      'bus': 'Veuillez saisir l\'arrêt de départ',
      'tram': 'Veuillez saisir l\'arrêt de départ',
      'metro': 'Veuillez saisir la station de départ',
      'ferry': 'Veuillez saisir le port de départ',
      'helicopter': 'Veuillez saisir l\'héliport de départ',
      'aerialway': 'Veuillez saisir la station de départ',
      'funicular': 'Veuillez saisir la gare de départ',
      'rail': 'Veuillez saisir la gare de départ',
      'other': 'Veuillez saisir le lieu de départ',
    });
    String _temp1 = intl.Intl.selectLogic(type, {
      'train': 'Veuillez saisir la gare d\'arrivée',
      'plane': 'Veuillez saisir l\'aéroport d\'arrivée',
      'bus': 'Veuillez saisir l\'arrêt d\'arrivée',
      'tram': 'Veuillez saisir l\'arrêt d\'arrivée',
      'metro': 'Veuillez saisir la station d\'arrivée',
      'ferry': 'Veuillez saisir le port d\'arrivée',
      'helicopter': 'Veuillez saisir l\'héliport d\'arrivée',
      'aerialway': 'Veuillez saisir la station d\'arrivée',
      'funicular': 'Veuillez saisir la gare d\'arrivée',
      'rail': 'Veuillez saisir la gare d\'arrivée',
      'other': 'Veuillez saisir le lieu d\'arrivée',
    });
    String _temp2 = intl.Intl.selectLogic(type, {
      'train': 'Veuillez saisir la gare',
      'plane': 'Veuillez saisir l\'aéroport',
      'bus': 'Veuillez saisir l\'arrêt',
      'tram': 'Veuillez saisir l\'arrêt',
      'metro': 'Veuillez saisir la station',
      'ferry': 'Veuillez saisir le port',
      'helicopter': 'Veuillez saisir l\'héliport',
      'aerialway': 'Veuillez saisir la station',
      'funicular': 'Veuillez saisir la gare',
      'rail': 'Veuillez saisir la gare',
      'other': 'Veuillez saisir le lieu',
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
      'train': 'Nom manuel de la gare',
      'plane': 'Nom manuel de l\'aéroport',
      'bus': 'Nom manuel de l\'arrêt',
      'tram': 'Nom manuel de l\'arrêt',
      'metro': 'Nom manuel de la station',
      'ferry': 'Nom manuel du port',
      'helicopter': 'Nom manuel de l\'héliport',
      'aerialway': 'Nom manuel de la station',
      'funicular': 'Nom manuel de la gare',
      'rail': 'Nom manuel de la gare',
      'other': 'Nom manuel du lieu',
    });
    return '$_temp0';
  }

  @override
  String searchStationHint(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'train': 'Rechercher une gare...',
      'plane': 'Rechercher un aéroport...',
      'bus': 'Rechercher un arrêt...',
      'tram': 'Rechercher un arrêt...',
      'metro': 'Rechercher une station...',
      'ferry': 'Rechercher un port...',
      'helicopter': 'Rechercher un héliport...',
      'aerialway': 'Rechercher une station...',
      'funicular': 'Rechercher une gare...',
      'rail': 'Rechercher une gare...',
      'other': 'Rechercher un lieu...',
    });
    return '$_temp0';
  }

  @override
  String get statisticsGraphUnitTrips => 'Trajet';

  @override
  String get statisticsGraphUnitDistance => 'Distance';

  @override
  String get statisticsGraphUnitCo2 => 'CO2';

  @override
  String get statisticsTripsUnitBase => 'trajets';

  @override
  String statisticsTripsUnitFor(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'trajets',
      one: 'trajet',
      zero: 'trajet',
    );
    return '$_temp0';
  }

  @override
  String get statisticsTripsUnitKilo => 'mille trajets';

  @override
  String get statisticsTripsUnitMega => 'million de trajet';

  @override
  String get statisticsTripsUnitGiga => 'milliard de trajet';

  @override
  String get statisticsOtherLabel => 'Autres';

  @override
  String get statisticsAllVehicles => 'Tous les modes';

  @override
  String statisticsPartialLoadWarning(String types) {
    return 'Impossible de charger les statistiques pour : $types';
  }

  @override
  String get statisticsTotalLabel => 'Total';

  @override
  String get statisticsUnitLabel => 'Unités :';

  @override
  String get statisticsUnitsTitle => 'Unités';

  @override
  String get statisticsTitle => 'Statistiques';

  @override
  String get statisticsFilterYear => 'Année';

  @override
  String get statisticsFilterMode => 'Mode';

  @override
  String get statisticsFilterUnit => 'Unité';

  @override
  String get statisticsViewBar => 'Barres';

  @override
  String get statisticsViewPie => 'Camembert';

  @override
  String get statisticsViewTable => 'Tableau';

  @override
  String get internationalWaters => 'Eaux internationales';

  @override
  String addTripStepProgress(int current, int total) {
    return 'ÉTAPE $current / $total';
  }

  @override
  String get addTripVehicleTypeTitle => 'Comment avez-vous voyagé ?';

  @override
  String get addTripVehicleTypeSubtitle =>
      'Choisissez le moyen de transport pour ce trajet';

  @override
  String get addTripRouteTitle => 'Où êtes-vous allé ?';

  @override
  String get addTripRouteSubtitle =>
      'Recherchez par nom, ou passez en manuel pour placer un repère';

  @override
  String get addTripSwapTooltip => 'Inverser le départ et l\'arrivée';

  @override
  String get addTripModeByName => 'Par nom';

  @override
  String get addTripModeManual => 'Manuel';

  @override
  String get addTripOperatorTitle => 'Qui a opéré ce trajet ?';

  @override
  String get addTripSelectedOperators => 'Transporteurs sélectionnés';

  @override
  String get addTripSuggestedOperators => 'Suggestions pour ce trajet';

  @override
  String get addTripSuggestedOperatorsHelper =>
      'Basé sur vos trajets précédents dans ce pays et pour ce type de véhicule.';

  @override
  String get addTripAddCustomOperator =>
      'Ajouter comme transporteur personnalisé';

  @override
  String addTripOperatorTripCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trajets',
      one: '1 trajet',
    );
    return '$_temp0';
  }

  @override
  String get addTripSkipButton => 'Passer — je ne sais pas';

  @override
  String get addTripSkipShort => 'Passer';

  @override
  String get addTripScheduled => 'Prévu';

  @override
  String get addTripDelayMinutes => 'Retard (min)';

  @override
  String get addTripPlaceOnMap => 'Placer sur la carte';

  @override
  String get addTripPlaceDeparture => 'Placer le départ';

  @override
  String get addTripPlaceArrival => 'Placer l’arrivée';

  @override
  String get addTripConfirmPoint => 'Valider ce point';

  @override
  String get addTripPlacedOnMap => 'Placé sur la carte';

  @override
  String get addTripCurrency => 'Devise';

  @override
  String get addTripExitConfirmationDialogueTitle => 'Arrêter la création ?';

  @override
  String get addTripExitConfirmationDialogueContent =>
      'Les données du trajet ont été modifiées et seront perdues. Voulez-vous vraiment quitter la création du trajet ?';

  @override
  String get addTripTransportationMode => 'Moyen de transport';

  @override
  String get addTripDeparture => 'Départ';

  @override
  String get addTripArrival => 'Arrivée';

  @override
  String get addTripLatitudeShort => 'Lat';

  @override
  String get addTripLongitudeShort => 'Long';

  @override
  String get addTripMapUsageHelper =>
      'En mode manuel vous pouvez saisir les coordonnées directement ou déplacer le marqueur à l’emplacement souhaité après avoir agrandi la carte.';

  @override
  String get addTripOperatorHint => 'Rechercher un transporteur...';

  @override
  String get addTripDateTypePrecise => 'Précis';

  @override
  String get addTripDateTypeUnknown => 'Inconnu';

  @override
  String get addTripDateTypeDate => 'Date';

  @override
  String get addTripRealTime => 'Horaire réel';

  @override
  String get addTripOriginDayLabel => 'Jour prévu';

  @override
  String get addTripResetToScheduled => 'Réinitialiser à l\'horaire prévu';

  @override
  String get addTripPast => 'Passé';

  @override
  String get addTripFuture => 'Futur';

  @override
  String get timezoneInformation =>
      'Les fuseaux horaires sont déterminés en fonction des coordonnées du point de départ et du point d’arrivée.';

  @override
  String get addTripDepartureAfterArrival => 'Le départ est après l\'arrivée !';

  @override
  String get addTripMissingDate => 'Sélectionnez la date';

  @override
  String get addTripMissingTime => 'Sélectionnez l\'heure';

  @override
  String get addTripMissingDateAndTime => 'Sélectionnez la date et l\'heure';

  @override
  String get addTripNotes => 'Note';

  @override
  String get addTripTicketTitle => 'Billet';

  @override
  String get addTripPurchaseDate => 'Date d\'achat';

  @override
  String get continueTripButton => 'Enregistrer et continuer le voyage';

  @override
  String get addTripPathUseNewRouter => 'Utiliser le nouveau routeur';

  @override
  String get addTripPathHelp =>
      'Le nouveau routeur est en bêta et affiche l\'électrification.\n\nLes routeurs (ancien et nouveau) sont les mêmes pour le train, le tramway et le métro. Vous devrez peut-être ajuster la position des marqueurs pour que le trajet suive le parcours souhaité.';

  @override
  String get addTicketPageTitle => 'Nouveau billet';

  @override
  String get addTagPageTitle => 'Nouveau Tag';

  @override
  String get addTripPathRoutingErrorBannerMessage =>
      'Erreur de routage détectée. Veuillez vérifier le chemin du trajet et ajuster les points de repère si nécessaire.';

  @override
  String get addTripRecordingMsg =>
      'Votre trajet est en cours d\'enregistrement, veuillez patienter';

  @override
  String get addTripFinishMsg => 'Votre trajet a été ajouté avec succès';

  @override
  String addTripFinishErrorMsg(String errorCode) {
    return 'Une erreur est survenue lors de l\'ajout de votre trajet, veuillez réessayer (erreur : $errorCode).';
  }

  @override
  String get addTripFinishFeedbackWarning =>
      'Le trajet a été ajouté mais les retours du serveur sont incomplets. Veuillez actualiser et vérifier les détails du trajet.';

  @override
  String get addTripPathGeodesic => 'Trajet géodésique';

  @override
  String get addTripPathFr24 => 'Trajet FR24';

  @override
  String get addTripWhenTitle => 'Quand était-ce ?';

  @override
  String get addTripOnTime => 'À l\'heure';

  @override
  String get addTripDelayed => 'Retardé';

  @override
  String get addTripRoughlyWhen => 'Quand environ';

  @override
  String get addTripOptional => 'facultatif';

  @override
  String get addTripDurationNotSet => 'Non renseignée';

  @override
  String get addTripDateOnlyHelper =>
      'Pas d\'heures exactes — juste le jour du trajet.';

  @override
  String addTripDurationSummary(String duration) {
    return 'Durée : $duration';
  }

  @override
  String addTripDurationSummaryScheduled(String duration, String scheduled) {
    return 'Durée : $duration (prévue $scheduled)';
  }

  @override
  String get addTripDetailsTitle => 'D\'autres détails ?';

  @override
  String get addTripDetailsSubtitle =>
      'Tout est facultatif — ajoutez ce que vous savez';

  @override
  String get addTripLineName => 'Nom de la ligne';

  @override
  String get addTripRegistrationNumber => 'Numéro d\'immatriculation';

  @override
  String get addTripTicketExtrasTitle => 'Billet et extras';

  @override
  String get addTripPrice => 'Prix';

  @override
  String get addTripSelectScheduledTimeFirst =>
      'Sélectionnez d\'abord l\'heure prévue';

  @override
  String get addTripTimezoneLabel => 'Fuseau horaire :';

  @override
  String get addTripDelayHelper =>
      'Indiquez le retard ou l\'avance en minutes ou avec l\'horaire réel.';

  @override
  String get addTripCheckRouteTitle => 'Vérifiez l\'itinéraire';

  @override
  String get addTripCheckRouteSubtitle =>
      'Ajustez le tracé sur la carte s\'il ne convient pas tout à fait';

  @override
  String get addTripSummaryTitle => 'Résumé';

  @override
  String get addTripSummaryVehicle => 'Véhicule';

  @override
  String get addTripSummaryTheoreticalDuration => 'Durée théorique';

  @override
  String get addTripSummaryEstimatedDuration => 'Durée estimée du trajet';

  @override
  String get addTripTodayButton => 'Auj.';

  @override
  String get aboutPageAboutSubPageTitle => 'Trainlog';

  @override
  String get aboutPageHowToSubPageTitle => 'Aide';

  @override
  String get aboutPagePrivacySubPageTitle => 'Confidentialité';

  @override
  String get supportTrainlogButton => 'Soutenir Trainlog';

  @override
  String get joinDiscordButton => 'Rejoignez la communauté sur Discord';

  @override
  String get websiteRepoButton => 'Dépôt du site web';

  @override
  String get applicationRepoButton => 'Dépôt de l\'application';

  @override
  String get pageNotAvailableInUserLanguage =>
      'Cette page est actuellement affichée en anglais car elle n\'est pas encore disponible en français.';

  @override
  String get tableOfContents => 'Sommaire';

  @override
  String get prerecorderExplanationTitle => 'Explications';

  @override
  String get prerecorderExplanation =>
      'L\'outil Géomémo est un pré-enregistreur intelligent. Lorsque vous cliquez sur le bouton d\'enregistrement, il sauvegarde automatiquement vos coordonnées actuelles, ainsi que la date et l\'heure. Vous pourrez ensuite sélectionner deux géomémo et les utiliser pour créer un nouveau parcours à partir des données enregistrées.';

  @override
  String get prerecorderExplanationStation =>
      'Cet outil recherchera automatiquement le nom de la gare et l’affichera s’il est trouvé (cela ne fonctionne que pour le rail, les bus et les ferry). Les gares les plus proches de vous seront affichées (vous pouvez modifier le rayon dans les paramètres), et vous pourrez sélectionner celle qui convient le mieux.';

  @override
  String get prerecorderExplanationDelete =>
      'Après la création du trajets, les deux géomémo sont automatiquement supprimés.';

  @override
  String get prerecorderExplanationPrivacy =>
      'Les données sont sauvegardées sur votre appareil uniquement.';

  @override
  String get prerecorderRecordButton => 'Enregistrer';

  @override
  String get prerecorderCreateTripButton => 'Créer un trajet';

  @override
  String get prerecorderNoData => 'Aucune données enregistrées';

  @override
  String get prerecorderHintPickArrival => 'Touchez le géomémo d’arrivée';

  @override
  String prerecorderPairSummary(
    String departure,
    String arrival,
    String duration,
  ) {
    return '$departure → $arrival · $duration';
  }

  @override
  String get prerecorderEmptyTitle => 'Aucun géomémo';

  @override
  String get prerecorderEmptyMessage =>
      'Touchez Enregistrer en gare pour noter l’endroit et l’heure. Deux géomémos font un trajet.';

  @override
  String get prerecorderSortNewestFirst => 'Plus récents d’abord';

  @override
  String get prerecorderSortOldestFirst => 'Plus anciens d’abord';

  @override
  String get prerecorderDeleteOneConfirm =>
      'Supprimer ce géomémo ? Cette action est irréversible.';

  @override
  String get undoButton => 'Annuler';

  @override
  String get tripDeletedMessage => 'Trajet supprimé';

  @override
  String get prerecorderGeologDeleted => 'Géomémo supprimé';

  @override
  String get prerecorderDayToday => 'Aujourd’hui';

  @override
  String get prerecorderDayYesterday => 'Hier';

  @override
  String get prerecorderNoteAction => 'Note';

  @override
  String get prerecorderUnknownStation => 'Gare inconnue';

  @override
  String get prerecorderDeleteSelectionConfirm =>
      'Êtes-vous sûr(e) de vouloir supprimer la sélection ? Cette action est irréversible.';

  @override
  String get prerecorderDeleteAllConfirm =>
      'Êtes-vous sûr(e) de vouloir supprimer touts les repères enregistrés ? Cette action est irréversible.';

  @override
  String get prerecorderSelectStation => 'Sélectionner une gare';

  @override
  String get prerecorderNoStationReachable => 'Aucune gare à proximité';

  @override
  String prerecorderAway(String distance) {
    return 'à $distance m';
  }

  @override
  String prerecorderStationsFound(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gares trouvées',
      one: '1 gare trouvée',
      zero: 'Aucune gare trouvée',
    );
    return '$_temp0';
  }

  @override
  String get prerecorderErrorLessThanTwoSelected =>
      'Veuillez sélectionner deux géomémo pour créer un trajet';

  @override
  String get prerecorderErrorMoreThanTwoSelected =>
      'Veuillez sélectionner seulement deux géomémo pour créer un trajet';

  @override
  String get prerecorderErrorDepartureAfterArrival =>
      'Le départ ne peut pas être après l\'arrivée';

  @override
  String get prerecorderErrorTypeSameForDepartureArrival =>
      'Le départ et l\'arrivée doivent être du même type de véhicule, ou de type inconnu';

  @override
  String get prerecorderErrorFetchingStation =>
      'Erreur lors de la recherche de gares';

  @override
  String get prerecorderSelectRailType => 'Type de transport ferroviaire';

  @override
  String get prerecorderSelectVehicleType => 'Type de transport';

  @override
  String get inboxPageTitle => 'Messages';

  @override
  String get inboxModified => '(modifié)';

  @override
  String get inboxLoadFailed =>
      'Impossible de charger les messages. Vérifiez votre connexion et réessayez.';

  @override
  String get instanceChangeFailed =>
      'Impossible de passer à cette instance. Vérifiez l\'adresse et votre connexion.';

  @override
  String inboxModifiedIndication(String date) {
    return '(modifié le $date)';
  }

  @override
  String get trainglogStatusPageTitle => 'État de Trainlog';

  @override
  String get onboardingGetStarted => 'Commencer';

  @override
  String get onboardingPage1Title => 'Visualisez vos voyages';

  @override
  String get onboardingPage1Subtitle =>
      'Gardez la trace de vos trajets en toute simplicité. Retrouvez tous vos voyages en train, bus, ferry et avion sur une carte.';

  @override
  String get onboardingPage2Title => 'Explorez vos statistiques';

  @override
  String get onboardingPage2Subtitle =>
      'Consultez une analyse détaillée de vos déplacements : comment, quand et où vous avez voyagé.\n\nDécouvrez vos gares les plus fréquentées, vos transporteurs les plus utilisés et la part du réseau ferroviaire de votre pays que vous avez parcourue.';

  @override
  String get onboardingPage3Title => 'Partagez vos voyages';

  @override
  String get onboardingPage3Subtitle =>
      'Créez des liens partageables pour vos trajets et communiquez vos projets de voyage à qui vous voulez.';

  @override
  String get onboardingPage4Title => 'Classements';

  @override
  String get onboardingPage4Subtitle =>
      'Êtes-vous un grand voyageur ? Comparez vos voyages avec ceux des autres membres du monde entier.';

  @override
  String get onboardingLocationTitle =>
      'Activation des services de localisation';

  @override
  String get onboardingLocationSubtitle =>
      'Trainlog utilise la position de votre appareil pour centrer la carte sur votre position, ou pour enregistrer votre position lorsque vous utilisez la fonction Géomémo. Ce n\'est pas obligatoire.';

  @override
  String get onboardingLocationActivate => 'Activer la localisation';

  @override
  String get onboardingLocationSkip => 'Passer';

  @override
  String get tapAgainToExit => 'Appuyez à nouveau pour quitter';

  @override
  String get tripsEmptyList => 'Aucun trajet';

  @override
  String get tripCardDateUndefined => 'Indéfinie';

  @override
  String changelogTitle(String version) {
    return 'Note de version v$version';
  }

  @override
  String get changelogTypeFeature => 'Nouvelles fonctionnalités';

  @override
  String get changelogTypeMinor => 'Améliorations';

  @override
  String get changelogTypeOther => 'Autres changements';

  @override
  String get changelogTypeFix => 'Corrections de bugs';

  @override
  String get editCopyTripRefreshedWarning =>
      'Ce trajet a été modifié ailleurs. La dernière version du serveur a été chargée.';

  @override
  String get editCopyServerUnreachableWarning =>
      'Le serveur n\'a pas pu être contacté. La version de ce trajet enregistrée sur cet appareil est utilisée.';

  @override
  String get editCopyTripUnavailableError =>
      'Ce trajet n\'a pas pu être chargé : le serveur n\'a pas pu être contacté et aucune copie n\'est enregistrée sur cet appareil.';

  @override
  String get editTripTitle => 'Modifier le trajet';

  @override
  String get duplicateTripTitle => 'Dupliquer le trajet';

  @override
  String editTripRouteSummary(String departure, String arrival, String date) {
    return '$departure → $arrival • $date';
  }

  @override
  String get editTripSectionRoute => 'Itinéraire';

  @override
  String get editTripSectionOperator => 'Opérateur';

  @override
  String get editTripSectionWhen => 'Quand';

  @override
  String get editTripSectionDetails => 'Détails';

  @override
  String get editTripSectionTicket => 'Billet';

  @override
  String get editTripSectionPath => 'Tracé';

  @override
  String get editTripVehicleTypeLabel => 'Type de véhicule';

  @override
  String get editTripChangeButton => 'Modifier';

  @override
  String get editTripChangeVehicleTypeTitle => 'Changer le type de véhicule';

  @override
  String get editTripVehicleTypeCurrent => 'Actuel';

  @override
  String get editTripStationNameHelper =>
      'Seul le nom affiché de la gare sera modifié, pas sa position';

  @override
  String get editTripAddOperatorButton => 'Ajouter un opérateur';

  @override
  String get editTripModifyPathButton => 'Modifier le tracé';

  @override
  String get editTripImportGpxButton => 'Importer un GPX';

  @override
  String get editTripSaveButton => 'Enregistrer les modifications';

  @override
  String get duplicateTripSaveButton => 'Créer un nouveau trajet';

  @override
  String get editTripComingSoon =>
      'Cette fonctionnalité sera disponible dans une prochaine mise à jour.';

  @override
  String get editTripSavedMsg => 'Trajet enregistré.';

  @override
  String get duplicateTripSavedMsg => 'Trajet dupliqué.';

  @override
  String editTripSaveErrorMsg(String error) {
    return 'Le trajet n\'a pas pu être enregistré : $error';
  }

  @override
  String get editPathTitle => 'Modifier le tracé';

  @override
  String get editPathTabMap => 'Carte';

  @override
  String get editPathTabDetails => 'Détails';

  @override
  String get editPathSaveButton => 'Enregistrer';

  @override
  String get editPathExitDialogTitle =>
      'Abandonner les modifications du tracé ?';

  @override
  String get editPathExitDialogContent =>
      'Le tracé a été modifié mais pas enregistré. Voulez-vous quitter sans enregistrer ?';

  @override
  String get editPathExitDialogConfirm => 'Quitter sans enregistrer';

  @override
  String get editPathRouteNotReady =>
      'L\'itinéraire est encore en cours de calcul. Réessayez dans un instant.';

  @override
  String get editPathUnsupported =>
      'Le serveur ne permet pas encore de modifier le tracé depuis l\'application.';

  @override
  String get editPathModeTitle => 'Mode de tracé';

  @override
  String get editPathModeRouter => 'Routeur';

  @override
  String get editPathModeFreehand => 'Main levée';

  @override
  String get editPathRouteTitle => 'Itinéraire';

  @override
  String get editPathVia => 'Via';

  @override
  String get editTripPathEditedNote =>
      'Tracé modifié. Il sera enregistré avec le trajet.';

  @override
  String get mapSearchLocationButton => 'Rechercher un lieu';

  @override
  String get mapSearchLocationHint =>
      'Rechercher un lieu, une adresse, un hôtel...';

  @override
  String get mapSearchLocationTip =>
      'Si vous ne trouvez pas votre lieu, recherchez-le dans la langue locale ou en anglais.';

  @override
  String get mapSearchLocationNoResult => 'Aucun lieu trouvé';

  @override
  String mapSearchLocationNoResultFor(String query) {
    return 'Aucun résultat pour « $query ».';
  }

  @override
  String mapSearchLocationCategory(String category) {
    String _temp0 = intl.Intl.selectLogic(category, {
      'railStation': 'Gare',
      'metro': 'Métro',
      'tram': 'Arrêt de tram',
      'busStop': 'Arrêt de bus',
      'ferry': 'Terminal de ferry',
      'airport': 'Aéroport',
      'aerialway': 'Remontée mécanique',
      'hotel': 'Hébergement',
      'food': 'Restauration',
      'shop': 'Commerce',
      'publicBuilding': 'Bâtiment public',
      'health': 'Santé',
      'education': 'Enseignement',
      'tourism': 'Tourisme',
      'religion': 'Lieu de culte',
      'nature': 'Nature',
      'sport': 'Sport',
      'city': 'Ville',
      'district': 'Quartier',
      'region': 'Région',
      'street': 'Rue',
      'address': 'Adresse',
      'other': 'Lieu',
    });
    return '$_temp0';
  }

  @override
  String get sessionExpiredBanner =>
      'Session expirée : vos trajets ne sont pas synchronisés';

  @override
  String get sessionExpiredTitle => 'Session expirée';

  @override
  String get sessionExpiredMessage =>
      'Reconnectez-vous pour synchroniser vos trajets et utiliser les fonctions en ligne. Vos données sur cet appareil sont conservées.';

  @override
  String get sessionExpiredContinueOffline => 'Continuer hors ligne';

  @override
  String get sessionExpiredWrongPassword => 'Mot de passe incorrect';

  @override
  String get sessionExpiredNetworkError =>
      'Impossible de joindre le serveur. Vérifiez votre connexion et réessayez.';

  @override
  String get sessionExpiredWebPage =>
      'Reconnectez-vous pour afficher cette page';

  @override
  String get refreshFailedOffline =>
      'Actualisation impossible : pas de connexion. Affichage des trajets enregistrés sur ce téléphone.';

  @override
  String get refreshFailed =>
      'Impossible d\'actualiser les trajets. Réessayez plus tard.';

  @override
  String get geologNoteSectionStation => 'Gare';

  @override
  String get geologNoteAddButton => 'Ajouter une note';

  @override
  String get geologNoteEditButton => 'Modifier la note';

  @override
  String get geologNoteHasNoteTooltip => 'Ce géomémo a une note';

  @override
  String get geologNoteTitle => 'Note du géomémo';

  @override
  String geologNoteSummary(String station, String date) {
    return '$station • $date';
  }

  @override
  String get geologNoteSaveButton => 'Enregistrer la note';

  @override
  String get geologNoteDeleteButton => 'Supprimer la note';

  @override
  String get geologNoteDeleteConfirm =>
      'Supprimer la note de ce géomémo ? Le géomémo lui-même est conservé.';

  @override
  String get geologNoteStationHelper =>
      'Touchez pour choisir une autre gare autour de la position du géomémo. Le type de véhicule suit la gare.';

  @override
  String get geologNoteStationSearchTitle => 'Gares à proximité';

  @override
  String get geologNoteStationSearchHint => 'Rechercher une gare';

  @override
  String get geologNoteNoStationFound =>
      'Aucune gare trouvée autour de cette position';

  @override
  String get geologNoteDateLabel => 'Date';

  @override
  String get geologNoteTimeLabel => 'Heure';

  @override
  String geologNoteRecordedAt(String dateTime) {
    return 'Enregistré le $dateTime';
  }

  @override
  String get geologNoteResetDateTime => 'Heure enregistrée';

  @override
  String get geologNoteConflictPriceTitle => 'Quel prix du billet ?';

  @override
  String get geologNoteConflictEnergyTitle => 'Quelle énergie ?';

  @override
  String get geologNoteConflictVisibilityTitle => 'Quelle visibilité ?';

  @override
  String get geologNoteConflictMessage =>
      'Les géomémos de départ et d\'arrivée ont des valeurs différentes. Choisissez celle à utiliser pour le trajet.';

  @override
  String tripsCountPastLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'trajets passés',
      one: 'trajet passé',
      zero: 'trajet passé',
    );
    return '$_temp0';
  }

  @override
  String tripsCountFutureLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'trajets à venir',
      one: 'trajet à venir',
      zero: 'trajet à venir',
    );
    return '$_temp0';
  }

  @override
  String tripsCountLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'trajets',
      one: 'trajet',
      zero: 'trajet',
    );
    return '$_temp0';
  }

  @override
  String get tripsLoadFailed => 'Impossible de charger les trajets.';

  @override
  String get tripsLoadRetry => 'Réessayer';

  @override
  String get tripsCountFiltered => 'filtrés';

  @override
  String get discardChangesTitle => 'Abandonner les modifications ?';

  @override
  String get discardChangesMessage =>
      'Les modifications faites ne seront pas enregistrées.';

  @override
  String get discardChangesConfirm => 'Abandonner les modifications';

  @override
  String get discardChangesKeepEditing => 'Continuer la modification';

  @override
  String get editTripChangeVehicle => 'Changer';

  @override
  String get editTripSoonBadge => 'Bientôt';

  @override
  String get userListOffline =>
      'Cette modification nécessite une connexion. Rien n\'a été enregistré.';

  @override
  String get userListChangeFailed =>
      'La modification n\'a pas pu être enregistrée. Veuillez réessayer.';

  @override
  String get userListShowingSaved =>
      'Actualisation impossible. Affichage des données enregistrées sur ce téléphone.';

  @override
  String get userListLoadFailed => 'La liste n\'a pas pu être chargée.';

  @override
  String get userListOldServer =>
      'Ce serveur ne propose pas encore cette page dans l\'application : voici la page web.';

  @override
  String get tagsEmpty =>
      'Aucun tag pour l\'instant. Utilisez-les pour regrouper les trajets d\'un voyage, ou autour d\'un thème.';

  @override
  String get tagTypeVoyage => 'Voyage';

  @override
  String get tagTypeCollection => 'Collection';

  @override
  String get tagTypeVoyageHelp =>
      'Les trajets successifs d\'un même voyage, reliés dans l\'ordre sur la carte.';

  @override
  String get tagTypeCollectionHelp =>
      'Des trajets ayant un point commun, sans ordre particulier.';

  @override
  String get tagTypeLabel => 'Type';

  @override
  String get tagColourLabel => 'Couleur';

  @override
  String get tagColourCustom => 'Couleur personnalisée';

  @override
  String get tagColourHue => 'Teinte';

  @override
  String get tagColourLightness => 'Luminosité';

  @override
  String get tagEditTitle => 'Modifier le tag';

  @override
  String tagDeleteTitle(String name) {
    return 'Supprimer « $name » ?';
  }

  @override
  String tagDeleteMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trajets perdent ce tag. Les trajets sont conservés.',
      one: '1 trajet perd ce tag. Le trajet est conservé.',
      zero: 'Aucun trajet n\'a ce tag.',
    );
    return '$_temp0';
  }

  @override
  String get tagInvitationsTitle => 'Invitations';

  @override
  String tagInvitedBy(String owner) {
    return '$owner vous invite';
  }

  @override
  String get tagInviteAccept => 'Accepter';

  @override
  String get tagInviteDecline => 'Refuser';

  @override
  String tagSharedBy(String owner) {
    return 'Partagé par $owner';
  }

  @override
  String get tagMembersTitle => 'Membres';

  @override
  String get tagOwnerLabel => 'Propriétaire';

  @override
  String get tagInvitePending => 'En attente';

  @override
  String get tagInviteFriends => 'Inviter des amis';

  @override
  String get tagNoFriendsToInvite =>
      'Tous vos amis sont déjà dans ce tag ou invités.';

  @override
  String get tagLeave => 'Quitter le tag';

  @override
  String get tagLeaveMessage =>
      'Vos trajets sont retirés de ce tag. Ils restent dans vos trajets.';

  @override
  String get tagRemoveMember => 'Retirer';

  @override
  String tagRemoveMemberMessage(String name) {
    return 'Retirer $name de ce tag ? Ses trajets en sont retirés aussi.';
  }

  @override
  String get tagInviteSent => 'Invitation envoyée';

  @override
  String get tagInviteExists => 'Cet utilisateur a déjà été invité à ce tag.';

  @override
  String get tagInviteNotFriend => 'Vous ne pouvez inviter que vos amis.';

  @override
  String get tagInviteNotFound => 'Cette invitation n\'existe plus.';

  @override
  String tagOtherTrips(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Et $count trajets d\'autres membres',
      one: 'Et 1 trajet d\'autres membres',
    );
    return '$_temp0';
  }

  @override
  String get tagSearchHint => 'Rechercher ou créer un tag';

  @override
  String tagCreateNamed(String name) {
    return 'Créer « $name »';
  }

  @override
  String get tripAddTag => 'Ajouter un tag';

  @override
  String get ticketsEmpty =>
      'Aucun billet pour l\'instant. Ajoutez un abonnement, un carnet ou un billet pour répartir son prix entre vos trajets.';

  @override
  String get ticketsCurrentTitle => 'En cours';

  @override
  String get ticketsPastTitle => 'Passés';

  @override
  String get ticketKindLabel => 'Type';

  @override
  String get ticketKindSingle => 'Billet';

  @override
  String get ticketKindPass => 'Abonnement';

  @override
  String get ticketKindCard => 'Carnet';

  @override
  String get ticketStateValid => 'Valable';

  @override
  String get ticketStateUpcoming => 'À venir';

  @override
  String get ticketStateInactive => 'Inactif';

  @override
  String get ticketStateExpired => 'Expiré';

  @override
  String get ticketStateUsed => 'Épuisé';

  @override
  String ticketUntilDate(String date) {
    return 'Jusqu\'au $date';
  }

  @override
  String ticketFromDate(String date) {
    return 'À partir du $date';
  }

  @override
  String ticketUsesCount(int used, int uses) {
    return '$used sur $uses utilisés';
  }

  @override
  String get ticketRenew => 'Renouveler';

  @override
  String get ticketEditTitle => 'Modifier le billet';

  @override
  String get ticketRenewTitle => 'Renouveler le billet';

  @override
  String get ticketEditAll => 'Tout modifier';

  @override
  String get ticketEditAllHelp =>
      'Les champs laissés vides diffèrent selon les billets : chacun garde le sien, sauf si vous les remplissez.';

  @override
  String ticketDeleteTitle(String name) {
    return 'Supprimer « $name » ?';
  }

  @override
  String ticketDeleteMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trajets perdent ce billet. Les trajets sont conservés.',
      one: '1 trajet perd ce billet. Le trajet est conservé.',
      zero: 'Aucun trajet n\'utilise ce billet.',
    );
    return '$_temp0';
  }

  @override
  String get ticketSwitchOn => 'Marquer comme actif';

  @override
  String get ticketSwitchOff => 'Marquer comme inactif';

  @override
  String get ticketSpent => 'Dépensé';

  @override
  String get ticketPerTrip => 'Par trajet';

  @override
  String get ticketPerKm => 'Par km';

  @override
  String get ticketHistoryTitle => 'Billets';

  @override
  String get ticketNoTrips => 'Aucun trajet pour l\'instant.';

  @override
  String get ticketValidityTitle => 'Validité';

  @override
  String get ticketValidOn => 'Valable le';

  @override
  String get ticketValidFrom => 'Valable du';

  @override
  String get ticketValidUntil => 'Valable jusqu\'au';

  @override
  String get ticketUses => 'Nombre de validations';

  @override
  String get ticketUseMinutes => 'Minutes par validation';

  @override
  String get ticketUseMinutesHelp =>
      'Les trajets partis dans ce délai après une validation comptent comme une seule, comme une correspondance.';

  @override
  String get ticketAutoRenew => 'Renouvellement automatique';

  @override
  String get ticketAutoRenewHelp =>
      'Un nouvel abonnement le même jour à chaque période, au même prix, jusqu\'à ce que vous le désactiviez sur le dernier.';

  @override
  String get ticketAutoRenewTooShort =>
      'Seulement pour les abonnements d\'un mois ou plus.';

  @override
  String ticketNextPeriod(String period) {
    return 'Suivant : $period';
  }

  @override
  String get ticketLength1Day => '1 jour';

  @override
  String get ticketLength7Days => '7 jours';

  @override
  String get ticketLength1Month => '1 mois';

  @override
  String get ticketLength1Year => '1 an';

  @override
  String get ticketBrand => 'Marque';

  @override
  String get ticketBrandHelp =>
      'Une marque comme Interrail : ses billets sont regroupés, quel que soit leur nom.';

  @override
  String get ticketAlsoValidWith => 'Aussi valable avec';

  @override
  String get ticketNone => 'Aucun';

  @override
  String get ticketErrorName => 'Donnez-lui un nom.';

  @override
  String get ticketErrorPrice => 'Indiquez un prix (0 s\'il était gratuit).';

  @override
  String get ticketErrorPeriod =>
      'Indiquez ses dates, la fin n\'étant pas avant le début.';

  @override
  String get ticketErrorUses => 'Indiquez un nombre de validations.';

  @override
  String get ticketSearchHint => 'Rechercher un billet';

  @override
  String get ticketPickerThatDay => 'Valables ce jour-là';

  @override
  String get ticketPickerOthers => 'Autres';

  @override
  String get ticketPickerShowPast => 'Afficher les billets passés';

  @override
  String get ticketPickerSuggested => 'Suggéré';

  @override
  String get tripAddTicket => 'Ajouter un billet';

  @override
  String get tripTicketsTitle => 'Billets';

  @override
  String tripTicketShare(String amount) {
    return '$amount pour ce trajet';
  }

  @override
  String get filterSearchTags => 'Rechercher des tags...';

  @override
  String get filterAllTags => 'Tous vos tags';

  @override
  String get tagNoFriendsYet =>
      'Vous n\'avez pas encore d\'amis sur Trainlog. Ajoutez-en pour partager ce tag.';

  @override
  String get tagAddFriends => 'Ajouter des amis';

  @override
  String get friendsEmpty =>
      'Pas encore d\'amis. Cherchez quelqu\'un pour lui envoyer une demande d\'ami.';

  @override
  String get friendsIncomingTitle => 'Demandes d\'ami';

  @override
  String get friendsOutgoingTitle => 'Demandes envoyées';

  @override
  String friendRequestDate(String date) {
    return 'Envoyée le $date';
  }

  @override
  String friendsSince(String date) {
    return 'Amis depuis $date';
  }

  @override
  String get friendOnTrip => 'En voyage';

  @override
  String get friendSearchPlaceholder => 'Rechercher un nom d\'utilisateur';

  @override
  String get friendSearchHelp =>
      'Saisissez au moins 2 lettres. Seules les personnes qui ont choisi d\'apparaître dans la recherche d\'amis, et qui ne sont pas déjà vos amis, sont listées.';

  @override
  String get friendSearchFailed =>
      'La recherche nécessite une connexion. Veuillez réessayer.';

  @override
  String friendRequestSentTo(String name) {
    return 'Demande d\'ami envoyée à $name';
  }

  @override
  String get friendAlreadyFriends => 'Vous êtes déjà amis.';

  @override
  String get friendRequestPending => 'Une demande d\'ami est déjà en attente.';

  @override
  String get friendNotSearchable =>
      'Cette personne n\'accepte pas les demandes d\'ami.';

  @override
  String get friendNotFound => 'Ce compte n\'existe plus.';

  @override
  String get friendRequestGone =>
      'Cette demande ou cette amitié n\'existe plus.';

  @override
  String friendRemoveTitle(String name) {
    return 'Retirer $name ?';
  }

  @override
  String get friendRemoveMessage =>
      'Vous ne verrez plus, l\'un et l\'autre, les trajets réservés à vos amis.';

  @override
  String friendRequestConfirm(String name) {
    return 'Envoyer une demande d\'ami à $name ?';
  }

  @override
  String get friendRequestSend => 'Envoyer';
}
