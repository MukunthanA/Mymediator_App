class EnquirylistPostModel {
  final String modelName;
  final int bhk;
  final double squareFeet;
  final double amount;
  final String name;
  final String mobileNumber;
  final String emailId;
  final String whatsappNumber;
  final String message;
  final String imageUrl;

  EnquirylistPostModel({
    required this.modelName,
    required this.bhk,
    required this.squareFeet,
    required this.amount,
    required this.name,
    required this.mobileNumber,
    required this.emailId,
    required this.whatsappNumber,
    required this.message,
    required this.imageUrl,
  });

  factory EnquirylistPostModel.fromJson(Map<String, dynamic> json) {
    return EnquirylistPostModel(
      modelName: json['modelname'],
      bhk: json['bhk'],
      squareFeet: json['squarefeet'].toDouble(),
      amount: json['amount'].toDouble(),
      name: json['name'],
      mobileNumber: json['mobilenumber'],
      emailId: json['emailid'],
      whatsappNumber: json['whatsappnumber'],
      message: json['message'],
      imageUrl: json['imageUrl'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'modelname': modelName,
      'bhk': bhk,
      'squarefeet': squareFeet,
      'amount': amount,
      'name': name,
      'mobilenumber': mobileNumber,
      'emailid': emailId,
      'whatsappnumber': whatsappNumber,
      'message': message,
      'imageUrl': imageUrl,
    };
  }
}
