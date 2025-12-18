import 'package:flutter/material.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

typedef GetPagingController<T> =
    Function(PagingController<int, T> pagingController);

class PagedListViewWidget<T> extends StatefulWidget {
  const PagedListViewWidget({
    super.key,
    required this.itemBuilder,
    required this.placeHolderWidget,
    required this.onFetchData,
    this.physics,
    this.padding,
    this.noMoreItemsText,
    this.noItemsFound,
    this.shrinkWrap,
    this.getPagingController,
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

  @override
  State<PagedListViewWidget<T>> createState() => _PagedListViewWidgetState<T>();
}

class _PagedListViewWidgetState<T> extends State<PagedListViewWidget<T>> {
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
        return PagedListView.separated(
          state: state,
          fetchNextPage: fetchNextPage,
          physics: widget.physics ?? const BouncingScrollPhysics(),
          padding: widget.padding ?? .symmetric(horizontal: 16, vertical: 16),
          shrinkWrap: true,
          builderDelegate: PagedChildBuilderDelegate<T>(
            itemBuilder: (context, item, index) =>
                widget.itemBuilder(context, item, index),
            // firstPageProgressIndicatorBuilder: (context) =>
            //     Skeletonizer(child: widget.placeHolderWidget),
            // newPageProgressIndicatorBuilder: (context) =>
            //     Skeletonizer(child: widget.placeHolderWidget),
            // noItemsFoundIndicatorBuilder: (context) =>
            //     widget.noItemsFound ?? const EmptyStateWidget(),
            noMoreItemsIndicatorBuilder: (context) =>
                Center(child: Text(widget.noMoreItemsText ?? 'No more data.')),
            // firstPageErrorIndicatorBuilder: (context) => Row(
            //   children: [
            //     Text(
            //       LocaleKeys.someThingWentWrong,
            //       style: textTheme.labelLarge,
            //     ),
            //     Text(
            //       LocaleKeys.tryAgain,
            //       style: textTheme.labelLarge?.copyWith(
            //         color: AppColors.primaryColor,
            //       ),
            //     ).onTap(() => _pagingController.refresh()),
            //   ],
            // ),
            // newPageErrorIndicatorBuilder: (context) => Row(
            //   children: [
            //     Text(
            //       LocaleKeys.someThingWentWrong,
            //       style: textTheme.labelLarge,
            //     ),
            //     TextViewWidget(
            //       LocaleKeys.tryAgain,
            //       style: textTheme.labelLarge?.copyWith(
            //         color: AppColors.primaryColor,
            //       ),
            //     ),
            //   ],
            // ),
          ),
          separatorBuilder: (context, index) => SizedBox(height: 12),
        );
      },
    );
  }
}
