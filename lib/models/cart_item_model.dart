import 'package:online_shopping/models/product_model.dart';

class CartItemModel {
  final Product product;
  int quantity;

  CartItemModel({required this.product, this.quantity = 1});

  double get subtotal => product.price * quantity;
}
