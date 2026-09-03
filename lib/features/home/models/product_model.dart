enum ProductCondition { newItem, used }

class ProductModel {
  final String id;
  final String sellerId;
  final String sellerName;
  final String? sellerPhotoUrl;
  final String title;
  final String category;
  final double price;
  final bool negotiable;
  final String description;
  final ProductCondition condition;
  final List<String> images;
  final DateTime createdAt;

  ProductModel({
    required this.id,
    required this.sellerId,
    required this.sellerName,
    this.sellerPhotoUrl,
    required this.title,
    required this.category,
    required this.price,
    required this.negotiable,
    required this.description,
    required this.condition,
    required this.images,
    required this.createdAt,
  });


  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'sellerId': sellerId,
      'sellerName': sellerName,
      'sellerPhotoUrl': sellerPhotoUrl,
      'title': title,
      'category': category,
      'price': price,
      'negotiable': negotiable,
      'description': description,
      'condition': condition == ProductCondition.newItem ? 'newItem' : 'used',
      'images': images,
      'createdAt': createdAt.toIso8601String(), 
    };
  }

 
  factory ProductModel.fromMap(Map<String, dynamic> map, String documentId) {
    return ProductModel(
      id: documentId,
      sellerId: map['sellerId'] ?? '',
      sellerName: map['sellerName'] ?? '',
      sellerPhotoUrl: map['sellerPhotoUrl'],
      title: map['title'] ?? '',
      category: map['category'] ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      negotiable: map['negotiable'] ?? false,
      description: map['description'] ?? '',
      condition: map['condition'] == 'newItem' 
          ? ProductCondition.newItem 
          : ProductCondition.used,
      images: List<String>.from(map['images'] ?? []),
      createdAt: map['createdAt'] != null 
          ? DateTime.parse(map['createdAt']) 
          : DateTime.now(),
    );
  }
}