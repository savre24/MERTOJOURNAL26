import 'package:flutter/material.dart';
import '../widgets/post_list.dart';

class CategoryFeedScreen extends StatelessWidget {
  final int categoryId;
  final String categoryName;

  const CategoryFeedScreen({
    super.key,
    required this.categoryId,
    required this.categoryName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(categoryName),
      ),
      body: PostList(
        categoryId: categoryId,
        label: categoryName,
      ),
    );
  }
}
