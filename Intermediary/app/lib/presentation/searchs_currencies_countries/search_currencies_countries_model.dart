/// Clase que representa los detalles de una moneda y su configuración en un país
class SearchCurrenciesCountries {
  // Definición de los campos (propiedades) de la clase
  final int? id;
  final int? idCountry;
  final String? country;
  final int? idMoneda;
  final String? description;
  final String? symbol;
  final String? iso4217Code;
  final String? thousandsSeparator;
  final String? decimalSeparator;
  final int? decimalPlaces;
  final String? symbolPosition;
  final String? formato;

  // Constructor de la clase, usando required para los campos obligatorios
  SearchCurrenciesCountries({
    required this.id,
    required this.idCountry,
    required this.country,
    required this.idMoneda,
    required this.description,
    required this.symbol,
    required this.iso4217Code,
    required this.thousandsSeparator,
    required this.decimalSeparator,
    required this.decimalPlaces,
    required this.symbolPosition,
    required this.formato,
  });

  /// Método que devuelve el n ombre completo como una cadena
  /// Se genera a partir de la información del pais, Codigo Iso 4217 y el nombre de la moneda
  String get displayCurrenciesCountries {
    final parts = [
      if (description?.isNotEmpty ?? false) description,
      if (iso4217Code?.isNotEmpty ?? false) '($iso4217Code)',
      if (country?.isNotEmpty ?? false) country,
    ].where((part) => part != null);

    return parts.join(' ');
  }

  /// Factory constructor para crear una instancia de la clase a partir de un Map (generalmente un JSON)
  factory SearchCurrenciesCountries.fromJson(Map<String, dynamic> json) {
    return SearchCurrenciesCountries(
      id: json['id'],
      idCountry: json['idCountry'],
      country: json['country'] ?? '',
      idMoneda: json['idMoneda'],
      description: json['descripcion'] ?? '',
      symbol: json['simbolo'] ?? '',
      iso4217Code: json['codigoIso4217'],
      thousandsSeparator: json['separadorMiles'] ?? ',',
      decimalSeparator: json['separadorDecimales'] ?? '.',
      decimalPlaces: json['cantidadDecimales'] ?? 2,
      symbolPosition: json['posicion'] ?? 'IZQUIERDA',
      formato: json['formato'] ?? '',
    );
  }
}
