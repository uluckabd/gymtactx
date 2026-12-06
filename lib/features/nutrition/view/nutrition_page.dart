import 'package:flutter/material.dart';

import '../../../product/language/app_strings.dart';

class NutritionPage extends StatelessWidget {
  const NutritionPage({super.key});

  final _strings = const AppStrings();

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: Text(_strings.myNutrition)));
  }
}
