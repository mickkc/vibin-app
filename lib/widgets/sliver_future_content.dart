import 'package:material_ui/material_ui.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:vibin_app/l10n/app_localizations.dart';

class SliverFutureContent<T> extends StatelessWidget {
  final Future<T> future;
  final Widget Function(BuildContext context, T data) builder;
  final bool Function(T data)? hasData;
  final T Function()? mockData;
  final Widget? emptyWidget;
  final Widget? loadingWidget;
  final Widget? errorWidget;

  const SliverFutureContent({
    super.key,
    required this.future,
    required this.builder,
    this.hasData,
    this.mockData,
    this.emptyWidget,
    this.loadingWidget,
    this.errorWidget,
  });

  @override
  Widget build(BuildContext context) {

    final theme = Theme.of(context);
    final lm = AppLocalizations.of(context)!;

    return FutureBuilder<T>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {

          if (mockData != null) {
            return SliverSkeletonizer(
              child: builder(context, mockData!())
            );
          }

          return SliverToBoxAdapter(
            child: loadingWidget ??
                const Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return SliverToBoxAdapter(
            child: errorWidget ??
              Center(
                child: Text(
                  '${lm.dialog_error}: ${snapshot.error}',
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
          );
        }

        if (snapshot.hasData) {
          final data = snapshot.data as T;

          if (hasData != null && !hasData!(data)) {
            return SliverToBoxAdapter(
              child: emptyWidget ?? Center(child: Text(lm.section_no_data)),
            );
          }

          return builder(context, data);
        }

        return SliverToBoxAdapter(
          child: emptyWidget ?? Center(child: Text(lm.section_no_data)),
        );
      },
    );
  }
}