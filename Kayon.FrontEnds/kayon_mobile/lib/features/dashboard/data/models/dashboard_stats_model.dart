import '../../domain/entities/dashboard_stats.dart';

class DashboardStatsModel extends DashboardStats {
  DashboardStatsModel({
    required super.totalProperties,
    required super.activeProperties,
    required super.totalContacts,
    required super.totalAgencies,
    required super.averagePrice,
    required super.occupancyRate,
    super.availableProperties,
    super.underOfferProperties,
    super.soldProperties,
    super.rentedProperties,
    super.archivedProperties,
    super.withdrawnProperties,
    required super.priceTrends,
    required super.opportunities,
    required super.alerts,
  });

  factory DashboardStatsModel.fromJson(Map<String, dynamic> json) {
    return DashboardStatsModel(
      totalProperties: json['totalProperties'] ?? 0,
      activeProperties: json['activeProperties'] ?? 0,
      totalContacts: json['totalContacts'] ?? 0,
      totalAgencies: json['totalAgencies'] ?? 0,
      averagePrice: (json['averagePrice'] ?? 0).toDouble(),
      occupancyRate: (json['occupancyRate'] ?? 0).toDouble(),
      availableProperties: json['availableProperties'] ?? 0,
      underOfferProperties: json['underOfferProperties'] ?? 0,
      soldProperties: json['soldProperties'] ?? 0,
      rentedProperties: json['rentedProperties'] ?? 0,
      archivedProperties: json['archivedProperties'] ?? 0,
      withdrawnProperties: json['withdrawnProperties'] ?? 0,
      priceTrends:
          (json['priceTrends'] as List?)
              ?.map((e) => TrendDataModel.fromJson(e))
              .toList() ??
          [],
      opportunities:
          (json['opportunities'] as List?)
              ?.map((e) => OpportunityMatchModel.fromJson(e))
              .toList() ??
          [],
      alerts:
          (json['alerts'] as List?)
              ?.map((e) => DashboardAlertModel.fromJson(e))
              .toList() ??
          [],
    );
  }
}

DateTime _parseDate(dynamic raw) {
  if (raw is String) {
    final parsed = DateTime.tryParse(raw);
    if (parsed != null) {
      return parsed;
    }
  }

  if (raw is int) {
    return DateTime.fromMillisecondsSinceEpoch(raw);
  }

  return DateTime.fromMillisecondsSinceEpoch(0);
}

class TrendDataModel extends TrendData {
  TrendDataModel({
    required super.date,
    required super.value,
    required super.label,
  });

  factory TrendDataModel.fromJson(Map<String, dynamic> json) {
    return TrendDataModel(
      date: _parseDate(json['date']),
      value: (json['value'] ?? 0).toDouble(),
      label: json['label'] ?? '',
    );
  }
}

class OpportunityMatchModel extends OpportunityMatch {
  OpportunityMatchModel({
    required super.id,
    required super.propertyId,
    required super.propertyTitle,
    required super.contactId,
    required super.contactName,
    required super.matchScore,
    required super.reason,
    required super.createdAt,
  });

  factory OpportunityMatchModel.fromJson(Map<String, dynamic> json) {
    return OpportunityMatchModel(
      id: json['id'] ?? '',
      propertyId: json['propertyId'] ?? '',
      propertyTitle: json['propertyTitle'] ?? '',
      contactId: json['contactId'] ?? '',
      contactName: json['contactName'] ?? '',
      matchScore: (json['matchScore'] ?? 0).toDouble(),
      reason: json['reason'] ?? '',
      createdAt: _parseDate(json['createdAt']),
    );
  }
}

class DashboardAlertModel extends DashboardAlert {
  DashboardAlertModel({
    required super.id,
    required super.title,
    required super.description,
    required super.type,
    required super.priority,
    required super.createdAt,
    super.actionUrl,
  });

  factory DashboardAlertModel.fromJson(Map<String, dynamic> json) {
    return DashboardAlertModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      type: _parseAlertType(json['type']),
      priority: _parseAlertPriority(json['priority']),
      createdAt: _parseDate(json['createdAt']),
      actionUrl: json['actionUrl'],
    );
  }

  static AlertType _parseAlertType(String? type) {
    switch (type) {
      case 'mandateExpiring':
        return AlertType.mandateExpiring;
      case 'visitScheduled':
        return AlertType.visitScheduled;
      case 'newLead':
        return AlertType.newLead;
      case 'priceChange':
        return AlertType.priceChange;
      case 'documentPending':
        return AlertType.documentPending;
      default:
        return AlertType.newLead;
    }
  }

  static AlertPriority _parseAlertPriority(String? priority) {
    switch (priority) {
      case 'low':
        return AlertPriority.low;
      case 'medium':
        return AlertPriority.medium;
      case 'high':
        return AlertPriority.high;
      case 'urgent':
        return AlertPriority.urgent;
      default:
        return AlertPriority.medium;
    }
  }
}
