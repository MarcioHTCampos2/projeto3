import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sistema de Autenticação',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: false,
      ),
      initialRoute: '/',
      onGenerateRoute: (RouteSettings settings) {
        // Verificar autenticação para rotas privadas
        final isAuthenticated = AuthService.isAuthenticated;

        switch (settings.name) {
          case '/':
            return MaterialPageRoute(
              builder: (context) => const HomeScreen(),
              settings: settings,
            );
          case '/public':
            return MaterialPageRoute(
              builder: (context) => const PublicScreen(),
              settings: settings,
            );
          case '/private-profile':
          // Rota privada - verificar autenticação
            if (!isAuthenticated) {
              return MaterialPageRoute(
                builder: (context) => const LoginScreen(
                  message: 'Faça login para acessar seu perfil',
                ),
                settings: settings,
              );
            }
            return MaterialPageRoute(
              builder: (context) => const PrivateProfileScreen(),
              settings: settings,
            );
          case '/private-data':
          // Rota privada com parâmetros - verificar autenticação
            if (!isAuthenticated) {
              return MaterialPageRoute(
                builder: (context) => const LoginScreen(
                  message: 'Faça login para visualizar os dados',
                ),
                settings: settings,
              );
            }
            final args = settings.arguments as Map<String, dynamic>?;
            return MaterialPageRoute(
              builder: (context) => PrivateDataScreen(
                userData: args ?? {},
              ),
              settings: settings,
            );
          case '/login':
            return MaterialPageRoute(
              builder: (context) => const LoginScreen(),
              settings: settings,
            );
          default:
            return MaterialPageRoute(
              builder: (context) => const NotFoundScreen(),
              settings: settings,
            );
        }
      },
    );
  }
}

// Serviço de autenticação simulado
class AuthService {
  static bool isAuthenticated = false;

  static void login() {
    isAuthenticated = true;
  }

  static void logout() {
    isAuthenticated = false;
  }
}

// TELA INICIAL
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sistema de Autenticação'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          if (AuthService.isAuthenticated)
            IconButton(
              onPressed: () {
                AuthService.logout();
                Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/',
                        (route) => false
                );
              },
              icon: const Icon(Icons.logout),
            )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              color: Colors.blue,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const Text(
                      'Status de Autenticação',
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      AuthService.isAuthenticated
                          ? 'Usuário AUTENTICADO'
                          : 'Usuário NÃO AUTENTICADO',
                      style: TextStyle(
                        fontSize: 18,
                        color: AuthService.isAuthenticated
                            ? Colors.green[100]
                            : Colors.red[100],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Rotas Públicas:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, '/public');
              },
              child: const Text('Tela Pública'),
            ),
            const SizedBox(height: 20),
            const Text(
              'Rotas Privadas (requerem login):',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () {
                if (AuthService.isAuthenticated) {
                  Navigator.pushNamed(context, '/private-profile');
                } else {
                  Navigator.pushNamed(
                      context,
                      '/login',
                      arguments: {
                        'message': 'Faça login para acessar seu perfil',
                        'redirect': '/private-profile'
                      }
                  );
                }
              },
              child: const Text('Perfil Privado'),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () {
                final userData = {
                  'nome': 'Dave',
                  'email': 'dave.david@email.com',
                  'telefone': '(99) 99999-9999',
                  'dataNascimento': '15/03/1990',
                  'endereco': 'Lorem - Ipsom, LI',
                  'profissao': 'Progamador',
                  'salario': 'R\$ 10.000,00',
                };

                if (AuthService.isAuthenticated) {
                  Navigator.pushNamed(
                      context,
                      '/private-data',
                      arguments: userData
                  );
                } else {
                  Navigator.pushNamed(
                      context,
                      '/login',
                      arguments: {
                        'message': 'Faça login para visualizar os dados',
                        'redirect': '/private-data',
                        'redirectArgs': userData
                      }
                  );
                }
              },
              child: const Text('Dados Privados (com parâmetros)'),
            ),
            const SizedBox(height: 20),
            if (!AuthService.isAuthenticated) ...[
              const Text(
                'Autenticação:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/login');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Fazer Login'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// TELA PÚBLICA
class PublicScreen extends StatelessWidget {
  const PublicScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tela Pública'),
        backgroundColor: Colors.blue.shade100,
      ),
      body: const Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Text(
              'Conteúdo Público:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text(
              'Bem-vindo ao nosso aplicativo! Esta é uma área pública '
                  'onde todos os visitantes podem acessar informações gerais '
                  'sobre nossos serviços e funcionalidades.',
              style: TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}

// TELA DE LOGIN
class LoginScreen extends StatelessWidget {
  final String message;

  const LoginScreen({
    super.key,
    this.message = 'Faça login para continuar'
  });

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final loginMessage = args?['message'] ?? message;
    final redirectRoute = args?['redirect'];
    final redirectArgs = args?['redirectArgs'];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tela de Login'),
        backgroundColor: Colors.orange.shade100,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              color: Colors.orange,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  loginMessage,
                  style: const TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const TextField(
              decoration: InputDecoration(
                labelText: 'E-mail',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            const TextField(
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Senha',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                // Simular login bem-sucedido
                AuthService.login();

                // Redirecionar conforme necessário
                if (redirectRoute != null) {
                  Navigator.pushReplacementNamed(
                      context,
                      redirectRoute,
                      arguments: redirectArgs
                  );
                } else {
                  Navigator.pushReplacementNamed(context, '/');
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('Entrar'),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Voltar'),
            ),
          ],
        ),
      ),
    );
  }
}

// TELA PRIVADA 1: Perfil do usuário
class PrivateProfileScreen extends StatelessWidget {
  const PrivateProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Meu Perfil'),
        backgroundColor: Colors.purple.shade100,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [

            const CircleAvatar(
              radius: 50,
              backgroundColor: Colors.purple,
              child: Icon(
                Icons.person,
                size: 50,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Dave',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Dave.David@email.com',
              style: TextStyle(fontSize: 16, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),
            InfoRow(icon: Icons.phone, label: 'Telefone', value: '(99) 99999-9999'),
            InfoRow(icon: Icons.cake, label: 'Data de Nasc.', value: '15/03/1990'),
            InfoRow(icon: Icons.location_on, label: 'Localização', value: 'Lorem - Ipsom, SI'),
            const Spacer(),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Voltar'),
            ),
          ],
        ),
      ),
    );
  }
}

// TELA PRIVADA 2: Dados com parâmetros
class PrivateDataScreen extends StatelessWidget {
  final Map<String, dynamic> userData;

  const PrivateDataScreen({
    super.key,
    required this.userData
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dados do Usuário'),
        backgroundColor: Colors.teal.shade100,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [


            Expanded(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Informações do Usuário:',
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold
                        ),
                      ),
                      const SizedBox(height: 16),
                      ...userData.entries.map((entry) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: 120,
                                child: Text(
                                  '${entry.key}:',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  entry.value.toString(),
                                  style: const TextStyle(fontSize: 16),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Voltar'),
            ),
          ],
        ),
      ),
    );
  }
}

// Componente para exibir informações em linha
class InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const InfoRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.purple),
          const SizedBox(width: 12),
          Text(
            '$label: ',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Text(value),
        ],
      ),
    );
  }
}

// TELA 404 - ROTA NÃO ENCONTRADA
class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Página Não Encontrada'),
        backgroundColor: Colors.red.shade100,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(
              Icons.error_outline,
              size: 100,
              color: Colors.red,
            ),
            const SizedBox(height: 20),
            const Text(
              '404',
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            const Text(
              'Página Não Encontrada',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/',
                      (route) => false,
                );
              },
              child: const Text('Voltar ao Início'),
            ),
          ],
        ),
      ),
    );
  }
}