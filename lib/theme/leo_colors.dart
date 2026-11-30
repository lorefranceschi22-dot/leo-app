import 'package:material_ui/material_ui.dart';

/// Palette LEO (PDF, sezione 3) con varianti scure per il testo.
///
/// I colori di brand vivaci (teal, coral, gold, lavender) hanno un contrasto
/// troppo basso su sfondo chiaro per essere usati come testo (es. teal 2,0:1).
/// Si usano per superfici, icone e sfondi; per il testo si usano le varianti
/// `...Text`, verificate ≥ 4,5:1 (WCAG AA) su off-white e bianco.
abstract final class LeoColors {
  // Brand (PDF)
  static const navy = Color(0xFF0B1F3A);
  static const navySecondary = Color(0xFF102B4C);
  static const teal = Color(0xFF00C7B7);
  static const purple = Color(0xFF6A5CFF);
  static const coral = Color(0xFFFF8A6A);
  static const lavender = Color(0xFFA78BFA);
  static const gold = Color(0xFFFBBF24);
  static const offWhite = Color(0xFFF5F8FB);
  static const textPrimary = Color(0xFF1F2937);

  // Varianti per testo su fondo chiaro (contrasto misurato su #F5F8FB)
  static const tealText = Color(0xFF00756B); // 5,2:1
  static const purpleText = Color(0xFF5546E8); // 5,8:1
  static const coralText = Color(0xFFC2410C); // 4,9:1
  static const lavenderText = Color(0xFF7C3AED); // 5,4:1
  static const goldText = Color(0xFFA16207); // 4,6:1
  // Il grigio del PDF (#64748B) fa 4,46:1 su off-white: scurito appena.
  static const textSecondary = Color(0xFF5B6B82); // 5,1:1

  static const surface = Colors.white;
  static const outline = Color(0xFFE2E8F0);

  // Categorie del diario: colore di superficie + colore per testo/icona.
  static const feeding = coral; // allattamento e biberon
  static const sleep = lavender;
  static const diaper = teal;
  static const growth = teal;
  static const reminder = gold;
}
