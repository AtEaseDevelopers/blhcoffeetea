import 'package:ice/domain/enum/app_type.dart';
import 'package:ice/utils/environment.dart';

class EnvironmentImpl extends IEnvironment {

  final Map<String, AppType> allApp = {
    "ice": AppType.ice,
    "abice": AppType.abice,
  };

  @override
  String get baseUrl => const String.fromEnvironment("BASE_URL");

  @override
  AppType get currentApp {
    String type = const String.fromEnvironment("APP_TYPE");
    if (allApp.containsKey(type)) {
      return allApp[type]!;
    }
    return AppType.unknown;
  }


  @override
  bool isOneOfTheApp(List<AppType> apps) {
    return apps.contains(currentApp);
  }
}
