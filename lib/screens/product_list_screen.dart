import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:online_shopping/core/constants/app_colors.dart';
import 'package:online_shopping/core/constants/app_strings.dart';
import 'package:online_shopping/screens/cart_screen.dart';
import 'package:online_shopping/screens/product_detail_screen.dart';
import 'package:online_shopping/viewmodels/cart_viewmodel.dart';
import 'package:online_shopping/viewmodels/product_viewmodel.dart';
import 'package:online_shopping/widgets/product_card.dart';

// Main catalog screen with pull-to-refresh and infinite scrolling.
class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductViewModel>().fetchInitialProducts();
    });
  }

  void _onScroll() {
    if (_scrollController.position.extentAfter < 500) {
      context.read<ProductViewModel>().fetchMoreProducts();
    }
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.products),
        actions: const [_CartActionButton(), SizedBox(width: 8)],
      ),
      body: Consumer<ProductViewModel>(
        builder: (context, vm, _) {
          if (vm.isLoading && vm.products.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (vm.errorMessage != null && vm.products.isEmpty) {
            return _ErrorState(
              message: vm.errorMessage!,
              onRetry: vm.fetchInitialProducts,
            );
          }

          final grid = RefreshIndicator(
            onRefresh: vm.fetchInitialProducts,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final crossAxisCount = width >= 1200
                    ? 4
                    : width >= 800
                    ? 3
                    : 2;

                final itemCount =
                    vm.products.length + (vm.isLoadingMore ? 1 : 0);

                return GridView.builder(
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(14),
                  itemCount: itemCount,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.62,
                  ),
                  itemBuilder: (context, index) {
                    if (index >= vm.products.length) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final product = vm.products[index];
                    return ProductCard(
                      product: product,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                ProductDetailScreen(product: product),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          );

          if (vm.errorMessage != null) {
            return Column(
              children: [
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(14, 14, 14, 0),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    vm.errorMessage!,
                    style: const TextStyle(color: AppColors.error),
                  ),
                ),
                Expanded(child: grid),
              ],
            );
          }

          return grid;
        },
      ),
    );
  }
}

class _CartActionButton extends StatelessWidget {
  const _CartActionButton();

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CartScreen()),
        );
      },
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          const Icon(Icons.shopping_cart_outlined),
          Positioned(
            right: -8,
            top: -8,
            child: Selector<CartViewModel, int>(
              selector: (context, vm) => vm.totalQuantity,
              builder: (context, total, child) {
                if (total == 0) return const SizedBox.shrink();
                return CircleAvatar(
                  radius: 8,
                  backgroundColor: AppColors.secondary,
                  child: Text(
                    '$total',
                    style: const TextStyle(fontSize: 10, color: Colors.white),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.wifi_off_rounded,
              size: 46,
              color: AppColors.error,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: onRetry, child: const Text('Try Again')),
          ],
        ),
      ),
    );
  }
}
