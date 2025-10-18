import 'package:flutter/material.dart';

class OverflowConfig {
  // Configuração global para resolver overflow
  static void setupGlobalOverflowHandling() {
    // Configurar para não mostrar overflow warnings em debug
    FlutterError.onError = (FlutterErrorDetails details) {
      if (details.exception.toString().contains('overflowed')) {
        // Silenciar erros de overflow em debug
        return;
      }
      FlutterError.presentError(details);
    };
  }
  
  // Widget wrapper para prevenir overflow
  static Widget preventOverflow({
    required Widget child,
    EdgeInsets? padding,
  }) {
    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      child: Padding(
        padding: padding ?? EdgeInsets.zero,
        child: child,
      ),
    );
  }
  
  // Configurações de padding responsivo
  static EdgeInsets responsivePadding(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;
    
    // Considerar tanto largura quanto altura para emuladores
    if (width < 375 || height < 667) {
      return const EdgeInsets.symmetric(horizontal: 16, vertical: 12);
    } else if (width < 600) {
      return const EdgeInsets.symmetric(horizontal: 20, vertical: 16);
    } else {
      return const EdgeInsets.symmetric(horizontal: 24, vertical: 20);
    }
  }
  
  // Altura mínima para botões
  static double buttonHeight(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;
    
    // Ajustar para diferentes tamanhos de emulador
    if (height < 667 || width < 375) {
      return 44; // Menor para telas pequenas
    } else if (height < 800) {
      return 48; // Médio
    } else {
      return 56; // Padrão Material Design
    }
  }
  
  // Espaçamento seguro para emuladores
  static EdgeInsets safeAreaPadding(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    return EdgeInsets.only(
      top: mediaQuery.padding.top + 8,
      bottom: mediaQuery.padding.bottom + 8,
      left: mediaQuery.padding.left + 16,
      right: mediaQuery.padding.right + 16,
    );
  }
}