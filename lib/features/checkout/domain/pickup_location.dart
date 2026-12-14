import 'package:equatable/equatable.dart';

final class PickupLocation extends Equatable {
  const PickupLocation({
    required this.name,
    required this.address,
    required this.hours,
  });

  final String name;
  final String address;
  final String hours;

  @override
  List<Object?> get props => [name, address, hours];

  static const all = <PickupLocation>[
    PickupLocation(
      name: 'Main Warehouse (A1)',
      address: '1234 Fulfillment Rd',
      hours: 'Open 6 AM – 10 PM',
    ),
    PickupLocation(
      name: 'North Hub (B2)',
      address: '5678 Logistics Ave',
      hours: 'Open 6 AM – 10 PM',
    ),
    PickupLocation(
      name: 'East Facility (C3)',
      address: '9012 Distribution Dr',
      hours: 'Open 6 AM – 10 PM',
    ),
  ];

  /// Resolves a stored location name back to its full details.
  static PickupLocation? byName(String name) =>
      all.where((location) => location.name == name).firstOrNull;
}
