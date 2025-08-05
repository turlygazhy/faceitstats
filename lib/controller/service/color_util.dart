import 'dart:ui';

class ColorUtil {
  static Color getColor(int lvl) {
    switch (lvl) {
      case 1:
        return Color(0xFF9E9E9E); // Серый
      case 2:
        return Color(0xFF8A8A8A); // Тёмно-серый
      case 3:
        return Color(0xFF757575); // Серо-графитовый
      case 4:
        return Color(0xFF4A90E2); // Синий
      case 5:
        return Color(0xFF357ABD); // Тёмно-синий
      case 6:
        return Color(0xFF2E7D32); // Зелёный
      case 7:
        return Color(0xFF9C27B0); // Фиолетовый
      case 8:
        return Color(0xFFE91E63); // Малиновый
      case 9:
        return Color(0xFFD84315); // Красно-оранжевый
      case 10:
        return Color(0xFFFF5500); // Оранжевый
      default:
        return Color(0xFF9E9E9E);
      // По умолчанию — серый
    }
  }
}
