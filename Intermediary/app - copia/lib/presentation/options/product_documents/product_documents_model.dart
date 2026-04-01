/// Modelo que representa archivos asociados a un producto.
/// Incluye información del archivo, tipo, ubicación y referencia a la empresa.
class ProductDocumentsModel {
  final int? id;
  final int idProduct;
  final int idProductSpecifications;
  final int idFileType;
  final String? base64;
  final String hash;
  final String fileName;
  final String extension;
  final int location;
  final int? idEmpresa;

  /// Constructor principal que requiere todos los campos excepto ID y empresa, que son opcionales.
  ProductDocumentsModel({
    this.id,
    required this.idProduct,
    required this.idProductSpecifications,
    required this.idFileType,
    required this.base64,
    required this.hash,
    required this.fileName,
    required this.extension,
    required this.location,
    this.idEmpresa,
  });

  /// Crea una instancia del modelo a partir de un mapa JSON.
  /// Asigna valores por defecto para evitar nulos en campos obligatorios.
  factory ProductDocumentsModel.fromJson(Map<String, dynamic> json) {
    return ProductDocumentsModel(
      id: json['id'],
      idProduct: json['idProducto'],
      idProductSpecifications: json['idProductoFicha'],
      idFileType: json['idTipoArchivo'],
      base64: json['base64'],
      hash: json['hash'] ?? '',
      fileName: json['nombre'] ?? '',
      extension: json['extension'] ?? '',
      location: json['idUbicacion'] ?? 0,
      idEmpresa: json['idEmpresa'],
    );
  }

  /// Convierte la instancia del modelo a un mapa JSON para enviar a la API.
  /// Incluye solo los campos que no son nulos para evitar enviar datos innecesarios.
  Map<String, dynamic> toJson() {
    return {
      'idProducto': idProduct,
      'idProductoFicha': idProductSpecifications,
      'idTipoArchivo': idFileType,
      'base64': base64,
      'hash': hash,
      'nombre': fileName,
      'extension': extension,
      'idUbicacion': location,
      if (id != null) 'id': id,
      if (idEmpresa != null) 'id_empresa': idEmpresa,
    };
  }
}
