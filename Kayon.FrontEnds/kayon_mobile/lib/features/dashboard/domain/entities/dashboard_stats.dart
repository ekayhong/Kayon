class DashboardStats {
  final int totalProperties;
  final int activeProperties;
  final int totalContacts;
  final int totalAgencies;
  final double averagePrice;
  final double occupancyRate;
  
  // Détail par statut
  final int availableProperties;
  final int underOfferProperties;
  final int soldProperties;
  final int rentedProperties;
  final int archivedProperties;
  final int withdrawnProperties;
  
  final List<TrendData> priceTrends;
  final List<OpportunityMatch> opportunities;
  final List<DashboardAlert> alerts;

  DashboardStats({
    required this.totalProperties,
    required this.activeProperties,
    required this.totalContacts,
    required this.totalAgencies,
    required this.averagePrice,
    required this.occupancyRate,
    this.availableProperties = 0,
    this.underOfferProperties = 0,
    this.soldProperties = 0,
    this.rentedProperties = 0,
    this.archivedProperties = 0,
    this.withdrawnProperties = 0,
    required this.priceTrends,
    required this.opportunities,
    required this.alerts,
  });
}

class TrendData {
  final DateTime date;
  final double value;
  final String label;

  TrendData({
    required this.date,
    required this.value,
    required this.label,
  });
}

class OpportunityMatch {
  final String id;
  final String propertyId;
  final String propertyTitle;
  final String contactId;
  final String contactName;
  final double matchScore;
  final String reason;
  final DateTime createdAt;

  OpportunityMatch({
    required this.id,
    required this.propertyId,
    required this.propertyTitle,
    required this.contactId,
    required this.contactName,
    required this.matchScore,
    required this.reason,
    required this.createdAt,
  });
}

class DashboardAlert {
  final String id;
  final String title;
  final String description;
  final AlertType type;
  final AlertPriority priority;
  final DateTime createdAt;
  final String? actionUrl;

  DashboardAlert({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.priority,
    required this.createdAt,
    this.actionUrl,
  });
}

enum AlertType {
  mandateExpiring,
  visitScheduled,
  newLead,
  priceChange,
  documentPending,
}

enum AlertPriority {
  low,
  medium,
  high,
  urgent,
}
