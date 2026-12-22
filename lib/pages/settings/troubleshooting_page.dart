import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:vibin_app/api/api_manager.dart';
import 'package:vibin_app/auth/auth_state.dart';
import 'package:vibin_app/dtos/success.dart';
import 'package:vibin_app/dtos/troubleshooting_check.dart';
import 'package:vibin_app/main.dart';
import 'package:vibin_app/pages/column_page.dart';
import 'package:vibin_app/utils/dialogs.dart';
import 'package:vibin_app/utils/error_handler.dart';
import 'package:vibin_app/widgets/future_content.dart';
import 'package:vibin_app/widgets/settings/settings_title.dart';
import 'package:vibin_app/ws/websocket_awaiter.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../../l10n/app_localizations.dart';
import '../../utils/url_utils.dart';

class TroubleshootingPage extends StatefulWidget {

  const TroubleshootingPage({ super.key });

  @override
  State<StatefulWidget> createState() => _TroubleshootingPageState();
}

class _WebsocketFrame {
  final bool fromServer;
  final String content;

  const _WebsocketFrame({ required this.fromServer, required this.content });
}

class _TroubleshootingPageState extends State<TroubleshootingPage> {

  final _apiManager = getIt<ApiManager>();
  final _authState = getIt<AuthState>();
  late final _lm = AppLocalizations.of(context)!;
  late var _checksFuture = _apiManager.service.getTroubleshootingStatus(_lm.language_code);
  late final _mailSupportedFuture = _apiManager.service.isMailSupported();

  final TextEditingController _emailTextController = TextEditingController();

  final List<_WebsocketFrame> _wsFrames = [];
  bool _checkingWs = false;
  bool _sendingTestMail = false;

  @override
  void dispose() {
    _emailTextController.dispose();
    super.dispose();
  }

  Widget _getStatusIcon(String state) {
    switch (state) {
      case "Success":
        return Icon(Icons.check_circle, color: Colors.green);
      case "Warning":
        return Icon(Icons.warning, color: Colors.yellow);
      case "Info":
        return Icon(Icons.info, color: Colors.lightBlue);
      case "Error":
        return Icon(Icons.error, color: Colors.red);
      default:
        return Icon(Icons.question_mark);
    }
  }

  Future<void> _rerunCheck(String id) async {
    try {
      final check = await _apiManager.service.runStatusChecker(id, _lm.language_code);
      final updated = (await _checksFuture).map((c) {
        if (c.id == check.id) {
          c.state = check.state;
          c.message = check.message;
        }
        return c;
      }).toList();

      setState(() {
        _checksFuture = Future.value(updated);
      });
    }
    catch (e, st) {
      if (!mounted) return;
      ErrorHandler.showErrorDialog(context, _lm.settings_troubleshooting_rerun_check_error, error: e, stackTrace: st);
    }
  }

  Future<void> _sendTestMail() async {
    if (_sendingTestMail) return;

    final address = _emailTextController.text;

    if (address.isEmpty && (_authState.user?.email == null || _authState.user!.email!.isEmpty)) {
      await Dialogs.showInfoDialog(context, _lm.settings_troubleshooting_test_mail_no_address);
      return;
    }

    setState(() {
      _sendingTestMail = true;
    });

    try {
      await _apiManager.service.sendTestEmail(address);
      if (mounted) {
        Dialogs.showInfoDialog(context, _lm.settings_troubleshooting_test_mail_success);
      }
    }
    catch (e, st) {
      if (!mounted) return;
      ErrorHandler.showErrorDialog(context, _lm.settings_troubleshooting_test_mail_error, error: e, stackTrace: st);
    }
    finally {
      setState(() {
        _sendingTestMail = false;
      });
    }
  }

  Future<void> _testWebSockets() async {

    StreamSubscription? sub;
    WebSocketChannel? channel;

    if (_checkingWs) return;
    try {
      setState(() {
        _checkingWs = true;
        _wsFrames.clear();
      });
      channel = WebSocketChannel.connect(
        Uri.parse(UrlUtils.getWsUrl("api/troubleshooting/ws")),
      );
      await channel.ready;

      final awaiter = WebsocketAwaiter();
      sub = channel.stream.listen(
        awaiter.onMessage,
        onError: awaiter.onError,
        onDone: awaiter.onDone,
      );

      for (var i = 0; i < 5; i++) {
        if (i > 0) await Future.delayed(Duration(seconds: 1));
        if (!mounted) return;

        if (channel.closeReason != null || channel.closeCode != null) {
          final errorMessage = "${_lm.settings_troubleshooting_test_websockets_connection_closed} - ${channel.closeCode}: ${channel.closeReason}";
          setState(() {
            _wsFrames.add(_WebsocketFrame(fromServer: true, content: errorMessage));
          });
          throw errorMessage;
        }

        final content = "${i + 1} / 5";
        channel.sink.add(content);
        setState(() {
          _wsFrames.add(_WebsocketFrame(fromServer: false, content: content));
        });
        final reply = await awaiter.nextMessage();
        if (!mounted) break;
        setState(() {
          _wsFrames.add(_WebsocketFrame(fromServer: true, content: reply.toString()));
        });
      }

      if (!mounted) return;
      Dialogs.showInfoDialog(context, _lm.settings_troubleshooting_test_websockets_success);
    }
    catch (e, st) {
      if (!mounted) return;
      ErrorHandler.showErrorDialog(context, _lm.settings_troubleshooting_test_websockets_error, error: e, stackTrace: st);
    }
    finally {
      try { await sub?.cancel(); } catch (_) {}
      try { await channel?.sink.close(); } catch (_) {}

      if (mounted) {
        setState(() {
          _checkingWs = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ColumnPage(
      children: [
        SettingsTitle(
          title: _lm.settings_troubleshooting_title,
          icon: Icons.troubleshoot,
          heroTag: "settings-server-troubleshooting",
        ),
        FutureContent(
          future: _checksFuture,
          mockData: () => List.filled(14, TroubleshootingCheck(
            id: BoneMock.name,
            name: BoneMock.name,
            state: "Success",
            message: BoneMock.subtitle
          )),
          builder: (context, checks) {
            return ListView.builder(
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: checks.length,
              itemBuilder: (context, i) {
                final check = checks[i];

                return ListTile(
                  title: Text(check.name),
                  subtitle: Text(check.message),
                  trailing: IconButton(
                    onPressed: () => _rerunCheck(check.id),
                    tooltip: _lm.settings_troubleshooting_rerun_check,
                    icon: const Icon(Icons.refresh)
                  ),
                  leading: _getStatusIcon(check.state),
                );
              }
            );
          }
        ),

        FutureContent(
          future: _mailSupportedFuture,
          mockData: () => Success(success: true),
          builder: (context, mailSupport) {
            return Column(
              spacing: 8,
              children: [
                if (mailSupport.success) ... [
                  const Divider(),
                  SettingsTitle(title: _lm.settings_troubleshooting_test_mail_title),
                  Row(
                    spacing: 8,
                    children: [
                      Expanded(
                        child: TextField(
                          decoration: InputDecoration(
                            hintText: _authState.user?.email,
                            labelText: _lm.settings_troubleshooting_test_mail_label,
                            border: OutlineInputBorder(),
                          ),
                          controller: _emailTextController,
                        )
                      ),
                      FilledButton.icon(
                        onPressed: _sendingTestMail ? null : _sendTestMail,
                        icon: const Icon(Icons.send),
                        label: Text(_lm.settings_troubleshooting_test_mail_send),
                        iconAlignment: IconAlignment.end,
                      )
                    ],
                  ),
                ]
              ],
            );
          }
        ),

        const Divider(),

        SettingsTitle(title: _lm.settings_troubleshooting_test_websockets),

        SizedBox(
          height: 350,
          child: ListView.builder(
            itemCount: _wsFrames.length,
            itemBuilder: (context, i) {
              final frame = _wsFrames[i];

              return Card(
                child: Row(
                  spacing: 8,
                  children: [
                    Icon(frame.fromServer ? Icons.dns : Icons.devices),
                    Text(frame.content)
                  ],
                ),
              );
            }
          ),
        ),

        FilledButton(
          onPressed: _checkingWs ? null : _testWebSockets,
          child: Text(_lm.settings_troubleshooting_test_websockets_start)
        )
      ]
    );
  }

}