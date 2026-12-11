class UserPreferences {
  final String name;
  final String email;
  final int age;
  final String registrationDate;
  final String themeMode;
  final double fontSize;
  final String language;
  final bool compactMode;
  final bool pushNotifications;
  final bool emailNotifications;
  final bool soundNotifications;
  final int reminderFrequency;
  final List<String> favoriteCategories;

  const UserPreferences({
    this.name = '',
    this.email = '',
    this.age = 18,
    this.registrationDate = '',
    this.themeMode = 'system',
    this.fontSize = 16,
    this.language = 'Українська',
    this.compactMode = false,
    this.pushNotifications = true,
    this.emailNotifications = true,
    this.soundNotifications = true,
    this.reminderFrequency = 1,
    this.favoriteCategories = const [],
  });

  factory UserPreferences.fromJson(Map<String, dynamic> json) {
    return UserPreferences(
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      age: (json['age'] as num?)?.toInt() ?? 18,
      registrationDate: json['registrationDate'] as String? ?? '',
      themeMode: json['themeMode'] as String? ?? 'system',
      fontSize: (json['fontSize'] as num?)?.toDouble() ?? 16,
      language: json['language'] as String? ?? 'Українська',
      compactMode: json['compactMode'] as bool? ?? false,
      pushNotifications: json['pushNotifications'] as bool? ?? true,
      emailNotifications: json['emailNotifications'] as bool? ?? true,
      soundNotifications: json['soundNotifications'] as bool? ?? true,
      reminderFrequency: (json['reminderFrequency'] as num?)?.toInt() ?? 1,
      favoriteCategories: (json['favoriteCategories'] as List<dynamic>? ?? [])
          .whereType<String>().toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'email': email,
    'age': age,
    'registrationDate': registrationDate,
    'themeMode': themeMode,
    'fontSize': fontSize,
    'language': language,
    'compactMode': compactMode,
    'pushNotifications': pushNotifications,
    'emailNotifications': emailNotifications,
    'soundNotifications': soundNotifications,
    'reminderFrequency': reminderFrequency,
    'favoriteCategories': favoriteCategories,
  };

  UserPreferences copyWith({
    String? name, String? email, int? age, String? registrationDate,
    String? themeMode, double? fontSize, String? language,
    bool? compactMode, bool? pushNotifications, bool? emailNotifications,
    bool? soundNotifications, int? reminderFrequency,
    List<String>? favoriteCategories,
  }) => UserPreferences(
    name: name ?? this.name,
    email: email ?? this.email,
    age: age ?? this.age,
    registrationDate: registrationDate ?? this.registrationDate,
    themeMode: themeMode ?? this.themeMode,
    fontSize: fontSize ?? this.fontSize,
    language: language ?? this.language,
    compactMode: compactMode ?? this.compactMode,
    pushNotifications: pushNotifications ?? this.pushNotifications,
    emailNotifications: emailNotifications ?? this.emailNotifications,
    soundNotifications: soundNotifications ?? this.soundNotifications,
    reminderFrequency: reminderFrequency ?? this.reminderFrequency,
    favoriteCategories: favoriteCategories ?? this.favoriteCategories,
  );

  static UserPreferences defaults() => UserPreferences(
    registrationDate: DateTime.now().toIso8601String().split('T').first,
  );
}
