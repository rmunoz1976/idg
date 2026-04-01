import 'dart:ui';

/// Clase que contiene constantes y métodos relacionados con las URLs y recursos de la aplicación.
class AppConst {
  static bool encriptado = false;

  // -------- Constantes para las URLs --------

  // Dirección IP y puerto del servidor (para desarrollo y pruebas)
  // OFICINA
  static String ipAddress = "10.0.2.2"; // Dirección para el emulador de Android (localhost)
  static String port = "8085"; // Puerto del servidor

  // CASA
  //static String ipAddress = "192.168.1.51";

  // OFICINA
  //static String ipAddress = "172.16.77.129";

  // Partes constantes de la URL
  static const String protocolHttpUrl = "http://";
  static const String basePathApiUrl = "/ws/intermediary/api/";

  // URLs para diferentes servicios
  static String listUrl = '/List';
  static String saveUrl = '/Save';
  static String updateUrl = '/Update/';
  static String deleteUrl = '/Delete/';
  static String allUrl = '/All';
  static String homeUrl = '/Home/';

  // URL de divisiones administrativas
  static String administrativeDivisionsUrl = 'AdministrativeDivisions';

  static String currenciesCountriesUrl = 'CurrenciesCountries';

  static String get searchAdministrativeDivisionsUrl => buildFullUrl('${AppConst.administrativeDivisionsUrl}/SearchAdministrativeDivisions');
  static String get searchAdministrativeDivisionsByIdMunicipalityUrl =>
      buildFullUrl('${AppConst.administrativeDivisionsUrl}/SearchAdministrativeDivisionsByIdMunicipio');

  static String get searchSearchCurrenciesCountriesUrl => buildFullUrl('${AppConst.currenciesCountriesUrl}/SearchCurrenciesCountries');

  static String fetchTypesUrl = '${AppConst.registerUrl}/t214tTipoPersonaRegister/List';
  static String fetchIdentificationTypesAllUrl = '${AppConst.registerUrl}/t216tTipoIdentificacionRegisterByIdTipoPersona/Param?searchTerm=';
  static String fetchIdentificationTypesFilteredUrl = '${AppConst.registerUrl}/t216tTipoIdentificacionRegisterById/Param?searchTerm=';
  static String idUserContactProfileUrlPathUrl = '/getUserProfile/Param?';

  // URLs de autenticación y registro
  static String get authUrl => buildFullUrl('auth');
  static String get registerUrl => buildFullUrl('register');
  static String get searchProductsUrl => buildFullUrl('SearchProducts');
  static String get searchCurrenciesUrl => buildFullUrl('SearchCurrencies');
  static String get userProfileUrl => buildFullUrl('UserProfile');

  static String get signinUrl => '/signin';
  static String get rolesUrl => '/t320eRolesRegister/List';
  static String get idTypesUrl => '/t216tTipoIdentificacionRegister/List';
  static String get idUserProfileUrl => '/getUserProfile/Param?';

  // URLs adicionales para productos y material
  static String get t132tMagnitudMedidaUrl => buildFullUrl('t132tMagnitudMedida');
  static String get t340eTipoMaterialUrl => buildFullUrl('t340eTipoMaterial');
  static String get t342eTipoEmpaqueUrl => buildFullUrl('t342eTipoEmpaque');
  static String get t362eMarcaUrl => buildFullUrl('t362eMarca');
  static String get t352eColorUrl => buildFullUrl('t352eColor');
  static String get t522eGrupoProductoUrl => buildFullUrl('t522eGrupoProducto');
  static String get t525eSubgrupoProductoUrl => buildFullUrl('t525eSubgrupoProducto');
  static String get t528eProductoUrl => buildFullUrl('t528eProducto');
  static String get t532eProductoFichaUrl => buildFullUrl('t532eProductoFicha');
  static String get t346eUnidadMedidaUrl => buildFullUrl('t346eUnidadMedida');
  static String get t360eMonedaUrl => buildFullUrl('t360eMoneda');
  static String get t330eEmpresaUrl => buildFullUrl('t330eEmpresa');

  // URLs para archivos y acciones con archivos
  static String t533eProductoImagenUrl = buildFullUrl('/t533eProductoImagen');
  static String t533eProductoDocumentoUrl = buildFullUrl('/t536eProductoDocumento');
  static String t333eCompanyDocumentsUrl = buildFullUrl('/t333eEmpresaDocumento');

  static const String urlSaveWithFileUrl = '/SaveWithFile';
  static const String urlUpdateWithFileUrl = '/UpdateWithFile';

  // -------- Constantes de texto --------

  static const String appText = "INTERMEDIARY";
  static const String sloganText = "Offer & Sell";
  static const String subtitleText = "Innovation and Development Group";
  static const String byText = "by IDG";
  static const String backgroundImagePath = 'assets/images/inicio_background.jpg';
  static const String step = "KSTEP- ";

  // -------- Constantes de tiempo --------

  // Duraciones para animaciones
  static const Duration animationDuration = Duration(milliseconds: 250);
  static const Duration splashDelay = Duration(milliseconds: 50);

  // -------- Constantes numéricas --------

  static const double spaceSizedBox10 = 10;
  static const double spaceSizedBox20 = 20;

  // -------- Constantes de colores --------

  static const Color primaryDarkGreen = Color(0xFF2E7D32);
  static const Color primaryLightGreen = Color(0xFFA5D6A7);
  static const Color textLight = Color(0xFFE8F5E9);
  static const Color textBlack = Color(0xFF000000);
  static const Color validationErrorInputBorderColor = Color(0xFFD32F2F);
  static const Color validationErrorTextColor = Color(0xFFE8F5E9);
  static const Color validationErrorColorPlus = Color(0xFFE53935);

  // -------- Separadores y otros --------

  static const String stringSeparator = '  •  ';

  /// Método para construir una URL completa a partir de un endpoint.
  /// Este método agrega la IP, el puerto y el camino base a un endpoint para formar una URL válida.
  static String buildFullUrl(String endpoint) {
    // Elimina la barra inicial del endpoint si es necesario
    String sanitizedEndpoint = endpoint.startsWith('/') ? endpoint.substring(1) : endpoint;

    // Devuelve la URL completa
    return '$protocolHttpUrl$ipAddress:$port$basePathApiUrl$sanitizedEndpoint';
  }

  /// Método para calcular el color de una letra en función de su posición en una animación.
  /// La animación varía el color de las letras entre dos tonos de verde.
  static Color getLetterColor(int index, double animationValue) {
    // Determina la posición en la animación en función del valor actual de la animación
    double position = animationValue * appText.length;

    // Si el índice de la letra está cerca de la posición de la animación, cambia su color
    if (index >= position - 1.5 && index <= position + 1.5) {
      double distance = (index - position).abs(); // Calcula la distancia desde la posición
      double intensity = 1.0 - distance.clamp(0.0, 1.0); // Controla la intensidad del color
      return Color.lerp(primaryDarkGreen, primaryLightGreen, intensity)!;
    }

    // Si la letra no está cerca de la posición, usa el color verde oscuro
    return primaryDarkGreen;
  }
}
