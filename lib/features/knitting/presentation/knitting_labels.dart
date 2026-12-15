import 'package:flutter/material.dart';

import '../knitting_model.dart';

/// The words of the knitting basket.
class KnitWords {
  KnitWords(BuildContext context)
      : tr = Localizations.localeOf(context).languageCode == 'tr';
  final bool tr;

  String name(GarmentKind kind) => switch (kind) {
        GarmentKind.sweater => tr ? 'Kazak' : 'Sweater',
        GarmentKind.beanie => tr ? 'Bere' : 'Beanie',
        GarmentKind.scarf => tr ? 'Atkı' : 'Scarf',
        GarmentKind.mittens => tr ? 'Eldiven' : 'Mittens',
        GarmentKind.socks => tr ? 'Çorap' : 'Socks',
      };

  String motif(KnitMotif motif) => switch (motif) {
        KnitMotif.hearts => tr ? 'Kalp' : 'Hearts',
        KnitMotif.firs => tr ? 'Çam' : 'Firs',
        KnitMotif.diamonds => tr ? 'Baklava' : 'Diamonds',
        KnitMotif.waves => tr ? 'Dalga' : 'Waves',
        KnitMotif.stars => tr ? 'Yıldız' : 'Stars',
        KnitMotif.dots => tr ? 'Puantiye' : 'Dots',
      };

  String title(KnitPiece piece) => piece.finished == null
      ? tr
          ? '${name(piece.kind)} örüyorsun'
          : switch (piece.kind) {
              GarmentKind.sweater => 'Knitting a sweater',
              GarmentKind.beanie => 'Knitting a beanie',
              GarmentKind.scarf => 'Knitting a scarf',
              GarmentKind.mittens => 'Knitting mittens',
              GarmentKind.socks => 'Knitting socks',
            }
      : switch (piece.kind) {
          GarmentKind.sweater => tr ? 'Kazağın bitti' : 'Your sweater is ready',
          GarmentKind.beanie => tr ? 'Beren bitti' : 'Your beanie is ready',
          GarmentKind.scarf => tr ? 'Atkın bitti' : 'Your scarf is ready',
          GarmentKind.mittens =>
            tr ? 'Eldivenlerin bitti' : 'Your mittens are ready',
          GarmentKind.socks => tr ? 'Çorapların bitti' : 'Your socks are ready',
        };

  String habits(int n) => tr
      ? '$n alışkanlık'
      : n == 1
          ? '1 habit'
          : '$n habits';
  String entries(int n) => tr
      ? '$n finans kaydı'
      : n == 1
          ? '1 finance entry'
          : '$n finance entries';

  String focus(int minutes) {
    final h = minutes ~/ 60, m = minutes % 60;
    final time = [
      if (h > 0) tr ? '$h sa' : '$h h',
      if (m > 0 || h == 0) tr ? '$m dk' : '$m min',
    ].join(' ');
    return tr ? '$time odak' : '$time of focus';
  }
}
