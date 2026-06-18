import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import '../../services/api_service.dart';
import '../../services/storage_service.dart';
import '../adopciones/adopciones_screen.dart';
import '../auth/login_screen.dart';
import '../auth/register_screen.dart';
import '../eventos/eventos_screen.dart';
import '../home/home_screen.dart';
import '../hoteles/hoteles_screen.dart';
import '../mascotas_perdidas/mascotas_perdidas_screen.dart';
import '../peluquerias/peluquerias_screen.dart';
import '../tienda/productos_screen.dart';
import '../veterinarias/veterinarias_screen.dart';
import 'info_pages_screen.dart';

class PublicLandingScreen extends StatefulWidget {
  const PublicLandingScreen({super.key});

  @override
  State<PublicLandingScreen> createState() => _PublicLandingScreenState();
}

class _PublicLandingScreenState extends State<PublicLandingScreen> {
  late Future<Map<String, dynamic>> _future;
  bool _hasSession = false;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<Map<String, dynamic>> _load() async {
    final token = await StorageService.getToken();
    _hasSession = token != null && token.isNotEmpty;

    final results = await Future.wait<dynamic>([
      ApiService.get('/adopciones', auth: false).catchError((_) => []),
      ApiService.get('/productos', auth: false).catchError((_) => []),
      ApiService.get('/veterinarias', auth: false).catchError((_) => []),
      ApiService.get('/hoteles', auth: false).catchError((_) => []),
      ApiService.get('/peluquerias', auth: false).catchError((_) => []),
      ApiService.get('/eventos', auth: false).catchError((_) => []),
      ApiService.get('/mascotas-perdidas', auth: false).catchError((_) => []),
    ]);

    return {
      'adopciones': _asList(results[0]),
      'productos': _asList(results[1]),
      'veterinarias': _asList(results[2]),
      'hoteles': _asList(results[3]),
      'peluquerias': _asList(results[4]),
      'eventos': _asList(results[5]),
      'perdidas': _asList(results[6]),
    };
  }

  List _asList(dynamic data) {
    if (data is List) return data;
    if (data is Map) {
      for (final key in [
        'data',
        'items',
        'productos',
        'mascotas',
        'veterinarias',
        'hoteles',
        'peluquerias',
        'eventos',
        'reportes',
        'perdidas',
      ]) {
        final value = data[key];
        if (value is List) return value;
      }
    }
    return [];
  }

  void _open(Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  void _showDetailModal({
    required String title,
    required Map<String, dynamic> item,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) {
        final entries = item.entries
            .where((entry) => entry.value != null)
            .where((entry) => entry.value is! List && entry.value is! Map)
            .where((entry) => !entry.key.startsWith('id_'))
            .take(8)
            .toList();

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 14),
                  for (final entry in entries)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: '${_label(entry.key)}: ',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            TextSpan(text: entry.value.toString()),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _label(String key) {
    return key
        .replaceAll('_', ' ')
        .split(' ')
        .map((word) => word.isEmpty ? word : '${word[0].toUpperCase()}${word.substring(1)}')
        .join(' ');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<Map<String, dynamic>>(
        future: _future,
        builder: (context, snapshot) {
          final data = snapshot.data ?? {};

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: RefreshIndicator(
                onRefresh: () async {
                  setState(() {
                    _future = _load();
                  });
                },
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, 22, 18, 30),
                  children: [
                    _topActions(),
                    const SizedBox(height: 12),
                    _hero(),
                    const SizedBox(height: 18),
                    _careMessage(),
                    const SizedBox(height: 18),
                    _quickActions(),
                    const SizedBox(height: 22),
                    _serviceCarousel(data),
                    const SizedBox(height: 22),
                    _previewSection(
                      title: 'Mascotas En Adopción',
                      subtitle: 'Conoce mascotas que buscan hogar',
                      icon: Icons.favorite,
                      color: Colors.pink,
                      items: _asList(data['adopciones']),
                      titleKey: 'nombre',
                      secondKey: 'refugio',
                      onViewAll: () => _open(const AdopcionesScreen()),
                    ),
                    _previewSection(
                      title: 'Mascotas Perdidas',
                      subtitle: 'Ayuda a reunir mascotas con sus familias',
                      icon: Icons.search,
                      color: Colors.deepOrange,
                      items: _asList(data['perdidas']),
                      titleKey: 'nombre_mascota',
                      secondKey: 'ubicacion',
                      onViewAll: () => _open(const MascotasPerdidasScreen()),
                    ),
                    _previewSection(
                      title: 'Productos Para Mascotas',
                      subtitle: 'Catálogo de tiendas PetHome',
                      icon: Icons.store,
                      color: Colors.green,
                      items: _asList(data['productos']),
                      titleKey: 'nombre',
                      secondKey: 'tienda',
                      onViewAll: () => _open(const ProductosScreen()),
                    ),
                    _previewSection(
                      title: 'Servicios Destacados',
                      subtitle: 'Veterinarias, hoteles y peluquerías',
                      icon: Icons.explore,
                      color: Colors.lightBlue,
                      items: [
                        ..._asList(data['veterinarias']).take(2),
                        ..._asList(data['hoteles']).take(2),
                        ..._asList(data['peluquerias']).take(2),
                      ],
                      titleKey: 'nombre',
                      secondKey: 'direccion',
                      onViewAll: () => _open(const VeterinariasScreen()),
                    ),
                    _previewSection(
                      title: 'Eventos',
                      subtitle: 'Actividades de la comunidad',
                      icon: Icons.event,
                      color: Colors.indigo,
                      items: _asList(data['eventos']),
                      titleKey: 'titulo',
                      secondKey: 'lugar',
                      onViewAll: () => _open(const EventosScreen()),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _topActions() {
    return Row(
      children: [
        const Spacer(),
        IconButton.filledTonal(
          tooltip: 'Información',
          onPressed: () => _open(const InfoPagesScreen()),
          icon: const Icon(Icons.info_outline),
        ),
        const SizedBox(width: 8),
        IconButton.filledTonal(
          tooltip: 'Iniciar sesión',
          onPressed: () => _open(const LoginScreen()),
          icon: const Icon(Icons.login),
        ),
        const SizedBox(width: 8),
        IconButton.filledTonal(
          tooltip: 'Crear cuenta',
          onPressed: () => _open(const RegisterScreen()),
          icon: const Icon(Icons.person_add),
        ),
        if (_hasSession) ...[
          const SizedBox(width: 8),
          IconButton.filledTonal(
            tooltip: 'Mi panel',
            onPressed: () => _open(const HomeScreen()),
            icon: const Icon(Icons.dashboard),
          ),
        ],
      ],
    );
  }

  Widget _hero() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(32),
      child: Container(
        constraints: const BoxConstraints(minHeight: 310),
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/pethome_hero_pets.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.black.withOpacity(0.68),
                Colors.black.withOpacity(0.26),
                Colors.transparent,
              ],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final maxTextWidth = constraints.maxWidth > 760 ? 500.0 : 420.0;
              return Align(
                alignment: Alignment.centerLeft,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxTextWidth),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.16),
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.pets, color: Colors.white, size: 20),
                            SizedBox(width: 8),
                            Text(
                              'Bienvenido a PetHome',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'Todo para el cuidado de tus mascotas en un solo lugar.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 34,
                          fontWeight: FontWeight.bold,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Explora adopciones, veterinarias, hoteles, peluquerías, productos y eventos de la comunidad con una experiencia más visual y cercana.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _careMessage() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          border: Border.all(color: Colors.white.withOpacity(0.06)),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 760;
            final text = Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Text(
                    'Cuidar una mascota es cuidar familia',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'En PetHome queremos ayudarte a encontrar servicios confiables, recordar citas importantes, apoyar adopciones responsables y actuar rápido ante emergencias.',
                    style: TextStyle(fontSize: 15, height: 1.5),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Cada mascota necesita atención, cariño, salud y un entorno seguro para vivir mejor. Por eso reunimos servicios y comunidad en una sola plataforma.',
                    style: TextStyle(fontSize: 15, height: 1.5),
                  ),
                ],
              ),
            );

            final image = SizedBox(
              height: wide ? 250 : 190,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    'assets/images/pethome_care_pets.png',
                    fit: BoxFit.cover,
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.22),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
              ),
            );

            if (!wide) {
              return Column(children: [image, text]);
            }

            return Row(
              children: [
                Expanded(flex: 5, child: text),
                Expanded(flex: 4, child: image),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _decoratedSection({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required Widget child,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          colors: [
            color.withOpacity(0.18),
            Colors.white.withOpacity(0.04),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: Colors.white.withOpacity(0.07)),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.10),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: color.withOpacity(0.18),
                  child: Icon(icon, color: color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(subtitle),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }

  Widget _quickActions() {
    return Row(
      children: [
        Expanded(
          child: _MiniAction(
            icon: Icons.favorite,
            label: 'Adoptar',
            color: Colors.pink,
            onTap: () => _open(const AdopcionesScreen()),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _MiniAction(
            icon: Icons.local_hospital,
            label: 'Veterinarias',
            color: Colors.red,
            onTap: () => _open(const VeterinariasScreen()),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _MiniAction(
            icon: Icons.store,
            label: 'Tienda',
            color: Colors.green,
            onTap: () => _open(const ProductosScreen()),
          ),
        ),
      ],
    );
  }

  Widget _serviceCarousel(Map<String, dynamic> data) {
    final cards = [
      _StatCard(
        icon: Icons.favorite,
        label: 'Adopciones',
        count: _asList(data['adopciones']).length,
        color: Colors.pink,
        onTap: () => _open(const AdopcionesScreen()),
      ),
      _StatCard(
        icon: Icons.local_hospital,
        label: 'Veterinarias',
        count: _asList(data['veterinarias']).length,
        color: Colors.red,
        onTap: () => _open(const VeterinariasScreen()),
      ),
      _StatCard(
        icon: Icons.hotel,
        label: 'Hoteles',
        count: _asList(data['hoteles']).length,
        color: Colors.brown,
        onTap: () => _open(const HotelesScreen()),
      ),
      _StatCard(
        icon: Icons.content_cut,
        label: 'Peluquerías',
        count: _asList(data['peluquerias']).length,
        color: Colors.lightBlue,
        onTap: () => _open(const PeluqueriasScreen()),
      ),
      _StatCard(
        icon: Icons.search,
        label: 'Perdidas',
        count: _asList(data['perdidas']).length,
        color: Colors.deepOrange,
        onTap: () => _open(const MascotasPerdidasScreen()),
      ),
    ];

    return CarouselSlider(
      items: cards,
      options: CarouselOptions(
        height: 126,
        enlargeCenterPage: true,
        viewportFraction: MediaQuery.of(context).size.width >= 800 ? 0.32 : 0.78,
        enableInfiniteScroll: false,
      ),
    );
  }

  Widget _previewSection({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required List items,
    required String titleKey,
    required String secondKey,
    required VoidCallback onViewAll,
  }) {
    final visibleItems = items.take(4).toList();

    return _decoratedSection(
      title: title,
      subtitle: subtitle,
      icon: icon,
      color: color,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: onViewAll,
              icon: const Icon(Icons.arrow_forward),
              label: const Text('Ver todo'),
            ),
          ),
          if (visibleItems.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 18),
              child: Text('No hay datos disponibles por ahora.'),
            )
          else
            for (final raw in visibleItems)
              Builder(
                builder: (_) {
                  final item = raw is Map
                      ? Map<String, dynamic>.from(raw)
                      : {'nombre': raw};
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.16),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white.withOpacity(0.06)),
                    ),
                    child: ListTile(
                      title: Text(
                        item[titleKey]?.toString() ??
                            item['nombre']?.toString() ??
                            'Registro',
                      ),
                      subtitle: Text(
                        item[secondKey]?.toString() ??
                            item['descripcion']?.toString() ??
                            'PetHome',
                      ),
                      trailing: const Icon(Icons.open_in_new, size: 14),
                      onTap: () => _showDetailModal(
                        title: item[titleKey]?.toString() ??
                            item['nombre']?.toString() ??
                            'Detalle',
                        item: item,
                      ),
                    ),
                  );
                },
              ),
        ],
      ),
    );
  }
}

class _MiniAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _MiniAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withOpacity(0.35)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final int count;
  final Color color;
  final VoidCallback onTap;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.count,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: color.withOpacity(0.16),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$count',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(label),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
