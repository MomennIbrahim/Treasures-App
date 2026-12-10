class StampCardModel {
  final int stamps;
  final int target;
  final bool canClaim;
  final String rewardSize;

  const StampCardModel({
    required this.stamps,
    required this.target,
    required this.canClaim,
    required this.rewardSize,
  });

  int get filled => stamps < 0 ? 0 : (stamps > target ? target : stamps);

  factory StampCardModel.fromApi(dynamic body) {
    final root = body is Map ? body : const {};
    final rawData = root['data'];
    final data = rawData is Map ? rawData : root;
    final rawTarget = _number(data['target'], fallback: 5);
    final target = rawTarget < 1 ? 1 : (rawTarget > 100 ? 100 : rawTarget);
    final rawStamps = data['stamps'];
    final stamps = rawStamps is List
        ? rawStamps.length
        : _number(rawStamps, fallback: _number(data['filled']));
    final canClaim = data['can_claim'] is bool
        ? data['can_claim'] as bool
        : stamps >= target;

    return StampCardModel(
      stamps: stamps,
      target: target,
      canClaim: canClaim,
      rewardSize: data['reward_size']?.toString().trim().isNotEmpty == true
          ? data['reward_size'].toString()
          : '50 ml',
    );
  }
}

int _number(dynamic value, {int fallback = 0}) =>
    value is num ? value.toInt() : int.tryParse('$value') ?? fallback;
