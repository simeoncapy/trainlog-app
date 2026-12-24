import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import 'package:trainlog_app/app/app_root.dart';
import 'package:trainlog_app/core/providers/polyline_provider.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/core/providers/friends_provider.dart';
import 'package:trainlog_app/core/providers/tags_provider.dart';
import 'package:trainlog_app/core/providers/tickets_provider.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/core/providers/trips_provider.dart';
import 'package:trainlog_app/core/services/flag_cache.dart';

class AppProviders extends StatelessWidget {
  final SettingsProvider settings;
  final TrainlogProvider auth;

  /// This is the widget you want to show when the user is authenticated,
  /// e.g. (_) => const MyApp()
  final WidgetBuilder signedInBuilder;

  const AppProviders({
    super.key,
    required this.settings,
    required this.auth,
    required this.signedInBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<SettingsProvider>.value(value: settings),
        ChangeNotifierProvider<TrainlogProvider>.value(value: auth),

        // Flag SVGs are fetched once, sanitised and cached (memory + disk) so
        // the leaderboard lists never re-hit the network while scrolling.
        Provider<FlagCache>(
          create: (ctx) =>
              FlagCache(ctx.read<TrainlogProvider>().fetchFlagSvg),
        ),

        ChangeNotifierProxyProvider2<TrainlogProvider, SettingsProvider, TripsProvider>(
          create: (_) => TripsProvider(),
          update: (_, auth, settings, trips) {
            final instance = trips ?? TripsProvider();
            instance.updateDeps(
              service: auth.tripsApi,
              settings: settings,
              username: auth.username,
            );
            return instance;
          },
        ),

        // Not lazy: their local copy and first refresh are ready by the time
        // a trip's details or the tags and tickets pages need them.
        ChangeNotifierProxyProvider2<TrainlogProvider, TripsProvider, TagsProvider>(
          lazy: false,
          create: (_) => TagsProvider(),
          update: (_, auth, trips, tags) => (tags ?? TagsProvider())
            ..updateDeps(
              api: auth.tagsApi,
              username: auth.username,
              tripsRevision: trips.revision,
            ),
        ),

        ChangeNotifierProxyProvider2<TripsProvider, SettingsProvider, PolylineProvider>(
          create: (ctx) => PolylineProvider(tags: ctx.read<TagsProvider>()),
          update: (_, trips, settings, poly) {
            final instance = poly!;
            instance.updateDependencies(trips: trips, settings: settings);
            return instance;
          },
        ),

        // Not lazy: the menu shows how many requests wait for an answer.
        ChangeNotifierProxyProvider<TrainlogProvider, FriendsProvider>(
          lazy: false,
          create: (_) => FriendsProvider(),
          update: (_, auth, friends) => (friends ?? FriendsProvider())
            ..updateDeps(api: auth.friendsApi, username: auth.username),
        ),

        // Not lazy, as the tags.
        ChangeNotifierProxyProvider2<TrainlogProvider, TripsProvider, TicketsProvider>(
          lazy: false,
          create: (_) => TicketsProvider(),
          update: (_, auth, trips, tickets) => (tickets ?? TicketsProvider())
            ..updateDeps(
              api: auth.ticketsApi,
              username: auth.username,
              tripsRevision: trips.revision,
            ),
        ),
      ],
      child: AppRoot(signedInBuilder: signedInBuilder),
    );
  }
}
