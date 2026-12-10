import '../../domain/entities/shop.dart';

class ShopModel extends Shop {
  const ShopModel({
    required super.id,
    required super.name,
    required super.description,
    required super.imagePath,
    required super.address,
    required super.isOpen,
  });

  factory ShopModel.fromJson(Map<String, dynamic> json) => ShopModel(
        id: json['id'],
        name: json['store_name'] ?? '',
        description: json['descriptions'] ?? '',
        imagePath: json['image'] ?? '',
        address: json['address'] ?? '',
        isOpen: (json['status'] ?? 'OPEN') == 'OPEN',
      );
}
