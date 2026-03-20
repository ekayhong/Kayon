import '../../domain/entities/property.dart';
import '../../domain/repositories/property_repository.dart';
import '../demo/demo_data.dart';

class PropertyRepositoryImpl implements PropertyRepository {
  @override
  Future<List<Property>> fetchFeaturedProperties() async {
    return DemoData.properties.take(3).map((item) => item.toEntity()).toList();
  }

  @override
  Future<List<Property>> fetchProperties() async {
    return DemoData.properties.map((item) => item.toEntity()).toList();
  }
}
