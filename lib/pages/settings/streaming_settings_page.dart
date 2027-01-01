import 'package:material_ui/material_ui.dart';
import 'package:vibin_app/l10n/app_localizations.dart';
import 'package:vibin_app/pages/column_page.dart';

import '../../settings/enums/metadata_image_size.dart';
import '../../settings/setting_definitions.dart';
import '../../widgets/settings/bool_settings_field.dart';
import '../../widgets/settings/enum_settings_field.dart';
import '../../widgets/settings/int_settings_field.dart';
import '../../widgets/settings/settings_title.dart';

class StreamingSettingsPage extends StatelessWidget {

  const StreamingSettingsPage({ super.key });

  @override
  Widget build(BuildContext context) {

    final lm = AppLocalizations.of(context)!;

    return ColumnPage(
      spacing: 0,
      children: [
        SettingsTitle(
          title: lm.settings_app_streaming_title,
          icon: Icons.audio_file,
          heroTag: "settings-streaming",
        ),

        BoolSettingsField(
          settingsKey: Settings.enableTranscoding,
          title: lm.settings_app_enable_transcoding_title,
          description: lm.settings_app_enable_transcoding_description,
          icon: Icons.sync_alt,
        ),

        EnumSettingsField(
          settingKey: Settings.preferredStreamingFormat,
          title: lm.settings_app_preferred_streaming_format_title,
          description: lm.settings_app_preferred_streaming_format_description,
          icon: Icons.audiotrack,
          optionLabel: (option) => option.name,
        ),

        IntSettingsInputField(
          settingsKey: Settings.preferredStreamingBitrate,
          label: lm.settings_app_preferred_streaming_bitrate_title,
          description: lm.settings_app_preferred_streaming_bitrate_description,
          icon: Icons.speed,
          min: 64,
          max: 320,
        ),

        BoolSettingsField(
          settingsKey: Settings.enableVolumeNormalization,
          title: lm.settings_app_normalize_volume_title,
          description: lm.settings_app_normalize_volume_description,
          icon: Icons.volume_up,
        ),
      ],
    );
  }
}
