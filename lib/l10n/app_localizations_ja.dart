// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'トレインログ';

  @override
  String get language => '日本語';

  @override
  String get languageWithEmoji => '🇯🇵 日本語';

  @override
  String get appVersion => 'アプリバージョン';

  @override
  String get appVersionCopied => 'バージョン番号をコピーしました。';

  @override
  String get filterButton => 'フィルター';

  @override
  String get descendingOrder => '降順';

  @override
  String get ascendingOrder => '昇順';

  @override
  String get deleteAll => 'すべて削除';

  @override
  String get deleteAllShort => '全て';

  @override
  String get deleteSelection => '選択を削除';

  @override
  String get deleteSelectionShort => '選択';

  @override
  String get deleteButton => '削除';

  @override
  String get loginButton => 'ログイン';

  @override
  String get logoutButton => 'ログアウト';

  @override
  String get loggedOut => 'ログアウトしました';

  @override
  String get createAccountButton => 'アカウントを作成';

  @override
  String get createAccountTitle => 'アカウントを作成';

  @override
  String get emailLabel => 'メールアドレス';

  @override
  String get emailHint => 'you@example.com';

  @override
  String get emailHelper => 'メールアドレスはパスワードを忘れた際に使用します';

  @override
  String get emailRequiredLabel => 'メールアドレスは必須です';

  @override
  String get emailValidLabel => '有効なメールアドレスを入力してください';

  @override
  String get usernameLabel => 'ユーザー名';

  @override
  String get usernameRequiredLabel => 'ユーザー名は必須です';

  @override
  String get passwordLabel => 'パスワード';

  @override
  String get passwordShowLabel => 'パスワードを表示';

  @override
  String get passwordHideLabel => 'パスワードを非表示';

  @override
  String get passwordRequiredLabel => 'パスワードは必須です';

  @override
  String get createAccountButtonShort => '作成';

  @override
  String get createAccountPrivacyPolicy =>
      'サインアップすることで、プライバシーポリシーに同意したことになります。';

  @override
  String get createAccountPrivacyPolicyLink => 'プライバシーポリシー';

  @override
  String get loginWelcomeBack => 'おかえりなさい';

  @override
  String get loginSubtitle => '次の旅を記録しよう';

  @override
  String get loginNewHere => '初めてですか？';

  @override
  String get changeInstance => 'インスタンスを変更';

  @override
  String get instanceSelectorLabel => 'インスタンス';

  @override
  String get errorCreationAccount => 'アカウントの作成中にエラーが発生しました。';

  @override
  String get errorCreationAccountUnreachable =>
      'サーバーに接続できませんでした。接続を確認して、もう一度お試しください。';

  @override
  String get errorCreationAccountLogin =>
      'アカウントは作成されましたが、ログインできませんでした。ログインしてください。';

  @override
  String get createAccountVerifying => 'ロボットでないことを確認しています…';

  @override
  String get connectionError => 'ログインに失敗しました。資格情報を確認してください。';

  @override
  String get refreshCompleted => '更新が完了しました';

  @override
  String get nextButton => '次へ';

  @override
  String get previousButton => '戻る';

  @override
  String get validateButton => '保存';

  @override
  String get continueButton => '続く';

  @override
  String get nameField => '名前';

  @override
  String get auto => '自動';

  @override
  String get energy => 'エネルギー';

  @override
  String get energyElectric => '電動';

  @override
  String get energyElectricShort => '電動';

  @override
  String get energyThermic => 'ガソリン';

  @override
  String get energyThermicShort => 'ガソリン';

  @override
  String get energyHydrogen => '水素';

  @override
  String get energyHydrogenShort => 'H2';

  @override
  String get manual => '手動';

  @override
  String get seat => '座席';

  @override
  String get distance => '距離';

  @override
  String get duration => '時間';

  @override
  String get noData => 'データなし';

  @override
  String get operator => '運行会社';

  @override
  String get material => '車両形式';

  @override
  String get fillRequiredFields => '必須項目を入力してください';

  @override
  String get visibility => '公開範囲';

  @override
  String get visibilityPublic => '公開';

  @override
  String get visibilityPublicLong => '公開の旅行';

  @override
  String get visibilityFriends => 'フレンドのみ';

  @override
  String get visibilityFriendsLong => 'フレンドのみが見える旅行';

  @override
  String get visibilityPrivate => '非公開';

  @override
  String get visibilityPrivateLong => '非公開の旅行';

  @override
  String get visibilityRestricted => '制限付き';

  @override
  String get visibilityRestrictedLong => '制限付きの旅行';

  @override
  String get helpTitle => '使い方';

  @override
  String get pageNotImplementedYet =>
      'このページはまだアプリに実装されていません。そのため、Webサイト版が表示されます。ユーザーインターフェースが最適でない場合があります。';

  @override
  String get departureSingleCharacter => '発';

  @override
  String get arrivalSingleCharacter => '着';

  @override
  String get locationServicesDisabled => '位置情報サービスが無効になっています';

  @override
  String get locationPermissionDenied => '位置情報の許可が拒否されました';

  @override
  String get duplicateBtnLabel => '複製';

  @override
  String get newBadge => '新しい';

  @override
  String nbrPassengers(num count) {
    return '乗客$count名';
  }

  @override
  String get dialogueDefaultInfoTitle => 'お知らせ';

  @override
  String get dialogueChangeInstanceTitle => 'Trainlogのインスタンスを変更';

  @override
  String get dialogueChangeInstanceButton => '変更';

  @override
  String get dialogueChangeInstanceCustomLabel => 'カスタムインスタンス';

  @override
  String get daySingleCharacter => '日';

  @override
  String get setBtnLabel => '設定';

  @override
  String get appLoading => 'アプリを読み込んでいます。しばらくお待ちください';

  @override
  String get dataLoading => 'あなたのデータを読み込んでいます。しばらくお待ちください';

  @override
  String get settingsAppCategory => 'アプリ設定';

  @override
  String get settingsMapCategory => '地図設定';

  @override
  String get settingsAccountCategory => 'アカウント設定';

  @override
  String get settingsDangerZoneCategory => '危険地帯';

  @override
  String get settingsLanguage => '言語';

  @override
  String get settingsThemeMode => 'テーマモード';

  @override
  String get settingsDark => 'ダーク';

  @override
  String get settingsLight => 'ライト';

  @override
  String get settingsDateFormat => '年月日の順序';

  @override
  String get settingsHourFormat12 => '12時間形式';

  @override
  String get settingsExampleShort => '例:';

  @override
  String get settingsCurrency => 'デフォルト通貨';

  @override
  String get settingsSprRadius => 'ジオログの駅検索の最大半径';

  @override
  String get settingsLandingPage => '起動時のページ';

  @override
  String get settingsSystem => 'システム';

  @override
  String get settingsMapTheme => '地図のテーマ';

  @override
  String get settingsMapThemeFollowApp => '自動';

  @override
  String get settingsMapPathDisplayOrder => '地図上の経路の表示順';

  @override
  String get settingMapPathDisplayOrderByCreation => '作成日順';

  @override
  String get settingMapPathDisplayOrderByTrip => '旅行日順';

  @override
  String get settingMapPathDisplayOrderByTripAndPlane => '旅行日順（上空のフライトを優先）';

  @override
  String get settingsMapColorPalette => '旅行のカラーパレット';

  @override
  String get settingsMapColorPaletteTrainlogApp => 'Trainlog App';

  @override
  String get settingsMapColorPaletteTrainlogWeb => 'Trainlog Web';

  @override
  String get settingsMapColorPaletteColourBlind => '色覚異常者用パレット';

  @override
  String get settingsMapColorPaletteTrainlogRed => '赤';

  @override
  String get settingsMapColorPaletteTrainlogGreen => '緑';

  @override
  String get settingsMapColorPaletteTrainlogBlue => '青';

  @override
  String get settingsMapColorPaletteVibrantTones => '鮮やかな色合い';

  @override
  String settingsCache(Object size) {
    return '$size MiB';
  }

  @override
  String get settingsCacheClearButton => '消す';

  @override
  String get settingsCacheTitle => 'キャッシュされたデータ';

  @override
  String get settingsCacheClearConfirmTitle => 'キャッシュを消しますか?';

  @override
  String get settingsCacheClearConfirmMessage =>
      'キャッシュデータを削除してもよろしいですか？この操作は元に戻せません。次回のアプリの読み込みに時間がかかる可能性があります。';

  @override
  String get settingsCacheClearGeologsToggle => 'すべてのジオログも削除する';

  @override
  String get settingsCacheClearedMessage => 'キャッシュが正常に消されました。';

  @override
  String get settingsDisplayUserMarker => '現在の位置を表示する';

  @override
  String get settingsDisplayTripDirection => '移動の方向を表示する';

  @override
  String get settingsDeleteAccount => 'アカウントを削除する';

  @override
  String get settingsDeleteAccountButton => '削除';

  @override
  String get deleteAccountDialogTitle => 'アカウントを削除';

  @override
  String get deleteAccountDialogWarning =>
      'この操作は、旅行記録、プラン、タグ、チケット、編成、設定など、アカウント内のすべてのデータを完全に削除します。この操作は元に戻せません。';

  @override
  String get deleteAccountPasswordLabel => '確認のためパスワードを入力してください';

  @override
  String deleteAccountConfirmLabel(Object username) {
    return '確認のためユーザー名を入力してください: $username';
  }

  @override
  String get deleteAccountConfirmButton => 'アカウントを完全に削除する';

  @override
  String get deleteAccountConfirmMismatch =>
      '入力されたユーザー名が一致しません。アカウントは削除されませんでした。';

  @override
  String get deleteAccountWrongPassword => 'パスワードが正しくありません。アカウントは削除されませんでした。';

  @override
  String get deleteAccountFailed => 'アカウントを削除できませんでした。接続を確認して、もう一度お試しください。';

  @override
  String get deleteAccountSuccess => 'アカウントとそのすべてのデータは完全に削除されました。';

  @override
  String get featureAvailableNextUpdate => '次回のアップデートで利用可能になります';

  @override
  String get settingsHideWarningMessage => '警告メッセージを非表示にする';

  @override
  String get settingsAccountLeaderboard => '公開ランキングに表示する';

  @override
  String get settingsAccountFriendSearch => 'フレンド検索に表示する';

  @override
  String get settingsAccountAppearGlobal => 'グローバルライブマップに表示する';

  @override
  String get settingsAccountAppearGlobalSubtitle => '(公開の旅行のみ)';

  @override
  String get settingsAccountVisibility => '他の人への公開範囲';

  @override
  String get settingsAccountVisibilitPrivateHelper =>
      'あなたのアカウントは完全に非公開のままです。誰も詳細やコンテンツを見ることはできません。';

  @override
  String get settingsAccountVisibilitRestrictedHelper =>
      '個々の旅行は、旅行IDを使用して共有できますが、個人データは非表示になります。ただし、公開プロフィールにはアクセスできません。';

  @override
  String get settingsAccountVisibilitPublicHelper =>
      'あなたの公開プロフィールは、あなたのユーザー名を通じてアクセスできます。';

  @override
  String get settingsInstanceUrl => 'Trainlogのインスタンス';

  @override
  String get settingsInstanceMsg =>
      'ログインページで、アプリケーションで使用されるTrainlogのインスタンスのパスを変更できます。';

  @override
  String get settingsLicenses => 'ライセンス';

  @override
  String get menuHomeLabel => 'ホーム';

  @override
  String get mapResetOrientation => '北を上にする';

  @override
  String get mapRecenter => '現在地に戻る';

  @override
  String get mapFollowPosition => '現在地を追従';

  @override
  String get menuMapTitle => '地図';

  @override
  String get menuTripsTitle => '旅行';

  @override
  String get menuRankingTitle => 'ランキング';

  @override
  String get rankingYourPosition => 'あなたの順位';

  @override
  String rankingPositionValue(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count位',
    );
    return '$_temp0';
  }

  @override
  String get rankingTypeTotal => '合計';

  @override
  String get rankingTypeVehicles => '乗り物';

  @override
  String get rankingTypeWorld => '世界';

  @override
  String get rankingTypeRailwayCoverage => '鉄道カバー率';

  @override
  String get rankingTypeCountries => '国';

  @override
  String get rankingTypeCarbon => 'CO2e';

  @override
  String get rankingUnitTrips => '旅行回数';

  @override
  String get rankingUnitTotalCarbon => 'CO2e合計';

  @override
  String get rankingUnitCarbonPerKm => 'CO2e/km';

  @override
  String get rankingCarbonExplanation => 'g/kmが低いほど良い — 最も炭素効率の高い旅行者が上位になります。';

  @override
  String get rankingSortAlphabetical => 'アルファベット順に並べ替え';

  @override
  String get rankingSortMenu => '並べ替え';

  @override
  String get rankingSortByValue => '値で並べ替え';

  @override
  String get rankingOrderAscending => '昇順';

  @override
  String get rankingOrderDescending => '降順';

  @override
  String get rankingWorldCovered => '世界マスの網羅率';

  @override
  String get rankingCountriesVisited => '訪問した国';

  @override
  String rankingCountryCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'か国',
    );
    return '$_temp0';
  }

  @override
  String get rankingNotRanked => 'ランク外';

  @override
  String get rankingSearchHint => 'ユーザーを検索…';

  @override
  String get railCoverageCountriesTab => '国';

  @override
  String get railCoverageRegionsTab => '地域';

  @override
  String get railCoverageSelectRegion => '国を選択';

  @override
  String railCoverageRegionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 地域',
    );
    return '$_temp0';
  }

  @override
  String railCoverageAreaSubtitle(String area) {
    return '$area の鉄道カバー率';
  }

  @override
  String get railCoverageYou => 'あなた';

  @override
  String get menuStatisticsTitle => '統計';

  @override
  String get menuDashboardTitle => 'ダッシュボード';

  @override
  String get menuCoverageTitle => '走破率';

  @override
  String get menuTagsTitle => 'タグ';

  @override
  String get menuTicketsTitle => '乗車券';

  @override
  String get menuFriendsTitle => 'フレンド';

  @override
  String get menuSmartPrerecorderTitle => 'ジオログ';

  @override
  String get menuSettingsTitle => '設定';

  @override
  String get menuAboutTitle => 'アプリについて';

  @override
  String get menuYouTitle => 'あなた';

  @override
  String get menuExploreSectionTitle => '探索';

  @override
  String get menuMenuSectionTitle => 'メニュー';

  @override
  String get menuShareProfile => 'プロフィールを共有';

  @override
  String get menuInboxTitle => '受信トレイ';

  @override
  String menuTripCountLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '件の旅程',
    );
    return '$_temp0';
  }

  @override
  String menuTripCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件の旅程',
      one: '1件の旅程',
      zero: '旅程なし',
    );
    return '$_temp0';
  }

  @override
  String get mapFilterYearsAllBtn => '全て';

  @override
  String get mapFilterYearsNoneBtn => 'なし';

  @override
  String get mapFilterVehicleTypeAllBtn => '全て';

  @override
  String get mapFilterVehicleTypeNoneBtn => 'なし';

  @override
  String get filterSelectAll => 'すべて選択';

  @override
  String get filterDeselectAll => 'すべて選択解除';

  @override
  String get mapFilterTitle => '地図を絞り込む';

  @override
  String get mapFilterReset => 'リセット';

  @override
  String get mapFilterTimeRange => '期間';

  @override
  String get mapFilterSelectYears => '年を選択';

  @override
  String get mapFilterUnknownFuture => '不明な未来';

  @override
  String get mapFilterUnknownPast => '不明な過去';

  @override
  String filterTripCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件の旅行',
      zero: '旅行なし',
    );
    return '$_temp0';
  }

  @override
  String mapFilterShowTrips(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件の旅行を表示',
      zero: '旅行なし',
    );
    return '$_temp0';
  }

  @override
  String get tripPathLoading => '旅行のパスを読み込んでいます。お待ちください';

  @override
  String get mapLockedOnPosition => '地図が現在地を追従中';

  @override
  String get yearTitle => '年';

  @override
  String get yearAllList => '全て';

  @override
  String get yearPastList => '過去';

  @override
  String get yearFutureList => '未来';

  @override
  String get typeTitle => '乗り物のタイプ';

  @override
  String get typeTrain => '列車';

  @override
  String get typeTram => '路面電車';

  @override
  String get typeMetro => '地下鉄';

  @override
  String get typeBus => 'バス';

  @override
  String get typeCar => '車';

  @override
  String get typePlane => '飛行機';

  @override
  String get typeFerry => 'フェリー';

  @override
  String get typeAerialway => '索道';

  @override
  String get typeWalk => '散歩';

  @override
  String get typePoi => '地点';

  @override
  String get typeCycle => '自転車';

  @override
  String get typeHelicopter => 'ヘリコプター';

  @override
  String get typeEScooter => '電動スクーター';

  @override
  String get typeFunicular => 'ケーブルカー';

  @override
  String get typeSki => 'スキー';

  @override
  String get typeRail => '鉄道（その他）';

  @override
  String get tripsTableHeaderOriginDestination => '出発・到着駅';

  @override
  String get tripsTableHeaderOrigin => '出発駅';

  @override
  String get tripsTableHeaderDestination => '到着駅';

  @override
  String get tripsTableHeaderStartTime => '出発時刻';

  @override
  String get tripsTableHeaderEndTime => '到着時刻';

  @override
  String get tripsTableHeaderLineName => '路線';

  @override
  String get tripsTableHeaderTripLength => '距離';

  @override
  String get tripsTableHeaderVisibility => '可視性';

  @override
  String tripsDetailTitle(Object vehicle) {
    return '$vehicleでの旅行';
  }

  @override
  String tripsDetailPurchasedDate(Object date) {
    return '$dateに購入';
  }

  @override
  String get tripsDetailsSectionDetails => '詳細';

  @override
  String get tripsDetailsLabelVehicle => '車両';

  @override
  String get tripsDetailsLabelRegistration => '登録番号';

  @override
  String tripsDetailsSectionOperator(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '運行会社',
    );
    return '$_temp0';
  }

  @override
  String tripsDetailsSectionCountry(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '国',
    );
    return '$_temp0';
  }

  @override
  String get tripsDetailsSectionTicket => 'チケット';

  @override
  String get tripsDetailsSectionNotes => 'メモ';

  @override
  String get tripsDetailsMetricAvgSpeed => '平均速度';

  @override
  String get tripsDetailsNoDate => '日付なし';

  @override
  String get tripsDetailsEditButton => '編集';

  @override
  String get tripsDetailsDeleteDialogTitle => 'この旅行を削除しますか？';

  @override
  String get tripsDetailsDeleteDialogMessage => 'この旅行を削除してもよろしいですか？';

  @override
  String get tripsDetailsDeleteFailed => '旅行の削除に失敗しました';

  @override
  String get tripsDetailsDeleteSuccess => '旅行が正常に削除されました';

  @override
  String get tripsFilterAllYears => '全ての年';

  @override
  String get tripsSearchFilterTitle => '旅行を検索';

  @override
  String get tripsSearchFilterSearchHint => '駅・路線・タグ...';

  @override
  String get tripsSearchFilterWhen => '期間';

  @override
  String get tripsSearchFilterAllTime => '全期間';

  @override
  String get tripsSearchFilterThisYear => '今年';

  @override
  String get tripsSearchFilterPast30Days => '過去30日間';

  @override
  String get tripsSearchFilterFrom => '開始日';

  @override
  String get tripsSearchFilterTo => '終了日';

  @override
  String get tripsSearchFilterOn => '当日';

  @override
  String get tripsSearchFilterOnHelper => 'この日の旅行のみを表示します';

  @override
  String get tripsSearchFilterCustom => 'カスタム';

  @override
  String get tripsSearchFilterCustomMenu => 'カスタム…';

  @override
  String get tripsSearchFilterAny => 'すべて';

  @override
  String get tripsSearchFilterNoDate => 'なし';

  @override
  String get tripsSearchFilterCountries => '国';

  @override
  String get tripsSearchFilterOperators => '運行会社';

  @override
  String get tripsSearchFilterAdd => '追加';

  @override
  String get tripsSearchFilterAllCountriesFromTrips => '旅行したすべての国';

  @override
  String get tripsSearchFilterAllOperatorsFromTrips => '利用したすべての運行会社';

  @override
  String get tripsSearchFilterSearchCountries => '国を検索...';

  @override
  String get tripsSearchFilterSearchOperators => '運行会社を検索...';

  @override
  String get tripsSearchFilterDone => '完了';

  @override
  String get filterClearButton => 'フィルターを消す';

  @override
  String get tripsAddButton => '旅行を追加';

  @override
  String get tripsTableViewTooltip => '表形式で表示';

  @override
  String get tripsCardViewTooltip => 'カード形式で表示';

  @override
  String get graphTypeCountry => '国';

  @override
  String get graphTypeYears => '年';

  @override
  String get graphTypeItinerary => '道順';

  @override
  String typeStation(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'train': '駅',
      'plane': '空港',
      'bus': '停留所',
      'tram': '停留場',
      'metro': '駅',
      'ferry': '港',
      'helicopter': 'ヘリポート',
      'aerialway': '駅',
      'funicular': '駅',
      'rail': '駅',
      'other': '場所',
    });
    return '$_temp0';
  }

  @override
  String typeStations(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'train': '駅',
      'plane': '空港',
      'bus': '停留所',
      'tram': '停留場',
      'metro': '駅',
      'ferry': '港',
      'helicopter': 'ヘリポート',
      'aerialway': '駅',
      'funicular': '駅',
      'rail': '駅',
      'other': '場所',
    });
    return '$_temp0';
  }

  @override
  String typeStationAddress(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'train': '駅の住所',
      'plane': '空港の住所',
      'bus': '停留所の住所',
      'tram': '停留場の住所',
      'metro': '駅の住所',
      'ferry': '港の住所',
      'helicopter': 'ヘリポートの住所',
      'aerialway': '駅の住所',
      'funicular': '駅の住所',
      'rail': '駅の住所',
      'other': '場所の住所',
    });
    return '$_temp0';
  }

  @override
  String enterStation(String direction, String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'train': '出発駅を入力してください',
      'plane': '出発空港を入力してください',
      'bus': '出発停留所を入力してください',
      'tram': '出発停留場を入力してください',
      'metro': '出発駅を入力してください',
      'ferry': '出発港を入力してください',
      'helicopter': '出発ヘリポートを入力してください',
      'aerialway': '出発駅を入力してください',
      'funicular': '出発駅を入力してください',
      'rail': '出発駅を入力してください',
      'other': '出発場所を入力してください',
    });
    String _temp1 = intl.Intl.selectLogic(type, {
      'train': '到着駅を入力してください',
      'plane': '到着空港を入力してください',
      'bus': '到着停留所を入力してください',
      'tram': '到着停留場を入力してください',
      'metro': '到着駅を入力してください',
      'ferry': '到着港を入力してください',
      'helicopter': '到着ヘリポートを入力してください',
      'aerialway': '到着駅を入力してください',
      'funicular': '到着駅を入力してください',
      'rail': '到着駅を入力してください',
      'other': '到着場所を入力してください',
    });
    String _temp2 = intl.Intl.selectLogic(type, {
      'train': '駅を入力してください',
      'plane': '空港を入力してください',
      'bus': '停留所を入力してください',
      'tram': '停留場を入力してください',
      'metro': '駅を入力してください',
      'ferry': '港を入力してください',
      'helicopter': 'ヘリポートを入力してください',
      'aerialway': '駅を入力してください',
      'funicular': '駅を入力してください',
      'rail': '駅を入力してください',
      'other': '場所を入力してください',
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
      'train': '駅の手動名称',
      'plane': '空港の手動名称',
      'bus': '停留所の手動名称',
      'tram': '停留場の手動名称',
      'metro': '駅の手動名称',
      'ferry': '港の手動名称',
      'helicopter': 'ヘリポートの手動名称',
      'aerialway': '駅の手動名称',
      'funicular': '駅の手動名称',
      'rail': '駅の手動名称',
      'other': '場所の手動名称',
    });
    return '$_temp0';
  }

  @override
  String searchStationHint(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'train': '駅を検索...',
      'plane': '空港を検索...',
      'bus': '停留所を検索...',
      'tram': '停留場を検索...',
      'metro': '駅を検索...',
      'ferry': '港を検索...',
      'helicopter': 'ヘリポートを検索...',
      'aerialway': '駅を検索...',
      'funicular': '駅を検索...',
      'rail': '駅を検索...',
      'other': '場所を検索...',
    });
    return '$_temp0';
  }

  @override
  String get statisticsGraphUnitTrips => '旅行';

  @override
  String get statisticsGraphUnitDistance => '距離';

  @override
  String get statisticsGraphUnitCo2 => 'CO2';

  @override
  String get statisticsTripsUnitBase => '回';

  @override
  String statisticsTripsUnitFor(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '回',
    );
    return '$_temp0';
  }

  @override
  String get statisticsTripsUnitKilo => '千回';

  @override
  String get statisticsTripsUnitMega => '百万回';

  @override
  String get statisticsTripsUnitGiga => '十億回';

  @override
  String get statisticsOtherLabel => 'その他';

  @override
  String get statisticsAllVehicles => '全ての交通手段';

  @override
  String statisticsPartialLoadWarning(String types) {
    return '次の統計を読み込めませんでした：$types';
  }

  @override
  String get statisticsTotalLabel => '総計';

  @override
  String get statisticsUnitLabel => '単位：';

  @override
  String get statisticsUnitsTitle => '単位';

  @override
  String get statisticsTitle => '統計';

  @override
  String get statisticsFilterYear => '年';

  @override
  String get statisticsFilterMode => '交通手段';

  @override
  String get statisticsFilterUnit => '単位';

  @override
  String get statisticsViewBar => '棒グラフ';

  @override
  String get statisticsViewPie => '円グラフ';

  @override
  String get statisticsViewTable => 'テーブル';

  @override
  String get internationalWaters => '公海';

  @override
  String addTripStepProgress(int current, int total) {
    return 'ステップ $current / $total';
  }

  @override
  String get addTripVehicleTypeTitle => 'どのように移動しましたか？';

  @override
  String get addTripVehicleTypeSubtitle => 'この旅行の交通手段を選択してください';

  @override
  String get addTripRouteTitle => 'どこへ行きましたか？';

  @override
  String get addTripRouteSubtitle => '名前で検索するか、手動に切り替えて地図上で位置を指定してください';

  @override
  String get addTripSwapTooltip => '出発地と到着地を入れ替える';

  @override
  String get addTripModeByName => '名前で';

  @override
  String get addTripModeManual => '手動';

  @override
  String get addTripOperatorTitle => '運行会社はどこですか？';

  @override
  String get addTripSelectedOperators => '選択した運行会社';

  @override
  String get addTripSuggestedOperators => 'この経路のおすすめ';

  @override
  String get addTripSuggestedOperatorsHelper =>
      'この国と乗り物のタイプで、過去に利用した運行会社に基づいています。';

  @override
  String get addTripAddCustomOperator => 'カスタム運行会社として追加';

  @override
  String addTripOperatorTripCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件の旅行',
    );
    return '$_temp0';
  }

  @override
  String get addTripSkipButton => 'スキップ — わからない';

  @override
  String get addTripSkipShort => 'スキップ';

  @override
  String get addTripScheduled => '予定';

  @override
  String get addTripDelayMinutes => '遅延（分）';

  @override
  String get addTripPlaceOnMap => '地図上に配置';

  @override
  String get addTripPlaceDeparture => '出発地を配置';

  @override
  String get addTripPlaceArrival => '到着地を配置';

  @override
  String get addTripConfirmPoint => 'この地点を使用';

  @override
  String get addTripPlacedOnMap => '地図上に配置済み';

  @override
  String get addTripCurrency => '通貨';

  @override
  String get addTripExitConfirmationDialogueTitle => '終了しますか？';

  @override
  String get addTripExitConfirmationDialogueContent =>
      '旅行データが変更されました。データは失われます。旅行の作成を本当に終了しますか？';

  @override
  String get addTripTransportationMode => '交通手段';

  @override
  String get addTripDeparture => '出発地';

  @override
  String get addTripArrival => '到着地';

  @override
  String get addTripLatitudeShort => '緯度';

  @override
  String get addTripLongitudeShort => '経度';

  @override
  String get addTripMapUsageHelper =>
      '手動モードでは座標を直接入力することも、地図を拡大してマーカーを目的の位置まで移動することもできます。';

  @override
  String get addTripOperatorHint => '運行会社を検索';

  @override
  String get addTripDateTypePrecise => '精密';

  @override
  String get addTripDateTypeUnknown => '不明';

  @override
  String get addTripDateTypeDate => '日付';

  @override
  String get addTripRealTime => '遅延後の時刻';

  @override
  String get addTripOriginDayLabel => '予定日';

  @override
  String get addTripResetToScheduled => '予定時刻にリセット';

  @override
  String get addTripPast => '過去';

  @override
  String get addTripFuture => '未来';

  @override
  String get timezoneInformation => 'タイムゾーンは、出発地点と到着地点の座標に基づいて決定されます。';

  @override
  String get addTripDepartureAfterArrival => '出発時間は到着時間より後です!';

  @override
  String get addTripMissingDate => '日付を選んでください';

  @override
  String get addTripMissingTime => '時刻を選んでください';

  @override
  String get addTripMissingDateAndTime => '日付と時刻を選んでください';

  @override
  String get addTripNotes => 'メモ';

  @override
  String get addTripTicketTitle => '乗車券';

  @override
  String get addTripPurchaseDate => '購入日';

  @override
  String get continueTripButton => '保存して旅行を続ける';

  @override
  String get addTripPathUseNewRouter => '新しいルーターを使用する';

  @override
  String get addTripPathHelp =>
      '新しいルーターはベータ版で、電化を示しています。\n\nルーター（新旧）は、電車、路面電車、地下鉄で同じです。希望の経路にルートを設定するには、ピンの配置を微調整する必要があるかもしれません。';

  @override
  String get addTicketPageTitle => '新しい乗車券';

  @override
  String get addTagPageTitle => '新しいタグ';

  @override
  String get addTripPathRoutingErrorBannerMessage =>
      'ルーティングエラーが検出されました。旅行の経路を確認し、必要に応じてピンポイントを調整してください。';

  @override
  String get addTripRecordingMsg => '旅行が記録されています。お待ちください';

  @override
  String get addTripFinishMsg => '旅行が正常に追加されました';

  @override
  String addTripFinishErrorMsg(String errorCode) {
    return '旅行の追加中にエラーが発生しました。もう一度お試しください（エラー：$errorCode）。';
  }

  @override
  String get addTripFinishFeedbackWarning =>
      '旅行は追加されましたが、サーバーからのフィードバックが不完全です。旅行をリフレッシュして、詳細を確認してください。';

  @override
  String get addTripPathGeodesic => '測地線経路';

  @override
  String get addTripPathFr24 => 'FR24経路';

  @override
  String get addTripWhenTitle => 'いつの旅でしたか？';

  @override
  String get addTripOnTime => '定刻';

  @override
  String get addTripDelayed => '遅延';

  @override
  String get addTripRoughlyWhen => 'おおよその時期';

  @override
  String get addTripOptional => '任意';

  @override
  String get addTripDurationNotSet => '未設定';

  @override
  String get addTripDateOnlyHelper => '正確な時刻はなし — 日付だけを記録します。';

  @override
  String addTripDurationSummary(String duration) {
    return '所要時間：$duration';
  }

  @override
  String addTripDurationSummaryScheduled(String duration, String scheduled) {
    return '所要時間：$duration（予定 $scheduled）';
  }

  @override
  String get addTripDetailsTitle => '他に詳細はありますか？';

  @override
  String get addTripDetailsSubtitle => 'すべて任意 — わかる範囲で入力してください';

  @override
  String get addTripLineName => '路線名';

  @override
  String get addTripRegistrationNumber => '車両番号';

  @override
  String get addTripTicketExtrasTitle => 'チケットとその他';

  @override
  String get addTripPrice => '料金';

  @override
  String get addTripSelectScheduledTimeFirst => '先に予定時刻を選択してください';

  @override
  String get addTripTimezoneLabel => 'タイムゾーン：';

  @override
  String get addTripDelayHelper => '遅延・早着は分数または実際の時刻で設定できます。';

  @override
  String get addTripCheckRouteTitle => 'ルートを確認';

  @override
  String get addTripCheckRouteSubtitle => '経路が正しくない場合は地図上で調整してください';

  @override
  String get addTripSummaryTitle => '概要';

  @override
  String get addTripSummaryVehicle => '交通手段';

  @override
  String get addTripSummaryTheoreticalDuration => '予定所要時間';

  @override
  String get addTripSummaryEstimatedDuration => 'ルートによる推定所要時間';

  @override
  String get addTripTodayButton => '今日';

  @override
  String get aboutPageAboutSubPageTitle => 'Trainlog';

  @override
  String get aboutPageHowToSubPageTitle => '使い方';

  @override
  String get aboutPagePrivacySubPageTitle => 'プライバシー';

  @override
  String get supportTrainlogButton => 'トレインログをサポートする';

  @override
  String get joinDiscordButton => 'Discordでコミュニティに参加しましょう';

  @override
  String get websiteRepoButton => 'ウェブサイトのリポジトリ';

  @override
  String get applicationRepoButton => 'アプリケーションのリポジトリ';

  @override
  String get pageNotAvailableInUserLanguage =>
      'このページは現在、日本語ではご利用いただけないため、英語で表示されています。';

  @override
  String get tableOfContents => '目次';

  @override
  String get prerecorderExplanationTitle => 'ジオログとは';

  @override
  String get prerecorderExplanation =>
      'ジオログツールは、スマートな事前記録ツールです。記録ボタンをクリックすると、現在の座標と日時が自動的に保存されます。その後、2つのログを選択して、保存したデータを使って新しい旅程を作成できます。';

  @override
  String get prerecorderExplanationStation =>
      'このツールは駅名を自動的に検索し、見つかった場合は表示します（鉄道・バス・フェリーのみ対応）。最も近い駅（設定で半径を変更できます）が表示され、最適な駅を選択できます。';

  @override
  String get prerecorderExplanationDelete => '旅行が作成されると、2つのログは自動的に削除されます。';

  @override
  String get prerecorderExplanationPrivacy => 'データはデバイスにのみ保存されます。';

  @override
  String get prerecorderRecordButton => '記録';

  @override
  String get prerecorderCreateTripButton => '旅行を作成する';

  @override
  String get prerecorderNoData => 'データは記録されていません';

  @override
  String get prerecorderHintPickArrival => '到着のジオログをタップしてください';

  @override
  String prerecorderPairSummary(
    String departure,
    String arrival,
    String duration,
  ) {
    return '$departure → $arrival · $duration';
  }

  @override
  String get prerecorderEmptyTitle => 'ジオログはありません';

  @override
  String get prerecorderEmptyMessage =>
      '駅で「記録」をタップすると、場所と時刻が保存されます。2つのジオログで旅行になります。';

  @override
  String get prerecorderSortNewestFirst => '新しい順';

  @override
  String get prerecorderSortOldestFirst => '古い順';

  @override
  String get prerecorderDeleteOneConfirm => 'このジオログを削除しますか？この操作は元に戻せません。';

  @override
  String get undoButton => '元に戻す';

  @override
  String get tripDeletedMessage => '旅行を削除しました';

  @override
  String get prerecorderGeologDeleted => 'ジオログを削除しました';

  @override
  String get prerecorderDayToday => '今日';

  @override
  String get prerecorderDayYesterday => '昨日';

  @override
  String get prerecorderNoteAction => 'メモ';

  @override
  String get prerecorderUnknownStation => '不明な駅';

  @override
  String get prerecorderDeleteSelectionConfirm =>
      '選択内容を削除してもよろしいですか? この操作は元に戻せません。';

  @override
  String get prerecorderDeleteAllConfirm =>
      '記録されたログをすべて削除してもよろしいですか? この操作は元に戻せません。';

  @override
  String get prerecorderSelectStation => '駅を選択する';

  @override
  String get prerecorderNoStationReachable => '近くに駅がありません';

  @override
  String prerecorderAway(String distance) {
    return '$distanceメートル離れたところ';
  }

  @override
  String prerecorderStationsFound(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countの駅が見つかりました',
      one: '1つの駅が見つかりました',
      zero: '駅が見つかりません',
    );
    return '$_temp0';
  }

  @override
  String get prerecorderErrorLessThanTwoSelected =>
      '旅行を作成するには、2つのジオログを選択してください';

  @override
  String get prerecorderErrorMoreThanTwoSelected =>
      '旅行を作成するには、2つのジオログのみを選択してください';

  @override
  String get prerecorderErrorDepartureAfterArrival => '出発は到着の後にできません';

  @override
  String get prerecorderErrorTypeSameForDepartureArrival =>
      '出発と到着は同じ乗り物のタイプ、または不明なタイプである必要があります';

  @override
  String get prerecorderErrorFetchingStation => '駅の取得中にエラーが発生しました';

  @override
  String get prerecorderSelectRailType => '鉄道のタイプ';

  @override
  String get prerecorderSelectVehicleType => '交通機関のタイプ';

  @override
  String get inboxPageTitle => 'お知らせ';

  @override
  String get inboxModified => '(変更)';

  @override
  String get inboxLoadFailed => 'お知らせを読み込めませんでした。接続を確認して、もう一度お試しください。';

  @override
  String get instanceChangeFailed => 'このインスタンスに切り替えられませんでした。アドレスと接続を確認してください。';

  @override
  String inboxModifiedIndication(String date) {
    return '($dateに変更)';
  }

  @override
  String get trainglogStatusPageTitle => 'Trainlogの状態';

  @override
  String get onboardingGetStarted => 'はじめる';

  @override
  String get onboardingPage1Title => '旅を可視化';

  @override
  String get onboardingPage1Subtitle =>
      '旅の記録を簡単に。電車・バス・フェリー・飛行機のすべての移動を地図上で見やすく確認できます。';

  @override
  String get onboardingPage2Title => '統計を探索';

  @override
  String get onboardingPage2Subtitle =>
      'いつ、どこへ、どのように旅したかを統計で確認できます。\n\n最もよく訪れた駅や最も利用した運行会社、自国の鉄道網をどれだけ乗ったかなど、役立つ情報が一目でわかります。';

  @override
  String get onboardingPage3Title => '旅をシェア';

  @override
  String get onboardingPage3Subtitle => '旅のリンクを作成して、移動の計画を誰とでも共有できます。';

  @override
  String get onboardingPage4Title => 'リーダーボード';

  @override
  String get onboardingPage4Subtitle => 'よく旅をするあなたへ。世界中のメンバーと旅の記録を比べてみましょう。';

  @override
  String get onboardingLocationTitle => '位置情報サービスの有効化';

  @override
  String get onboardingLocationSubtitle =>
      'Trainlogは、地図を現在地に合わせたり、ジオログ機能使用時に位置情報を記録したりするためにデバイスの位置情報を利用します。これは必須ではありません。';

  @override
  String get onboardingLocationActivate => '位置情報を有効にする';

  @override
  String get onboardingLocationSkip => 'スキップ';

  @override
  String get tapAgainToExit => 'もう一度タップすると終了します';

  @override
  String get tripsEmptyList => 'まだ旅はありません';

  @override
  String get tripCardDateUndefined => '未定義';

  @override
  String changelogTitle(String version) {
    return '変更履歴 v$version';
  }

  @override
  String get changelogTypeFeature => '新機能';

  @override
  String get changelogTypeMinor => '改善';

  @override
  String get changelogTypeOther => 'その他の変更';

  @override
  String get changelogTypeFix => '不具合修正';

  @override
  String get editCopyTripRefreshedWarning =>
      'この旅は別の場所で変更されました。サーバーから最新版を読み込みました。';

  @override
  String get editCopyServerUnreachableWarning =>
      'サーバーに接続できませんでした。この端末に保存されているこの旅の版を使用します。';

  @override
  String get editCopyTripUnavailableError =>
      'この旅を読み込めませんでした。サーバーに接続できず、この端末にも保存された版がありません。';

  @override
  String get editTripTitle => '旅を編集';

  @override
  String get duplicateTripTitle => '旅を複製';

  @override
  String editTripRouteSummary(String departure, String arrival, String date) {
    return '$departure → $arrival • $date';
  }

  @override
  String get editTripSectionRoute => '経路';

  @override
  String get editTripSectionOperator => '運行会社';

  @override
  String get editTripSectionWhen => '日時';

  @override
  String get editTripSectionDetails => '詳細';

  @override
  String get editTripSectionTicket => 'チケット';

  @override
  String get editTripSectionPath => 'ルート';

  @override
  String get editTripVehicleTypeLabel => '乗り物の種類';

  @override
  String get editTripChangeButton => '変更';

  @override
  String get editTripChangeVehicleTypeTitle => '乗り物の種類を変更';

  @override
  String get editTripVehicleTypeCurrent => '現在';

  @override
  String get editTripStationNameHelper => '駅の表示名のみが変更され、位置は変わりません';

  @override
  String get editTripAddOperatorButton => '運行会社を追加';

  @override
  String get editTripModifyPathButton => 'ルートを編集';

  @override
  String get editTripImportGpxButton => 'GPXをインポート';

  @override
  String get editTripSaveButton => '変更を保存';

  @override
  String get duplicateTripSaveButton => '新しい旅を作成';

  @override
  String get editTripComingSoon => 'この機能は今後のアップデートで利用できるようになります。';

  @override
  String get editTripSavedMsg => '旅程を保存しました。';

  @override
  String get duplicateTripSavedMsg => '旅程を複製しました。';

  @override
  String editTripSaveErrorMsg(String error) {
    return '旅程を保存できませんでした：$error';
  }

  @override
  String get editPathTitle => 'ルートを編集';

  @override
  String get editPathTabMap => '地図';

  @override
  String get editPathTabDetails => '詳細';

  @override
  String get editPathSaveButton => '保存';

  @override
  String get editPathExitDialogTitle => 'ルートの変更を破棄しますか？';

  @override
  String get editPathExitDialogContent => 'ルートは変更されましたが保存されていません。保存せずに終了しますか？';

  @override
  String get editPathExitDialogConfirm => '保存せずに終了';

  @override
  String get editPathRouteNotReady => 'ルートを計算中です。しばらくしてからもう一度お試しください。';

  @override
  String get editPathUnsupported => 'サーバーはまだアプリからのルート編集に対応していません。';

  @override
  String get editPathModeTitle => '描画モード';

  @override
  String get editPathModeRouter => 'ルーター';

  @override
  String get editPathModeFreehand => '手描き';

  @override
  String get editPathRouteTitle => 'ルート';

  @override
  String get editPathVia => '経由';

  @override
  String get editTripPathEditedNote => 'ルートが変更されました。旅程と一緒に保存されます。';

  @override
  String get mapSearchLocationButton => '場所を検索';

  @override
  String get mapSearchLocationHint => '場所、住所、ホテルなどを検索...';

  @override
  String get mapSearchLocationTip => '場所が見つからない場合は、現地の言語または英語で検索してください。';

  @override
  String get mapSearchLocationNoResult => '場所が見つかりません';

  @override
  String mapSearchLocationNoResultFor(String query) {
    return '「$query」に一致する結果はありません。';
  }

  @override
  String mapSearchLocationCategory(String category) {
    String _temp0 = intl.Intl.selectLogic(category, {
      'railStation': '駅',
      'metro': '地下鉄',
      'tram': '路面電車停留所',
      'busStop': 'バス停',
      'ferry': 'フェリーターミナル',
      'airport': '空港',
      'aerialway': 'ロープウェイ',
      'hotel': '宿泊施設',
      'food': '飲食店',
      'shop': '店舗',
      'publicBuilding': '公共施設',
      'health': '医療',
      'education': '教育',
      'tourism': '観光',
      'religion': '宗教施設',
      'nature': '自然',
      'sport': 'スポーツ',
      'city': '都市',
      'district': '地区',
      'region': '地域',
      'street': '通り',
      'address': '住所',
      'other': '場所',
    });
    return '$_temp0';
  }

  @override
  String get sessionExpiredBanner => 'セッションの有効期限が切れました：旅程は同期されていません';

  @override
  String get sessionExpiredTitle => 'セッションの有効期限切れ';

  @override
  String get sessionExpiredMessage =>
      '旅程を同期し、オンライン機能を使うには、もう一度ログインしてください。この端末のデータは保持されます。';

  @override
  String get sessionExpiredContinueOffline => 'オフラインで続ける';

  @override
  String get sessionExpiredWrongPassword => 'パスワードが正しくありません';

  @override
  String get sessionExpiredNetworkError => 'サーバーに接続できません。接続を確認して、もう一度お試しください。';

  @override
  String get sessionExpiredWebPage => 'このページを表示するには、もう一度ログインしてください';

  @override
  String get refreshFailedOffline => '更新できません：接続がありません。この端末に保存された旅程を表示しています。';

  @override
  String get refreshFailed => '旅程を更新できませんでした。しばらくしてから、もう一度お試しください。';

  @override
  String get geologNoteSectionStation => '駅';

  @override
  String get geologNoteAddButton => 'メモを追加';

  @override
  String get geologNoteEditButton => 'メモを編集';

  @override
  String get geologNoteHasNoteTooltip => 'このジオログにはメモがあります';

  @override
  String get geologNoteTitle => 'ジオログのメモ';

  @override
  String geologNoteSummary(String station, String date) {
    return '$station • $date';
  }

  @override
  String get geologNoteSaveButton => 'メモを保存';

  @override
  String get geologNoteDeleteButton => 'メモを削除';

  @override
  String get geologNoteDeleteConfirm => 'このジオログのメモを削除しますか？ジオログ自体は残ります。';

  @override
  String get geologNoteStationHelper =>
      'タップしてジオログの位置周辺の別の駅を選択します。乗り物の種類は駅に合わせて変わります。';

  @override
  String get geologNoteStationSearchTitle => '周辺の駅';

  @override
  String get geologNoteStationSearchHint => '駅を検索';

  @override
  String get geologNoteNoStationFound => 'この位置の周辺に駅が見つかりません';

  @override
  String get geologNoteDateLabel => '日付';

  @override
  String get geologNoteTimeLabel => '時刻';

  @override
  String geologNoteRecordedAt(String dateTime) {
    return '記録日時：$dateTime';
  }

  @override
  String get geologNoteResetDateTime => '記録時刻に戻す';

  @override
  String get geologNoteConflictPriceTitle => 'どの運賃を使いますか？';

  @override
  String get geologNoteConflictEnergyTitle => 'どの動力を使いますか？';

  @override
  String get geologNoteConflictVisibilityTitle => 'どの公開範囲を使いますか？';

  @override
  String get geologNoteConflictMessage => '出発と到着のジオログの値が異なります。旅程に使う値を選択してください。';

  @override
  String tripsCountPastLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '件の過去の旅程',
    );
    return '$_temp0';
  }

  @override
  String tripsCountFutureLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '件の今後の旅程',
    );
    return '$_temp0';
  }

  @override
  String tripsCountLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '件の旅程',
    );
    return '$_temp0';
  }

  @override
  String get tripsLoadFailed => '旅程を読み込めませんでした。';

  @override
  String get tripsLoadRetry => '再試行';

  @override
  String get tripsCountFiltered => '絞り込み中';

  @override
  String get discardChangesTitle => '変更を破棄しますか？';

  @override
  String get discardChangesMessage => '行った変更は保存されません。';

  @override
  String get discardChangesConfirm => '変更を破棄';

  @override
  String get discardChangesKeepEditing => '編集を続ける';

  @override
  String get editTripChangeVehicle => '変更';

  @override
  String get editTripSoonBadge => '近日公開';

  @override
  String get userListOffline => 'この変更には接続が必要です。保存されていません。';

  @override
  String get userListChangeFailed => '変更を保存できませんでした。もう一度お試しください。';

  @override
  String get userListShowingSaved => '更新できませんでした。この端末に保存された内容を表示しています。';

  @override
  String get userListLoadFailed => '一覧を読み込めませんでした。';

  @override
  String get userListOldServer => 'このサーバーはまだアプリ版に対応していないため、ウェブページを表示しています。';

  @override
  String get tagsEmpty => 'タグはまだありません。旅やテーマごとにトリップをまとめられます。';

  @override
  String get tagTypeVoyage => '旅程';

  @override
  String get tagTypeCollection => 'コレクション';

  @override
  String get tagTypeVoyageHelp => 'ひとつの旅の連続したトリップです。地図上で順番につながります。';

  @override
  String get tagTypeCollectionHelp => '共通点のあるトリップを、順番に関係なくまとめます。';

  @override
  String get tagTypeLabel => '種類';

  @override
  String get tagColourLabel => '色';

  @override
  String get tagColourCustom => 'カスタムカラー';

  @override
  String get tagColourHue => '色相';

  @override
  String get tagColourLightness => '明るさ';

  @override
  String get tagEditTitle => 'タグを編集';

  @override
  String tagDeleteTitle(String name) {
    return '「$name」を削除しますか？';
  }

  @override
  String tagDeleteMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のトリップからこのタグが外れます。トリップは削除されません。',
      zero: 'このタグの付いたトリップはありません。',
    );
    return '$_temp0';
  }

  @override
  String get tagInvitationsTitle => '招待';

  @override
  String tagInvitedBy(String owner) {
    return '$ownerさんからの招待';
  }

  @override
  String get tagInviteAccept => '承認';

  @override
  String get tagInviteDecline => '拒否';

  @override
  String tagSharedBy(String owner) {
    return '$ownerさんが共有';
  }

  @override
  String get tagMembersTitle => 'メンバー';

  @override
  String get tagOwnerLabel => 'オーナー';

  @override
  String get tagInvitePending => '保留中';

  @override
  String get tagInviteFriends => '友達を招待';

  @override
  String get tagNoFriendsToInvite => '友達は全員、このタグのメンバーか招待済みです。';

  @override
  String get tagLeave => 'タグから退出';

  @override
  String get tagLeaveMessage => 'あなたのトリップがこのタグから外れます。トリップは削除されません。';

  @override
  String get tagRemoveMember => '削除';

  @override
  String tagRemoveMemberMessage(String name) {
    return '$nameさんをこのタグから外しますか？そのトリップも外れます。';
  }

  @override
  String get tagInviteSent => '招待を送信しました';

  @override
  String get tagInviteExists => 'このユーザーはすでに招待されています。';

  @override
  String get tagInviteNotFriend => '招待できるのは友達のみです。';

  @override
  String get tagInviteNotFound => 'この招待はもう存在しません。';

  @override
  String tagOtherTrips(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '他のメンバーのトリップ$count件',
    );
    return '$_temp0';
  }

  @override
  String get tagSearchHint => 'タグを検索または作成';

  @override
  String tagCreateNamed(String name) {
    return '「$name」を作成';
  }

  @override
  String get tripAddTag => 'タグを追加';

  @override
  String get ticketsEmpty => '切符はまだありません。定期券・回数券・普通券を追加すると、価格がトリップごとに割り当てられます。';

  @override
  String get ticketsCurrentTitle => '有効';

  @override
  String get ticketsPastTitle => '過去';

  @override
  String get ticketKindLabel => '種類';

  @override
  String get ticketKindSingle => '普通券';

  @override
  String get ticketKindPass => '定期券';

  @override
  String get ticketKindCard => '回数券';

  @override
  String get ticketStateValid => '有効';

  @override
  String get ticketStateUpcoming => '開始前';

  @override
  String get ticketStateInactive => '無効';

  @override
  String get ticketStateExpired => '期限切れ';

  @override
  String get ticketStateUsed => '使用済み';

  @override
  String ticketUntilDate(String date) {
    return '$dateまで';
  }

  @override
  String ticketFromDate(String date) {
    return '$dateから';
  }

  @override
  String ticketUsesCount(int used, int uses) {
    return '$uses回中$used回使用';
  }

  @override
  String get ticketRenew => '更新';

  @override
  String get ticketEditTitle => '切符を編集';

  @override
  String get ticketRenewTitle => '切符を更新';

  @override
  String get ticketEditAll => 'すべて編集';

  @override
  String get ticketEditAllHelp => '空欄の項目は切符ごとに異なります。入力しない限り、それぞれの値が残ります。';

  @override
  String ticketDeleteTitle(String name) {
    return '「$name」を削除しますか？';
  }

  @override
  String ticketDeleteMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のトリップからこの切符が外れます。トリップは削除されません。',
      zero: 'この切符を使ったトリップはありません。',
    );
    return '$_temp0';
  }

  @override
  String get ticketSwitchOn => '有効にする';

  @override
  String get ticketSwitchOff => '無効にする';

  @override
  String get ticketSpent => '支出';

  @override
  String get ticketPerTrip => '1回あたり';

  @override
  String get ticketPerKm => '1kmあたり';

  @override
  String get ticketHistoryTitle => '切符';

  @override
  String get ticketNoTrips => 'トリップはまだありません。';

  @override
  String get ticketValidityTitle => '有効期間';

  @override
  String get ticketValidOn => '有効日';

  @override
  String get ticketValidFrom => '有効開始日';

  @override
  String get ticketValidUntil => '有効期限';

  @override
  String get ticketUses => '利用回数';

  @override
  String get ticketUseMinutes => '1回の有効時間（分）';

  @override
  String get ticketUseMinutesHelp => 'この時間内に出発した乗車は、乗り継ぎとして1回に数えます。';

  @override
  String get ticketAutoRenew => '自動更新';

  @override
  String get ticketAutoRenewHelp => '毎期間、同じ日に同じ価格で更新されます。最新の切符でオフにすると停止します。';

  @override
  String get ticketAutoRenewTooShort => '1か月以上の定期券のみ。';

  @override
  String ticketNextPeriod(String period) {
    return '次回：$period';
  }

  @override
  String get ticketLength1Day => '1日';

  @override
  String get ticketLength7Days => '7日';

  @override
  String get ticketLength1Month => '1か月';

  @override
  String get ticketLength1Year => '1年';

  @override
  String get ticketBrand => 'ブランド';

  @override
  String get ticketBrandHelp => 'Interrailなどのブランド。名前が違っても切符がまとめて表示されます。';

  @override
  String get ticketAlsoValidWith => '他の利用可能な事業者';

  @override
  String get ticketNone => 'なし';

  @override
  String get ticketErrorName => '名前を入力してください。';

  @override
  String get ticketErrorPrice => '価格を入力してください（無料の場合は0）。';

  @override
  String get ticketErrorPeriod => '日付を入力してください。終了日は開始日以降にしてください。';

  @override
  String get ticketErrorUses => '利用回数を入力してください。';

  @override
  String get ticketSearchHint => '切符を検索';

  @override
  String get ticketPickerThatDay => 'その日に有効';

  @override
  String get ticketPickerOthers => 'その他';

  @override
  String get ticketPickerShowPast => '過去の切符を表示';

  @override
  String get ticketPickerSuggested => 'おすすめ';

  @override
  String get tripAddTicket => '切符を追加';

  @override
  String get tripTicketsTitle => '切符';

  @override
  String tripTicketShare(String amount) {
    return 'このトリップ分：$amount';
  }

  @override
  String get filterSearchTags => 'タグを検索...';

  @override
  String get filterAllTags => 'すべてのタグ';

  @override
  String get tagNoFriendsYet => 'Trainlogの友達がまだいません。友達を追加すると、このタグを共有できます。';

  @override
  String get tagAddFriends => '友達を追加';

  @override
  String get friendsEmpty => 'まだ友達がいません。検索して友達リクエストを送りましょう。';

  @override
  String get friendsIncomingTitle => '友達リクエスト';

  @override
  String get friendsOutgoingTitle => '送信済みのリクエスト';

  @override
  String friendRequestDate(String date) {
    return '$dateに送信';
  }

  @override
  String friendsSince(String date) {
    return '$dateから友達';
  }

  @override
  String get friendOnTrip => '旅行中';

  @override
  String get friendSearchPlaceholder => 'ユーザー名で検索';

  @override
  String get friendSearchHelp =>
      '2文字以上入力してください。友達検索への表示を許可していて、まだ友達でない人だけが表示されます。';

  @override
  String get friendSearchFailed => '検索には接続が必要です。もう一度お試しください。';

  @override
  String friendRequestSentTo(String name) {
    return '$nameさんに友達リクエストを送信しました';
  }

  @override
  String get friendAlreadyFriends => 'すでに友達です。';

  @override
  String get friendRequestPending => '友達リクエストはすでに保留中です。';

  @override
  String get friendNotSearchable => 'このユーザーは友達リクエストを受け付けていません。';

  @override
  String get friendNotFound => 'このアカウントは存在しません。';

  @override
  String get friendRequestGone => 'このリクエストまたは友達関係はもう存在しません。';

  @override
  String friendRemoveTitle(String name) {
    return '$nameさんを友達から外しますか？';
  }

  @override
  String get friendRemoveMessage => 'お互いに、友達にだけ公開しているトリップが見られなくなります。';

  @override
  String friendRequestConfirm(String name) {
    return '$nameさんに友達リクエストを送信しますか？';
  }

  @override
  String get friendRequestSend => '送信';
}
