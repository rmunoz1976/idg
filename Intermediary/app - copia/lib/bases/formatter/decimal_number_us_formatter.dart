import 'package:intl/intl.dart';

/// Clase utilitaria para formatear y parsear números decimales según el formato estadounidense
/// (usando comas como separador de miles y punto para decimales)
class DecimalNumberUSFormatter {
  /// Formatea un string numérico al formato US con separadores de miles y decimales
  static String formatToUSNumberString(String value) {
    // Si el valor está vacío, retornarlo sin cambios
    if (value.isEmpty) return value;

    // Limpiar el valor removiendo cualquier caracter no numérico o punto decimal
    String cleanValue = value.replaceAll(RegExp(r'[^\d.]'), '');

    // Validar que el valor limpio sea un número válido
    if (double.tryParse(cleanValue) == null) return value;

    // Crear formateador con patrón US: 1,000,000.00
    final formatter = NumberFormat("#,###,##0.00", "en_US");

    // Aplicar formato al número convertido a double
    return formatter.format(double.parse(cleanValue));
  }

  /// Convierte un string formateado (US) a un valor numérico double
  static double parseUSDecimal(String value) {
    // Valor por defecto si está vacío o no es válido
    if (value.isEmpty) return 0.0;

    // Limpiar el valor removiendo caracteres no numéricos
    String cleanValue = value.replaceAll(RegExp(r'[^\d.]'), '');

    // Intentar parsear a double, retornar 0.0 si falla
    return double.tryParse(cleanValue) ?? 0.0;
  }
}
