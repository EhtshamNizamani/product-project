import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:zyneventures/config/app_colors.dart';
import 'package:zyneventures/core/widgets/custom_text_widget.dart';
import 'package:zyneventures/core/widgets/product_skeleton_loader.dart';
import 'package:zyneventures/viewmodels/auth_viewmodel.dart';
import 'package:zyneventures/viewmodels/product_viewmodel.dart';
import 'package:zyneventures/views/product/add_edit_product_view.dart';
import 'package:zyneventures/views/product/widgets/product_card.dart';

class ProductListViewBody extends StatefulWidget {
  const ProductListViewBody({super.key});

  @override
  State<ProductListViewBody> createState() => _ProductListViewBodyState();
}

class _ProductListViewBodyState extends State<ProductListViewBody> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    // Infinite Scroll Listener
    _scrollController.addListener(() {
      final viewModel = context.read<ProductViewModel>();
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        viewModel.fetchMoreProducts();
      }
    });

    // Fetch initial products (if not already)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductViewModel>().fetchInitialProducts();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// 🔹 Pull to refresh logic
  Future<void> _onRefresh() async {
    await context.read<ProductViewModel>().refreshProducts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const CustomTextWidget(text:"Products"),
      actions: [IconButton(onPressed: (){
        context.read<AuthViewModel>().signOut();
      }, icon: Icon(Icons.logout_outlined))],
      ),
      body: Consumer<ProductViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.isInitialLoading) {
            return const ProductSkeletonLoader();
          }

          if (viewModel.products.isEmpty) {
            return RefreshIndicator(
              onRefresh: _onRefresh,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 200),
                  Center(
                    child: CustomTextWidget(
                      text: "No product found.",
                      fontWeight: FontWeight.w500,
                      color: AppColors.buttonDisable,
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _onRefresh,
            child: GridView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(8),
              physics: const AlwaysScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 0.8,
              ),
              itemCount: viewModel.products.length +
                  (viewModel.hasMoreProducts ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == viewModel.products.length) {
                  return const Center(child: CircularProgressIndicator());
                }
                final product = viewModel.products[index];
                return ProductCard(product: product);
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddEditProductView()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}
