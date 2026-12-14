/// The sounds made by `tool/notification_sounds.py`, plus the phone's own.
enum NotificationSound {
  kalimba,
  bowl,
  wood,
  drops,
  chimes,
  phone;

  /// File name without extension; null for the phone's own sound.
  String? get file => this == phone ? null : 'mira_$name';

  String label(bool isTr) => switch (this) {
        kalimba => 'Kalimba',
        bowl => isTr ? 'Çan kasesi' : 'Singing bowl',
        wood => isTr ? 'Tahta tıkırtısı' : 'Wooden knock',
        drops => isTr ? 'Su damlası' : 'Water drops',
        chimes => isTr ? 'Rüzgâr çanı' : 'Wind chimes',
        phone => isTr ? 'Telefonun sesi' : 'Phone default',
      };
}

/// The notifications that can each have their own sound.
enum NotificationKind {
  habit(NotificationSound.kalimba, 'habit_reminders'),
  timer(NotificationSound.bowl, 'mira_timer_completed_channel_v2'),
  social(NotificationSound.wood, 'social_interactions_v2');

  const NotificationKind(this.defaultSound, this.oldChannelId);

  final NotificationSound defaultSound;

  /// The channel used before sounds could be chosen.
  final String oldChannelId;

  /// Android fixes a channel's sound and vibration once it exists, so every
  /// combination is its own channel. The default social one is also named in
  /// AndroidManifest.xml.
  String channelId({
    required NotificationSound sound,
    required bool playSound,
    required bool vibrate,
  }) =>
      '$channelPrefix${playSound ? sound.name : 'silent'}'
      '${vibrate ? '' : '_still'}';

  String get channelPrefix => 'mira_sound_${name}_';
}
