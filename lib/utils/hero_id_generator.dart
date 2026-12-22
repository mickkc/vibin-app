import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

class HeroIdGenerator {

  static int _counter = 0;

  static String getHeroId() {
    return "hero-${_counter++}";
  }

  static String? getHeroIdFromParameters(BuildContext context, { String? suffix }) {
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      final params = router.state.extra;

      if (params is Map) {
        final param = params["heroId"];
        if (param == null) return null;
        if (suffix == null) return param;
        return "$param-$suffix";
      }
      else return null;
    }
    else return null;
  }
}
