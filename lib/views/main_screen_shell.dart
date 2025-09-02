import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'profile_screen.dart'; // Nossa tela de perfil existente

class MainScreenShell extends StatefulWidget {
  const MainScreenShell({super.key});

  @override
  State<MainScreenShell> createState() => _MainScreenShellState();
}

class _MainScreenShellState extends State<MainScreenShell> {
  int _selectedIndex = 0;

  // Lista de telas que serão controladas pela NavigationBar
  static const List<Widget> _widgetOptions = <Widget>[
    HomeScreen(), // Nossa nova tela de início
    Text('Tela de Treinos (Em breve)'), // Placeholder
    Text('Tela de Progresso (Em breve)'), // Placeholder
    ProfileScreen(), // Nossa tela de perfil já existente
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // A mágica começa aqui:
      extendBody: true, // Permite que o body ocupe a tela toda, atrás da navbar
      body: Center(child: _widgetOptions.elementAt(_selectedIndex)),
      bottomNavigationBar: Container(
        margin: const EdgeInsets.fromLTRB(
          20,
          0,
          20,
          20,
        ), // Margem para criar o efeito flutuante
        decoration: BoxDecoration(
          color: Colors.grey[900],
          borderRadius: BorderRadius.circular(30), // Bordas arredondadas
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              spreadRadius: 2,
              blurRadius: 10,
            ),
          ],
        ),
        child: ClipRRect(
          // ClipRRect para garantir que os itens da navbar respeitem as bordas
          borderRadius: BorderRadius.circular(30),
          child: BottomNavigationBar(
            items: const <BottomNavigationBarItem>[
              BottomNavigationBarItem(
                icon: Icon(Icons.home_filled),
                label: 'Início',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.fitness_center),
                label: 'Treinos',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.bar_chart),
                label: 'Progresso',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person),
                label: 'Perfil',
              ),
            ],
            currentIndex: _selectedIndex,
            selectedItemColor: Colors.deepPurpleAccent,
            unselectedItemColor: Colors.grey,
            backgroundColor: Colors
                .transparent, // Fundo transparente para usar a cor do Container
            type: BottomNavigationBarType.fixed,
            elevation: 0, // Remove a sombra padrão
            onTap: _onItemTapped,
          ),
        ),
      ),
    );
  }
}
