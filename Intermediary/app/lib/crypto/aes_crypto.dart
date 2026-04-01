import 'package:app/core/constans/app_constants.dart';
import 'package:encrypt/encrypt.dart';

/// Clase para manejo de encriptación y desencriptación usando AES
/// Con el modo CBC (Cipher Block Chaining)
class AESCrypto {
  // Claves estáticas para la encriptación
  static final String keyString = 'my32lengthsupersecretnooneknows1'; // Clave de 32 bytes para AES
  static final String ivString = 'my16lengthivkey1'; // Vector de inicialización de 16 bytes

  /// Cifra un campo individual y devuelve su versión en base64
  ///
  /// Esta función convierte cualquier tipo de dato en una cadena y la cifra con AES.
  /// La salida es la versión cifrada en base64 del campo.
  static String encryptField(dynamic field) {
    // Si el encriptado está desactivado, retornar el valor original como String
    if (!AppConst.encriptado) {
      return field.toString();
    }

    // Creación de la clave y el vector de inicialización a partir de las cadenas
    final key = Key.fromUtf8(keyString); // Convierte la cadena keyString a una clave AES
    final iv = IV.fromUtf8(ivString); // Convierte la cadena ivString a un IV AES

    // Se inicializa el encriptador con el algoritmo AES en modo CBC
    final encrypter = Encrypter(AES(key, mode: AESMode.cbc));

    // Convertimos el campo a String (funciona para cualquier tipo de dato)
    final fieldString = field.toString();

    // Se devuelve el campo cifrado en formato base64
    return encrypter.encrypt(fieldString, iv: iv).base64;
  }

  /// Descifra un campo individual desde base64
  ///
  /// Esta función toma un campo cifrado en base64 y lo descifra con AES.
  /// El campo descifrado es el valor original antes de ser cifrado.
  static dynamic decryptField(String encryptedField) {
    // Creación de la clave y el vector de inicialización a partir de las cadenas
    final key = Key.fromUtf8(keyString); // Convierte la cadena keyString a una clave AES
    final iv = IV.fromUtf8(ivString); // Convierte la cadena ivString a un IV AES

    // Inicializamos el encriptador con el algoritmo AES en modo CBC
    final encrypter = Encrypter(AES(key, mode: AESMode.cbc));

    // Se devuelve el campo descifrado
    return encrypter.decrypt64(encryptedField, iv: iv);
  }

  /// Cifra todos los campos de un mapa individualmente
  ///
  /// Toma un mapa de claves y valores, cifra cada valor usando `encryptField`,
  /// y devuelve un nuevo mapa con las claves y los valores cifrados.
  static Map<String, String> encryptMap(Map<String, dynamic> data) {
    // Creamos un mapa vacío para almacenar los valores cifrados
    final encryptedMap = <String, String>{};

    // Recorremos el mapa original y ciframos cada campo
    data.forEach((key, value) {
      encryptedMap[key] = encryptField(value); // Ciframos el valor y lo asignamos
    });

    // Devolvemos el mapa con los campos cifrados
    return encryptedMap;
  }

  /// Descifra todos los campos de un mapa individualmente
  ///
  /// Toma un mapa de claves y valores cifrados en base64, descifra cada valor
  /// usando `decryptField`, y devuelve un nuevo mapa con las claves y los valores descifrados.
  static Map<String, dynamic> decryptMap(Map<String, String> encryptedData) {
    // Creamos un mapa vacío para almacenar los valores descifrados
    final decryptedMap = <String, dynamic>{};

    // Recorremos el mapa cifrado y desciframos cada campo
    encryptedData.forEach((key, value) {
      decryptedMap[key] = decryptField(value); // Desciframos el valor y lo asignamos
    });

    // Devolvemos el mapa con los campos descifrados
    return decryptedMap;
  }
}
