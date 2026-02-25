import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:online_shopping/core/constants/app_colors.dart';
import 'package:online_shopping/core/constants/app_strings.dart';
import 'package:online_shopping/models/product_model.dart';
import 'package:online_shopping/screens/cart_screen.dart';
import 'package:online_shopping/viewmodels/cart_viewmodel.dart';
import 'package:online_shopping/widgets/custom_button.dart';

// Product details with image gallery and add-to-cart action.
class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Detail'),
        actions: const [_CartActionButton(), SizedBox(width: 8)],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _ImageCarousel(images: product.images),
            const SizedBox(height: 18),
            Text(
              product.title,
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              '\$${product.price.toStringAsFixed(2)}',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Description',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              product.description,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                height: 1.5,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            CustomButton(
              label: AppStrings.addToCart,
              icon: Icons.add_shopping_cart_rounded,
              onPressed: () {
                context.read<CartViewModel>().addToCart(product);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('"${product.title}" added to cart')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ImageCarousel extends StatelessWidget {
  const _ImageCarousel({required this.images});

  final List<String> images;

  @override
  Widget build(BuildContext context) {
    if (images.isEmpty) {
      return AspectRatio(
        aspectRatio: 1,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(Icons.image_not_supported_outlined, size: 50),
        ),
      );
    }

    return SizedBox(
      height: 320,
      child: PageView.builder(
        itemCount: images.length,
        itemBuilder: (context, index) {
          return ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 2),
              color: Colors.grey.shade100,
              child: Image.network(
                images[index],
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return const Center(child: CircularProgressIndicator());
                },
                errorBuilder: (context, error, stackTrace) => const Center(
                  child: Icon(Icons.broken_image_outlined, size: 42),
                ),
              ),
            ),
          );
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
