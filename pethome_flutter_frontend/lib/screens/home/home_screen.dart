import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/storage_service.dart';
import '../../widgets/info_card.dart';
import '../../widgets/generic_list_screen.dart';
import '../admin/admin_dashboard_screen.dart';
import '../mascotas/mascotas_screen.dart';
import '../perfil/perfil_screen.dart';
import '../auth/login_screen.dart';
import '../veterinarias/veterinarias_screen.dart';
import '../citas/mis_citas_screen.dart';
import '../adopciones/adopciones_screen.dart';
import '../tienda/productos_screen.dart';
import '../hoteles/hoteles_screen.dart';
import '../peluquerias/peluquerias_screen.dart';
import '../mascotas_perdidas/mascotas_perdidas_screen.dart';
import '../notificaciones/notificaciones_screen.dart';
import '../agenda/agenda_screen.dart';
import '../eventos/eventos_screen.dart';
import '../emergencias/emergencias_screen.dart';
import '../vacunas/vacunas_screen.dart';
import '../historial/historial_medico_screen.dart';
import '../mapa/mapa_servicios_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String nombre = '';
  String rol = '';

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = await StorageService.getUser();
    setState(() {
      nombre = user['nombre'] ?? 'Usuario';
      rol = user['rol'] ?? '';
    });
  }

  Future<void> _logout() async {
    await AuthService.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  void _open(Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = rol == 'Administrador';

    return Scaffold(
      appBar: AppBar(
        title: const Text('PetHome'),
        actions: [
          IconButton(onPressed: _logout, icon: const Icon(Icons.logout)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
Container(
  padding: const EdgeInsets.all(20),
  decoration: BoxDecoration(
    gradient: const LinearGradient(
      colors: [
        Colors.green,
        Colors.teal,
      ],
    ),
    borderRadius: BorderRadius.circular(22),
  ),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Hola, $nombre',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
      ),
      const SizedBox(height: 4),
      Text(
        'Rol: $rol',
        style: const TextStyle(
          color: Colors.white,
        ),
      ),
    ],
  ),
),

const SizedBox(height: 20),

GridView.count(
  shrinkWrap: true,
  physics: const NeverScrollableScrollPhysics(),

  crossAxisCount: 2,

  crossAxisSpacing: 14,
  mainAxisSpacing: 14,

  childAspectRatio: 1.1,

  children: [

    _menuTile(
      Icons.pets,
      'Mascotas',
      () => _open(const MascotasScreen()),
    ),

    _menuTile(
      Icons.local_hospital,
      'Veterinarias',
      () => _open(const VeterinariasScreen()),
    ),

    _menuTile(
      Icons.calendar_month,
      'Citas',
      () => _open(const MisCitasScreen()),
    ),

    _menuTile(
      Icons.favorite,
      'Adopciones',
      () => _open(const AdopcionesScreen()),
    ),

    _menuTile(
      Icons.store,
      'Tienda',
      () => _open(const ProductosScreen()),
    ),

    _menuTile(
      Icons.hotel,
      'Hoteles',
      () => _open(const HotelesScreen()),
    ),

    _menuTile(
      Icons.content_cut,
      'Peluquería',
      () => _open(const PeluqueriasScreen()),
    ),

    _menuTile(
      Icons.search,
      'Perdidas',
      () => _open(const MascotasPerdidasScreen()),
    ),

    _menuTile(
      Icons.notifications,
      'Notificaciones',
      () => _open(const NotificacionesScreen()),
    ),

    _menuTile(
      Icons.event_note,
      'Agenda',
      () => _open(const AgendaScreen()),
    ),

    _menuTile(
      Icons.event,
      'Eventos',
      () => _open(const EventosScreen()),
    ),

    _menuTile(
      Icons.warning,
      'Emergencias',
      () => _open(const EmergenciasScreen()),
    ),

    _menuTile(
      Icons.vaccines,
      'Vacunas',
      () => _open(
        const VacunasScreen(
          idMascota: 1,
        ),
      ),
    ),

    _menuTile(
      Icons.medical_services,
      'Historial',
      () => _open(
        const HistorialMedicoScreen(
          idMascota: 1,
        ),
      ),
    ),

    _menuTile(
      Icons.map,
      'Mapa',
      () => _open(
        const MapaServiciosScreen(),
      ),
    ),

    _menuTile(
      Icons.person,
      'Perfil',
      () => _open(
        const PerfilScreen(),
      ),
    ),
    
  ],
 
),
], // <- AGREGAR

), 
    );
  }
  Widget _menuTile(
  IconData icon,
  String title,
  VoidCallback onTap,
) {
  return Card(
    child: InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 40,
              color: Colors.teal,
            ),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
}
