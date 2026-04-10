/// Modèle représentant le nombre de propriétés par ville
class PropertyLocation {
  final String city;
  final int count;

  PropertyLocation({required this.city, required this.count});

  @override
  String toString() => 'PropertyLocation(city: $city, count: $count)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PropertyLocation &&
          runtimeType == other.runtimeType &&
          city == other.city &&
          count == other.count;

  @override
  int get hashCode => city.hashCode ^ count.hashCode;
}
