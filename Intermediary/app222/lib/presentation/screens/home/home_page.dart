import 'package:app/bases/Strings/base_ui_strings.dart';
import 'package:app/presentation/screens/home/home_search_page.dart';
import 'package:app/utils/logs/logger.dart';
import 'dart:async';
import 'package:app/bases/layout/footer_page.dart';
import 'package:app/core/constans/app_constants.dart';
import 'package:app/core/constans/app_routes.dart';
import 'package:app/core/services/storage_service.dart';
import 'package:app/presentation/searchs_products/searchs_products_model.dart';
import 'package:app/presentation/searchs_products/searchs_products_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:app/presentation/screens/settings/settings_page.dart';

// 2. CONSTANTES
final _textStrings = const HomeStrings();

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  final TextEditingController _searchController =
      TextEditingController(); // Controlador de búsqueda
  final SearchProductsService _searchService =
      SearchProductsService(); // Servicio para realizar búsquedas
  late TabController _tabController; // Controlador de las pestañas
  late List<Map<String, dynamic>>
  _filteredIconItems; // Elementos filtrados para las pestañas
  Timer?
  _debounce; // Temporizador para evitar búsquedas repetidas mientras el usuario escribe
  List<SearchProductsModel> _searchProductsModelResults =
      []; // Resultados de productos encontrados
  bool _isSearching = false; // Estado de la búsqueda
  String selectedItemSearch =
      'Products'; // Ítem actualmente seleccionado para búsqueda

  final List<Map<String, dynamic>> _allIconItems = [
    {
      'icon': Icons.settings,
      'label': 'Settings',
      'color': const Color.fromRGBO(169, 169, 169, 1.0),
    },
    {
      'icon': Icons.shopping_bag,
      'label': 'Products',
      'color': const Color.fromRGBO(0, 128, 128, 1.0),
    },
    {
      'icon': Icons.business,
      'label': 'Company',
      'color': const Color.fromRGBO(139, 69, 19, 1.0),
    },
    {
      'icon': Icons.flag,
      'label': 'Countries',
      'color': const Color.fromRGBO(75, 0, 130, 1.0),
    },
    {
      'icon': Icons.public,
      'label': 'World',
      'color': const Color.fromRGBO(0, 0, 139, 1.0),
    },
    {
      'icon': Icons.access_time,
      'label': 'Recent',
      'color': const Color.fromRGBO(0, 128, 0, 1.0),
    },
    {
      'icon': Icons.favorite_border,
      'label': 'Favorites',
      'color': const Color.fromRGBO(255, 0, 0, 1.0),
    },
    {
      'icon': Icons.new_releases,
      'label': 'News',
      'color': const Color.fromRGBO(255, 140, 0, 1.0),
    },
    {
      'icon': Icons.inbox,
      'label': 'Lockers',
      'color': const Color.fromRGBO(128, 0, 128, 1.0),
    },
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(
      this,
    ); // Observador para cambios en el ciclo de vida de la app
    _initializeTabs(); // Inicializa las pestañas según la configuración del usuario
  }

  // Inicializa las pestañas filtrando los elementos según el rol del usuario.
  void _initializeTabs() {
    _filteredIconItems =
        _allIconItems.where((item) {
          if (item['label'] == 'Settings') {
            return StorageService().getUserRole() ==
                'ROLE_IMPORT'; // Solo muestra "Settings" si el rol es 'ROLE_IMPORT'
          }
          return true;
        }).toList();

    _tabController = TabController(
      length: _filteredIconItems.length,
      vsync: this,
    ); // Controlador de las pestañas
    _resetToProductsTab(); // Establece la pestaña inicial en "Products"
  }

  // Resetea la vista de las pestañas a la de "Products" cuando se vuelve de la pantalla de configuración
  void _resetToProductsTab() {
    final productsIndex = _filteredIconItems.indexWhere(
      (item) => item['label'] == 'Products',
    );
    if (productsIndex != -1) {
      _tabController.animateTo(
        productsIndex,
      ); // Mueve a la pestaña de "Products"
      setState(() {
        selectedItemSearch = 'Products'; // Actualiza la búsqueda a "Products"
        _searchController.clear(); // Limpiar el controlador de búsqueda
        _searchProductsModelResults = []; // Limpiar los resultados de búsqueda
        _isSearching = false; // Desactivar el estado de búsqueda
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _resetToProductsTab(); // Restablece la pestaña de productos cuando la app se reanuda
    }
  }

  @override
  void dispose() {
    _debounce?.cancel(); // Cancela el temporizador si existe
    _tabController.dispose(); // Elimina el controlador de las pestañas
    _searchController.dispose(); // Elimina el controlador de búsqueda
    WidgetsBinding.instance.removeObserver(
      this,
    ); // Elimina el observador del ciclo de vida de la app
    super.dispose();
  }

  // Muestra un diálogo de confirmación de salida
  Future<bool> _showExitDialog() async {
    return await showDialog(
          context: context,
          builder:
              (context) => AlertDialog(
                title: Text(_textStrings.confirmLogoutTitle),
                content: Text(_textStrings.confirmLogoutMessage),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: Text(_textStrings.cancel),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    child: Text(_textStrings.exit),
                  ),
                ],
              ),
        ) ??
        false; // Retorna si el usuario quiere salir
  }

  // Maneja el cierre de sesión del usuario
  void _handleLogout() async {
    final shouldLogout =
        await _showExitDialog(); // Muestra el diálogo de salida
    if (!shouldLogout || !mounted) {
      return; // Si el usuario no desea salir o la vista ya no está montada, no hace nada
    }

    await StorageService().clearAuthData(); // Limpia los datos de autenticación
    if (!mounted) return;

    // Dependiendo de la plataforma, se maneja el cierre de sesión de diferente forma
    if (Theme.of(context).platform == TargetPlatform.android) {
      SystemNavigator.pop(); // Cierra la app en Android
    } else {
      Get.offAllNamed(
        AppRoutes.login,
      ); // Redirige a la página de login en otras plataformas
    }
  }

  // Maneja el cambio en el campo de búsqueda
  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) {
      _debounce?.cancel(); // Cancela el temporizador si está activo
    }

    if (query.length < 3) {
      setState(() {
        _searchProductsModelResults =
            []; // Limpia los resultados si la búsqueda es menor a 3 caracteres
        _isSearching = false; // Desactiva el estado de búsqueda
      });
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 500), () async {
      if (!mounted) return;

      setState(() => _isSearching = true); // Activa el estado de búsqueda

      try {
        List<SearchProductsModel> results =
            []; // Lista para almacenar los resultados de búsqueda

        try {
          // Según el ítem seleccionado, se hace una búsqueda diferente
          switch (selectedItemSearch) {
            case 'Products':
            case 'Company':
            case 'Countries':
              results = await _searchService.fetchSearchProductsHome(
                selectedItemSearch,
                query,
              ); // Llama al servicio de búsqueda
              break;
            case 'World':
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('EN CONSTRUCCION'),
                  duration: Duration(seconds: 1),
                ),
              );
              break;
            case 'Settings':
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('NO HABILITADO'),
                  duration: Duration(seconds: 1),
                ),
              );
              return;
            default:
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('EN CONSTRUCCION'),
                  duration: Duration(seconds: 1),
                ),
              );
              return;
          }

          if (!mounted) return;

          setState(() {
            _searchProductsModelResults =
                results; // Actualiza los resultados de búsqueda
            _isSearching = false; // Desactiva el estado de búsqueda
          });
        } catch (e) {
          Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
        }
      } catch (e) {
        Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
        if (!mounted) return;
        setState(() => _isSearching = false);
        setState(
          () => _searchProductsModelResults = [],
        ); // Limpia los resultados en caso de error
      }
    });
  }

  // Navega a la página de configuración
  void _navigateToSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SettingsPage()),
    ).then((_) {
      _resetToProductsTab(); // Restablece la pestaña a "Products" después de salir de configuración
    });
  }

  // Construye los resultados de búsqueda
  Widget _buildSearchResults() {
    return HomeSearchResultsPage(
      isSearching: _isSearching,
      searchResults: _searchProductsModelResults,
      backgroundImagePath: AppConst.backgroundImagePath,
      textStrings: _textStrings,
    );
  }

  // Construye el contenido de las pestañas
  Widget _buildTabContent() {
    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage(AppConst.backgroundImagePath),
              fit: BoxFit.cover,
            ),
          ),
        ),

        // Muestra el título de la pestaña seleccionada
        Center(
          child: Text(
            _filteredIconItems[_tabController
                .index]['label'], // Título de la pestaña
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return BaseLayout(
      child: Scaffold(
        appBar: AppBar(
          title: Text(_textStrings.appTitle), // Título de la app
          backgroundColor: Colors.transparent,
          elevation: 0,
          actions: [
            // Botón para salir de la app
            IconButton(
              icon: const Icon(Icons.home),
              onPressed: () async {
                await StorageService()
                    .clearAuthData(); // Limpia los datos de autenticación
                Get.offAllNamed(
                  AppRoutes.login,
                ); // Redirige a la página de login
              },
              tooltip: _textStrings.homeTooltip,
            ),
            // Botón para cerrar sesión
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: _handleLogout,
              tooltip: _textStrings.signOutTooltip,
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(150),
            child: Column(
              children: [
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(
                        (0.7 * 255).round(),
                      ), // Fondo semi-transparente
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.black.withAlpha((0.3 * 255).round()),
                        width: 1,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 6,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller:
                          _searchController, // Controlador del campo de búsqueda
                      decoration: InputDecoration(
                        hintText:
                            '${_textStrings.searchHint} ${selectedItemSearch.toLowerCase()}',
                        prefixIcon: const Icon(Icons.search),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 15,
                        ),
                      ),
                      onChanged:
                          _onSearchChanged, // Maneja los cambios en el campo de búsqueda
                    ),
                  ),
                ),
                // Barra de pestañas
                TabBar(
                  controller: _tabController,
                  isScrollable: true,
                  indicatorColor: Colors.black87,
                  indicatorWeight: 3,
                  labelColor: Colors.black,
                  unselectedLabelColor: Colors.grey[600],
                  onTap: (index) {
                    final selectedItem =
                        _filteredIconItems[index]; // Obtiene el ítem seleccionado de las pestañas
                    setState(() {
                      selectedItemSearch =
                          selectedItem['label']; // Actualiza la búsqueda al ítem seleccionado
                    });
                    _searchController.clear(); // Limpia el campo de búsqueda

                    if (selectedItem['label'] == 'Settings') {
                      _navigateToSettings(); // Navega a la página de configuración
                    } else {
                      setState(() {
                        _searchProductsModelResults =
                            []; // Limpia los resultados de búsqueda
                      });
                    }
                  },
                  tabs:
                      _filteredIconItems
                          .map(
                            (item) => Tab(
                              icon: Icon(item['icon'], color: item['color']),
                              text: item['label'],
                            ),
                          )
                          .toList(), // Muestra las pestañas con iconos y etiquetas
                ),
              ],
            ),
          ),
        ),
        body: Column(
          children: [
            if (_searchProductsModelResults.isNotEmpty || _isSearching)
              Expanded(
                child: _buildSearchResults(),
              ), // Si hay resultados de búsqueda, muestra los resultados
            if (_searchProductsModelResults.isEmpty && !_isSearching)
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: List.generate(
                    _filteredIconItems.length,
                    (index) => _buildTabContent(),
                  ),
                ), // Muestra el contenido de la pestaña si no hay resultados
              ),
          ],
        ),
      ),
    );
  }
}
