import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/app_error.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/info_card.dart';
import '../../widgets/generic_list_screen.dart';
import 'usuarios_admin_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  late Future<dynamic> _future;

  @override
  void initState() {
    super.initState();
    _future = ApiService.get('/admin/dashboard');
  }

  void _open(String title, String path) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => GenericListScreen(title: title, path: path)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Panel administrativo')),
      body: FutureBuilder<dynamic>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const LoadingView();
          if (snapshot.hasError) return AppError(message: snapshot.error.toString());

          final data = snapshot.data;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Resumen general', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                      const SizedBox(height: 8),
                      Text(data.toString()),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              InfoCard(icon: Icons.people, title: 'Usuarios', subtitle: 'Listar usuarios', onTap: () => _open('Usuarios', '/admin/usuarios')),
              InfoCard(icon: Icons.home_work, title: 'Refugios', subtitle: 'Refugios registrados', onTap: () => _open('Refugios', '/admin/refugios')),
              InfoCard(icon: Icons.local_hospital, title: 'Veterinarias', subtitle: 'Veterinarias registradas', onTap: () => _open('Veterinarias', '/admin/veterinarias')),
              InfoCard(icon: Icons.store, title: 'Tiendas', subtitle: 'Tiendas registradas', onTap: () => _open('Tiendas', '/admin/tiendas')),
              InfoCard(icon: Icons.shopping_bag, title: 'Productos', subtitle: 'Productos registrados', onTap: () => _open('Productos', '/admin/productos')),
              InfoCard(icon: Icons.receipt, title: 'Pedidos', subtitle: 'Pedidos realizados', onTap: () => _open('Pedidos', '/admin/pedidos')),
              InfoCard(icon: Icons.volunteer_activism, title: 'Donaciones', subtitle: 'Donaciones registradas', onTap: () => _open('Donaciones', '/admin/donaciones')),
              InfoCard(icon: Icons.warning, title: 'Emergencias', subtitle: 'Emergencias veterinarias', onTap: () => _open('Emergencias', '/admin/emergencias')),
              InfoCard(icon: Icons.calendar_month, title: 'Citas', subtitle: 'Citas veterinarias', onTap: () => _open('Citas', '/admin/citas')),
              InfoCard(icon: Icons.favorite, title: 'Adopciones', subtitle: 'Publicaciones de adopción', onTap: () => _open('Adopciones', '/admin/adopciones')),
              InfoCard(icon: Icons.search, title: 'Mascotas perdidas', subtitle: 'Reportes de mascotas perdidas', onTap: () => _open('Mascotas perdidas', '/admin/mascotas-perdidas')),
              InfoCard(title: 'Usuarios',value: 'Gestionar',icon: Icons.people,color: Colors.blue,onTap: () {Navigator.push(context,MaterialPageRoute(builder: (_) => const UsuariosAdminScreen(),),);},),
            ],
          );
        },
      ),
    );
  }
}
