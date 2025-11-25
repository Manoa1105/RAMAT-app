import 'package:flutter/material.dart';

class Product {
  final String id;
  String nom;
  String unite;
  int stock;
  int seuil;
  int prix; // prix par unite, en MGA
  String? imageUrl;

  Product({
    required this.id,
    required this.nom,
    required this.unite,
    required this.stock,
    required this.seuil,
    required this.prix,
    this.imageUrl,
  });
}

class ProductRepository {
  ProductRepository._internal();

  static final ProductRepository instance = ProductRepository._internal();

  // Liste d'exemple, à remplacer plus tard par une vraie source de données
  final List<Product> products = [
    Product(
      id: 'fer-beton',
      nom: 'Fer à béton',
      unite: 'barres',
      stock: 120,
      seuil: 10,
      prix: 25000,
      imageUrl:
          'https://images.pexels.com/photos/847280/pexels-photo-847280.jpeg?auto=compress&cs=tinysrgb&w=400',
    ),
    Product(
      id: 'ciment-50kg',
      nom: 'Ciment 50kg',
      unite: 'sacs',
      stock: 45,
      seuil: 10,
      prix: 32000,
      imageUrl:
          'https://images.pexels.com/photos/461428/pexels-photo-461428.jpeg?auto=compress&cs=tinysrgb&w=400',
    ),
    Product(
      id: 'sable',
      nom: 'Sable',
      unite: 'm³',
      stock: 18,
      seuil: 10,
      prix: 70000,
      imageUrl:
          'https://images.pexels.com/photos/416024/pexels-photo-416024.jpeg?auto=compress&cs=tinysrgb&w=400',
    ),
    Product(
      id: 'gravier',
      nom: 'Gravier',
      unite: 'm³',
      stock: 10,
      seuil: 10,
      prix: 80000,
      imageUrl:
          'https://images.pexels.com/photos/679441/pexels-photo-679441.jpeg?auto=compress&cs=tinysrgb&w=400',
    ),
  ];

  Product? findById(String id) {
    try {
      return products.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  void retirerStock(String id, int quantite) {
    final produit = findById(id);
    if (produit == null) return;
    produit.stock = (produit.stock - quantite).clamp(0, 1 << 31 - 1);
  }

  void ajouterStock(String id, int quantite) {
    final produit = findById(id);
    if (produit == null) return;
    produit.stock = produit.stock + quantite;
  }
}
