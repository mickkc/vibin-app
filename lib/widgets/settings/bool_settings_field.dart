import 'package:material_ui/material_ui.dart';
import 'package:vibin_app/settings/settings_key.dart';

import '../../main.dart';
import '../../settings/settings_manager.dart';

class BoolSettingsField extends StatefulWidget {
  final BoolSettingsKey settingsKey;
  final String title;
  final String? description;
  final IconData? icon;
  final Function(bool)? onChange;

  const BoolSettingsField({
    super.key,
    required this.settingsKey,
    required this.title,
    this.description,
    this.icon,
    this.onChange
  });

  @override
  State<BoolSettingsField> createState() => _BoolSettingsFieldState();
}

class _BoolSettingsFieldState extends State<BoolSettingsField> {

  final _settingsManager = getIt<SettingsManager>();
  late bool value = _settingsManager.get(widget.settingsKey);

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      value: value,
      title: Text(widget.title),
      subtitle: widget.description != null ? Text(widget.description!) : null,
      secondary: widget.icon != null ? Icon(widget.icon) : null,
      onChanged: (bool newValue) {
        _settingsManager.set(widget.settingsKey, newValue);
        setState(() {
          value = newValue;
        });
        if (widget.onChange != null) {
          widget.onChange!(newValue);
        }
      },
    );
  }
}