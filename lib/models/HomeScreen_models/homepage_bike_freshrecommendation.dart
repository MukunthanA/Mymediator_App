class HomepageBikeFreshrecommendation {
  String imageUrl;
  String productName;
  int amount;
  int year;
  String location;

  HomepageBikeFreshrecommendation({
    required this.imageUrl,
    required this.productName,
    required this.year,
    required this.location,
    required this.amount,
  });

  // Factory constructor to create an instance from a JSON object
  factory HomepageBikeFreshrecommendation.fromJson(Map<String, dynamic> json) {
    return HomepageBikeFreshrecommendation(
      imageUrl: json['imageUrl'] ?? '', // Default empty string if null
      productName: json['productName'] ?? 'Unknown Product',
      year: (json['year'] as int?) ?? 0, // Default value 0 if null
      location: json['location'] ?? 'Unknown Location',
      amount: (json['amount'] as int?) ?? 0, // Default value 0 if null
    );
  }

  // Method to convert the object to a JSON map
  Map<String, dynamic> toJson() {
    return {
      'imageUrl': imageUrl,
      'productName': productName,
      'year': year,
      'location': location,
      'amount': amount,
    };
  }
}
