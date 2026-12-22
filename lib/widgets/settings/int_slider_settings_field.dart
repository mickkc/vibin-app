import 'package:material_ui/material_ui.dart';
import 'package:vibin_app/main.dart';
import 'package:vibin_app/settings/settings_key.dart';
import 'package:vibin_app/settings/settings_manager.dart';
import 'package:vibin_app/widgets/settings/base_setting_widget.dart';

class IntSliderSettingsInputField extends StatefulWidget {
  final IntSettingsKey settingsKey;
  final String label;
  final String? description;
  final IconData? icon;
  final int min;
  final int max;
  final int? step;
  final String Function(int)? valueLabel;

  const IntSliderSettingsInputField({
    super.key,
    required this.settingsKey,
    required this.label,
    this.description,
    this.icon,
    this.min = 0,
    this.max = 100,
    this.step,
    this.valueLabel
  });

  @override
  State<IntSliderSettingsInputField> createState() => _IntSliderSettingsInputFieldState();
}

class _IntSliderSettingsInputFieldState extends State<IntSliderSettingsInputField> {

  final _settingsManager = getIt<SettingsManager>();

  late int _value = _settingsManager.get(widget.settingsKey).clamp(widget.min, widget.max);

  @override
  Widget build(BuildContext context) {
    return BaseSettingWidget(
      title: widget.label,
      description: widget.description,
      icon: widget.icon,
      rowWidgetWidth: 250,
      child: (context, rowCol) => Slider(
        value: _value.roundToDouble(),
        onChanged: (value) {
          final intValue = value.toInt();
          _settingsManager.set(widget.settingsKey, intValue);

          setState(() {
            _value = intValue;
          });
        },
        min: widget.min.roundToDouble(),
        max: widget.max.roundToDouble(),
        divisions: widget.step == null ? null : ((widget.max - widget.min) / widget.step!).toInt(),
        showValueIndicator: ShowValueIndicator.onDrag,
        label: widget.valueLabel == null ? null : widget.valueLabel!(_value),
      )
    );
  }
}