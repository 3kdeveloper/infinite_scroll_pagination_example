import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:infinite_scroll_pagination_example/models/products_model.dart';
import 'package:infinite_scroll_pagination_example/view_model/products_view_model.dart';
import 'package:infinite_scroll_pagination_example/widgets/paged_list_view_widget.dart';

class ListViewWidget extends StatelessWidget {
  const ListViewWidget({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('List View')),
    body: PagedListViewWidget<ProductModel>(
      itemBuilder: (context, item, index) => Container(
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.blueGrey,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          '$index ${item.title}',
          style: TextStyle(color: Colors.white, fontSize: 16),
        ),
      ),
      placeHolderWidget: CupertinoActivityIndicator(),
      onFetchData: (page) => ProductsViewModel.fetchProducts(page, 50),
    ),
  );
}
