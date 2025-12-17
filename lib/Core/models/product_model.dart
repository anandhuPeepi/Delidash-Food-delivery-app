class FoodModel {
  final String name;
  final String imageCard;
  final String imageDetails;
  final double price;
  final double rate;
  final String specialitems;
  final String desc; // 🔹 renamed from description → desc
  final String category;
  final int kcal;
  final String time;

  FoodModel({
    required this.name,
    required this.imageCard,
    required this.imageDetails,
    required this.price,
    required this.rate,
    required this.specialitems,
    required this.desc,
    required this.category,
    required this.kcal,
    required this.time,
  });

  /// 🔹 From Supabase / JSON
  factory FoodModel.fromJson(Map<String, dynamic> json) {
    return FoodModel(
      name: json['name'] ?? '',
      imageCard: json['imageCard'] ?? '',
      imageDetails: json['imageDetails'] ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      rate: (json['rate'] as num?)?.toDouble() ?? 0.0,
      specialitems: json['specialitems'] ?? '',
      desc: json['desc'] ?? '', // 🔹 renamed
      category: json['category'] ?? '',
      kcal: json['kcal'] ?? 0,
      time: json['time'] ?? '',
    );
  }

  /// 🔹 To Supabase / JSON
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'imageCard': imageCard,
      'imageDetails': imageDetails,
      'price': price,
      'rate': rate,
      'specialitems': specialitems,
      'desc': desc, // 🔹 renamed
      'category': category,
      'kcal': kcal,
      'time': time,
    };
  }
}
