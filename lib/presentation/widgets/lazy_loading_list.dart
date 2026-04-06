import 'package:flutter/material.dart';

class LazyLoadingList extends StatefulWidget {
  final int itemCount;
  final bool isLoading;
  final bool hasMore;
  final Future<void> Function() onLoadMore;
  final Widget Function(BuildContext, int) itemBuilder;
  final Widget? loadingIndicator;
  final EdgeInsetsGeometry padding;

  const LazyLoadingList({
    super.key,
    required this.itemCount,
    required this.isLoading,
    required this.hasMore,
    required this.onLoadMore,
    required this.itemBuilder,
    this.loadingIndicator,
    this.padding = const EdgeInsets.all(10),
  });

  @override
  State<LazyLoadingList> createState() => _LazyLoadingListState();
}

class _LazyLoadingListState extends State<LazyLoadingList> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // إعداد مستشعر التمرير (Scroll Listener) بصرامة
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    // إذا اقترب المستخدم من نهاية القائمة بمسافة 200 بكسل ولم نكن في حالة تحميل حالياً
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        !widget.isLoading &&
        widget.hasMore) {
      widget.onLoadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      controller: _scrollController,
      padding: widget.padding,
      // إضافة 1 للطول الإجمالي لعرض مؤشر التحميل في الأسفل
      itemCount: widget.itemCount + (widget.hasMore ? 1 : 0),
      // تحسين الأداء بجعل التطبيق يحمل فقط الجزء الظاهر + مساحة تخزين مؤقت بسيطة
      cacheExtent: 500, 
      itemBuilder: (context, index) {
        if (index < widget.itemCount) {
          // عرض العنصر العادي (بطاقة المنتج أو الخانة)
          return widget.itemBuilder(context, index);
        } else {
          // عرض مؤشر التحميل في نهاية القائمة عند طلب المزيد من البيانات
          return Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: widget.loadingIndicator ??
                  const CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.teal),
                  ),
            ),
          );
        }
      },
    );
  }
}