import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shopping_exam/screens/product_details_screen.dart';
import 'package:shopping_exam/widgets/product_card.dart';
import '../providers/shop_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _searchQuery = '';

  Iterable<String> _suggestions(
    TextEditingValue textEditingValue,
    List<String> productTitles,
  ) {
    final query = textEditingValue.text.trim().toLowerCase();
    if (query.isEmpty) return productTitles.take(8);

    return productTitles
        .where((title) => title.toLowerCase().contains(query))
        .take(8);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ShopProvider>();
    final query = _searchQuery.trim().toLowerCase();
    final filteredProducts = provider.products
        .where((p) => p.title.toLowerCase().contains(query))
        .toList();
    final titles = provider.products.map((p) => p.title).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Shop'),
        actions: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Center(
              child: Text(provider.total.toStringAsFixed(2)),
            ),
          ),
        ],
      ),
      body: provider.products.isEmpty
          ? const Center(child: Text('No Products Available'))
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                  child: Autocomplete<String>(
                    optionsBuilder: (textEditingValue) =>
                        _suggestions(textEditingValue, titles),
                    onSelected: (selection) {
                      setState(() => _searchQuery = selection);
                    },
                    fieldViewBuilder:
                        (context, textController, focusNode, onSubmit) {
                      if (textController.text != _searchQuery) {
                        textController.value = TextEditingValue(
                          text: _searchQuery,
                          selection: TextSelection.collapsed(
                            offset: _searchQuery.length,
                          ),
                        );
                      }

                      return TextField(
                        controller: textController,
                        focusNode: focusNode,
                        onChanged: (value) {
                          setState(() => _searchQuery = value);
                        },
                        decoration: InputDecoration(
                          hintText: 'Search products...',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _searchQuery.isEmpty
                              ? null
                              : IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () {
                                    textController.clear();
                                    setState(() => _searchQuery = '');
                                  },
                                ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: filteredProducts.isEmpty
                      ? const Center(
                          child: Text('No products match your search'),
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.all(12),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                            childAspectRatio: 3 / 4,
                          ),
                          itemCount: filteredProducts.length,
                          itemBuilder: (_, i) {
                            final p = filteredProducts[i];
                            return ProductCard(
                              title: p.title,
                              price: '${p.price} LE',
                              imageUrl: p.imageUrl,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        ProductDetailsScreen(product: p),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
