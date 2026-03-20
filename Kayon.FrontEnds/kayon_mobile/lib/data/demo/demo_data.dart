import '../models/activity_model.dart';
import '../models/client_model.dart';
import '../models/dashboard_stat_model.dart';
import '../models/notification_model.dart';
import '../models/property_model.dart';
import '../models/transaction_model.dart';

class DemoData {
  static const stats = [
    DashboardStatModel(label: 'Active Listings', value: '128', delta: '+12%'),
    DashboardStatModel(label: 'Monthly Volume', value: '2.4M', delta: '+8%'),
    DashboardStatModel(label: 'New Clients', value: '36', delta: '+5%'),
    DashboardStatModel(label: 'Closing Rate', value: '71%', delta: '+3%'),
  ];

  static const activities = [
    ActivityModel(
      id: 'a1',
      title: 'Offer accepted on Marina Tower 18B',
      time: '2h ago',
      category: 'Offer',
    ),
    ActivityModel(
      id: 'a2',
      title: 'New rental inquiry for Palm Loft',
      time: '4h ago',
      category: 'Inquiry',
    ),
    ActivityModel(
      id: 'a3',
      title: 'Inspection scheduled for Westbay Villa',
      time: '1d ago',
      category: 'Inspection',
    ),
  ];

  static const notifications = [
    NotificationModel(
      id: 'n1',
      title: 'New inquiry: Palm Loft Residence',
      time: '2m ago',
    ),
    NotificationModel(
      id: 'n2',
      title: 'Offer accepted on Marina Tower 18B',
      time: '1h ago',
    ),
    NotificationModel(
      id: 'n3',
      title: 'Inspection scheduled: Westbay Villa',
      time: 'Today',
    ),
  ];

  static const properties = [
    PropertyModel(
      id: 'p1',
      title: 'Marina Tower 18B',
      location: 'Dubai Marina',
      price: 'AED 3.2M',
      status: 'For Sale',
      area: '210 sqm',
      beds: 3,
      baths: 2,
      type: 'Apartment',
      tags: ['Sea View', 'High Floor'],
    ),
    PropertyModel(
      id: 'p2',
      title: 'Palm Loft Residence',
      location: 'Palm Jumeirah',
      price: 'AED 28K/mo',
      status: 'For Rent',
      area: '160 sqm',
      beds: 2,
      baths: 2,
      type: 'Loft',
      tags: ['Private Beach', 'Furnished'],
    ),
    PropertyModel(
      id: 'p3',
      title: 'Westbay Villa',
      location: 'Jumeirah',
      price: 'AED 12.8M',
      status: 'For Sale',
      area: '520 sqm',
      beds: 5,
      baths: 4,
      type: 'Villa',
      tags: ['Garden', 'Smart Home'],
    ),
    PropertyModel(
      id: 'p4',
      title: 'Downtown Sky',
      location: 'Downtown',
      price: 'AED 2.1M',
      status: 'For Sale',
      area: '140 sqm',
      beds: 2,
      baths: 2,
      type: 'Apartment',
      tags: ['City View', 'Gym'],
    ),
    PropertyModel(
      id: 'p5',
      title: 'Creekside Duplex',
      location: 'Dubai Creek',
      price: 'AED 18K/mo',
      status: 'For Rent',
      area: '190 sqm',
      beds: 3,
      baths: 3,
      type: 'Duplex',
      tags: ['Terrace', 'Parking'],
    ),
    PropertyModel(
      id: 'p6',
      title: 'Business Bay Studio',
      location: 'Business Bay',
      price: 'AED 950K',
      status: 'For Sale',
      area: '78 sqm',
      beds: 1,
      baths: 1,
      type: 'Studio',
      tags: ['Near Metro', 'Investment'],
    ),
  ];

  static const transactions = [
    TransactionModel(
      id: 't1',
      propertyTitle: 'Marina Tower 18B',
      clientName: 'Lina Saad',
      type: 'Sale',
      stage: 'Contract',
      amount: 'AED 3.2M',
      updatedAt: 'Today',
    ),
    TransactionModel(
      id: 't2',
      propertyTitle: 'Palm Loft Residence',
      clientName: 'Omar Khaled',
      type: 'Rent',
      stage: 'Viewing',
      amount: 'AED 28K/mo',
      updatedAt: 'Yesterday',
    ),
    TransactionModel(
      id: 't3',
      propertyTitle: 'Westbay Villa',
      clientName: 'Nadia Rahman',
      type: 'Sale',
      stage: 'Offer',
      amount: 'AED 12.8M',
      updatedAt: '2d ago',
    ),
    TransactionModel(
      id: 't4',
      propertyTitle: 'Downtown Sky',
      clientName: 'James Liu',
      type: 'Sale',
      stage: 'Negotiation',
      amount: 'AED 2.1M',
      updatedAt: '3d ago',
    ),
  ];

  static const clients = [
    ClientModel(
      id: 'c1',
      name: 'Lina Saad',
      role: 'Buyer',
      email: 'lina@kayon.ae',
      phone: '+971 50 221 7845',
    ),
    ClientModel(
      id: 'c2',
      name: 'Omar Khaled',
      role: 'Tenant',
      email: 'omar@kayon.ae',
      phone: '+971 55 872 6654',
    ),
    ClientModel(
      id: 'c3',
      name: 'Nadia Rahman',
      role: 'Seller',
      email: 'nadia@kayon.ae',
      phone: '+971 50 114 0922',
    ),
    ClientModel(
      id: 'c4',
      name: 'James Liu',
      role: 'Buyer',
      email: 'james@kayon.ae',
      phone: '+971 58 601 9910',
    ),
  ];
}
