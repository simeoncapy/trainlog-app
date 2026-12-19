import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/data/models/trip_form_model.dart';
import 'package:trainlog_app/features/trips_edit_copy/cupertino/edit_trip_path_cupertino_view.dart';
import 'package:trainlog_app/features/trips_edit_copy/edit_trip_path_controller.dart';
import 'package:trainlog_app/features/trips_edit_copy/material/edit_trip_path_material_view.dart';
import 'package:trainlog_app/ui/design.dart';

/// Path editor of the edit/duplicate form, opened from its path block.
///
/// The routing web page is opened on the trip's current route (its endpoints
/// and the via points it was saved with) and the user redraws it there. The
/// "Details" tab holds what the website shows in the map's side menu: the
/// drawing mode, the router choice and the route's summary.
///
/// Nothing is sent from here. Save reads the route back from the page
/// (`getRouteForApp()`, never `saveTrip()`, which would create a new trip),
/// keeps it in the [TripFormModel] the caller provides above this page, and
/// pops; the route is saved with the rest of the edit. Save only shows once
/// the route differs from the one the page opened with, and leaving with such
/// a change asks first.
///
/// This entry provides the [EditTripPathController] both views read, and
/// picks the view.
class EditTripPathPage extends StatelessWidget {
  const EditTripPathPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) =>
          EditTripPathController(form: context.read<TripFormModel>()),
      child: PlatformView(
        material: (_) => const EditTripPathMaterialView(),
        cupertino: (_) => const EditTripPathCupertinoView(),
      ),
    );
  }
}
