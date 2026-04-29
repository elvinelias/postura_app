enum PostureZone { optimal, slouching, critical }

class PostureData {
  final int score;
  final double angle;
  final PostureZone zone;

  PostureData({
    required this.score,
    required this.angle,
    required this.zone,
  });
}