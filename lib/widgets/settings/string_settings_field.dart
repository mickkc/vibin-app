import 'package:material_ui/material_ui.dart';
import 'package:vibin_app/main.dart';
import 'package:vibin_app/settings/settings_key.dart';
import 'package:vibin_app/settings/settings_manager.dart';
import 'package:vibin_app/widgets/settings/base_setting_widget.dart';

class StringSettingsField extends StatefulWidget {
  final StringSettingsKey settingsKey;
  final String label;
  final String? description;
  final IconData? icon;
  final double fieldWidth;

  const StringSettingsField({
    super.key,
    required this.settingsKey,
    required this.label,
    this.description,
    this.icon,
    this.fieldWidth = 100
  });

  @override
  State<StringSettingsField> createState() => _StringSettingsFieldState();
}

class _StringSettingsFieldState extends State<StringSettingsField> {

  final _settingsManager = getIt<SettingsManager>();

  late String _value = _settingsManager.get(widget.settingsKey);
  late final _controller = TextEditingController(text: _value);

  @override
  Widget build(BuildContext context) {
    return BaseSettingWidget(
      title: widget.label,
      description: widget.description,
      icon: widget.icon,
      rowWidgetWidth: widget.fieldWidth,
      child: (context, rowCol) => TextField(
        controller: _controller,
        decoration: InputDecoration(
          border: OutlineInputBorder(),
          isDense: true,
          contentPadding: EdgeInsets.symmetric(vertical: 8, horizontal: 8),
        ),
        textAlign: TextAlign.start,
        onSubmitted: (text) {
          _settingsManager.set(widget.settingsKey, text);
          setState(() {
            _value = text;
          });
        },
      ),
    );
  }
}