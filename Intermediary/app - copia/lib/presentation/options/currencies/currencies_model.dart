/// Modelo que representa una moneda en el sistema.
/// Contiene detalles como códigos ISO, símbolos, formatos numéricos y asociación geográfica.
class CurrenciesModel {
  final int? id;
  final String code;
  final String iso4217Code;
  final String description;
  final String symbol;
  final String thousandsSeparator;
  final String decimalSeparator;
  final int decimalPlaces;
  final String symbolPosition;
  final int? idCountry;
  final int? idEmpresa;

  /// Constructor principal de la clase.
  /// Requiere todos los campos obligatorios; el ID, país y empresa son opcionales.
  CurrenciesModel({
    this.id,
    required this.code,
    required this.iso4217Code,
    required this.description,
    required this.symbol,
    required this.thousandsSeparator,
    required this.decimalSeparator,
    required this.decimalPlaces,
    required this.symbolPosition,
    this.idCountry,
    this.idEmpresa,
  });

  /// Crea una instancia del modelo a partir de un mapa JSON.
  /// Asigna valores por defecto para algunos campos para evitar valores nulos.
  factory CurrenciesModel.fromJson(Map<String, dynamic> json) {
    return CurrenciesModel(
      id: json['id'],
      code: json['codigo'] ?? '',
      iso4217Code: json['codigoIso4217'] ?? '',
      description: json['descripcion'] ?? '',
      symbol: json['simbolo'] ?? '',
      thousandsSeparator: json['separadorMiles'] ?? '',
      decimalSeparator: json['separadorDecimales'] ?? '.',
      decimalPlaces: json['cantidadDecimales'] ?? 2,
      symbolPosition: json['posicion'] ?? 'IZQUIERDA',
      idCountry: json['idCountry'],
      idEmpresa: json['idEmpresa'],
    );
  }

  /// Convierte la instancia del modelo a un mapa JSON para enviar a la API.
  /// Incluye solo los campos que no son nulos para evitar enviar datos innecesarios.
  Map<String, dynamic> toJson() {
    return {
      'codigo': code,
      'codigoIso4217': iso4217Code,
      'descripcion': description,
      'simbolo': symbol,
      'separadorMiles': thousandsSeparator,
      'separadorDecimales': decimalSeparator,
      'cantidadDecimales': decimalPlaces,
      'posicion': symbolPosition,
      if (id != null) 'id': id,
      if (idCountry != null) 'idCountry': idCountry,
      if (idEmpresa != null) 'idEmpresa': idEmpresa,
    };
  }
}
