// The course brief requires Flutter Material widgets and disallows extra UI packages.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/product.dart';

class ProductDetailPage extends StatelessWidget {
  const ProductDetailPage({
    super.key,
    required this.product,
    required this.onAddToCart,
  });

  final Product product;
  final VoidCallback onAddToCart;

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xFF183D33);
    const paper = Color(0xFFF4F0E6);
    const coral = Color(0xFFE46645);

    return Scaffold(
      backgroundColor: paper,
      appBar: AppBar(
        backgroundColor: paper,
        foregroundColor: ink,
        elevation: 0,
        title: const Text('Ürün detayı', style: TextStyle(fontFamily: 'serif', fontSize: 18)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: AspectRatio(
              aspectRatio: 1.05,
              child: Image.asset(product.image, fit: BoxFit.cover),
            ),
          ),
          const SizedBox(height: 23),
          Text(product.category.toUpperCase(), style: const TextStyle(color: coral, fontSize: 10, letterSpacing: 1.5)),
          const SizedBox(height: 8),
          Text(product.name, style: const TextStyle(color: ink, fontFamily: 'serif', fontSize: 30, height: 1.1)),
          const SizedBox(height: 11),
          Text(product.formattedPrice, style: const TextStyle(color: ink, fontSize: 17, fontWeight: FontWeight.w600)),
          const SizedBox(height: 15),
          Text(product.description, style: const TextStyle(color: Color(0xFF6E776C), height: 1.7, fontSize: 14)),
          const SizedBox(height: 25),
          FilledButton.icon(
            onPressed: () {
              onAddToCart();
              Navigator.of(context).pop();
            },
            icon: const Icon(Icons.add_shopping_cart),
            label: const Text('Sepete ekle'),
            style: FilledButton.styleFrom(
              backgroundColor: ink,
              foregroundColor: paper,
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(3)),
            ),
          ),
        ],
      ),
    );
  }
}
