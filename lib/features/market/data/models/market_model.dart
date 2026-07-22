import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/market.dart';

class MarketModel {
  const MarketModel({required this.id, required this.name, this.address});

  final String id;
  final String name;
  final String? address;

  factory MarketModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return MarketModel(id: doc.id, name: data['name'] as String, address: data['address'] as String?);
  }

  Market toEntity() => Market(id: id, name: name, address: address);
}
