import 'package:flutter_test/flutter_test.dart';
import 'package:konoz/features/stamp_rewards/data/model/stamp_card_model.dart';

void main() {
  test('parses stamp progress and caps filled circles at the target', () {
    final card = StampCardModel.fromApi({
      'data': {
        'target': 5,
        'stamps': 7,
        'filled': 5,
        'can_claim': true,
        'reward_size': '50 ml',
      },
    });

    expect(card.stamps, 7);
    expect(card.target, 5);
    expect(card.filled, 5);
    expect(card.canClaim, isTrue);
    expect(card.rewardSize, '50 ml');
  });

  test('uses plan defaults when optional values are omitted', () {
    final card = StampCardModel.fromApi({
      'data': {'stamps': 2},
    });

    expect(card.target, 5);
    expect(card.filled, 2);
    expect(card.canClaim, isFalse);
    expect(card.rewardSize, '50 ml');
  });
}
