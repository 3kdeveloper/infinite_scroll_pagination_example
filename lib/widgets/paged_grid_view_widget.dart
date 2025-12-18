import 'package:flutter/material.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

typedef GetPagingController<T> =
    Function(PagingController<int, T> pagingController);

class PagedGridViewWidget<T> extends StatefulWidget {
  const PagedGridViewWidget({
    super.key,
    required this.itemBuilder,
    required this.onFetchData,
    required this.placeHolderWidget,
    this.physics,
    this.padding,
    this.noMoreItemsText,
    this.noItemsFound,
    this.shrinkWrap,
    this.getPagingController,
    this.crossAxisCount = 2,
    this.crossAxisSpacing = 8.0,
    this.mainAxisSpacing = 8.0,
    this.childAspectRatio = 1 / .8,
  });

  final ScrollPhysics? physics;
  final EdgeInsetsGeometry? padding;
  final Widget placeHolderWidget;
  final Widget? noItemsFound;
  final String? noMoreItemsText;
  final bool? shrinkWrap;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;
  final Function(int page) onFetchData;
  final GetPagingController<T>? getPagingController;
  final int crossAxisCount;
  final double crossAxisSpacing;
  final double mainAxisSpacing;
  final double childAspectRatio;

  @override
  State<PagedGridViewWidget<T>> createState() => _PagedGridViewWidgetState<T>();
}

class _PagedGridViewWidgetState<T> extends State<PagedGridViewWidget<T>> {
  late final PagingController<int, T> _pagingController;

  @override
  void initState() {
    super.initState();

    _pagingController = PagingController(
      getNextPageKey: (state) =>
          state.lastPageIsEmpty ? null : state.nextIntPageKey,
      fetchPage: (pageKey) => widget.onFetchData(pageKey),
    );
    widget.getPagingController?.call(_pagingController);
  }

  @override
  void dispose() {
    _pagingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PagingListener(
      controller: _pagingController,
      builder: (context, state, fetchNextPage) {
        return PagedGridView(
          state: state,
          fetchNextPage: fetchNextPage,
          physics: widget.physics ?? const BouncingScrollPhysics(),
          padding:
              widget.padding ??
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          shrinkWrap: widget.shrinkWrap ?? true,
          showNewPageProgressIndicatorAsGridChild: false,
          showNewPageErrorIndicatorAsGridChild: false,
          showNoMoreItemsIndicatorAsGridChild: false,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: widget.crossAxisCount,
            crossAxisSpacing: widget.crossAxisSpacing,
            mainAxisSpacing: widget.mainAxisSpacing,
            childAspectRatio: widget.childAspectRatio,
          ),
          builderDelegate: PagedChildBuilderDelegate<T>(
            itemBuilder: (context, item, index) =>
                widget.itemBuilder(context, item, index),
            firstPageProgressIndicatorBuilder: (context) =>
                widget.placeHolderWidget,
            newPageProgressIndicatorBuilder: (context) =>
                const Center(child: CircularProgressIndicator()),
            noItemsFoundIndicatorBuilder: (context) =>
                widget.noItemsFound ??
                const Center(child: Text('No items found')),
            noMoreItemsIndicatorBuilder: (context) => Center(
              child: Center(
                child: Text(widget.noMoreItemsText ?? 'No more data.'),
              ),
            ),
          ),
        );
      },
    );
  }
}
