import 'dart:convert';

enum CardType { bank, license, fuel, custom }
enum DisplayMode { info, qr }

class CardModel {
  final String id;
  String name;
  String bankName;
  CardType type;
  DisplayMode displayMode;
  
  // Info mode
  String holderName;
  String cardNumber;
  String expiryDate;
  String customField1Label;
  String customField1Value;
  String customField2Label;
  String customField2Value;
  
  // QR mode
  String? qrImagePath;
  
  // Foto del frente (licencia)
  String? frontImagePath;
  
  // Colores
  int primaryColor;
  int secondaryColor;

  CardModel({
    required this.id,
    required this.name,
    required this.bankName,
    required this.type,
    required this.displayMode,
    this.holderName = '',
    this.cardNumber = '',
    this.expiryDate = '',
    this.customField1Label = '',
    this.customField1Value = '',
    this.customField2Label = '',
    this.customField2Value = '',
    this.qrImagePath,
    this.frontImagePath,
    this.primaryColor = 0xFF1A1A2E,
    this.secondaryColor = 0xFF16213E,
  });

  Map<String, dynamic> toJson() => {
    'id': id, 'name': name, 'bankName': bankName,
    'type': type.index, 'displayMode': displayMode.index,
    'holderName': holderName, 'cardNumber': cardNumber,
    'expiryDate': expiryDate,
    'customField1Label': customField1Label, 'customField1Value': customField1Value,
    'customField2Label': customField2Label, 'customField2Value': customField2Value,
    'qrImagePath': qrImagePath, 'frontImagePath': frontImagePath,
    'primaryColor': primaryColor, 'secondaryColor': secondaryColor,
  };

  factory CardModel.fromJson(Map<String, dynamic> json) => CardModel(
    id: json['id'], name: json['name'], bankName: json['bankName'],
    type: CardType.values[json['type']],
    displayMode: DisplayMode.values[json['displayMode']],
    holderName: json['holderName'] ?? '',
    cardNumber: json['cardNumber'] ?? '',
    expiryDate: json['expiryDate'] ?? '',
    customField1Label: json['customField1Label'] ?? '',
    customField1Value: json['customField1Value'] ?? '',
    customField2Label: json['customField2Label'] ?? '',
    customField2Value: json['customField2Value'] ?? '',
    qrImagePath: json['qrImagePath'],
    frontImagePath: json['frontImagePath'],
    primaryColor: json['primaryColor'] ?? 0xFF1A1A2E,
    secondaryColor: json['secondaryColor'] ?? 0xFF16213E,
  );
}