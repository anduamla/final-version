import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mobile_app/l10n/app_localizations.dart';
import 'package:mobile_app/providers/user_provider.dart';
import 'package:mobile_app/network/api_service.dart';
import 'package:mobile_app/providers/product_provider.dart';
import 'package:mobile_app/models/product_model.dart';
import 'package:mobile_app/models/user_model.dart';
import 'product_detail_screen.dart';

class ProductsTab extends StatefulWidget {
  final Function(int, String, [Product?])? onChatOpen;
  final Function(Product)? onProductOpen;
  final bool showOnlyFavorites;

  const ProductsTab({
    super.key,
    this.onChatOpen,
    this.onProductOpen,
    this.showOnlyFavorites = false,
  });

  @override
  State<ProductsTab> createState() => _ProductsTabState();
}

class _ProductsTabState extends State<ProductsTab> {
  String _searchQuery = '';
  final String _selectedCategory = 'All'; // Default category

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = Provider.of<UserProvider>(
        context,
        listen: false,
      ).currentUser;
      Provider.of<ProductProvider>(
        context,
        listen: false,
      ).fetchProducts(userId: user?.id ?? 0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Consumer<ProductProvider>(
      builder: (context, provider, child) {
        final user = Provider.of<UserProvider>(
          context,
          listen: false,
        ).currentUser;
        final products = provider.products.where((p) {
          final matchesSearch = p.name.toLowerCase().contains(
            _searchQuery.toLowerCase(),
          );
          final matchesCategory =
              _selectedCategory == 'All' || p.category == _selectedCategory;
          // Filter out own products unless in favorites? 
          // Usually people like other's products.
          final isNotMine = user == null || p.userId != user.id;
          
          final matchesFavorites = !widget.showOnlyFavorites || p.isLiked;
          
          return matchesSearch && matchesCategory && isNotMine && matchesFavorites;
        }).toList();

        return Column(
          children: [
            // Search Bar (Hide if only favorites to keep it clean)
            if (!widget.showOnlyFavorites)
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: SizedBox(
                  height: 60,
                  child: TextField(
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: l10n?.searchProducts ?? 'Search products...',
                      prefixIcon: const Icon(Icons.search, size: 28),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 18,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                      hintStyle: TextStyle(color: Colors.grey[400], fontSize: 16),
                    ),
                  ),
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  l10n?.myFavorites ?? "My Favorites", // Fallback for lint/generation lag
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
              ),
            // Product List
            Expanded(
              child: provider.isLoading && products.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : products.isEmpty
                  ? Center(child: Text(l10n?.noProductsFound ?? "No products found"))
                  : RefreshIndicator(
                      onRefresh: () async {
                        final user = Provider.of<UserProvider>(
                          context,
                          listen: false,
                        ).currentUser;
                        await provider.fetchProducts(userId: user?.id ?? 0);
                      },
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            // Fixed height calculation to prevent overflow
                            const double cardHeight = 245; 
                            
                            if (constraints.maxWidth < 600) {
                              return GridView.builder(
                                padding: const EdgeInsets.all(10),
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  mainAxisExtent: cardHeight, 
                                  crossAxisSpacing: 10,
                                  mainAxisSpacing: 10,
                                ),
                                itemCount: products.length,
                                itemBuilder: (context, index) =>
                                    _buildMobileProductCard(products[index]),
                              );
                            }
                            return GridView.builder(
                              padding: const EdgeInsets.all(16),
                              gridDelegate:
                                  const SliverGridDelegateWithMaxCrossAxisExtent(
                                maxCrossAxisExtent: 450,
                                mainAxisExtent: cardHeight + 10, 
                                crossAxisSpacing: 16,
                                mainAxisSpacing: 16,
                              ),
                              itemCount: products.length,
                              itemBuilder: (context, index) =>
                                  _buildWebProductCard(products[index]),
                            );
                          },
                        ),
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMobileProductCard(Product product) {
    final l10n = AppLocalizations.of(context);
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 0.1,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          // Navigate to product details on card click
          if (widget.onProductOpen != null) {
            widget.onProductOpen!(product);
          } else {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProductDetailScreen(
                  product: product,
                  onChatOpen: widget.onChatOpen,
                ),
              ),
            );
          }
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Fixed Height Image to prevent shifting layout
            Container(
              height: 105, // Fixed height
              width: double.infinity,
              color: Theme.of(context).brightness == Brightness.dark
                  ? const Color(0xFF334155)
                  : Colors.grey[100],
              child: product.imagePath != null
                  ? Image.network(
                      "${ApiService.imageBaseUrl}/${product.imagePath}",
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.image_not_supported, size: 20),
                    )
                  : const Icon(Icons.agriculture, size: 30, color: Colors.green),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 8, 4), // Tighter padding
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min, // Keep it tight
                children: [
                  Text(
                    product.name,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    "${product.price.toStringAsFixed(0)} Birr",
                    style: const TextStyle(
                      color: Color(0xFF00C853),
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  Row(
                    children: [
                      const Icon(Icons.location_on, color: Colors.grey, size: 9),
                      const SizedBox(width: 2),
                      Expanded(
                        child: Text(
                          product.region ?? "City",
                          style: TextStyle(color: Colors.grey[500], fontSize: 9),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10), 
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (Provider.of<UserProvider>(context, listen: false).currentUser?.role != UserRole.farmer)
                        Expanded(
                          child: SizedBox(
                            height: 28,
                            child: ElevatedButton(
                              onPressed: () {
                                if (widget.onProductOpen != null) {
                                  widget.onProductOpen!(product);
                                } else {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ProductDetailScreen(
                                        product: product,
                                        onChatOpen: widget.onChatOpen,
                                      ),
                                    ),
                                  );
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF2E7D32),
                                padding: EdgeInsets.zero,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                              child: Text(
                                l10n?.orderAction ?? 'Order',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        )
                      else
                        const Spacer(),
                      const SizedBox(width: 4),
                      // Comments Count
                      InkWell(
                        onTap: () => _showCommentsBottomSheet(context, product),
                        child: Padding(
                          padding: const EdgeInsets.all(4.0), // Better touch target
                          child: Row(
                            children: [
                              Icon(Icons.chat_bubble_outline, size: 13, color: Colors.grey[500]),
                              const SizedBox(width: 2),
                              Text(
                                "${product.commentsCount}",
                                style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      // Likes Count
                      InkWell(
                        onTap: () {
                          final user = Provider.of<UserProvider>(
                            context,
                            listen: false,
                          ).currentUser;
                          if (user != null) {
                            Provider.of<ProductProvider>(
                              context,
                              listen: false,
                            ).toggleLike(user.id, product.id);
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(4.0), // Better touch target
                          child: Row(
                            children: [
                              Icon(
                                product.isLiked ? Icons.favorite : Icons.favorite_border,
                                size: 15,
                                color: product.isLiked ? Colors.red : Colors.grey[500],
                              ),
                              const SizedBox(width: 2),
                              Text(
                                "${product.likesCount}",
                                style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildWebProductCard(Product product) {
    return _buildMobileProductCard(
      product,
    ); // Web uses same compact card for now
  }

  void _showCommentsBottomSheet(BuildContext context, Product product) {
    final l10n = AppLocalizations.of(context);
    final commentController = TextEditingController();
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.75,
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              height: 4,
              width: 40,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n?.commentsTitle ?? "Comments",
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: FutureBuilder<List<dynamic>>(
                future: Provider.of<ProductProvider>(
                  context,
                  listen: false,
                ).fetchComments(product.id),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final comments = snapshot.data ?? [];
                  if (comments.isEmpty) {
                    return Center(
                      child: Text(
                        l10n?.noCommentsYet ?? "No comments yet.",
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    itemCount: comments.length,
                    itemBuilder: (context, index) {
                      final c = comments[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              backgroundColor: Colors.grey[200],
                              radius: 16,
                              child: Text(
                                (c['user_name'] ?? "?")[0].toUpperCase(),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    c['user_name'] ?? "Unknown",
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(c['comment'] ?? ""),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            if (userProvider.currentUser != null)
              Container(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                  left: 20,
                  right: 20,
                  top: 10,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  border: Border(
                    top: BorderSide(color: Theme.of(context).dividerColor),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: commentController,
                        decoration: InputDecoration(
                          hintText: l10n?.addCommentHint ?? "Add a comment...",
                          filled: true,
                          fillColor: Colors.grey[100],
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(25),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 10,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: () async {
                        if (commentController.text.trim().isEmpty) return;
                        final res =
                            await Provider.of<ProductProvider>(
                              context,
                              listen: false,
                            ).addComment(
                              userId: userProvider.currentUser!.id,
                              productId: product.id,
                              comment: commentController.text.trim(),
                            );
                        if (res['success'] == true) {
                          commentController.clear();
                          // ignore: use_build_context_synchronously
                          Navigator.pop(context);
                          // ignore: use_build_context_synchronously
                          _showCommentsBottomSheet(context, product);
                        }
                      },
                      icon: const Icon(Icons.send, color: Colors.blue),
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





