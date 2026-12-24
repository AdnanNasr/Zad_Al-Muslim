import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:zad_al_muslim/core/constants/enums/my_enums.dart';
import 'package:zad_al_muslim/core/extensions/color_ext.dart';
import 'package:zad_al_muslim/features/hadith/presentation/providers/hadith_provider.dart';
import 'package:zad_al_muslim/features/hadith/presentation/widgets/filter_container.dart';
import 'package:zad_al_muslim/features/hadith/presentation/widgets/hadith_search_bar.dart';
import 'package:zad_al_muslim/features/hadith/presentation/widgets/hadith_card.dart';
import 'package:zad_al_muslim/features/hadith/presentation/widgets/hadith_modal_bottom.dart';

class HadithTab extends ConsumerStatefulWidget {
  const HadithTab({super.key});

  @override
  ConsumerState<HadithTab> createState() => _HadithTabState();
}

class _HadithTabState extends ConsumerState<HadithTab> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey<HadithSearchBarState> _searchBarKey =
      GlobalKey<HadithSearchBarState>();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(hadithProvider.notifier).loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final hadithState = ref.watch(hadithProvider);
    final notifier = ref.watch(hadithProvider.notifier);

    // Smart Tags list defined by user
    final smartTags = [
      SahihBukhariBook.belief, // الإيمان
      SahihBukhariBook.salat, // الصلاة
      SahihBukhariBook.knowledge, // العلم
      SahihBukhariBook.salesAndTrade, // البيوع
      SahihBukhariBook.adab, // الأدب
      SahihBukhariBook.riqaq, // الرقاق
      SahihBukhariBook.invocations, // الدعوات
      SahihBukhariBook.tawheel, // التوحيد
    ];

    return Padding(
      padding: EdgeInsets.fromLTRB(14.w, 10.h, 14.w, 0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          // Search Bar
          HadithSearchBar(key: _searchBarKey),
          SizedBox(height: 2.h),
          // Smart Tags
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: 38.h),
            child: AnimationLimiter(
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: smartTags.length,
                separatorBuilder: (context, index) => SizedBox(width: 8.w),
                itemBuilder: (context, index) {
                  final tag = smartTags[index];
                  final isSelected = notifier.currentBookNumber == tag.id;
                  return AnimationConfiguration.staggeredList(
                    position: index,
                    duration: const Duration(milliseconds: 700),
                    child: SlideAnimation(
                      horizontalOffset: 40,
                      curve: Curves.ease,
                      child: FadeInAnimation(
                        child: ChoiceChip(
                          backgroundColor: context.color.surface,
                          selectedColor: context.color.tertiaryContainer,
                          side: BorderSide(
                            color: isSelected
                                ? context.color.tertiary
                                : context.color.outlineVariant,
                          ),
                          label: Text(
                            tag.arabicName,
                            style: TextStyle(
                              fontFamily: "Cairo",
                              fontSize: 13.sp,
                              color: isSelected
                                  ? context.color.onTertiaryContainer
                                  : context.color.onSurfaceVariant,
                            ),
                          ),
                          checkmarkColor: context.color.onTertiaryContainer,
                          selected: isSelected,
                          onSelected: (selected) {
                            ref
                                .read(hadithProvider.notifier)
                                .setBook(selected ? tag.id : null);
                          },
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          SizedBox(height: 10.h),

          // Filters and Search (Future)
          Row(
            children: [
              const BookFilterContainer(
                title: "الكتاب",
                iconData: Icons.book_outlined,
                // color: context.color.primary,
              ),
              const Spacer(),
              if (!notifier.isFilterEmpty)
                clearAllFilters(context: context, ref: ref),
            ],
          ),

          SizedBox(height: 8.h),

          Expanded(
            child: hadithState.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(
                child: Text(
                  "خطأ في تحميل الأحاديث: $err",
                  style: TextStyle(fontSize: 16.sp, fontFamily: "Cairo"),
                ),
              ),
              data: (hadiths) {
                if (hadiths.isEmpty) {
                  return const _EmptyHadiths();
                }

                return Scrollbar(
                  controller: _scrollController,
                  thumbVisibility: false,
                  radius: const Radius.circular(24),

                  child: AnimationLimiter(
                    child: ListView.builder(
                      controller: _scrollController,
                      padding: EdgeInsets.only(top: 6.h, bottom: 24.h),
                      itemCount: hadiths.length + (notifier.hasMore ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == hadiths.length) {
                          return Padding(
                            padding: EdgeInsets.symmetric(vertical: 16.h),
                            child: const Center(
                              child: CircularProgressIndicator(),
                            ),
                          );
                        }

                        final hadith = hadiths[index];
                        return AnimationConfiguration.staggeredList(
                          duration: const Duration(milliseconds: 700),
                          position: index,
                          child: SlideAnimation(
                            verticalOffset: 40,
                            child: FadeInAnimation(
                              child: HadithCard(
                                hadith: hadith,
                                index: index,
                                onTap: () {
                                  showModalBottomSheet(
                                    context: context,
                                    isDismissible: true,
                                    enableDrag: true,
                                    showDragHandle: false,
                                    useSafeArea: true,
                                    isScrollControlled: true,
                                    backgroundColor: Colors.transparent,
                                    builder: (context) =>
                                        HadithModalBottom(hadith: hadith),
                                  );
                                },
                                onToggleFavorite: () async {
                                  await ref
                                      .read(hadithProvider.notifier)
                                      .toggleIsFeatured(hadith);
                                },
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget clearAllFilters({
    required BuildContext context,
    required WidgetRef ref,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 4.h),
      child: InkWell(
        borderRadius: BorderRadius.circular(12.r),
        onTap: () {
          ref.read(hadithProvider.notifier).clearFilters();
          _searchBarKey.currentState?.clearText();

          setState(() {});
        },
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.error.withValues(alpha: .1),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: Theme.of(context).colorScheme.error.withValues(alpha: .2),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.filter_alt_off_outlined,
                size: 18.sp,
                color: Theme.of(context).colorScheme.error,
              ),
              SizedBox(width: 8.w),
              Text(
                "حذف الفلاتر",
                style: TextStyle(
                  fontSize: 12.sp,
                  fontFamily: "Cairo",
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyHadiths extends StatelessWidget {
  const _EmptyHadiths();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(28.r),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(18.r),
              decoration: BoxDecoration(
                color: scheme.tertiaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.search_off_rounded,
                size: 38.sp,
                color: scheme.onTertiaryContainer,
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              'لا توجد نتائج مطابقة',
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 17.sp,
                fontWeight: FontWeight.w800,
                color: scheme.onSurface,
              ),
            ),
            SizedBox(height: 5.h),
            Text(
              'جرّب تغيير عبارة البحث أو إزالة بعض الفلاتر.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 12.sp,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
