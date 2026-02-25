import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:online_shopping/core/constants/app_strings.dart';
import 'package:online_shopping/core/theme/app_theme.dart';
import 'package:online_shopping/screens/splash_screen.dart';
import 'package:online_shopping/viewmodels/cart_viewmodel.dart';
import 'package:online_shopping/viewmodels/product_viewmodel.dart';

void main() {
  runApp(const OnlineShoppingApp());
}

class OnlineShoppingApp extends StatelessWidget {
  const OnlineShoppingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ProductViewModel()),
        ChangeNotifierProvider(create: (_) => CartViewModel()),
      ],
      child: MaterialApp(
        title: AppStrings.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),
      ),
    );
  }
}
