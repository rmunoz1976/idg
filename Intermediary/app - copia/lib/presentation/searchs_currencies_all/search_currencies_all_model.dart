/// Clase que representa los detalles de una moneda y su configuración en un país
class SearchCurrenciesAll {
  // Definición de los campos (propiedades) de la clase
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
  SearchCurrenciesAll({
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

  /// Factory constructor para crear una instancia de la clase a partir de un Map (generalmente un JSON)
  factory SearchCurrenciesAll.fromJson(Map<String, dynamic> json) {
    return SearchCurrenciesAll(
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

  /// Método que devuelve una representación en forma de cadena de la moneda (país y formato)
  @override
  String toString() {
    return '$country [$formato]'; // Devuelve el nombre del país y el formato
  }
}
