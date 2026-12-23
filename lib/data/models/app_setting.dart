class AppSetting {
  const AppSetting({required this.key, required this.value});

  final String key;
  final String value;

  factory AppSetting.fromMap(Map<String, Object?> map) {
    return AppSetting(
      key: map['key'] as String,
      value: map['value'] as String,
    );
  }

  Map<String, Object?> toMap() => {'key': key, 'value': value};
}

class SettingKeys {
  SettingKeys._();
  static const String shortcutSurahs = 'shortcut_surahs';
}
