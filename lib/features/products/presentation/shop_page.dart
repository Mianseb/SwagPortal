import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:swagportal/app/app_router.dart';
import 'package:swagportal/core/theme/app_colors.dart';
import 'package:swagportal/core/theme/app_radius.dart';
import 'package:swagportal/core/theme/app_spacing.dart';
import 'package:swagportal/core/theme/app_text_styles.dart';
import 'package:swagportal/core/widgets/app_widgets.dart';
import 'package:swagportal/features/catalog/domain/product.dart';
import 'package:swagportal/features/catalog/presentation/catalog_bloc.dart';
import 'package:swagportal/l10n/app_strings.dart';

class ShopPage extends StatefulWidget {
  const ShopPage({super.key});

  @override
  State<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends State<ShopPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppTopBar(
      title: context.tr('Swag Shop'),
      actions: [
        Badge(
          label: const Text('2'),
          child: IconButton(
            onPressed: () => context.push(AppRoutes.cart),
            tooltip: context.tr('Open cart'),
            icon: const Icon(Icons.shopping_bag_outlined),
          ),
        ),
      ],
    ),
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.xs,
            AppSpacing.md,
            AppSpacing.xs,
          ),
          child: AppSearchField(
            controller: _searchController,
            hintText: context.tr('Search for products, e.g. backpack, bottle...'),
            onChanged: (value) =>
                context.read<CatalogBloc>().add(CatalogSearchChanged(value)),
          ),
        ),
        const _CategorySelector(),
        Expanded(
          child: BlocBuilder<CatalogBloc, CatalogState>(
            buildWhen: (previous, current) => previous != current,
            builder: (context, state) {
              if (state is CatalogLoading) return const _ShopSkeleton();
              if (state is CatalogFailure) {
                return ErrorState(
                  message: state.message,
                  onRetry: () =>
                      context.read<CatalogBloc>().add(CatalogStarted()),
                );
              }
              if (state is! CatalogSuccess || state.products.isEmpty) {
                return EmptyState(
                  title: context.tr('No products found'),
                  message: context.tr('Try a different search or category.'),
                );
              }
              return CustomScrollView(
                slivers: [
                  const SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.xs,
                      AppSpacing.md,
                      AppSpacing.sm,
                    ),
                    sliver: SliverToBoxAdapter(child: _ShopSectionTitle()),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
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
                                crossAxisSpacing: AppSpacing.sm,
                                mainAxisSpacing: AppSpacing.sm,
                                childAspectRatio: .82,
                              ),
                          itemCount: state.products.length,
                          itemBuilder: (context, index) {
                            final product = state.products[index];
                            return _ShopProductCard(
                              key: ValueKey(product.id),
                              product: product,
                            );
                          },
                        );
                      },
                    ),
                  ),
                  const SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.md,
                      AppSpacing.md,
                      AppSpacing.xxl,
                    ),
                    sliver: SliverToBoxAdapter(child: _NewArrivalsBanner()),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    ),
  );
}

class _ShopSectionTitle extends StatelessWidget {
  const _ShopSectionTitle();
  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(context.tr('Featured'), style: AppTextStyles.title),
      TextButton(onPressed: () {}, child: Text(context.tr('See all'))),
    ],
  );
}

class _CategorySelector extends StatelessWidget {
  const _CategorySelector();

  @override
  Widget build(BuildContext context) =>
      BlocSelector<CatalogBloc, CatalogState, String?>(
        selector: (state) => state is CatalogSuccess ? state.category : null,
        builder: (context, selected) {
          const categories = <String?>[
            null,
            'Apparel',
            'Accessories',
            'Home & Living',
            'Tech',
          ];
          return SizedBox(
            height: 48,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (_, index) =>
                  const SizedBox(width: AppSpacing.xs),
              itemBuilder: (context, index) {
                final category = categories[index];
                return ChoiceChip(
                  selected: selected == category,
                  label: Text(context.tr(category ?? 'All')),
                  onSelected: (_) => context.read<CatalogBloc>().add(
                    CatalogCategoryChanged(category),
                  ),
                );
              },
            ),
          );
        },
      );
}

class _ShopProductCard extends StatelessWidget {
  const _ShopProductCard({required this.product, super.key});
  final Product product;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '${product.name}, ${product.points} points',
    child: InkWell(
      onTap: () => context.push(AppRoutes.product, extra: product),
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xs),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          color: context.colors.background,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: Hero(
                          tag: 'product-${product.id}',
                          child: ProductArtwork(productId: product.id),
                        ),
                      ),
                    ),
                    Positioned(
                      top: AppSpacing.xxs,
                      right: AppSpacing.xxs,
                      child: IconButton(
                        onPressed: () {},
                        tooltip: 'Favorite ${product.name}',
                        icon: const Icon(
                          Icons.favorite_border_rounded,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                product.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.label,
              ),
              Text(
                '${product.points} pts',
                style: AppTextStyles.label.copyWith(color: AppColors.orange),
              ),
              const SizedBox(height: AppSpacing.xxs),
            ],
          ),
        ),
      ),
    ),
  );
}

class _NewArrivalsBanner extends StatelessWidget {
  const _NewArrivalsBanner();

  @override
  Widget build(BuildContext context) => Container(
    height: 74,
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [AppColors.navy2, AppColors.navy3],
      ),
      borderRadius: BorderRadius.circular(AppRadius.lg),
    ),
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
    child: Row(
      children: [
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.tr('New Arrivals'),
                style: AppTextStyles.title.copyWith(color: AppColors.white),
              ),
              Text(
                context.tr('Check out the latest swag items'),
                style: AppTextStyles.caption.copyWith(color: AppColors.white),
              ),
            ],
          ),
        ),
        Container(
          width: 36,
          height: 36,
          decoration: const BoxDecoration(
            color: AppColors.white,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.arrow_forward_rounded, color: AppColors.navy),
        ),
      ],
    ),
  );
}

class _ShopSkeleton extends StatelessWidget {
  const _ShopSkeleton();

  @override
  Widget build(BuildContext context) => GridView.builder(
    padding: const EdgeInsets.all(AppSpacing.md),
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 2,
      crossAxisSpacing: AppSpacing.sm,
      mainAxisSpacing: AppSpacing.sm,
      childAspectRatio: .82,
    ),
    itemCount: 4,
    itemBuilder: (_, index) => const Card(
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.xs),
        child: Column(
          children: [
            Expanded(child: SkeletonBox(height: double.infinity)),
            SizedBox(height: AppSpacing.xs),
            SkeletonBox(width: 120, height: 14),
            SizedBox(height: AppSpacing.xxs),
            SkeletonBox(width: 55, height: 12),
          ],
        ),
      ),
    ),
  );
}
