import 'dart:math';
import 'api_service.dart';

class PasswordResetService {
  static final Map<String, String> _resetCodes = {};
  static final Map<String, DateTime> _codeExpiry = {};
  
  // Gerar código de 6 dígitos
  static String _generateResetCode() {
    final random = Random();
    return (100000 + random.nextInt(900000)).toString();
  }
  
  // Solicitar código de recuperação
  static Future<Map<String, dynamic>> requestResetCode(String email) async {
    try {
      // Verificar se email existe
      final emailExists = await ApiService.checkEmailExists(email);
      
      if (!emailExists) {
        return {
          'success': false,
          'message': 'Email não encontrado em nossa base de dados.'
        };
      }
      
      // Gerar código
      final code = _generateResetCode();
      _resetCodes[email] = code;
      _codeExpiry[email] = DateTime.now().add(const Duration(minutes: 15));
      
      // Simular envio de email (em produção, usar serviço real)
      print('Código de recuperação para $email: $code');
      
      // Tentar enviar via backend (se disponível)
      await ApiService.requestPasswordReset(email);
      
      return {
        'success': true,
        'message': 'Código enviado para seu email!',
        'code': code // Apenas para desenvolvimento
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Erro ao enviar código. Tente novamente.'
      };
    }
  }
  
  // Verificar código
  static bool verifyResetCode(String email, String code) {
    final storedCode = _resetCodes[email];
    final expiry = _codeExpiry[email];
    
    if (storedCode == null || expiry == null) {
      return false;
    }
    
    if (DateTime.now().isAfter(expiry)) {
      _resetCodes.remove(email);
      _codeExpiry.remove(email);
      return false;
    }
    
    return storedCode == code;
  }
  
  // Redefinir senha
  static Future<bool> resetPassword(String email, String code, String newPassword) async {
    if (!verifyResetCode(email, code)) {
      print('Código inválido para $email');
      return false;
    }
    
    try {
      print('Tentando alterar senha para $email');
      
      // Alterar senha no backend
      final success = await ApiService.resetUserPassword(email, newPassword);
      
      if (success) {
        print('Senha alterada com sucesso para $email');
        // Limpar código usado
        _resetCodes.remove(email);
        _codeExpiry.remove(email);
        return true;
      } else {
        print('Falha ao alterar senha no backend para $email');
      }
      
      return false;
    } catch (e) {
      print('Erro ao redefinir senha: $e');
      return false;
    }
  }
  
  // Limpar códigos expirados
  static void cleanExpiredCodes() {
    final now = DateTime.now();
    _codeExpiry.removeWhere((email, expiry) {
      if (now.isAfter(expiry)) {
        _resetCodes.remove(email);
        return true;
      }
      return false;
    });
  }
}