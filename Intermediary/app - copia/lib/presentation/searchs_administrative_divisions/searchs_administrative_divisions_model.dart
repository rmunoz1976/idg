/// Clase que representa las divisiones administrativas de un país
/// Contiene información detallada sobre un país, su división geográfica y administrativa.
class SearchAdministrativeDivisions {
  final int idAdministativeDivision;
  final int geoidp;
  final String descriptionGeo;
  final int countryId;
  final String countryCode;
  final String countryDescription;
  final String descriptionEs;
  final String descriptionEn;
  final String descriptionIso;
  final String daneCode;
  final String dianCode;
  final String isoAlphanumericCode;
  final String iso31661Alpha2Code;
  final String iso31661Alpha3Code;
  final String phonePrefix;
  final String domainTldCode;
  final int idContinent;
  final int idCurrencyCode;
  final int geoidd;
  final String departamentCode;
  final String departamentDescription;
  final String departamentType;
  final int? geoidm;
  final String? municipalityCode;
  final String? municipalityDescription;
  final String? municipalityType;

  /// Constructor de la clase, que inicializa todas las propiedades
  SearchAdministrativeDivisions({
    required this.idAdministativeDivision,
    required this.geoidp,
    required this.descriptionGeo,
    required this.countryId,
    required this.countryCode,
    required this.countryDescription,
    required this.descriptionEs,
    required this.descriptionEn,
    required this.descriptionIso,
    required this.daneCode,
    required this.dianCode,
    required this.isoAlphanumericCode,
    required this.iso31661Alpha2Code,
    required this.iso31661Alpha3Code,
    required this.phonePrefix,
    required this.domainTldCode,
    required this.idContinent,
    required this.idCurrencyCode,
    required this.geoidd,
    required this.departamentCode,
    required this.departamentDescription,
    required this.departamentType,
    this.geoidm,
    this.municipalityCode,
    this.municipalityDescription,
    this.municipalityType,
  });

  /// Método que devuelve la ubicación completa como una cadena
  /// Se genera a partir de la información del municipio, departamento y país
  String get displayLocation {
    // Filtra los valores nulos o vacíos antes de generar la ubicación
    final parts = [
      municipalityDescription,
      departamentDescription,
      countryDescription,
    ].where((part) => part != null && part.isNotEmpty);
    return parts.join(', ');
  }

  /// Método de fábrica que crea una instancia de [SearchAdministrativeDivisions] a partir de un mapa JSON
  factory SearchAdministrativeDivisions.fromJson(Map<String, dynamic> json) {
    return SearchAdministrativeDivisions(
      idAdministativeDivision: json['id'] ?? 0,
      geoidp: json['geoidp'] ?? 0,
      descriptionGeo: json['descripcionGeo'] ?? '',
      countryId: json['idPais'] ?? 0,
      countryCode: json['codigo'] ?? '',
      countryDescription: json['country'] ?? '',
      descriptionEs: json['descripcionEs'] ?? '',
      descriptionEn: json['descripcionEn'] ?? '',
      descriptionIso: json['descripcionIso'] ?? '',
      daneCode: json['codigoDane'] ?? '',
      dianCode: json['codigoDian'] ?? '',
      isoAlphanumericCode: json['codigoIsoAlfanumerico'] ?? '',
      iso31661Alpha2Code: json['codigoIso31661Alfa2'] ?? '',
      iso31661Alpha3Code: json['codigoIso31661Alfa3'] ?? '',
      phonePrefix: json['indicativoTelefono'] ?? '',
      domainTldCode: json['codigoDominioTdl'] ?? '',
      idContinent: json['idContinent'] ?? 0,
      idCurrencyCode: json['idCurrencyCode'] ?? 0,
      geoidd: json['geoidd'] ?? 0,
      departamentCode: json['codigoDepartamento'] ?? '',
      departamentDescription: json['descripcionDepartamento'] ?? '',
      departamentType: json['tipoDepartamento'] ?? '',
      geoidm: json['geoidm'],
      municipalityCode: json['codigoMunicipio'],
      municipalityDescription: json['descripcionMunicipio'],
      municipalityType: json['tipoMunicipio'],
    );
  }
}
