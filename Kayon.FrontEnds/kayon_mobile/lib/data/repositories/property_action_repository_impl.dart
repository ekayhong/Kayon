import 'package:flutter/foundation.dart';

import '../../domain/entities/property.dart';
import '../../domain/repositories/property_action_repository.dart';

class PropertyActionRepositoryImpl implements PropertyActionRepository {
  @override
  Future<void> shareProperty(Property property) async {
    debugPrint('Share property: ${property.id}');
  }

  @override
  Future<void> printProperty(Property property) async {
    debugPrint('Print property: ${property.id}');
  }
}
