import 'package:flutter/material.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

///! TODO: Recheck, test and improve this

typedef GetPagingController<T> =
    Function(PagingController<int, T> pagingController);

enum _PagedType { grid, list }

class Paged<T> extends StatefulWidget {
  const Paged._({
    super.key,
    required _PagedType type,
    required this.itemBuilder,
    required this.onFetchData,
    required this.placeHolderWidget,
    this.physics,
    this.padding,
    this.noMoreItemsText,
    this.noItemsFound,
    this.shrinkWrap,
    this.getPagingController,
    this.crossAxisCount,
    this.crossAxisSpacing,
    this.mainAxisSpacing,
    this.childAspectRatio,
    this.separatorBuilder,
  }) : _type = type;

  /// Creates a paged grid view with infinite scroll pagination
  const Paged.grid({
    Key? key,
    required Widget Function(BuildContext context, T item, int index)
    itemBuilder,
    required Function(int page) onFetchData,
    required Widget placeHolderWidget,
    ScrollPhysics? physics,
    EdgeInsetsGeometry? padding,
    String? noMoreItemsText,
    Widget? noItemsFound,
    bool? shrinkWrap,
    GetPagingController<T>? getPagingController,
    int crossAxisCount = 2,
    double crossAxisSpacing = 8.0,
    double mainAxisSpacing = 8.0,
    double childAspectRatio = 1 / .8,
  }) : this._(
         key: key,
         type: _PagedType.grid,
         itemBuilder: itemBuilder,
         onFetchData: onFetchData,
         placeHolderWidget: placeHolderWidget,
         physics: physics,
         padding: padding,
         noMoreItemsText: noMoreItemsText,
         noItemsFound: noItemsFound,
         shrinkWrap: shrinkWrap,
         getPagingController: getPagingController,
         crossAxisCount: crossAxisCount,
         crossAxisSpacing: crossAxisSpacing,
         mainAxisSpacing: mainAxisSpacing,
         childAspectRatio: childAspectRatio,
       );

  /// Creates a paged list view with infinite scroll pagination
  const Paged.list({
    Key? key,
    required Widget Function(BuildContext context, T item, int index)
    itemBuilder,
    required Function(int page) onFetchData,
    required Widget placeHolderWidget,
    ScrollPhysics? physics,
    EdgeInsetsGeometry? padding,
    String? noMoreItemsText,
    Widget? noItemsFound,
    bool? shrinkWrap,
    GetPagingController<T>? getPagingController,
    Widget Function(BuildContext context, int index)? separatorBuilder,
  }) : this._(
         key: key,
         type: _PagedType.list,
         itemBuilder: itemBuilder,
         onFetchData: onFetchData,
         placeHolderWidget: placeHolderWidget,
         physics: physics,
         padding: padding,
         noMoreItemsText: noMoreItemsText,
         noItemsFound: noItemsFound,
         shrinkWrap: shrinkWrap,
         getPagingController: getPagingController,
         separatorBuilder: separatorBuilder,
       );

  final _PagedType _type;
  final ScrollPhysics? physics;
  final EdgeInsetsGeometry? padding;
  final Widget placeHolderWidget;
  final Widget? noItemsFound;
  final String? noMoreItemsText;
  final bool? shrinkWrap;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;
  final Function(int page) onFetchData;
  final GetPagingController<T>? getPagingController;

  // Grid-specific properties
  final int? crossAxisCount;
  final double? crossAxisSpacing;
  final double? mainAxisSpacing;
  final double? childAspectRatio;

  // List-specific properties
  final Widget Function(BuildContext context, int index)? separatorBuilder;

  @override
  State<Paged<T>> createState() => _PagedState<T>();
}

class _PagedState<T> extends State<Paged<T>> {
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
        return widget._type == _PagedType.grid
            ? _buildGridView(state, fetchNextPage)
            : _buildListView(state, fetchNextPage);
      },
    );
  }

  Widget _buildGridView(PagingState state, VoidCallback fetchNextPage) {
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
        crossAxisCount: widget.crossAxisCount ?? 2,
        crossAxisSpacing: widget.crossAxisSpacing ?? 8.0,
        mainAxisSpacing: widget.mainAxisSpacing ?? 8.0,
        childAspectRatio: widget.childAspectRatio ?? 1 / .8,
      ),
      builderDelegate: PagedChildBuilderDelegate<T>(
        itemBuilder: (context, item, index) =>
            widget.itemBuilder(context, item, index),
        firstPageProgressIndicatorBuilder: (context) =>
            widget.placeHolderWidget,
        newPageProgressIndicatorBuilder: (context) =>
            const Center(child: CircularProgressIndicator()),
        noItemsFoundIndicatorBuilder: (context) =>
            widget.noItemsFound ?? const Center(child: Text('No items found')),
        noMoreItemsIndicatorBuilder: (context) =>
            Center(child: Text(widget.noMoreItemsText ?? 'No more data.')),
      ),
    );
  }

  Widget _buildListView(PagingState state, VoidCallback fetchNextPage) {
    return PagedListView.separated(
      state: state,
      fetchNextPage: fetchNextPage,
      physics: widget.physics ?? const BouncingScrollPhysics(),
      padding:
          widget.padding ??
          const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      shrinkWrap: widget.shrinkWrap ?? true,
      builderDelegate: PagedChildBuilderDelegate<T>(
        itemBuilder: (context, item, index) =>
            widget.itemBuilder(context, item, index),
        firstPageProgressIndicatorBuilder: (context) =>
            widget.placeHolderWidget,
        newPageProgressIndicatorBuilder: (context) =>
            const Center(child: CircularProgressIndicator()),
        noItemsFoundIndicatorBuilder: (context) =>
            widget.noItemsFound ?? const Center(child: Text('No items found')),
        noMoreItemsIndicatorBuilder: (context) =>
            Center(child: Text(widget.noMoreItemsText ?? 'No more data.')),
      ),
      separatorBuilder:
          widget.separatorBuilder ??
          (context, index) => const SizedBox(height: 12),
    );
  }
}
