import 'package:flutter/foundation.dart';

/// Referral milestone state for a single invited friend.
enum ReferralStatus {
  joined,
  booked,
  completed;

  int get stepIndex => switch (this) {
        ReferralStatus.joined => 0,
        ReferralStatus.booked => 1,
        ReferralStatus.completed => 2,
      };

  static ReferralStatus fromKey(String? raw) {
    return switch ((raw ?? '').toLowerCase()) {
      'booked' => ReferralStatus.booked,
      'completed' => ReferralStatus.completed,
      _ => ReferralStatus.joined,
    };
  }
}

@immutable
class ReferralInviteModel {
  final String friendName;
  final ReferralStatus status;
  final double rewardAmount;
  final DateTime updatedAt;

  const ReferralInviteModel({
    required this.friendName,
    required this.status,
    required this.rewardAmount,
    required this.updatedAt,
  });

  bool get isRewardCredited => status == ReferralStatus.completed;

  factory ReferralInviteModel.fromJson(Map<String, dynamic> json) {
    return ReferralInviteModel(
      friendName: json['friend_name'] as String? ?? 'Friend',
      status: ReferralStatus.fromKey(json['status'] as String?),
      rewardAmount: (json['reward_amount'] as num?)?.toDouble() ?? 100.0,
      updatedAt: DateTime.tryParse(json['updated_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'friend_name': friendName,
        'status': status.name,
        'reward_amount': rewardAmount,
        'updated_at': updatedAt.toIso8601String(),
      };
}

@immutable
class ReferralSummaryModel {
  final String referralCode;
  final String shareUrl;
  final double rewardPerReferral;
  final double totalEarned;
  final List<ReferralInviteModel> invites;

  const ReferralSummaryModel({
    required this.referralCode,
    required this.shareUrl,
    this.rewardPerReferral = 100.0,
    required this.totalEarned,
    this.invites = const [],
  });

  factory ReferralSummaryModel.fromJson(Map<String, dynamic> json) {
    final rawInvites = json['invites'] as List<dynamic>?;
    return ReferralSummaryModel(
      referralCode: json['referral_code'] as String? ?? 'OJI100',
      shareUrl:
          json['share_url'] as String? ?? 'https://ojione.app/r/OJI100',
      rewardPerReferral:
          (json['reward_per_referral'] as num?)?.toDouble() ?? 100.0,
      totalEarned: (json['total_earned'] as num?)?.toDouble() ?? 0.0,
      invites: rawInvites != null
          ? rawInvites
              .whereType<Map<String, dynamic>>()
              .map(ReferralInviteModel.fromJson)
              .toList()
          : const [],
    );
  }

  Map<String, dynamic> toJson() => {
        'referral_code': referralCode,
        'share_url': shareUrl,
        'reward_per_referral': rewardPerReferral,
        'total_earned': totalEarned,
        'invites': invites.map((e) => e.toJson()).toList(),
      };
}
