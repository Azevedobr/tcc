import UsuarioService from './UsuarioService';

class PasswordResetService {
  static resetCodes = new Map();
  static codeExpiry = new Map();

  static generateResetCode() {
    return Math.floor(100000 + Math.random() * 900000).toString();
  }

  static async requestResetCode(email) {
    try {
      // Verificar se email existe
      const users = await UsuarioService.findAll();
      const emailExists = users.data.some(user => user.email === email);
      
      if (!emailExists) {
        return {
          success: false,
          message: 'Email não encontrado em nossa base de dados.'
        };
      }

      // Gerar código
      const code = this.generateResetCode();
      this.resetCodes.set(email, code);
      this.codeExpiry.set(email, Date.now() + 15 * 60 * 1000); // 15 minutos

      console.log(`Código de recuperação para ${email}: ${code}`);

      return {
        success: true,
        message: 'Código enviado para seu email!',
        code: code // Apenas para desenvolvimento
      };
    } catch (error) {
      return {
        success: false,
        message: 'Erro ao enviar código. Tente novamente.'
      };
    }
  }

  static verifyResetCode(email, code) {
    const storedCode = this.resetCodes.get(email);
    const expiry = this.codeExpiry.get(email);

    if (!storedCode || !expiry) {
      return false;
    }

    if (Date.now() > expiry) {
      this.resetCodes.delete(email);
      this.codeExpiry.delete(email);
      return false;
    }

    return storedCode === code;
  }

  static async resetPassword(email, code, newPassword) {
    if (!this.verifyResetCode(email, code)) {
      return false;
    }

    try {
      // Buscar usuário por email
      const users = await UsuarioService.findAll();
      const user = users.data.find(u => u.email === email);
      
      if (!user) return false;

      // Alterar senha
      await UsuarioService.alterarSenha(user.id, { senha: newPassword });

      // Limpar código usado
      this.resetCodes.delete(email);
      this.codeExpiry.delete(email);

      return true;
    } catch (error) {
      console.error('Erro ao redefinir senha:', error);
      return false;
    }
  }
}

export default PasswordResetService;