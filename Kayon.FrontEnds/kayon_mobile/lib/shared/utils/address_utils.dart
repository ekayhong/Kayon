({String streetNumber, String street}) splitStreetAddress(String? value) {
  final normalized = value?.trim() ?? '';
  if (normalized.isEmpty) {
    return (streetNumber: '', street: '');
  }

  final parts = normalized.split(RegExp(r'\s+'));
  if (parts.length < 2) {
    return (streetNumber: '', street: normalized);
  }

  final firstToken = parts.first;
  final secondToken = parts[1].toLowerCase();
  final isStreetNumber = RegExp(r'^\d+[\w\-/]*$').hasMatch(firstToken);

  if (!isStreetNumber) {
    return (streetNumber: '', street: normalized);
  }

  final annexTokens = {'bis', 'ter', 'quater', 'a', 'b', 'c'};
  if (annexTokens.contains(secondToken) && parts.length >= 3) {
    return (
      streetNumber: '$firstToken ${parts[1]}',
      street: parts.sublist(2).join(' '),
    );
  }

  return (streetNumber: firstToken, street: parts.sublist(1).join(' '));
}

String? composeStreetAddress({String? streetNumber, String? street}) {
  final parts = <String>[
    if (streetNumber != null && streetNumber.trim().isNotEmpty)
      streetNumber.trim(),
    if (street != null && street.trim().isNotEmpty) street.trim(),
  ];

  if (parts.isEmpty) {
    return null;
  }

  return parts.join(' ');
}
