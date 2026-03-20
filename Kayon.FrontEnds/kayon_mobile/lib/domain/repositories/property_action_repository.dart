import '../entities/property.dart';

abstract class PropertyActionRepository {
  Future<void> shareProperty(Property property);
  Future<void> printProperty(Property property);
}
