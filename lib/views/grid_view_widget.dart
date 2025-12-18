import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:infinite_scroll_pagination_example/models/products_model.dart';
import 'package:infinite_scroll_pagination_example/view_model/products_view_model.dart';
import 'package:infinite_scroll_pagination_example/widgets/paged_grid_view_widget.dart';

class GridViewWidget extends StatelessWidget {
  const GridViewWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Grid View')),
      body: PagedGridViewWidget<ProductModel>(
        itemBuilder: (context, item, index) => Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.blueGrey,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '$index ${item.title}',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white, fontSize: 16),
          ),
        ),
        placeHolderWidget: Center(child: CupertinoActivityIndicator()),
        onFetchData: (page) => ProductsViewModel.fetchProducts(page, 50),
      ),
    );
  }
}
