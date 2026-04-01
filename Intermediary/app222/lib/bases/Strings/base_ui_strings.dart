/// Clase abstracta que contiene textos comunes reutilizables en la UI
///
/// Proporciona strings genéricos para formularios y páginas, permitiendo personalización
/// a través del parámetro pageName que se usa para contextualizar mensajes.
abstract class BaseUIStrings {
  final String pageName;

  const BaseUIStrings(this.pageName);

  // --------------------------
  // Strings comunes
  // --------------------------
  final String update = 'Update';
  final String noResults = 'No results found';
  final String clear = 'Clear';
  final String save = 'Save';
  final String success = 'Success';
  final String results = 'results';
  final String deletedError = 'Server responded with';

  // --------------------------
  // Strings para campos de formulario
  // --------------------------
  final String code = 'Code';
  final String description = 'Description';
  final String descriptionEs = 'Description Spanish';
  final String descriptionEn = 'Description English';
  final String codeRequired = 'Code is required';
  final String descriptionRequired = 'Description is required';
  final String descriptionEsRequired = 'Description Spanish is required';
  final String descriptionEnRequired = 'Description English is required';

  // --------------------------
  // Métodos que usan pageName
  // --------------------------
  String get search => 'Search $pageName';
  String get noListAvailable => 'No $pageName available';
  String get errorLoading => 'Error loading $pageName';
  String get errorSaving => 'Error saving $pageName';
  String get errorDeleting => 'Error deleting $pageName';
  String get errorGeneric => 'Error Generic $pageName';
  String get createdSuccess => '$pageName created successfully';
  String get updatedSuccess => '$pageName updated successfully';
  String get deletedSuccess => '$pageName deleted successfully';
  String get uploadedSuccess => '$pageName uploaded successfully';
  String get failedToLoad => 'Failed to load $pageName';

  String get nameAdministrativeDivisions => 'City Name';
  String get hintAdministrativeDivisions => 'E.g.: Atlanta, Bogotá, París, Rome, Sídney, Tokio';

  String get nameCurrenciesCountries => 'Currency Name';
  String get hintCurrenciesCountries => 'E.g.: Dollar, Euro, Peso, Yen';

  String get noCurrenciesAvailable => 'No currencies available';

  String get fetchBaseQuantitiesFailed => 'Failed to fetch Base Quantities';
  String get fetchMaterialTypeFailed => 'Failed to fetch Material Types';
  String get fetchProductSpecificationsFailed => 'Failed to fetch Product Specifications';
  String get fetchProductsFailed => 'Failed to fetch Products';
  String get fetchPackagingTypeFailed => 'Failed to fetch Packaging Types';
  String get fetchMeasurementUnitFailed => 'Failed to fetch Measurement Units';
  String get fetchBrandsFailed => 'Failed to fetch Brands';
  String get fetchColorFailed => 'Failed to fetch Colors';
  String get fetchCurrenciesFailed => 'Failed to fetch Currencies';
  String get fetchProductCategoriesFailed => 'Failed to fetch Product Categories';
  String get fetchProductSubcategoriesFailed => 'Failed to fetch Product Subcategories';
  String get fetchLocationTypeFailed => 'Failed to fetch Product Subcategories';
}

/// Strings utilizados en la página de login
class LoginStrings extends BaseUIStrings {
  const LoginStrings() : super('Login');

  // Strings específicos de login
  final String login = 'Login';
  final String email = 'Email';
  final String password = 'Password';
  final String forgotPassword = 'Forgot password?';
  final String newHereSignUp = 'New here? Sign up';

  final String errorPrefix = 'Error: ';
  final String unknownError = 'Unknown error';
  final String welcomeDefault = 'Welcome to Intermediary App!';
  final String welcomeExplorer = 'Browse. Explore. Find opportunities!';
  final String welcomeExport = 'Locate it. Sell it globally!';
  final String welcomeImport = 'Search. Connect. Import smartly!';
  final String welcomeTitlePrefix = 'Welcome ';
  final String authTokenKey = 'auth_token';

  final String parsingErrorMessage = 'Error parsing response';
  final String networkErrorMessage = 'Network error';
  final String contentTypeJson = 'application/json';
  final String usernameKey = 'username';
  final String passwordKey = 'password';
}

/// Strings específicos para la página de inicio
class HomeStrings extends BaseUIStrings {
  const HomeStrings() : super('Home');

  // --------------------------
  // Textos para la UI
  // --------------------------
  final String appTitle = 'INTERMEDIARY';
  final String searchHint = 'Search ';
  final String confirmLogoutTitle = 'Confirm logout';
  final String confirmLogoutMessage = 'Log out and exit the app?';
  final String cancel = 'Cancel';
  final String exit = 'Exit';
  final String homeTooltip = 'Home';
  final String signOutTooltip = 'Sign out';
  final String searching = 'Searching...';

  // --------------------------
  // Etiquetas para campos específicos
  // --------------------------
  final String productSpecifications = 'P.E.';
  final String packagingType = 'Packaging';
  final String materialType = 'Material';
  final String brand = 'Brand';
  final String price = 'Price';
}

/// Strings para la página de configuración
class SettingsStrings extends BaseUIStrings {
  const SettingsStrings() : super('Settings');

  final String materialTypes = 'Material\nTypes';
  final String packagingTypes = 'Packaging\nTypes';
  final String measurementUnits = 'Measurement\nUnits';
  final String colors = 'Colors\n';
  final String currencies = 'Currencies\n';
  final String brands = 'Brands\n';
  final String productCategories = 'Product\nCategories';
  final String productSubcategories = 'Product\nSubcategories';
  final String products = 'Products\n';
  final String productSpecifications = 'Product\nSpecifications';
  final String productsImages = 'Product\nImages';
  final String productsDocuments = 'Product\nDocuments';
  final String baseQuantities = 'Base\nQuantities';
  final String userProfile = 'User\nProfile';
  final String company = 'Company';
  final String companyDocuments = 'Company\nDocumentssss';
}

/// Strings para la página de Tipos de Material
class MaterialTypesStrings extends BaseUIStrings {
  const MaterialTypesStrings() : super('Material Types');
}

/// Strings para la página de Tipos de Empaque
class PackagingTypesStrings extends BaseUIStrings {
  const PackagingTypesStrings() : super('Packaging Types');

  final String materialType = 'Material Type';
  final String materialTypeRequired = 'Material type is required';
  final String noMaterialTypesAvailable = 'No material types available';
}

/// Strings para la página de Unidades de Medida
class MeasurementUnitsStrings extends BaseUIStrings {
  const MeasurementUnitsStrings() : super('Measurement Unit');

  final String mainUnit = 'Main Unit';
  final String symbol = 'Symbol';
  final String idBaseQuantities = 'Base Quantities';
  final String symbolRequired = 'Symbol is required';
  final String idBaseQuantitiesRequired = 'Base quantities are required';
  final String noBaseQuantitiesAvailable = 'No base quantities available';
}

/// Strings para la página de Colores
class ColorsStrings extends BaseUIStrings {
  const ColorsStrings() : super('Colors');

  final String red = 'Red';
  final String green = 'Green';
  final String blue = 'Blue';
  final String colorValueRequired = 'Color value is required';
}

/// Strings para la página de Monedas
class CurrenciesStrings extends BaseUIStrings {
  const CurrenciesStrings() : super('Currencies');

  final String symbol = 'Symbol';
  final String iso4217Code = 'ISO 4217 Code';
  final String thousandsSeparator = 'Thousands Separator';
  final String decimalSeparator = 'Decimal Separator';
  final String decimalPlaces = 'Decimal Places';
  final String symbolPosition = 'Symbol Position';
  final String beforeAmount = 'Before Amount';
  final String afterAmount = 'After Amount';

  final String symbolRequired = 'Symbol is required';
  final String iso4217CodeRequired = 'ISO 4217 code is required';
  final String thousandsSeparatorRequired = 'Thousands separator is required';
}

/// Strings para la página de Marcas
class BrandsStrings extends BaseUIStrings {
  const BrandsStrings() : super('Brands');
}

/// Strings para la página de Productos
class ProductsStrings extends BaseUIStrings {
  const ProductsStrings() : super('Products');

  final String nombreCorto = 'Short Name';
  final String nombreLargo = 'Long Name';
  final String idProductSubCategories = 'Product Subcategories';

  final String nameShortRequired = 'Short name is required';
  final String nameLargeRequired = 'Long name is required';
  final String idProductSubCategoriesRequired = 'Product subcategories are required';

  final String noProductSubCategoriesAvailable = 'No product subcategories available';
}

/// Strings para la página de Subcategorías de Producto
class LocationTypeStrings extends BaseUIStrings {
  const LocationTypeStrings() : super('Location Type');
}

/// Strings para la página de Categorías de Producto
class ProductCategoriesStrings extends BaseUIStrings {
  const ProductCategoriesStrings() : super('Product Categories');
}

/// Strings para la página de Subcategorías de Producto
class ProductSubcategoriesStrings extends BaseUIStrings {
  const ProductSubcategoriesStrings() : super('Product Subcategories');

  final String idProductCategories = 'Product Categories';
  final String idProductCategoriesRequired = 'Product categories are required';
  final String noProductCategoriesAvailable = 'No product categories available';
}

/// Strings para la página de Especificaciones de Producto
class ProductSpecificationsStrings extends BaseUIStrings {
  const ProductSpecificationsStrings() : super('Product Specifications');

  final String basicInfo = 'Basic';
  final String dimensionsInfo = 'Dimensions';
  final String additionalInfo = 'Additional';

  final String product = 'Product';
  final String packagingType = 'Packaging Type';
  final String dimensionUnit = 'Dimension Unit';
  final String height = 'Height';
  final String length = 'Length';
  final String width = 'Width';
  final String massUnit = 'Mass Unit';
  final String mass = 'Mass';
  final String brand = 'Brand';
  final String color = 'Color';
  final String currency = 'Currency';
  final String price = 'Price';

  final String productRequired = 'Product is required';
  final String packagingTypeRequired = 'Packaging type is required';
  final String dimensionUnitRequired = 'Dimension unit is required';
  final String heightRequired = 'Height is required';
  final String lengthRequired = 'Length is required';
  final String widthRequired = 'Width is required';
  final String massUnitRequired = 'Mass unit is required';
  final String massRequired = 'Mass is required';
  final String brandRequired = 'Brand is required';
  final String colorRequired = 'Color is required';
  final String currencyRequired = 'Currency is required';
  final String priceRequired = 'Price is required';

  final String noProductsAvailable = 'No products available';
  final String noPackagingTypesAvailable = 'No packaging types available';
  final String noDimensionUnitsAvailable = 'No dimension units available';
  final String noMassUnitsAvailable = 'No mass units available';
  final String noBrandsAvailable = 'No brands available';
  final String noColorsAvailable = 'No colors available';
}

/// Strings para la página de Archivos de Producto
class ProductImagesStrings extends BaseUIStrings {
  const ProductImagesStrings() : super('Product Images');

  final String idProducts = 'Products';
  final String productSpecifications = 'Product Specifications';
  final String file = 'File';
  final String selectFile = 'Select file';
  final String fileName = 'File Name';
  final String extension = 'Extension';
  final String imageLocation = 'Image Location';

  final String idProductsRequired = 'Products are required';
  final String productSpecificationsRequired = 'Product specifications are required';
  final String fileRequired = 'File is required';
  final String locationRequired = 'Image location is required';
  final String locationMustBeNumber = 'Image location must be a number';
  final String noProductsAvailable = 'No products available';
  final String noProductSpecificationsAvailable = 'No product specifications available';

  final String errorUploading = 'Error uploading file';
  final String nameFile = 'File:';
  final String location = 'Location:';

  String get errorUpdating => 'Error updating $pageName';
}

/// Strings para la página de Archivos de Producto
class ProductDocumentsStrings extends BaseUIStrings {
  const ProductDocumentsStrings() : super('Product Documents');

  final String idProducts = 'Products';
  final String productSpecifications = 'Product Specifications';
  final String file = 'File';
  final String selectFile = 'Select file';
  final String fileName = 'File Name';
  final String extension = 'Extension';
  final String documentLocation = 'Document Location';

  final String idProductsRequired = 'Products are required';
  final String productSpecificationsRequired = 'Product specifications are required';
  final String fileRequired = 'File is required';
  final String locationRequired = 'Document location is required';
  final String locationMustBeNumber = 'Document location must be a number';
  final String noProductsAvailable = 'No products available';
  final String noProductSpecificationsAvailable = 'No product specifications available';

  final String errorUploading = 'Error uploading file';
  final String nameFile = 'File:';
  final String location = 'Location:';

  String get errorUpdating => 'Error updating $pageName';
}

/// Strings para la página de Archivos de Compañia
class CompanyDocumentsStrings extends BaseUIStrings {
  const CompanyDocumentsStrings() : super('Company Documents');

  final String file = 'File';
  final String selectFile = 'Select file';
  final String fileName = 'File Name';
  final String extension = 'Extension';
  final String documentLocation = 'Document Location';

  final String fileRequired = 'File is required';
  final String locationRequired = 'Document location is required';
  final String locationMustBeNumber = 'Document location must be a number';
  final String noCompanyAvailable = 'No company available';
  final String noLocationTypeAvailable = 'No location available';

  final String idLocationType = 'Location Type';
  final String idLocationTypeRequired = 'Location yype are required';

  final String errorUploading = 'Error uploading file';
  final String nameFile = 'File:';
  final String location = 'Location:';

  String get errorUpdating => 'Error updating $pageName';
}

/// Strings para la página de Cantidades Base
class BaseQuantitiesStrings extends BaseUIStrings {
  const BaseQuantitiesStrings() : super('Base Quantities');
}

/// Strings para el registro de usuario
class RegisterUserStrings extends BaseUIStrings {
  const RegisterUserStrings() : super('User Registration');

  final String email = "Email";
  final String username = "Username";
  final String password = "Password";
  final String role = "Role";
  final String idIdentificationType = "Identification Type";
  final String idIdentificationNumber = "Identification Number";
  final String firstName = "First Name";
  final String secondName = "Middle Name";
  final String firstLastName = "Last Name";
  final String secondLastName = "Second Last Name";
  final String next = "Next";
  final String fieldRequired = "This field is required";
  final String noRolesAvailable = "No roles available";
  final String noIdentificationTypesAvailable = "No identification types available";
  final String errorLoadingRoles = "Error loading roles";
  final String errorLoadingIdentificationTypes = "Error loading identification types";
  final String errorLoadingProfile = "Error loading profile";
  final String errorIdentificationTypesNotFound = "Identification type not found";

  final String failedToLoadRoles = 'Failed to load roles';
  final String failedToLoadIdTypes = 'Failed to load identification types';
  final String failedToLoadIdUserProfile = 'Failed to 222 load user profile';
  final String noPasswordHiddenForSafety = 'Hidden For Safety';
}

/// Strings para el registro de contacto
class RegisterContactStrings extends BaseUIStrings {
  const RegisterContactStrings() : super('Contact Information');

  final String type = 'Company Type';
  final String idIdentificationType = 'Identification Type';
  final String identificationNumber = 'Identification Number';
  final String verificationDigit = 'Verification Digit';
  final String acronym = 'Acronym (Optional)';
  final String fullName = 'Full Name';
  final String address = 'Address (Optional)';
  final String phone = 'Phone (Optional)';
  final String mobile = 'Mobile';
  final String position = 'Position (Optional)';

  final String back = 'Back';
  final String submit = 'Submit';

  final String noTypesAvailable = 'No company types available';
  final String noIdentificationTypesAvailable = 'No identification types available';
  final String loadingIdentificationTypes = 'Loading identification types...';

  final String requiredField = 'This field is required';

  final String registrationSuccess = 'Registration completed successfully';
  final String registrationError = 'Registration failed';
  final String connectionError = 'Connection error';

  final String erroLoadingInitial = 'Error loading initial data';
  final String erroLoadingTypes = 'Error loading types';
  final String errorLoadingProfile = 'Error loading profile';
  final String failedToLoadTypes = 'Failed to load company types';
  final String failedToLoadIdentificationTypes = 'Failed to load identification types';
  final String failedToLoadIdUserContactProfile = 'Failed to load contact profile';
}

/// Strings para empresas
class CompanyStrings extends BaseUIStrings {
  const CompanyStrings() : super('Company');

  final String idIdentificationType = "Identification Type";
  final String identificationNumber = "Identification Number";
  final String verificationDigit = "Verification Digit";
  final String acronym = "Acronym";
  final String fullName = "Full Name";

  final String identificationTypeRequired = 'Identification type is required';
  final String identificationRequired = 'Identification is required';
  final String fullNameRequired = 'Full name is required';
  final String loadingIdentificationTypes = 'Loading identification types';
  final String noIdentificationTypesAvailable = 'No identification types available';
  final String errorLoadingIdentificationTypes = 'Error loading identification types';
  final String failedToLoadIdentificationTypes = 'Failed to load identification types';
}

/// Strings para búsquedas
class AdministrativeDivisionsStrings extends BaseUIStrings {
  const AdministrativeDivisionsStrings() : super('Administrative Divisions Search');

  final String failedToLoadAdministrativeDivisions = 'Failed to load administrative divisions';
}

// Strings para búsquedas
class SearchCurrenciesCountriesStrings extends BaseUIStrings {
  const SearchCurrenciesCountriesStrings() : super('Currencies Countries Search');

  final String failedToLoadCurrenciesCountriesStrings = 'Failed to load currencies xountries';
}

class SearchCurrenciesAllStrings extends BaseUIStrings {
  const SearchCurrenciesAllStrings() : super('Currencies Search');

  final String currenciesTitle = 'Currencies';
  final String selectedCurrencyId = 'Selected Currency ID:';
  final String selectCurrency = 'Please select a currency:';
  final String failedToLoadCurrencies = 'Failed to load currencies';
  final String errorLoadingCurrencies = 'Error loading currencies';
}

class SearchProductsStrings extends BaseUIStrings {
  const SearchProductsStrings() : super('Products Search');

  final String productsSearchTitle = 'Search Products11';
  final String productsSearchLabel = 'Products';
  final String failedToLoadProducts = 'Failed to load products';
  final String productsSearchHintText = 'Search products...';
}
