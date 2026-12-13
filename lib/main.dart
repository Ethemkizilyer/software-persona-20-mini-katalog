import 'dart:convert';

// The course brief requires Flutter Material widgets and disallows extra UI packages.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'models/product.dart';
import 'screens/product_detail_page.dart';

const ink = Color(0xFF183D33);
const paper = Color(0xFFF4F0E6);
const coral = Color(0xFFE46645);
const muted = Color(0xFF777F73);

void main() => runApp(const MiniCatalogApp());

class MiniCatalogApp extends StatelessWidget {
  const MiniCatalogApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mini Katalog',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: paper,
        colorScheme: ColorScheme.fromSeed(seedColor: ink, primary: ink, secondary: coral),
        fontFamily: 'sans-serif',
      ),
      home: const CatalogPage(),
    );
  }
}

class CatalogPage extends StatefulWidget {
  const CatalogPage({super.key});

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  final _searchController = TextEditingController();
  List<Product> _products = [];
  String _query = '';
  String _category = 'Tümü';
  int _cartCount = 0;
  bool _loading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadProducts() async {
    try {
      final jsonText = await rootBundle.loadString('assets/products.json');
      final rows = jsonDecode(jsonText) as List<dynamic>;
      if (!mounted) return;
      setState(() {
        _products = rows
            .map((row) => Product.fromJson(row as Map<String, dynamic>))
            .toList();
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = 'Ürün kataloğu yüklenemedi: $error';
        _loading = false;
      });
    }
  }

  List<Product> get _visibleProducts {
    final query = _query.trim().toLowerCase();
    return _products.where((product) {
      final matchesCategory = _category == 'Tümü' || product.category == _category;
      final matchesQuery = query.isEmpty ||
          '${product.name} ${product.category} ${product.description}'
              .toLowerCase()
              .contains(query);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  void _addToCart(Product product) {
    setState(() => _cartCount++);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${product.name} sepete eklendi'),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  Future<void> _openDetails(Product product) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ProductDetailPage(
          product: product,
          onAddToCart: () => _addToCart(product),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final products = _visibleProducts;
    final width = MediaQuery.sizeOf(context).width;
    final columns = width > 1000 ? 4 : width > 650 ? 3 : 2;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          key: const ValueKey('catalog-scroll'),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(22, 14, 22, 0),
              sliver: SliverToBoxAdapter(child: _buildTopBar()),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(22, 20, 22, 0),
              sliver: SliverToBoxAdapter(child: _buildHero()),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(22, 26, 22, 0),
              sliver: SliverToBoxAdapter(child: _buildTools()),
            ),
            if (_loading)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: CircularProgressIndicator(color: ink)),
              )
            else if (_loadError != null)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: Text(_loadError!)),
              )
            else if (products.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: Text('Bu aramayla eşleşen ürün yok.')),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(22, 16, 22, 30),
                sliver: SliverGrid.builder(
                  itemCount: products.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 12,
                    childAspectRatio: width < 380 ? .67 : .73,
                  ),
                  itemBuilder: (context, index) => _ProductCard(
                    key: ValueKey(products[index].id),
                    product: products[index],
                    onOpen: () => _openDetails(products[index]),
                    onAdd: () => _addToCart(products[index]),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Row(
      children: [
        Container(
          width: 37,
          height: 37,
          alignment: Alignment.center,
          decoration: const BoxDecoration(color: ink, shape: BoxShape.circle),
          child: const Text('m.', style: TextStyle(color: paper, fontSize: 19, fontFamily: 'serif')),
        ),
        const SizedBox(width: 10),
        const Text('mini katalog', style: TextStyle(color: ink, fontSize: 17, fontFamily: 'serif', fontWeight: FontWeight.w600)),
        const Spacer(),
        Stack(
          clipBehavior: Clip.none,
          children: [
            IconButton(
              key: const ValueKey('cart-button'),
              onPressed: _showCartMessage,
              tooltip: 'Sepet',
              icon: const Icon(Icons.shopping_bag_outlined, color: ink),
            ),
            if (_cartCount > 0)
              Positioned(
                right: 1,
                top: 1,
                child: Container(
                  key: const ValueKey('cart-count'),
                  padding: const EdgeInsets.all(4),
                  constraints: const BoxConstraints(minWidth: 17, minHeight: 17),
                  decoration: const BoxDecoration(color: coral, shape: BoxShape.circle),
                  child: Text('$_cartCount', textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
                ),
              ),
          ],
        ),
      ],
    );
  }

  void _showCartMessage() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(_cartCount == 0 ? 'Sepetinde henüz ürün yok.' : 'Sepetinde $_cartCount ürün var.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Widget _buildHero() {
    return Container(
      constraints: const BoxConstraints(minHeight: 172),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: ink,
        borderRadius: BorderRadius.circular(4),
        gradient: const LinearGradient(
          colors: [Color(0xFF214D3F), Color(0xFF183D33), Color(0xFF315C4C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -15,
            top: -42,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0x557DB09A)),
              ),
            ),
          ),
          Positioned(
            right: 22,
            top: -18,
            child: Container(
              width: 125,
              height: 125,
              decoration: const BoxDecoration(color: Color(0xFFDE7950), shape: BoxShape.circle),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('SEÇİLMİŞ PARÇALAR · 01 / 06', style: TextStyle(color: Color(0xFFB8C8B8), fontSize: 9, letterSpacing: 1.6)),
              const SizedBox(height: 18),
              const Text('Evin için küçük\nbir iyi fikir.', style: TextStyle(color: Color(0xFFF8F1DF), fontSize: 29, height: 1.02, fontFamily: 'serif', fontWeight: FontWeight.w500)),
              const SizedBox(height: 11),
              const Text('Günlük hayatı güzelleştiren tasarımlar.', style: TextStyle(color: Color(0xFFD0D9CA), fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTools() {
    final categories = ['Tümü', ...{for (final product in _products) product.category}];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _searchController,
          onChanged: (value) => setState(() => _query = value),
          decoration: InputDecoration(
            hintText: 'Katalogda ara',
            prefixIcon: const Icon(Icons.search, color: muted),
            suffixIcon: _query.isNotEmpty
                ? IconButton(
                    tooltip: 'Aramayı temizle',
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _query = '');
                    },
                    icon: const Icon(Icons.close, size: 18),
                  )
                : null,
            filled: true,
            fillColor: const Color(0xFFECE8DC),
            contentPadding: const EdgeInsets.symmetric(vertical: 13),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(3), borderSide: BorderSide.none),
          ),
        ),
        const SizedBox(height: 13),
        SizedBox(
          height: 34,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 7),
            itemBuilder: (context, index) {
              final category = categories.elementAt(index);
              return ChoiceChip(
                label: Text(category),
                selected: _category == category,
                onSelected: (_) => setState(() => _category = category),
                labelStyle: TextStyle(fontSize: 10, color: _category == category ? Colors.white : ink),
                backgroundColor: const Color(0xFFEAE5D9),
                selectedColor: ink,
                side: BorderSide.none,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                padding: const EdgeInsets.symmetric(horizontal: 7),
                showCheckmark: false,
              );
            },
          ),
        ),
        const SizedBox(height: 19),
        Row(
          children: [
            const Text('KATALOĞUN TAMAMI', style: TextStyle(color: muted, fontSize: 9, letterSpacing: 1.4)),
            const Spacer(),
            Text('${_visibleProducts.length.toString().padLeft(2, '0')} ÜRÜN', style: const TextStyle(color: muted, fontSize: 9, letterSpacing: 1)),
          ],
        ),
      ],
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    super.key,
    required this.product,
    required this.onOpen,
    required this.onAdd,
  });

  final Product product;
  final VoidCallback onOpen;
  final VoidCallback onAdd;

  IconData get _categoryIcon {
    switch (product.category) {
      case 'Aydınlatma':
        return Icons.lightbulb_outline;
      case 'Teknoloji':
        return Icons.headphones_outlined;
      case 'Mutfak':
        return Icons.coffee_outlined;
      case 'Kırtasiye':
        return Icons.auto_stories_outlined;
      default:
        return Icons.spa_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFFBF8F0),
      borderRadius: BorderRadius.circular(4),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(product.image, fit: BoxFit.cover),
                  Center(child: Icon(_categoryIcon, size: 58, color: Colors.white.withValues(alpha: .9))),
                  Positioned(
                    left: 9,
                    top: 9,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                      color: paper.withValues(alpha: .9),
                      child: Text(product.category.toUpperCase(), style: const TextStyle(color: ink, fontSize: 8, letterSpacing: .7)),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(11, 10, 11, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: ink, fontSize: 13, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(product.formattedPrice, style: const TextStyle(color: muted, fontSize: 11)),
                  const SizedBox(height: 9),
                  SizedBox(
                    width: double.infinity,
                    height: 31,
                    child: OutlinedButton(
                      onPressed: onAdd,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: ink,
                        side: const BorderSide(color: Color(0xFFD4D5C8)),
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
                      ),
                      child: const Text('Sepete ekle  +', style: TextStyle(fontSize: 10)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
