import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';

/// How the views name and draw a [VehicleType]: the model in `lib/core`
/// knows neither the translations nor the icons.
extension VehicleTypeView on VehicleType {
  String label(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    switch (this) {
      case VehicleType.train:
        return l10n.typeTrain;
      case VehicleType.plane:
        return l10n.typePlane;
      case VehicleType.tram:
        return l10n.typeTram;
      case VehicleType.metro:
        return l10n.typeMetro;
      case VehicleType.rail:
        return l10n.typeRail;
      case VehicleType.funicular:
        return l10n.typeFunicular;
      case VehicleType.ski:
        return l10n.typeSki;
      case VehicleType.eScooter:
        return l10n.typeEScooter;
      case VehicleType.bus:
        return l10n.typeBus;
      case VehicleType.car:
        return l10n.typeCar;
      case VehicleType.ferry:
        return l10n.typeFerry;
      case VehicleType.aerialway:
        return l10n.typeAerialway;
      case VehicleType.walk:
        return l10n.typeWalk;
      case VehicleType.poi:
        return l10n.typePoi;
      case VehicleType.cycle:
        return l10n.typeCycle;
      case VehicleType.helicopter:
        return l10n.typeHelicopter;
      case VehicleType.unknown:
        return 'unknown';
    }
  }

  Icon icon() {
    switch (this) {
      case VehicleType.train:
        return Icon(Icons.train);
      case VehicleType.plane:
        return Icon(Icons.flight);
      case VehicleType.tram:
        return Icon(Icons.tram);
      case VehicleType.metro:
        return Icon(Icons.subway);
      case VehicleType.rail:
        return Icon(Symbols.directions_railway_2, fill: 1);
      case VehicleType.funicular:
        return Icon(Symbols.funicular, fill: 1);
      case VehicleType.bus:
        return Icon(Icons.directions_bus);
      case VehicleType.car:
        return Icon(Icons.directions_car);
      case VehicleType.ferry:
        return Icon(Icons.directions_ferry);
      case VehicleType.aerialway:
        return Icon(Symbols.gondola_lift, fill: 1);
      case VehicleType.walk:
        return Icon(Icons.directions_walk);
      case VehicleType.poi:
        return Icon(Icons.flag_circle);
      case VehicleType.cycle:
        return Icon(Icons.pedal_bike);
      case VehicleType.eScooter:
        return Icon(Icons.electric_scooter);
      case VehicleType.ski:
        return Icon(Icons.downhill_skiing);
      case VehicleType.helicopter:
        return Icon(Symbols.helicopter, fill: 1);
      case VehicleType.unknown:
        return Icon(Icons.question_mark);
    }
  }
}
