class Redemption {
  final int? id;
  final int shopItemId;
  final int pointsSpent;
  final String redeemedAt;
  final String status;

  const Redemption({
    this.id,
    required this.shopItemId,
    required this.pointsSpent,
    required this.redeemedAt,
    this.status = 'completed',
  });

  Map<String, dynamic> toMap() => {
        'shop_item_id': shopItemId,
        'points_spent': pointsSpent,
        'redeemed_at': redeemedAt,
        'status': status,
      };

  factory Redemption.fromMap(Map<String, dynamic> map) => Redemption(
        id: map['id'] as int?,
        shopItemId: map['shop_item_id'] as int,
        pointsSpent: map['points_spent'] as int,
        redeemedAt: map['redeemed_at'] as String,
        status: map['status'] as String? ?? 'completed',
      );
}
