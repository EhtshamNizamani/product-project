import 'package:get_it/get_it.dart';
import 'package:zyneventures/data/repositories/auth_repository.dart';
import 'package:zyneventures/data/repositories/product_repository.dart';
import 'package:zyneventures/viewmodels/auth_viewmodel.dart';
import 'package:zyneventures/viewmodels/product_viewmodel.dart';

// Create an instance of GetIt
final GetIt locator = GetIt.instance;

// This function registers all our dependencies
void setupLocator() {
  // SERVICES & REPOSITORIES (Lazy Singletons)
  // They are created only once when they are first needed.
  locator.registerLazySingleton<AuthRepository>(() => AuthRepository());
  locator.registerLazySingleton<ProductRepository>(() => ProductRepository());

  // VIEWMODELS (Factories)
  // A new instance is created every time it's requested.
  // This is good for ViewModels to ensure a fresh state for each view.
  locator.registerFactory<AuthViewModel>(() => AuthViewModel(authRepository: locator<AuthRepository>()));
  locator.registerFactory<ProductViewModel>(() => ProductViewModel(productRepository: locator<ProductRepository>()));
}