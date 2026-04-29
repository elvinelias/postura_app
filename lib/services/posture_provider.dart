import 'package:flutter/material.dart';
import '../models/posture_data.dart';

class PostureProvider extends ValueNotifier<PostureData> {
  PostureProvider() : super(PostureData(score: 0, angle: 0, zone: PostureZone.optimal));

  // This function will eventually be called by our Bluetooth service
  void updateFromSensor(double newAngle) {
    int newScore = (100 - newAngle.abs()).toInt().clamp(0, 100);
    
    PostureZone newZone;
    if (newScore > 80) {
      newZone = PostureZone.optimal;
    } else if (newScore > 50) {
      newZone = PostureZone.slouching;
    } else {
      newZone = PostureZone.critical;
    }

    value = PostureData(score: newScore, angle: newAngle, zone: newZone);
  }
}

// Global instance for the rough draft
final postureProvider = PostureProvider();