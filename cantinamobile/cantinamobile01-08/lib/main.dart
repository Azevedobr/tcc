import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'theme/app_theme.dart';
import 'widgets/custom_text_field.dart';
import 'widgets/gradient_button.dart';
import 'utils/validators.dart';
import 'screens/home_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/edit_profile_screen.dart';
import 'screens/history_screen.dart';
import 'screens/orders_screen.dart';
import 'screens/payments_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/change_password_screen.dart';
import 'screens/terms_screen.dart';
import 'screens/privacy_screen.dart';
import 'models/cart_item.dart';
import 'utils/responsive.dart';
import 'utils/mobile_config.dart';
import 'utils/overflow_config.dart';
import 'providers/app_provider.dart';
import 'services/api_service.dart';
import 'services/auth_service.dart';
import 'services/password_reset_service.dart';
import 'models/user.dart';

void main() {
  OverflowConfig.setupGlobalOverflowHandling();
  runApp(
    ChangeNotifierProvider(
      create: (context) => AppProvider(),
      child: const FiebFoodApp(),
    ),
  );
}

class FiebFoodApp extends StatelessWidget {
  const FiebFoodApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, appProvider, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'FiebFood',
          theme: AppTheme.darkTheme,
          initialRoute: '/',
          routes: {
            '/': (context) => const SplashScreen(),
            '/login': (context) => const LoginScreen(),
            '/register': (context) => const RegisterScreen(),
            '/forgot-password': (context) => const ForgotPasswordScreen(),
            '/home': (context) => const HomeScreen(),
            '/cart': (context) => const CartScreen(),
            '/profile': (context) => const ProfileScreen(),
            '/edit-profile': (context) => const EditProfileScreen(),
            '/history': (context) => const HistoryScreen(),
            '/orders': (context) => const OrdersScreen(),
            '/payments': (context) => const PaymentsScreen(),
            '/settings': (context) => const SettingsScreen(),
            '/change-password': (context) => const ChangePasswordScreen(),
            '/terms': (context) => const TermsScreen(),
            '/privacy': (context) => const PrivacyScreen(),
          },
        );
      },
    );
  }
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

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
          child: Padding(
            padding: OverflowConfig.responsivePadding(context),
            child: Column(
              children: [
                const Spacer(),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF6C63FF).withOpacity(0.3),
                        blurRadius: 30,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                  child: Image.asset(
                    'assets/images/tcc.png',
                    height: Responsive.hp(context, 20),
                    fit: BoxFit.contain,
                  ),
                ).animate().scale(duration: 800.ms, curve: Curves.elasticOut),
                SizedBox(height: Responsive.isSmallDevice(context) ? 30 : 40),
                Text(
                  'FiebFood',
                  style: GoogleFonts.poppins(
                    fontSize: Responsive.sp(context, 32),
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 2,
                  ),
                ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.3),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'Transforme seu pedido saudável\nEncontrando os melhores produtos na nossa loja',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: Responsive.sp(context, 14),
                      color: Colors.white.withOpacity(0.8),
                      height: 1.5,
                    ),
                  ),
                ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.3),
                const Spacer(),
                Column(
                  children: [
                    GradientButton(
                      text: 'Entrar',
                      onPressed: () {
                        Navigator.pushNamed(context, '/login');
                      },
                    ).animate().fadeIn(delay: 900.ms).slideY(begin: 0.3),
                    const SizedBox(height: 16),
                    GradientButton(
                      text: 'Criar conta',
                      isOutlined: true,
                      onPressed: () {
                        Navigator.pushNamed(context, '/register');
                      },
                    ).animate().fadeIn(delay: 1200.ms).slideY(begin: 0.3),
                  ],
                ),
                SizedBox(height: Responsive.isSmallDevice(context) ? 30 : 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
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
          child: Padding(
            padding: OverflowConfig.responsivePadding(context),
            child: SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: Responsive.isSmallDevice(context) ? 20 : 40),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const FaIcon(FontAwesomeIcons.arrowLeft, color: Colors.white),
                    ).animate().fadeIn().slideX(begin: -0.3),
                    const SizedBox(height: 20),
                    Text(
                      'Bem-vindo\nde volta!',
                      style: GoogleFonts.poppins(
                        fontSize: Responsive.sp(context, 28),
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        height: 1.2,
                      ),
                    ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.3),
                    const SizedBox(height: 8),
                    Text(
                      'Entre com sua conta para continuar',
                      style: GoogleFonts.poppins(
                        fontSize: Responsive.sp(context, 14),
                        color: Colors.white.withOpacity(0.7),
                      ),
                    ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.3),
                    SizedBox(height: Responsive.isSmallDevice(context) ? 30 : 40),
                    CustomTextField(
                      controller: _emailController,
                      label: 'E-mail',
                      hint: 'Digite seu e-mail',
                      keyboardType: TextInputType.emailAddress,
                      prefixIcon: FontAwesomeIcons.envelope,
                      validator: Validators.email,
                    ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.3),
                    SizedBox(height: Responsive.isSmallDevice(context) ? 16 : 24),
                    CustomTextField(
                      controller: _passwordController,
                      label: 'Senha',
                      hint: 'Digite sua senha',
                      isPassword: true,
                      prefixIcon: FontAwesomeIcons.lock,
                      validator: Validators.password,
                    ).animate().fadeIn(delay: 800.ms).slideY(begin: 0.3),
                    const SizedBox(height: 16),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          Navigator.pushNamed(context, '/forgot-password');
                        },
                        child: Text(
                          'Esqueceu a senha?',
                          style: GoogleFonts.poppins(
                            color: const Color(0xFF6C63FF),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ).animate().fadeIn(delay: 1000.ms),
                    SizedBox(height: Responsive.isSmallDevice(context) ? 24 : 32),
                    GradientButton(
                      text: 'Entrar',
                      onPressed: () async {
                        if (_formKey.currentState!.validate()) {
                          final user = await ApiService.loginUser(
                            _emailController.text,
                            _passwordController.text,
                          );
                          
                          if (user != null) {
                            AuthService().setCurrentUser(user);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Login realizado com sucesso!',
                                  style: GoogleFonts.poppins(),
                                ),
                                backgroundColor: const Color(0xFF6C63FF),
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            );
                            Navigator.pushReplacementNamed(context, '/home');
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Email ou senha incorretos!',
                                  style: GoogleFonts.poppins(),
                                ),
                                backgroundColor: Colors.red,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            );
                          }
                        }
                      },
                    ).animate().fadeIn(delay: 1200.ms).slideY(begin: 0.3),
                    SizedBox(height: Responsive.isSmallDevice(context) ? 24 : 32),
                    Row(
                      children: [
                        const Expanded(child: Divider(color: Colors.white24)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            'ou continue com',
                            style: GoogleFonts.poppins(
                              color: Colors.white.withOpacity(0.7),
                            ),
                          ),
                        ),
                        const Expanded(child: Divider(color: Colors.white24)),
                      ],
                    ).animate().fadeIn(delay: 1400.ms),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              return Container(
                                height: OverflowConfig.buttonHeight(context),
                                width: constraints.maxWidth - 4,
                                decoration: BoxDecoration(
                                  color: AppTheme.surfaceColor,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: Colors.white.withOpacity(0.1)),
                                ),
                                child: const Center(
                                  child: FaIcon(
                                    FontAwesomeIcons.google,
                                    color: Colors.white,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              return Container(
                                height: OverflowConfig.buttonHeight(context),
                                width: constraints.maxWidth - 4,
                                decoration: BoxDecoration(
                                  color: AppTheme.surfaceColor,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: Colors.white.withOpacity(0.1)),
                                ),
                                child: const Center(
                                  child: FaIcon(
                                    FontAwesomeIcons.facebook,
                                    color: Colors.white,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ).animate().fadeIn(delay: 1600.ms).slideY(begin: 0.3),
                    SizedBox(height: Responsive.isSmallDevice(context) ? 24 : 32),
                    Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Não tem uma conta? ',
                            style: GoogleFonts.poppins(
                              color: Colors.white.withOpacity(0.7),
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              Navigator.pushNamed(context, '/register');
                            },
                            child: Text(
                              'Cadastre-se',
                              style: GoogleFonts.poppins(
                                color: const Color(0xFF6C63FF),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(delay: 1800.ms),
                    SizedBox(height: Responsive.isSmallDevice(context) ? 30 : 40),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _acceptTerms = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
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
          child: Padding(
            padding: OverflowConfig.responsivePadding(context),
            child: SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const FaIcon(FontAwesomeIcons.arrowLeft, color: Colors.white),
                    ).animate().fadeIn().slideX(begin: -0.3),
                    const SizedBox(height: 20),
                    Text(
                      'Criar\nConta',
                      style: GoogleFonts.poppins(
                        fontSize: Responsive.sp(context, 28),
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        height: 1.2,
                      ),
                    ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.3),
                    const SizedBox(height: 8),
                    Text(
                      'Preencha os dados para criar sua conta',
                      style: GoogleFonts.poppins(
                        fontSize: Responsive.sp(context, 14),
                        color: Colors.white.withOpacity(0.7),
                      ),
                    ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.3),
                    SizedBox(height: Responsive.isSmallDevice(context) ? 24 : 32),
                    CustomTextField(
                      controller: _nameController,
                      label: 'Nome completo',
                      hint: 'Digite seu nome completo',
                      prefixIcon: FontAwesomeIcons.user,
                      validator: Validators.name,
                    ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.3),
                    SizedBox(height: Responsive.isSmallDevice(context) ? 16 : 20),
                    CustomTextField(
                      controller: _emailController,
                      label: 'E-mail',
                      hint: 'Digite seu e-mail',
                      keyboardType: TextInputType.emailAddress,
                      prefixIcon: FontAwesomeIcons.envelope,
                      validator: Validators.email,
                    ).animate().fadeIn(delay: 700.ms).slideY(begin: 0.3),
                    SizedBox(height: Responsive.isSmallDevice(context) ? 16 : 20),
                    CustomTextField(
                      controller: _passwordController,
                      label: 'Senha',
                      hint: 'Digite sua senha',
                      isPassword: true,
                      prefixIcon: FontAwesomeIcons.lock,
                      validator: Validators.password,
                    ).animate().fadeIn(delay: 900.ms).slideY(begin: 0.3),
                    SizedBox(height: Responsive.isSmallDevice(context) ? 16 : 20),
                    CustomTextField(
                      controller: _confirmPasswordController,
                      label: 'Confirmar senha',
                      hint: 'Confirme sua senha',
                      isPassword: true,
                      prefixIcon: FontAwesomeIcons.lock,
                      validator: (value) => Validators.confirmPassword(value, _passwordController.text),
                    ).animate().fadeIn(delay: 1000.ms).slideY(begin: 0.3),
                    SizedBox(height: Responsive.isSmallDevice(context) ? 16 : 24),
                    Container(
                      padding: EdgeInsets.all(Responsive.isSmallDevice(context) ? 12 : 16),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceColor.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white.withOpacity(0.1)),
                      ),
                      child: Row(
                        children: [
                          Transform.scale(
                            scale: 1.2,
                            child: Checkbox(
                              value: _acceptTerms,
                              onChanged: (value) {
                                setState(() {
                                  _acceptTerms = value ?? false;
                                });
                              },
                              activeColor: const Color(0xFF6C63FF),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Li e aceito os termos de uso e a política de privacidade',
                              style: GoogleFonts.poppins(
                                color: Colors.white.withOpacity(0.8),
                                fontSize: Responsive.sp(context, 12).clamp(11.0, 14.0),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(delay: 1100.ms).slideY(begin: 0.3),
                    SizedBox(height: Responsive.isSmallDevice(context) ? 24 : 32),
                    GradientButton(
                      text: 'Criar Conta',
                      onPressed: () async {
                        if (_formKey.currentState!.validate()) {
                          if (!_acceptTerms) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Você deve aceitar os termos de uso',
                                  style: GoogleFonts.poppins(),
                                ),
                                backgroundColor: Colors.red,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            );
                            return;
                          }
                          
                          final user = User(
                            nome: _nameController.text,
                            email: _emailController.text,
                            senha: _passwordController.text,
                          );
                          
                          final success = await ApiService.registerUser(user);
                          
                          if (success) {
                            AuthService().setCurrentUser(user);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Conta criada com sucesso!',
                                  style: GoogleFonts.poppins(),
                                ),
                                backgroundColor: const Color(0xFF6C63FF),
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            );
                            Navigator.pushReplacementNamed(context, '/home');
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Erro ao criar conta. Email já cadastrado!',
                                  style: GoogleFonts.poppins(),
                                ),
                                backgroundColor: Colors.red,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            );
                          }
                        }
                      },
                    ).animate().fadeIn(delay: 1200.ms).slideY(begin: 0.3),
                    const SizedBox(height: 24),
                    Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Já tem uma conta? ',
                            style: GoogleFonts.poppins(
                              color: Colors.white.withOpacity(0.7),
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              Navigator.pushNamed(context, '/login');
                            },
                            child: Text(
                              'Entre aqui',
                              style: GoogleFonts.poppins(
                                color: const Color(0xFF6C63FF),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(delay: 1400.ms),
                    SizedBox(height: Responsive.isSmallDevice(context) ? 30 : 40),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailFormKey = GlobalKey<FormState>();
  final _codeFormKey = GlobalKey<FormState>();
  final _passwordFormKey = GlobalKey<FormState>();
  
  final _emailController = TextEditingController();
  final _codeController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  
  int _currentStep = 0;
  bool _isLoading = false;
  String _resetCode = '';

  @override
  void dispose() {
    _emailController.dispose();
    _codeController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _sendResetCode() async {
    if (!_emailFormKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    
    try {
      final result = await PasswordResetService.requestResetCode(_emailController.text);
      
      if (result['success']) {
        _resetCode = result['code'] ?? '';
        setState(() => _currentStep = 1);
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${result['message']}\nCódigo: $_resetCode', // Apenas para desenvolvimento
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: const Color(0xFF6C63FF),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'], style: GoogleFonts.poppins()),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }
  
  Future<void> _verifyCode() async {
    if (!_codeFormKey.currentState!.validate()) return;
    
    if (PasswordResetService.verifyResetCode(_emailController.text, _codeController.text)) {
      setState(() => _currentStep = 2);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Código inválido ou expirado!', style: GoogleFonts.poppins()),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }
  
  Future<void> _resetPassword() async {
    if (!_passwordFormKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    
    try {
      final success = await PasswordResetService.resetPassword(
        _emailController.text,
        _codeController.text,
        _passwordController.text,
      );
      
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Senha alterada com sucesso!', style: GoogleFonts.poppins()),
            backgroundColor: const Color(0xFF6C63FF),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
        Navigator.pushReplacementNamed(context, '/login');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao alterar senha!', style: GoogleFonts.poppins()),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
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
          child: Padding(
            padding: OverflowConfig.responsivePadding(context),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: Responsive.isSmallDevice(context) ? 20 : 40),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const FaIcon(FontAwesomeIcons.arrowLeft, color: Colors.white),
                  ).animate().fadeIn().slideX(begin: -0.3),
                  SizedBox(height: Responsive.isSmallDevice(context) ? 20 : 40),
                  
                  // Indicador de progresso
                  Row(
                    children: List.generate(3, (index) {
                      return Expanded(
                        child: Container(
                          margin: EdgeInsets.only(right: index < 2 ? 8 : 0),
                          height: 4,
                          decoration: BoxDecoration(
                            color: index <= _currentStep 
                                ? const Color(0xFF6C63FF) 
                                : Colors.white.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      );
                    }),
                  ).animate().fadeIn(delay: 200.ms),
                  
                  SizedBox(height: Responsive.isSmallDevice(context) ? 24 : 32),
                  
                  if (_currentStep == 0) _buildEmailStep(),
                  if (_currentStep == 1) _buildCodeStep(),
                  if (_currentStep == 2) _buildPasswordStep(),
                  
                  SizedBox(height: Responsive.isSmallDevice(context) ? 30 : 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
  
  Widget _buildEmailStep() {
    return Form(
      key: _emailFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF6C63FF).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const FaIcon(
              FontAwesomeIcons.envelope,
              color: Color(0xFF6C63FF),
              size: 40,
            ),
          ).animate().fadeIn(delay: 300.ms).scale(),
          SizedBox(height: Responsive.isSmallDevice(context) ? 24 : 32),
          Text(
            'Recuperar\nSenha',
            style: GoogleFonts.poppins(
              fontSize: Responsive.sp(context, 28),
              fontWeight: FontWeight.bold,
              color: Colors.white,
              height: 1.2,
            ),
          ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.3),
          const SizedBox(height: 16),
          Text(
            'Digite seu e-mail para receber um código de verificação.',
            style: GoogleFonts.poppins(
              fontSize: Responsive.sp(context, 14),
              color: Colors.white.withOpacity(0.7),
              height: 1.5,
            ),
          ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.3),
          SizedBox(height: Responsive.isSmallDevice(context) ? 30 : 40),
          CustomTextField(
            controller: _emailController,
            label: 'E-mail',
            hint: 'Digite seu e-mail',
            keyboardType: TextInputType.emailAddress,
            prefixIcon: FontAwesomeIcons.envelope,
            validator: Validators.email,
          ).animate().fadeIn(delay: 800.ms).slideY(begin: 0.3),
          SizedBox(height: Responsive.isSmallDevice(context) ? 24 : 32),
          GradientButton(
            text: _isLoading ? 'Enviando...' : 'Enviar Código',
            onPressed: _isLoading ? null : _sendResetCode,
          ).animate().fadeIn(delay: 1000.ms).slideY(begin: 0.3),
        ],
      ),
    );
  }
  
  Widget _buildCodeStep() {
    return Form(
      key: _codeFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF6C63FF).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const FaIcon(
              FontAwesomeIcons.key,
              color: Color(0xFF6C63FF),
              size: 40,
            ),
          ).animate().fadeIn(delay: 300.ms).scale(),
          SizedBox(height: Responsive.isSmallDevice(context) ? 24 : 32),
          Text(
            'Código\nEnviado',
            style: GoogleFonts.poppins(
              fontSize: Responsive.sp(context, 28),
              fontWeight: FontWeight.bold,
              color: Colors.white,
              height: 1.2,
            ),
          ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.3),
          const SizedBox(height: 16),
          Text(
            'Digite o código de 6 dígitos enviado para ${_emailController.text}',
            style: GoogleFonts.poppins(
              fontSize: Responsive.sp(context, 14),
              color: Colors.white.withOpacity(0.7),
              height: 1.5,
            ),
          ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.3),
          SizedBox(height: Responsive.isSmallDevice(context) ? 30 : 40),
          CustomTextField(
            controller: _codeController,
            label: 'Código de Verificação',
            hint: '000000',
            keyboardType: TextInputType.number,
            prefixIcon: FontAwesomeIcons.key,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Digite o código';
              }
              if (value.length != 6) {
                return 'Código deve ter 6 dígitos';
              }
              return null;
            },
          ).animate().fadeIn(delay: 800.ms).slideY(begin: 0.3),
          SizedBox(height: Responsive.isSmallDevice(context) ? 24 : 32),
          GradientButton(
            text: 'Verificar Código',
            onPressed: _verifyCode,
          ).animate().fadeIn(delay: 1000.ms).slideY(begin: 0.3),
          const SizedBox(height: 16),
          Center(
            child: Column(
              children: [
                TextButton(
                  onPressed: () => setState(() => _currentStep = 0),
                  child: Text(
                    'Alterar e-mail',
                    style: GoogleFonts.poppins(
                      color: const Color(0xFF6C63FF),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () async {
                    final connected = await ApiService.checkBackendConnection();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          connected ? 'Backend conectado!' : 'Backend desconectado!',
                          style: GoogleFonts.poppins(),
                        ),
                        backgroundColor: connected ? Colors.green : Colors.red,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    );
                  },
                  child: Text(
                    'Testar Backend',
                    style: GoogleFonts.poppins(
                      color: Colors.orange,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildPasswordStep() {
    return Form(
      key: _passwordFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF6C63FF).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const FaIcon(
              FontAwesomeIcons.lock,
              color: Color(0xFF6C63FF),
              size: 40,
            ),
          ).animate().fadeIn(delay: 300.ms).scale(),
          SizedBox(height: Responsive.isSmallDevice(context) ? 24 : 32),
          Text(
            'Nova\nSenha',
            style: GoogleFonts.poppins(
              fontSize: Responsive.sp(context, 28),
              fontWeight: FontWeight.bold,
              color: Colors.white,
              height: 1.2,
            ),
          ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.3),
          const SizedBox(height: 16),
          Text(
            'Digite sua nova senha. Ela deve ter pelo menos 6 caracteres.',
            style: GoogleFonts.poppins(
              fontSize: Responsive.sp(context, 14),
              color: Colors.white.withOpacity(0.7),
              height: 1.5,
            ),
          ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.3),
          SizedBox(height: Responsive.isSmallDevice(context) ? 30 : 40),
          CustomTextField(
            controller: _passwordController,
            label: 'Nova Senha',
            hint: 'Digite sua nova senha',
            isPassword: true,
            prefixIcon: FontAwesomeIcons.lock,
            validator: Validators.password,
          ).animate().fadeIn(delay: 800.ms).slideY(begin: 0.3),
          SizedBox(height: Responsive.isSmallDevice(context) ? 16 : 20),
          CustomTextField(
            controller: _confirmPasswordController,
            label: 'Confirmar Nova Senha',
            hint: 'Confirme sua nova senha',
            isPassword: true,
            prefixIcon: FontAwesomeIcons.lock,
            validator: (value) => Validators.confirmPassword(value, _passwordController.text),
          ).animate().fadeIn(delay: 900.ms).slideY(begin: 0.3),
          SizedBox(height: Responsive.isSmallDevice(context) ? 24 : 32),
          GradientButton(
            text: _isLoading ? 'Alterando...' : 'Alterar Senha',
            onPressed: _isLoading ? null : _resetPassword,
          ).animate().fadeIn(delay: 1000.ms).slideY(begin: 0.3),
        ],
      ),
    );
  }
}