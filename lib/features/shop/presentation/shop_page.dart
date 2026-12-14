import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:swagportal/app/app_router.dart';
import 'package:swagportal/core/theme/app_colors.dart';
import 'package:swagportal/core/theme/app_radius.dart';
import 'package:swagportal/core/theme/app_spacing.dart';
import 'package:swagportal/core/theme/app_text_styles.dart';
import 'package:swagportal/core/widgets/app_widgets.dart';
import 'package:swagportal/features/cart/presentation/cart_cubit.dart';
import 'package:swagportal/features/catalog/presentation/catalog_bloc.dart';
import 'package:swagportal/features/favorites/presentation/favorite_button.dart';
import 'package:swagportal/l10n/app_strings.dart';

class ShopPage extends StatefulWidget {
  const ShopPage({super.key});

  @override
  State<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends State<ShopPage> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => StatusBarStyle(
    lightIcons: Theme.of(context).brightness == Brightness.dark,
    child: Column(
      children: [
        DarkHeader(
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      context.tr('Swag Shop'),
                      style: AppTextStyles.headline.copyWith(
                        color: context.colors.onCard,
                      ),
                    ),
                  ),
                  const _CartButton(),
                ],
              ),
              const SizedBox(height: 14),
              AppSearchField(
                controller: _search,
                hintText: context.tr('Search for products, e.g. backpack, bottle...'),
                onChanged: (value) => context.read<CatalogBloc>().add(
                  CatalogSearchChanged(value),
                ),
              ),
            ],
          ),
        ),
        const _CategoryChips(),
        Expanded(
          child: BlocBuilder<CatalogBloc, CatalogState>(
            builder: (context, state) => switch (state) {
              CatalogLoading() => const _ProductSkeletonGrid(),
              CatalogFailure(:final message) => ErrorState(
                message: message,
                onRetry: () =>
                    context.read<CatalogBloc>().add(CatalogStarted()),
              ),
              CatalogSuccess(:final products) when products.isEmpty =>
                EmptyState(
                  title: context.tr('No products found'),
                  message: context.tr('Try a different search or category.'),
                  icon: Icons.search_off_rounded,
                ),
              CatalogSuccess(:final products) => CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                    sliver: SliverToBoxAdapter(
                      child: SectionHeader(
                        title: context.tr('Featured'),
                        actionLabel: context.tr('See all'),
                        onAction: () => context.read<CatalogBloc>().add(
                          const CatalogCategoryChanged(null),
                        ),
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                    sliver: SliverLayoutBuilder(
                      builder: (context, gridConstraints) {
                        final columns = gridConstraints.crossAxisExtent >= 700
                            ? 4
                            : gridConstraints.crossAxisExtent >= 480
                            ? 3
                            : 2;
                        return SliverGrid.builder(
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: columns,
                                mainAxisSpacing: 14,
                                crossAxisSpacing: 14,
                                childAspectRatio: .8,
                              ),
                          itemCount: products.length,
                          itemBuilder: (context, index) {
                            final product = products[index];
                            return ProductCard(
                              key: ValueKey(product.id),
                              product: product,
                              favorite: FavoriteButton(productId: product.id),
                              onTap: () => context.push(
                                AppRoutes.product,
                                extra: product,
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                  const SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      20,
                      16,
                      20,
                      AppSpacing.navClearance,
                    ),
                    sliver: SliverToBoxAdapter(child: _NewArrivalsBanner()),
                  ),
                ],
              ),
            },
          ),
        ),
      ],
    ),
  );
}

class _CartButton extends StatelessWidget {
  const _CartButton();

  @override
  Widget build(BuildContext context) => BlocSelector<CartCubit, CartState, int>(
    selector: (state) => state.count,
    builder: (context, count) => IconButton(
      onPressed: () => context.push(AppRoutes.cart),
      tooltip: '${context.tr('Open cart')} ($count)',
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text('$count'),
        backgroundColor: AppColors.orange,
        textColor: AppColors.navy,
        child: Icon(Icons.shopping_cart_outlined, color: context.colors.onCard),
      ),
    ),
  );
}

class _CategoryChips extends StatelessWidget {
  const _CategoryChips();

  static const _categories = <String?>[
    null,
    'Apparel',
    'Accessories',
    'Home & Living',
    'Tech',
  ];

  @override
  Widget build(
    BuildContext context,
  ) => BlocSelector<CatalogBloc, CatalogState, String?>(
    selector: (state) => state is CatalogSuccess ? state.category : null,
    builder: (context, selected) => SizedBox(
      height: 52,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isSelected = category == selected;
          return Semantics(
            button: true,
            selected: isSelected,
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadius.pill),
              onTap: () => context.read<CatalogBloc>().add(
                CatalogCategoryChanged(category),
              ),
              child: Container(
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.navy : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  border: Border.all(
                    color: isSelected ? AppColors.navy : context.colors.border,
                  ),
                ),
                child: Text(
                  context.tr(category ?? 'All'),
                  style: AppTextStyles.labelSmall.copyWith(
                    color: isSelected ? AppColors.white : context.colors.text,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    ),
  );
}

class _NewArrivalsBanner extends StatelessWidget {
  const _NewArrivalsBanner();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      gradient: const LinearGradient(
        colors: [AppColors.navy, Color(0xFF3A2A1E)],
      ),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.tr('New Arrivals'),
                style: AppTextStyles.title.copyWith(color: AppColors.orange),
              ),
              const SizedBox(height: 2),
              Text(
                context.tr('Check out the latest swag items'),
                style: AppTextStyles.caption.copyWith(color: AppColors.white),
              ),
            ],
          ),
        ),
        Container(
          width: 32,
          height: 32,
          decoration: const BoxDecoration(
            color: AppColors.white,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.chevron_right_rounded, color: AppColors.navy),
        ),
      ],
    ),
  );
}

class _ProductSkeletonGrid extends StatelessWidget {
  const _ProductSkeletonGrid();

  @override
  Widget build(BuildContext context) => GridView.builder(
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 2,
      mainAxisSpacing: 14,
      crossAxisSpacing: 14,
      childAspectRatio: .8,
    ),
    itemCount: 4,
    itemBuilder: (_, _) => const SkeletonBox(height: 200, radius: AppRadius.lg),
  );
}
