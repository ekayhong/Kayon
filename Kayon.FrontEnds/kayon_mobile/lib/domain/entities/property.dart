class Property {
  const Property({
    required this.id,
    required this.title,
    required this.location,
    required this.price,
    required this.status,
    required this.area,
    required this.beds,
    required this.baths,
    required this.type,
    required this.tags,
  });

  final String id;
  final String title;
  final String location;
  final String price;
  final String status;
  final String area;
  final int beds;
  final int baths;
  final String type;
  final List<String> tags;
}
