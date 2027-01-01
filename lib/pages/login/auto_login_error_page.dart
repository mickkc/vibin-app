import 'package:flutter/services.dart';
import 'package:flutter_m3shapes_extended/flutter_m3shapes_extended.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vibin_app/api/exceptions/error_info.dart';
import 'package:vibin_app/auth/auth_state.dart';
import 'package:vibin_app/l10n/app_localizations.dart';
import 'package:vibin_app/main.dart';
import 'package:vibin_app/utils/error_handler.dart';

import '../../auth/auto_login_result.dart';

class AutoLoginErrorPage extends StatefulWidget {
  const AutoLoginErrorPage({super.key});

  @override
  State<AutoLoginErrorPage> createState() => _AutoLoginErrorPageState();
}

class _AutoLoginErrorPageState extends State<AutoLoginErrorPage> {
  final _authState = getIt<AuthState>();
  late var _autoLoginResult = _authState.autoLoginResult;

  late final _router = GoRouter.of(context);
  late final _lm = AppLocalizations.of(context)!;

  late final _cs = ColorScheme.of(context);

  void _retry() async {
    final result = await _authState.tryAutoLogin();
    _setAutoLoginResult(result);
    if (!result.isError()) {
      _authState.clearAutoLoginResult();
      _router.replace('/home');
    }
  }

  void _reconnect() async {
    await _authState.logout();
    _router.replace('/login');
  }

  void _quit() {
    SystemNavigator.pop();
  }

  void _setAutoLoginResult(AutoLoginResult? result) {
    setState(() {
      _autoLoginResult = result;
    });
  }

  void _performAction(ErrorInfoActionType type) {
    switch (type) {
      case ErrorInfoActionType.retry:
        _retry();
        break;
      case ErrorInfoActionType.reconnect:
        _reconnect();
        break;
      case ErrorInfoActionType.showError:
        ErrorHandler.showErrorDialog(context, _lm.dialog_error_generic_message, error: _autoLoginResult?.error);
        break;
      case ErrorInfoActionType.quit:
        _quit();
        break;
    }
  }

  @override
  Widget build(BuildContext context) {

    final info = getErrorInfo(context, _autoLoginResult?.error);

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 500),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          spacing: 16,
          children: [
            M3EContainer.pill(
              width: 128,
              height: 128,
              color: _cs.surfaceContainerHigh,
              child: Icon(
                info.icon,
                size: 64,
                color: _cs.primary,
              )
            ),
            Text(
              info.message,
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            Text(
              info.description,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              spacing: 8,
              children: info.actions.map((a) => ElevatedButton(
                onPressed: () => _performAction(a.action),
                style: a.primary ? FilledButton.styleFrom(backgroundColor: _cs.primary, foregroundColor: _cs.onPrimary) : ElevatedButton.styleFrom(),
                child: Text(a.title),
              )).toList(),
            )
          ],
        ),
      ),
    );
  }
}
