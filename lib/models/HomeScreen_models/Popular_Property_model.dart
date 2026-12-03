class PopularPropertyModel {
  final String image;
  final String title;
  final int squareFeet;
  final String bhk;
  final String individual;
  final double amount;

  PopularPropertyModel({
    required this.image,
    required this.title,
    required this.squareFeet,
    required this.individual,
    required this.bhk,
    required this.amount,
  });

  factory PopularPropertyModel.fromJson(Map<String, dynamic> json) {
    return PopularPropertyModel(
      image: json['image'],
      title: json['title'],
      squareFeet: json['squareFeet'],
      bhk: json['bhk'],
      individual: json['individual'], // Fixed field name
      amount: (json['amount'] as num).toDouble(), // Ensuring safe conversion
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'image': image,
      'title': title,
      'squareFeet': squareFeet,
      'bhk': bhk,
      'individual': individual, // Fixed field name
      'amount': amount,
    };
  }
}
