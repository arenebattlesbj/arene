import 'duel.dart';

enum DuelVoteStatus { none, selected, sending, recorded, failed }

class VoteReceipt {
  const VoteReceipt({
    required this.time,
    required this.number,
    required this.campAPercentage,
    required this.campBPercentage,
  });

  final String time;
  final int number;
  final int campAPercentage;
  final int campBPercentage;
}

class DuelVoteState {
  const DuelVoteState({
    this.status = DuelVoteStatus.none,
    this.selectedCandidateId,
    this.receipt,
    this.trend,
    this.errorMessage,
  });

  final DuelVoteStatus status;
  final String? selectedCandidateId;
  final VoteReceipt? receipt;
  final DuelTrend? trend;
  final String? errorMessage;

  bool get trendVisible =>
      status == DuelVoteStatus.recorded && (receipt != null || trend != null);

  DuelVoteState copyWith({
    DuelVoteStatus? status,
    String? selectedCandidateId,
    VoteReceipt? receipt,
    DuelTrend? trend,
    String? errorMessage,
    bool clearError = false,
  }) {
    return DuelVoteState(
      status: status ?? this.status,
      selectedCandidateId: selectedCandidateId ?? this.selectedCandidateId,
      receipt: receipt ?? this.receipt,
      trend: trend ?? this.trend,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}
