import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/product_provider.dart';
import 'package:mobile_app/l10n/app_localizations.dart';
import '../../providers/user_provider.dart';
import '../../services/api_service.dart';
import '../../models/product.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../product_detail_screen.dart';

class MyStockTab extends StatelessWidget {
  final Function(Product)? onProductOpen;
  const MyStockTab({super.key, this.onProductOpen});

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserProvider>(context).currentUser;
    final productProvider = Provider.of<ProductProvider>(context);

    if (user == null) {
      return Center(child: Text(AppLocalizations.of(context)!.pleaseLogin));
    }

    final myProducts = productProvider.userProducts(user.id);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Text(
                'የእኔ ምርቶች (My Inventory)',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Text(
                '${myProducts.length} Items',
                style: TextStyle(color: Colors.grey[600]),
              ),
            ],
          ),
        ),
        Expanded(
          child: myProducts.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.inventory_2_outlined,
                        size: 64,
                        color: Colors.grey[300],
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        "You haven't added any products yet.",
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: myProducts.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final product = myProducts[index];
                    return ListTile(
                      tileColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: Colors.grey[200]!),
                      ),
                      leading: product.imagePath != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                '${ApiService.imageBaseUrl}${product.imagePath}',
                                width: 50,
                                height: 50,
                                fit: BoxFit.cover,
                              ),
                            )
                          : const Icon(Icons.image, size: 40),
                      title: Text(
                        product.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        '${product.quantity} ${product.unit} @ ${product.price} ብር',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        if (kIsWeb && onProductOpen != null) {
                          onProductOpen!(product);
                        } else {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  ProductDetailScreen(product: product),
                            ),
                          );
                        }
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }
}
