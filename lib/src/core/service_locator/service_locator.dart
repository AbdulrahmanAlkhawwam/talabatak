import 'package:get_it/get_it.dart';

import 'auth_services.dart';
import 'cart_services.dart';
import 'core_services.dart';
import 'favorite_services.dart';
import 'order_services.dart';
import 'product_services.dart';
import 'search_services.dart';
import 'settings_services.dart';
import 'shop_services.dart';
import 'user_services.dart';

final sl = GetIt.instance;

Future<void> initializeApp() async {
  await initializeCoreServices(sl);
  initializeAuthServices(sl);
  initializeUserServices(sl);
  initializeSettingsServices(sl);
  initializeShopServices(sl);
  initializeProductServices(sl);
  initializeSearchServices(sl);
  initializeCartServices(sl);
  initializeFavoriteServices(sl);
  initializeOrderServices(sl);
}
