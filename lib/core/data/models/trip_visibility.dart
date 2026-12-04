/// Who can see a trip. Its labels and icons are a view extension
/// (`TripVisibilityView`, lib/ui/models).
enum TripVisibility {
  public,
  friends,
  private;

  static TripVisibility fromString(String? s) {
    final v = s?.toLowerCase();
    return TripVisibility.values.firstWhere(
      (e) => e.name == v,
      orElse: () => TripVisibility.private,
    );
  }
}
