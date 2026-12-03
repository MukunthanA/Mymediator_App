class ListElectronicsModel {
  final double amount;
  final String modelName;
  final int modelYear;
  final String location;
  final String date; // Keeping it as String
  final String image; // URL or file path of the image

  ListElectronicsModel({
    required this.amount,
    required this.modelName,
    required this.modelYear,
    required this.location,
    required this.date,
    required this.image,
  });

  factory ListElectronicsModel.fromJson(Map<String, dynamic> json) {
    return ListElectronicsModel(
      amount: (json['amount'] as num).toDouble(),
      modelName: json['modelName'] as String,
      modelYear: json['modelYear'] as int,
      location: json['location'] as String,
      date: json['date'] is DateTime // Check if it's a DateTime
          ? (json['date'] as DateTime)
              .toIso8601String() // Convert DateTime to String
          : json['date'].toString(), // Otherwise, keep it as String
      image: json['image'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'amount': amount,
      'modelName': modelName,
      'modelYear': modelYear,
      'location': location,
      'date': date, // Keep it as String
      'image': image,
    };
  }
}
