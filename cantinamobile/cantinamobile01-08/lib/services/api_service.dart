import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import '../models/user.dart';
import '../models/produto.dart';
import '../models/order.dart';

class ApiService {
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:8080';
    }
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:8080';
    }
    if (Platform.isIOS) {
      return 'http://localhost:8080';
    }
    return 'http://localhost:8080';
  }
  
  static const Duration _timeout = Duration(seconds: 10);
  
  static Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
  
  // Método para verificar se o backend está rodando
  static Future<bool> checkBackendConnection() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/usuario/findAll'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 5));
      
      print('Backend connection test - Status: ${response.statusCode}');
      return response.statusCode == 200 || response.statusCode == 404;
    } catch (e) {
      print('Backend não está rodando: $e');
      return false;
    }
  }
  
  // Método para tentar descobrir o endpoint correto de atualização
  static Future<String?> discoverUpdateEndpoint(int userId) async {
    // Primeiro, vamos tentar GET no usuário para ver se existe
    try {
      final getResponse = await http.get(
        Uri.parse('$baseUrl/usuario/$userId'),
        headers: {'Content-Type': 'application/json'},
      );
      
      if (getResponse.statusCode == 200) {
        print('Usuário encontrado via GET /usuario/$userId');
        return '$baseUrl/usuario/$userId';
      }
    } catch (e) {
      print('Erro ao tentar GET: $e');
    }
    
    return null;
  }

  static Future<bool> registerUser(User user) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/usuario/signup'),
        headers: _headers,
        body: jsonEncode(user.toJson()),
      ).timeout(_timeout);

      print('Register response: ${response.statusCode}');
      return response.statusCode == 200;
    } catch (e) {
      print('Erro no registro: $e');
      return false;
    }
  }

  static Future<User?> loginUser(String email, String senha) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/usuario/login'),
        headers: _headers,
        body: jsonEncode({'email': email, 'senha': senha}),
      ).timeout(_timeout);

      print('Login response status: ${response.statusCode}');
      print('Login response body: ${response.body}');

      if (response.statusCode == 200) {
        final userData = jsonDecode(response.body);
        print('Dados do usuário: $userData');
        
        final user = User.fromJson(userData);
        print('Usuário criado - ID: ${user.id}, Nome: ${user.nome}');
        
        // Se o backend não retornou ID, tentar buscar por email
        if (user.id == null) {
          print('ID não encontrado no login, tentando buscar usuário por email...');
          final userWithId = await findUserByEmail(email);
          if (userWithId != null) {
            return userWithId;
          }
          
          // Se ainda não encontrou, criar um ID temporário
          print('Criando ID temporário para o usuário');
          return User(
            id: DateTime.now().millisecondsSinceEpoch, // ID temporário
            nome: user.nome,
            email: user.email,
            senha: user.senha,
            nivelAcesso: user.nivelAcesso,
            statusUsuario: user.statusUsuario,
          );
        }
        
        return user;
      }
      return null;
    } catch (e) {
      print('Erro no login: $e');
      return null;
    }
  }

  static Future<List<Produto>> getProdutos() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/produto/findAllAtivos'),
        headers: _headers,
      ).timeout(_timeout);
      
      print('Produtos response: ${response.statusCode}');

      if (response.statusCode == 200) {
        List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Produto.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  static Future<List<Order>> getUserOrders(int userId) async {
    try {
      print('Buscando pedidos para usuário: $userId');
      
      // Primeiro tenta buscar por usuário específico
      var response = await http.get(
        Uri.parse('$baseUrl/pedido/usuario/$userId'),
        headers: _headers,
      ).timeout(_timeout);

      print('Status Code (específico): ${response.statusCode}');
      
      // Se não funcionar, busca todos os pedidos e filtra
      if (response.statusCode != 200) {
        print('Endpoint específico não funcionou, buscando todos os pedidos...');
        response = await http.get(
          Uri.parse('$baseUrl/pedido/findAll'),
          headers: _headers,
        ).timeout(_timeout);
        
        print('Status Code (findAll): ${response.statusCode}');
      }
      
      print('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        
        if (responseData is List) {
          // Filtrar pedidos do usuário logado
          final userOrders = responseData.where((pedidoData) {
            final usuario = pedidoData['usuario'];
            return usuario != null && usuario['id'] == userId;
          }).toList();
          
          print('Encontrados ${userOrders.length} pedidos para o usuário $userId de ${responseData.length} total');
          
          // Ordenar por data (mais recentes primeiro)
          userOrders.sort((a, b) {
            final dateA = DateTime.tryParse(a['dataPedido'] ?? '') ?? DateTime.now();
            final dateB = DateTime.tryParse(b['dataPedido'] ?? '') ?? DateTime.now();
            return dateB.compareTo(dateA);
          });
          
          return userOrders.map((json) => Order.fromJson(json)).toList();
        } else {
          print('Resposta não é uma lista: $responseData');
          return [];
        }
      } else {
        print('Erro ao buscar pedidos: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('Erro ao buscar pedidos do usuário: $e');
      return [];
    }
  }

  static Future<bool> updateUser(int userId, String nome, String email) async {
    try {
      print('Atualizando usuário $userId com nome: $nome, email: $email');
      
      final response = await http.put(
        Uri.parse('$baseUrl/usuario/atualizarPerfil/$userId'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'nome': nome,
          'email': email,
        }),
      );

      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        print('Perfil atualizado com sucesso!');
        return true;
      } else {
        print('Erro ao atualizar perfil: ${response.statusCode}');
        return false;
      }
      
    } catch (e) {
      print('Erro ao atualizar usuário: $e');
      return false;
    }
  }
  
  // Método auxiliar para buscar usuário por email
  static Future<User?> findUserByEmail(String email) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/usuario/findAll'),
        headers: {'Content-Type': 'application/json'},
      );
      
      if (response.statusCode == 200) {
        List<dynamic> users = jsonDecode(response.body);
        for (var userData in users) {
          if (userData['email'] == email) {
            print('Usuário encontrado por email: $userData');
            return User.fromJson(userData);
          }
        }
      }
    } catch (e) {
      print('Erro ao buscar usuário por email: $e');
    }
    return null;
  }
  
  // Método para validar senha atual do usuário
  static Future<bool> validateCurrentPassword(int userId, String currentPassword) async {
    final response = await http.post(
      Uri.parse('$baseUrl/usuario/validatePassword'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'userId': userId,
        'password': currentPassword,
      }),
    );
    
    print('Validando senha para usuário $userId');
    print('Status Code: ${response.statusCode}');
    print('Response Body: ${response.body}');
    
    if (response.statusCode == 200) {
      final responseData = jsonDecode(response.body);
      return responseData['valid'] == true;
    }
    
    throw Exception('Erro ao validar senha: ${response.statusCode}');
  }
  
  // Método para alterar senha do usuário
  static Future<bool> changePassword(int userId, String currentPassword, String newPassword) async {
    final response = await http.put(
      Uri.parse('$baseUrl/usuario/changePassword'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'userId': userId,
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      }),
    );
    
    print('Alterando senha para usuário $userId');
    print('Status Code: ${response.statusCode}');
    print('Response Body: ${response.body}');
    
    if (response.statusCode == 200) {
      return true;
    }
    
    throw Exception('Erro ao alterar senha: ${response.statusCode}');
  }
  
  // Método para criar pedido
  static Future<bool> createOrder(Map<String, dynamic> orderData) async {
    try {
      print('Criando pedido: $orderData');
      
      final response = await http.post(
        Uri.parse('$baseUrl/pedido/create'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(orderData),
      );
      
      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      
      return response.statusCode == 200;
    } catch (e) {
      print('Erro ao criar pedido: $e');
      return false;
    }
  }
  
  // Método para solicitar recuperação de senha
  static Future<bool> requestPasswordReset(String email) async {
    try {
      print('Solicitando recuperação de senha para: $email');
      
      final response = await http.post(
        Uri.parse('$baseUrl/usuario/forgot-password'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email}),
      );
      
      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      
      return response.statusCode == 200;
    } catch (e) {
      print('Erro ao solicitar recuperação de senha: $e');
      return false;
    }
  }
  
  // Método para alterar senha via recuperação
  static Future<bool> resetUserPassword(String email, String newPassword) async {
    try {
      // Primeiro busca o usuário pelo email
      final user = await findUserByEmail(email);
      if (user == null) return false;
      
      print('Alterando senha para usuário: ${user.id}');
      
      final response = await http.put(
        Uri.parse('$baseUrl/usuario/alterarSenha/${user.id}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'senha': newPassword}),
      );
      
      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      
      return response.statusCode == 200;
    } catch (e) {
      print('Erro ao alterar senha: $e');
      return false;
    }
  }
  
  // Método para verificar se email existe
  static Future<bool> checkEmailExists(String email) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/usuario/findAll'),
        headers: {'Content-Type': 'application/json'},
      );
      
      if (response.statusCode == 200) {
        List<dynamic> users = jsonDecode(response.body);
        return users.any((user) => user['email'] == email);
      }
      return false;
    } catch (e) {
      print('Erro ao verificar email: $e');
      return false;
    }
  }
}