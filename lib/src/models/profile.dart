class Profile {
  const Profile({
    required this.totalExp,
    required this.completedTaskCount,
    this.dailyStreakCount = 0,
    this.lastEligibleCompletionDate,
  });

  const Profile.empty()
    : totalExp = 0,
      completedTaskCount = 0,
      dailyStreakCount = 0,
      lastEligibleCompletionDate = null;

  final int totalExp;
  final int completedTaskCount;
  final int dailyStreakCount;
  final DateTime? lastEligibleCompletionDate;

  int get level => (totalExp ~/ 100) + 1;

  int get expIntoLevel => totalExp % 100;

  Profile copyWith({
    int? totalExp,
    int? completedTaskCount,
    int? dailyStreakCount,
    Object? lastEligibleCompletionDate = _unchanged,
  }) {
    return Profile(
      totalExp: totalExp ?? this.totalExp,
      completedTaskCount: completedTaskCount ?? this.completedTaskCount,
      dailyStreakCount: dailyStreakCount ?? this.dailyStreakCount,
      lastEligibleCompletionDate: lastEligibleCompletionDate == _unchanged
          ? this.lastEligibleCompletionDate
          : lastEligibleCompletionDate as DateTime?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalExp': totalExp,
      'completedTaskCount': completedTaskCount,
      'dailyStreakCount': dailyStreakCount,
      'lastEligibleCompletionDate': lastEligibleCompletionDate
          ?.toIso8601String(),
    };
  }

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      totalExp: json['totalExp'] as int? ?? 0,
      completedTaskCount: json['completedTaskCount'] as int? ?? 0,
      dailyStreakCount: json['dailyStreakCount'] as int? ?? 0,
      lastEligibleCompletionDate: json['lastEligibleCompletionDate'] == null
          ? null
          : DateTime.parse(json['lastEligibleCompletionDate'] as String),
    );
  }
}

const _unchanged = Object();
