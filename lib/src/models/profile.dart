class Profile {
  const Profile({
    required this.totalExp,
    required this.streakCount,
    required this.completedTaskCount,
  });

  const Profile.empty() : totalExp = 0, streakCount = 0, completedTaskCount = 0;

  final int totalExp;
  final int streakCount;
  final int completedTaskCount;

  int get level => (totalExp ~/ 100) + 1;

  int get expIntoLevel => totalExp % 100;

  Profile copyWith({int? totalExp, int? streakCount, int? completedTaskCount}) {
    return Profile(
      totalExp: totalExp ?? this.totalExp,
      streakCount: streakCount ?? this.streakCount,
      completedTaskCount: completedTaskCount ?? this.completedTaskCount,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalExp': totalExp,
      'streakCount': streakCount,
      'completedTaskCount': completedTaskCount,
    };
  }

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      totalExp: json['totalExp'] as int? ?? 0,
      streakCount: json['streakCount'] as int? ?? 0,
      completedTaskCount: json['completedTaskCount'] as int? ?? 0,
    );
  }
}
