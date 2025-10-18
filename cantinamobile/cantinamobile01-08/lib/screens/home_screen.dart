import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../utils/overflow_config.dart';
import '../models/cart_item.dart';
import '../services/cart_service.dart';
import '../providers/app_provider.dart';
import '../services/api_service.dart';
import '../models/produto.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _categoryScrollController = ScrollController();
  int _selectedCategoryIndex = 0;
  String _searchQuery = '';
  final CartService _cartService = CartService();
  List<Produto> _produtos = [];
  bool _isLoading = true;
  
  void _addToCart(Produto product) {
    final cartItem = CartItem(
      id: product.id.toString(),
      name: product.nome,
      price: product.preco,
      image: '🛒',
    );
    
    _cartService.addItem(cartItem);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${product.nome} adicionado ao carrinho!',
          style: GoogleFonts.poppins(color: Colors.white),
        ),
        backgroundColor: AppTheme.primaryColor,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  List<String> _categories = ['Todos'];
  
  // Mapeamento de categorias para nomes mais amigáveis
  String _mapCategoryName(String originalName) {
    final mapping = {
      'salgadinho': 'Salgadinhos',
      'salgadinhos': 'Salgadinhos',
      'carne e frios': 'Salgados',
      'carnes & frios': 'Salgados',
      'carne': 'Salgados', 
      'frios': 'Salgados',
      'salgados': 'Salgados',
      'salgado': 'Salgados',
      'bebida': 'Bebidas',
      'bebidas': 'Bebidas',
      'suco': 'Bebidas',
      'sucos': 'Bebidas',
      'doce': 'Doces',
      'doces': 'Doces',
      'sorvete': 'Sorvetes',
      'sorvetes': 'Sorvetes',
      'frango': 'Sorvetes',
      'bolacha': 'Bolachas',
      'bolachas': 'Bolachas',
      'biscoito': 'Bolachas',
      'biscoitos': 'Bolachas',
      'queijo': 'Bolachas',
      'queijos': 'Bolachas',
      'lanche': 'Lanches',
      'lanches': 'Lanches',
    };
    
    final key = originalName.toLowerCase();
    return mapping[key] ?? originalName;
  }
  
  void _loadCategories() {
    // Extrair categorias únicas dos produtos
    final Set<String> categoryNames = {'Todos'};
    
    for (final produto in _produtos) {
      if (produto.categoria != null && produto.categoria!['nome'] != null) {
        final originalName = produto.categoria!['nome'].toString();
        final mappedName = _mapCategoryName(originalName);
        categoryNames.add(mappedName);
      }
    }
    
    setState(() {
      _categories = categoryNames.toList();
    });
    
    print('Categorias carregadas: $_categories');
  }

  void _loadProdutos() async {
    setState(() {
      _isLoading = true;
    });
    
    final produtos = await ApiService.getProdutos();
    
    setState(() {
      _produtos = produtos;
      _isLoading = false;
    });
    
    // Carregar categorias após carregar produtos
    _loadCategories();
  }

  List<Produto> get _filteredProducts {
    List<Produto> products = _produtos;
    
    // Filtrar por categoria
    if (_selectedCategoryIndex > 0) {
      final selectedCategory = _categories[_selectedCategoryIndex];
      print('Filtrando por categoria: $selectedCategory');
      
      products = products.where((product) {
        if (product.categoria != null && product.categoria!['nome'] != null) {
          final originalCategoryName = product.categoria!['nome'].toString();
          final mappedCategoryName = _mapCategoryName(originalCategoryName);
          final match = mappedCategoryName.toLowerCase() == selectedCategory.toLowerCase();
          if (match) {
            print('Produto ${product.nome} corresponde à categoria $selectedCategory');
          }
          return match;
        }
        return false;
      }).toList();
      
      print('Produtos filtrados: ${products.length}');
    }
    
    // Filtrar por pesquisa
    if (_searchQuery.isNotEmpty) {
      products = products.where((product) {
        return product.nome.toLowerCase().contains(_searchQuery.toLowerCase());
      }).toList();
    }
    
    return products;
  }

  @override
  void initState() {
    super.initState();
    _loadProdutos();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0A0E27),
              Color(0xFF1A1F3A),
              Color(0xFF2D1B69),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              _buildSearchBar(),
              _buildCategories(),
              Expanded(child: _buildProductGrid()),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => _showDrawer(context),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.surfaceColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const FaIcon(
                FontAwesomeIcons.bars,
                color: Colors.white,
                size: 20,
              ),
            ),
          ).animate().fadeIn().slideX(begin: -0.3),
          const Spacer(),
          Column(
            children: [
              Text(
                'FiebFood Cantina',
                style: GoogleFonts.poppins(
                  fontSize: Responsive.sp(context, 16).clamp(14.0, 18.0),
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                'Alimentação Saudável',
                style: GoogleFonts.poppins(
                  fontSize: Responsive.sp(context, 10).clamp(10.0, 12.0),
                  color: Colors.white.withOpacity(0.7),
                ),
              ),
            ],
          ).animate().fadeIn(delay: 200.ms),
          const Spacer(),
          GestureDetector(
            onTap: () => Navigator.pushNamed(context, '/cart'),
            child: Stack(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const FaIcon(
                    FontAwesomeIcons.shoppingCart,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                ListenableBuilder(
                  listenable: _cartService,
                  builder: (context, child) {
                    if (_cartService.totalItems == 0) return const SizedBox.shrink();
                    return Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: AppTheme.secondaryColor,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          _cartService.totalItems.toString(),
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ).animate().fadeIn(delay: 400.ms).slideX(begin: 0.3),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.surfaceColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: TextField(
          controller: _searchController,
          style: GoogleFonts.poppins(color: Colors.white),
          onChanged: (value) {
            setState(() {
              _searchQuery = value;
            });
          },
          decoration: InputDecoration(
            hintText: 'Buscar produtos...',
            hintStyle: GoogleFonts.poppins(
              color: Colors.white.withOpacity(0.5),
            ),
            prefixIcon: const FaIcon(
              FontAwesomeIcons.search,
              color: Colors.white54,
              size: 18,
            ),
            suffixIcon: _searchQuery.isNotEmpty
                ? IconButton(
                    onPressed: () {
                      _searchController.clear();
                      setState(() {
                        _searchQuery = '';
                      });
                    },
                    icon: const FaIcon(
                      FontAwesomeIcons.times,
                      color: Colors.white54,
                      size: 16,
                    ),
                  )
                : null,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.all(16),
          ),
        ),
      ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.3),
    );
  }

  Widget _buildCategories() {
    return Container(
      height: Responsive.isSmallDevice(context) ? 70 : 80,
      margin: EdgeInsets.symmetric(vertical: Responsive.isSmallDevice(context) ? 16 : 20),
      child: Listener(
        onPointerSignal: (pointerSignal) {
          if (pointerSignal is PointerScrollEvent) {
            final double scrollDelta = pointerSignal.scrollDelta.dy;
            _categoryScrollController.animateTo(
              _categoryScrollController.offset + scrollDelta,
              duration: const Duration(milliseconds: 100),
              curve: Curves.easeOut,
            );
          }
        },
        child: Scrollbar(
          controller: _categoryScrollController,
          thumbVisibility: true,
          child: ListView.builder(
            controller: _categoryScrollController,
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            physics: const BouncingScrollPhysics(),
            itemCount: _categories.length,
            itemBuilder: (context, index) {
              final isSelected = index == _selectedCategoryIndex;
              return GestureDetector(
                onTap: () {
                  print('Categoria selecionada: ${_categories[index]} (index: $index)');
                  setState(() {
                    _selectedCategoryIndex = index;
                  });
                },
                child: Container(
                  margin: EdgeInsets.only(
                    right: index == _categories.length - 1 ? 20 : 16,
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: Responsive.isSmallDevice(context) ? 20 : 28,
                    vertical: Responsive.isSmallDevice(context) ? 12 : 16,
                  ),
                  constraints: BoxConstraints(
                    minWidth: Responsive.isSmallDevice(context) ? 100 : 120,
                    minHeight: Responsive.isSmallDevice(context) ? 50 : 60,
                  ),
                  decoration: BoxDecoration(
                    gradient: isSelected
                        ? const LinearGradient(
                            colors: [AppTheme.primaryColor, Color(0xFF8B7EFF)],
                          )
                        : null,
                    color: isSelected ? null : AppTheme.surfaceColor,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: AppTheme.primaryColor.withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                  ),
                  child: Center(
                    child: Text(
                      _categories[index],
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                        fontSize: Responsive.sp(context, 14).clamp(12.0, 16.0),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ).animate(delay: (index * 100).ms).fadeIn().slideX(begin: 0.3);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildProductGrid() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: AppTheme.primaryColor,
        ),
      );
    }
    
    final products = _filteredProducts;
    
    if (products.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.surfaceColor.withOpacity(0.5),
                shape: BoxShape.circle,
              ),
              child: const FaIcon(
                FontAwesomeIcons.search,
                color: Colors.white54,
                size: 40,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Nenhum produto encontrado',
              style: GoogleFonts.poppins(
                color: Colors.white.withOpacity(0.7),
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _searchQuery.isNotEmpty
                  ? 'Tente buscar por outro termo'
                  : 'Não há produtos nesta categoria',
              style: GoogleFonts.poppins(
                color: Colors.white.withOpacity(0.5),
                fontSize: 14,
              ),
            ),
          ],
        ).animate().fadeIn(),
      );
    }
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GridView.builder(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: Responsive.isLargeDevice(context) ? 3 : 2,
          childAspectRatio: Responsive.isLargeDevice(context) 
              ? 0.9 
              : Responsive.isSmallDevice(context) ? 0.75 : 0.8,
          crossAxisSpacing: Responsive.isSmallDevice(context) ? 12 : 16,
          mainAxisSpacing: Responsive.isSmallDevice(context) ? 12 : 16,
        ),
        itemCount: products.length,
        itemBuilder: (context, index) {
          final product = products[index];
          return GestureDetector(
            onTap: () => _showProductDetails(product),
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.cardColor,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceColor,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(20),
                        topRight: Radius.circular(20),
                      ),
                    ),
                    child: const Center(
                      child: Text(
                        '🛒',
                        style: TextStyle(fontSize: 40),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Padding(
                    padding: EdgeInsets.all(Responsive.isSmallDevice(context) ? 8 : 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.nome,
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: Responsive.sp(context, 12).clamp(11.0, 14.0),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          product.descricao ?? '',
                          style: GoogleFonts.poppins(
                            color: Colors.white.withOpacity(0.6),
                            fontSize: Responsive.sp(context, 10).clamp(9.0, 11.0),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const Spacer(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'R\$ ${product.preco.toStringAsFixed(2).replaceAll('.', ',')}',
                              style: GoogleFonts.poppins(
                                color: AppTheme.secondaryColor,
                                fontWeight: FontWeight.bold,
                                fontSize: Responsive.sp(context, 14).clamp(12.0, 16.0),
                              ),
                            ),
                            GestureDetector(
                              onTap: () => _addToCart(product),
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [AppTheme.primaryColor, Color(0xFF8B7EFF)],
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const FaIcon(
                                  FontAwesomeIcons.plus,
                                  color: Colors.white,
                                  size: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ).animate(delay: (index * 100).ms).fadeIn().slideY(begin: 0.3),
          );
        },
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      height: Responsive.isSmallDevice(context) ? 70 : 80,
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(25),
          topRight: Radius.circular(25),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(FontAwesomeIcons.home, 'Início', true),
          GestureDetector(
            onTap: () => Navigator.pushNamed(context, '/orders'),
            child: _buildNavItem(FontAwesomeIcons.shoppingBag, 'Pedidos', false),
          ),
          GestureDetector(
            onTap: () => Navigator.pushNamed(context, '/history'),
            child: _buildNavItem(FontAwesomeIcons.history, 'Histórico', false),
          ),
          GestureDetector(
            onTap: () => Navigator.pushNamed(context, '/profile'),
            child: _buildNavItem(FontAwesomeIcons.user, 'Perfil', false),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, bool isSelected) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            gradient: isSelected
                ? const LinearGradient(
                    colors: [AppTheme.primaryColor, Color(0xFF8B7EFF)],
                  )
                : null,
            borderRadius: BorderRadius.circular(12),
          ),
          child: FaIcon(
            icon,
            color: isSelected ? Colors.white : Colors.white54,
            size: 18,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: GoogleFonts.poppins(
            color: isSelected ? Colors.white : Colors.white54,
            fontSize: Responsive.sp(context, 9).clamp(8.0, 10.0),
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ],
    );
  }

  void _showProductDetails(Produto product) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.9,
        builder: (context, scrollController) => Container(
          decoration: const BoxDecoration(
            color: AppTheme.surfaceColor,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(25),
              topRight: Radius.circular(25),
            ),
          ),
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.9,
            minHeight: MediaQuery.of(context).size.height * 0.5,
          ),
          child: Column(
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: OverflowConfig.responsivePadding(context),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Imagem do produto
                      Container(
                        width: double.infinity,
                        height: Responsive.isSmallDevice(context) ? 150 : 200,
                        decoration: BoxDecoration(
                          color: AppTheme.cardColor,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Center(
                          child: Text(
                            '🛒',
                            style: TextStyle(fontSize: 80),
                          ),
                        ),
                      ).animate().fadeIn().scale(),
                      const SizedBox(height: 20),
                      
                      // Nome do produto
                      Text(
                        product.nome,
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: Responsive.sp(context, 24).clamp(20.0, 28.0),
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ).animate(delay: 200.ms).fadeIn().slideX(begin: -0.3),
                      const SizedBox(height: 8),
                      
                      // Categoria
                      if (product.categoria != null && product.categoria!['nome'] != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppTheme.primaryColor.withOpacity(0.3)),
                          ),
                          child: Text(
                            _mapCategoryName(product.categoria!['nome'].toString()),
                            style: GoogleFonts.poppins(
                              color: AppTheme.primaryColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ).animate(delay: 300.ms).fadeIn().slideX(begin: -0.3),
                      const SizedBox(height: 16),
                      
                      // Preço
                      Text(
                        'R\$ ${product.preco.toStringAsFixed(2).replaceAll('.', ',')}',
                        style: GoogleFonts.poppins(
                          color: AppTheme.secondaryColor,
                          fontSize: Responsive.sp(context, 28).clamp(24.0, 32.0),
                          fontWeight: FontWeight.bold,
                        ),
                      ).animate(delay: 400.ms).fadeIn().slideX(begin: -0.3),
                      const SizedBox(height: 20),
                      
                      // Descrição
                      Text(
                        'Descrição',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ).animate(delay: 500.ms).fadeIn().slideX(begin: -0.3),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppTheme.cardColor,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.white.withOpacity(0.1)),
                        ),
                        child: Text(
                          product.descricao?.isNotEmpty == true 
                              ? product.descricao! 
                              : 'Delicioso produto da nossa cantina. Feito com ingredientes frescos e de qualidade.',
                          style: GoogleFonts.poppins(
                            color: Colors.white.withOpacity(0.8),
                            fontSize: 14,
                            height: 1.5,
                          ),
                        ),
                      ).animate(delay: 600.ms).fadeIn().slideY(begin: 0.3),
                      const SizedBox(height: 20),
                      
                      // Informações adicionais
                      if (product.categoria != null)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppTheme.primaryColor.withOpacity(0.2)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const FaIcon(
                                    FontAwesomeIcons.info,
                                    color: AppTheme.primaryColor,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Informações',
                                    style: GoogleFonts.poppins(
                                      color: AppTheme.primaryColor,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '• Produto disponível na cantina\n• Pagamento no local ou online\n• Retirada imediata após o pedido',
                                style: GoogleFonts.poppins(
                                  color: Colors.white.withOpacity(0.8),
                                  fontSize: 12,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ).animate(delay: 700.ms).fadeIn().slideY(begin: 0.3),
                      const SizedBox(height: 30),
                      
                      // Botão adicionar ao carrinho
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            _addToCart(product);
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ).copyWith(
                            backgroundColor: MaterialStateProperty.all(Colors.transparent),
                          ),
                          child: Ink(
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [AppTheme.primaryColor, Color(0xFF8B7EFF)],
                              ),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Container(
                              alignment: Alignment.center,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const FaIcon(
                                    FontAwesomeIcons.shoppingCart,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    'Adicionar ao Carrinho',
                                    style: GoogleFonts.poppins(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ).animate(delay: 800.ms).fadeIn().slideY(begin: 0.3),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDrawer(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context, listen: false);
    
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: AppTheme.surfaceColor,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(25),
            topRight: Radius.circular(25),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: EdgeInsets.symmetric(vertical: Responsive.isSmallDevice(context) ? 8 : 12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: OverflowConfig.responsivePadding(context),
              child: Column(
                children: [
                  _buildDrawerItem(
                    FontAwesomeIcons.shoppingCart,
                    appProvider.translate('cart') ?? 'Carrinho',
                    () => Navigator.pushNamed(context, '/cart'),
                  ),
                  _buildDrawerItem(
                    FontAwesomeIcons.shoppingBag,
                    'Meus Pedidos',
                    () => Navigator.pushNamed(context, '/orders'),
                  ),
                  _buildDrawerItem(
                    FontAwesomeIcons.history,
                    appProvider.translate('history') ?? 'Histórico',
                    () => Navigator.pushNamed(context, '/history'),
                  ),


                  _buildDrawerItem(
                    FontAwesomeIcons.creditCard,
                    appProvider.translate('payments') ?? 'Pagamentos',
                    () => Navigator.pushNamed(context, '/payments'),
                  ),
                  _buildDrawerItem(
                    FontAwesomeIcons.user,
                    appProvider.translate('profile') ?? 'Perfil',
                    () => Navigator.pushNamed(context, '/profile'),
                  ),
                  _buildDrawerItem(
                    FontAwesomeIcons.cog,
                    appProvider.translate('settings') ?? 'Configurações',
                    () => Navigator.pushNamed(context, '/settings'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem(IconData icon, String title, VoidCallback onTap) {
    return Container(
      margin: EdgeInsets.only(bottom: Responsive.isSmallDevice(context) ? 4 : 8),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(
          horizontal: Responsive.isSmallDevice(context) ? 12 : 16,
          vertical: Responsive.isSmallDevice(context) ? 4 : 8,
        ),
        leading: Container(
          padding: EdgeInsets.all(Responsive.isSmallDevice(context) ? 6 : 8),
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: FaIcon(
            icon,
            color: AppTheme.primaryColor,
            size: Responsive.isSmallDevice(context) ? 16 : 18,
          ),
        ),
        title: Text(
          title,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w500,
            fontSize: Responsive.sp(context, 14).clamp(12.0, 16.0),
          ),
        ),
        trailing: FaIcon(
          FontAwesomeIcons.chevronRight,
          color: Colors.white54,
          size: Responsive.isSmallDevice(context) ? 12 : 14,
        ),
        onTap: () {
          Navigator.pop(context);
          onTap();
        },
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _categoryScrollController.dispose();
    super.dispose();
  }
}