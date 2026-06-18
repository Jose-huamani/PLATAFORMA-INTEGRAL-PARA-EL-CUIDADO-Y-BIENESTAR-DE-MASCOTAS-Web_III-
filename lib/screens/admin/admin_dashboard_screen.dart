import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/app_error.dart';
import '../../widgets/app_ui.dart';
import '../../widgets/generic_list_screen.dart';
import '../../widgets/info_card.dart';
import '../../widgets/loading_view.dart';
import 'usuarios_admin_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  late Future<dynamic> _future;
  String _focus = 'General';

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _future = ApiService.get('/admin/dashboard');
  }

  void _open(String title, String path) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GenericListScreen(title: title, path: path),
      ),
    );
  }

  Map<String, dynamic> _asMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    return {};
  }

  List<Map<String, dynamic>> _asMapList(dynamic data) {
    if (data is! List) return [];
    return data
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  int _count(Map<String, dynamic> resumen, String key) {
    return int.tryParse(resumen[key]?.toString() ?? '') ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Panel administrativo')),
      body: FutureBuilder<dynamic>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingView();
          }
          if (snapshot.hasError) {
            return AppError(
              message: snapshot.error.toString().replaceFirst('Exception: ', ''),
              onRetry: () => setState(_load),
            );
          }

          final root = _asMap(snapshot.data);
          final resumen = _asMap(root['resumen'] ?? root['data']?['resumen']);
          final estados = _asMap(root['estados'] ?? root['data']?['estados']);

          return RefreshIndicator(
            onRefresh: () async => setState(_load),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1180),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                  children: [
                    _AdminHero(
                      usuarios: _count(resumen, 'usuarios'),
                      mascotas: _count(resumen, 'mascotas'),
                      servicios: _count(resumen, 'veterinarias') +
                          _count(resumen, 'peluquerias') +
                          _count(resumen, 'hoteles') +
                          _count(resumen, 'tiendas'),
                    ),
                    const SizedBox(height: 16),
                    AppFilterChips(
                      options: const [
                        'General',
                        'Usuarios',
                        'Mascotas',
                        'Operaciones',
                        'Comunidad',
                        'Ventas',
                      ],
                      selected: _focus,
                      onSelected: (value) => setState(() => _focus = value),
                    ),
                    const SizedBox(height: 16),
                    _MetricGrid(resumen: resumen),
                    const SizedBox(height: 16),
                    _ChartsGrid(
                      resumen: resumen,
                      pedidos: _asMapList(estados['pedidos']),
                      citas: _asMapList(estados['citas']),
                      adopciones: _asMapList(estados['adopciones']),
                      donaciones: _asMapList(estados['donaciones']),
                    ),
                    const SizedBox(height: 16),
                    _ReportInsights(resumen: resumen, focus: _focus),
                    const SizedBox(height: 20),
                    const Text(
                      'Gestión del sistema',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    _AdminActions(open: _open),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _AdminHero extends StatelessWidget {
  final int usuarios;
  final int mascotas;
  final int servicios;

  const _AdminHero({
    required this.usuarios,
    required this.mascotas,
    required this.servicios,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          colors: [Color(0xFF1D4ED8), Color(0xFF06B6D4), Color(0xFF22C55E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.cyan.withOpacity(0.16),
            blurRadius: 30,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth > 760;
          final title = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Resumen general',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Vista administrativa de usuarios, servicios, operaciones y actividad de PetHome.',
                style: TextStyle(color: Colors.white, height: 1.5),
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _HeroPill(label: 'Usuarios', value: usuarios),
                  _HeroPill(label: 'Mascotas', value: mascotas),
                  _HeroPill(label: 'Servicios', value: servicios),
                ],
              ),
            ],
          );

          final icon = Container(
            width: wide ? 170 : 110,
            height: wide ? 170 : 110,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.16),
              border: Border.all(color: Colors.white.withOpacity(0.18)),
            ),
            child: const Icon(Icons.analytics, color: Colors.white, size: 74),
          );

          if (!wide) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [icon, const SizedBox(height: 18), title],
            );
          }

          return Row(
            children: [
              Expanded(child: title),
              const SizedBox(width: 20),
              icon,
            ],
          );
        },
      ),
    );
  }
}

class _HeroPill extends StatelessWidget {
  final String label;
  final int value;

  const _HeroPill({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.18),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.14)),
      ),
      child: Text(
        '$label: $value',
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _MetricGrid extends StatelessWidget {
  final Map<String, dynamic> resumen;

  const _MetricGrid({required this.resumen});

  int _value(String key) => int.tryParse(resumen[key]?.toString() ?? '') ?? 0;

  @override
  Widget build(BuildContext context) {
    final metrics = [
      _MetricItem('Usuarios', _value('usuarios'), Icons.people, Colors.blue),
      _MetricItem('Mascotas', _value('mascotas'), Icons.pets, Colors.green),
      _MetricItem('Veterinarias', _value('veterinarias'), Icons.local_hospital, Colors.red),
      _MetricItem('Tiendas', _value('tiendas'), Icons.store, Colors.teal),
      _MetricItem('Productos', _value('productos'), Icons.shopping_bag, Colors.orange),
      _MetricItem('Pedidos', _value('pedidos'), Icons.receipt_long, Colors.purple),
      _MetricItem('Citas', _value('citas'), Icons.calendar_month, Colors.cyan),
      _MetricItem('Emergencias', _value('emergencias'), Icons.warning, Colors.deepOrange),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= 980
            ? 4
            : width >= 680
                ? 3
                : 2;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: metrics.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: width >= 680 ? 2.1 : 1.55,
          ),
          itemBuilder: (context, index) => _MetricCard(item: metrics[index]),
        );
      },
    );
  }
}

class _MetricItem {
  final String label;
  final int value;
  final IconData icon;
  final Color color;

  const _MetricItem(this.label, this.value, this.icon, this.color);
}

class _MetricCard extends StatelessWidget {
  final _MetricItem item;

  const _MetricCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(
            colors: [
              item.color.withOpacity(0.16),
              Colors.white.withOpacity(0.03),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: item.color.withOpacity(0.18),
              child: Icon(item.icon, color: item.color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.label),
                  const SizedBox(height: 4),
                  Text(
                    item.value.toString(),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChartsGrid extends StatelessWidget {
  final Map<String, dynamic> resumen;
  final List<Map<String, dynamic>> pedidos;
  final List<Map<String, dynamic>> citas;
  final List<Map<String, dynamic>> adopciones;
  final List<Map<String, dynamic>> donaciones;

  const _ChartsGrid({
    required this.resumen,
    required this.pedidos,
    required this.citas,
    required this.adopciones,
    required this.donaciones,
  });

  int _value(String key) => int.tryParse(resumen[key]?.toString() ?? '') ?? 0;

  @override
  Widget build(BuildContext context) {
    final services = {
      'Veterinarias': _value('veterinarias'),
      'Peluquerías': _value('peluquerias'),
      'Hoteles': _value('hoteles'),
      'Tiendas': _value('tiendas'),
      'Refugios': _value('refugios'),
    };

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 900;
        final charts = [
          _ChartPanel(
            title: 'Servicios registrados',
            subtitle: 'Distribución por tipo de negocio',
            child: _HorizontalBars(values: services),
          ),
          _ChartPanel(
            title: 'Estados de pedidos',
            subtitle: 'Actividad comercial',
            child: _DonutChart(items: _stateItems(pedidos, 'estado_pedido')),
          ),
          _ChartPanel(
            title: 'Citas veterinarias',
            subtitle: 'Seguimiento por estado',
            child: _DonutChart(items: _stateItems(citas, 'estado_cita')),
          ),
          _ChartPanel(
            title: 'Adopciones y donaciones',
            subtitle: 'Comunidad y apoyo',
            child: _StackedStates(
              groups: {
                'Adopciones': _stateItems(adopciones, 'estado_adopcion'),
                'Donaciones': _stateItems(donaciones, 'estado_donacion'),
              },
            ),
          ),
        ];

        if (!wide) {
          return Column(
            children: [
              for (final chart in charts) ...[
                chart,
                const SizedBox(height: 12),
              ],
            ],
          );
        }

        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.65,
          children: charts,
        );
      },
    );
  }

  List<_StateItem> _stateItems(List<Map<String, dynamic>> rows, String labelKey) {
    final colors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.red,
      Colors.purple,
      Colors.cyan,
    ];

    return rows.asMap().entries.map((entry) {
      final row = entry.value;
      return _StateItem(
        row[labelKey]?.toString() ?? 'Sin estado',
        int.tryParse(row['total']?.toString() ?? '') ?? 0,
        colors[entry.key % colors.length],
      );
    }).toList();
  }
}

class _ChartPanel extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;

  const _ChartPanel({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(subtitle),
            const SizedBox(height: 14),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}

class _HorizontalBars extends StatelessWidget {
  final Map<String, int> values;

  const _HorizontalBars({required this.values});

  @override
  Widget build(BuildContext context) {
    final maxValue = values.values.fold<int>(0, math.max);
    if (maxValue == 0) return const Center(child: Text('Sin datos todavía'));

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: values.entries.map((entry) {
        final percent = entry.value / maxValue;
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            children: [
              SizedBox(width: 92, child: Text(entry.key)),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: LinearProgressIndicator(
                    value: percent,
                    minHeight: 12,
                    backgroundColor: Colors.white.withOpacity(0.08),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 34,
                child: Text(
                  entry.value.toString(),
                  textAlign: TextAlign.end,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _StateItem {
  final String label;
  final int value;
  final Color color;

  const _StateItem(this.label, this.value, this.color);
}

class _DonutChart extends StatelessWidget {
  final List<_StateItem> items;

  const _DonutChart({required this.items});

  @override
  Widget build(BuildContext context) {
    final total = items.fold<int>(0, (sum, item) => sum + item.value);
    if (total == 0) return const Center(child: Text('Sin datos todavía'));

    return Row(
      children: [
        SizedBox(
          width: 130,
          height: 130,
          child: CustomPaint(
            painter: _DonutPainter(items: items),
            child: Center(
              child: Text(
                total.toString(),
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final item in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: item.color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: Text(item.label)),
                      Text(
                        item.value.toString(),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DonutPainter extends CustomPainter {
  final List<_StateItem> items;

  const _DonutPainter({required this.items});

  @override
  void paint(Canvas canvas, Size size) {
    final total = items.fold<int>(0, (sum, item) => sum + item.value);
    final rect = Offset.zero & size;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.round;
    var start = -math.pi / 2;

    for (final item in items) {
      final sweep = total == 0 ? 0.0 : (item.value / total) * math.pi * 2;
      paint.color = item.color;
      canvas.drawArc(rect.deflate(12), start, sweep, false, paint);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) {
    return oldDelegate.items != items;
  }
}

class _StackedStates extends StatelessWidget {
  final Map<String, List<_StateItem>> groups;

  const _StackedStates({required this.groups});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: groups.entries.map((entry) {
        final total = entry.value.fold<int>(0, (sum, item) => sum + item.value);
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      entry.key,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  Text(total.toString()),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Row(
                  children: entry.value.isEmpty
                      ? [
                          Expanded(
                            child: Container(
                              height: 14,
                              color: Colors.white.withOpacity(0.08),
                            ),
                          ),
                        ]
                      : entry.value.map((item) {
                          final flex = total == 0 ? 1 : math.max(item.value, 1);
                          return Expanded(
                            flex: flex,
                            child: Container(height: 14, color: item.color),
                          );
                        }).toList(),
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 12,
                runSpacing: 6,
                children: entry.value
                    .map(
                      (item) => Text(
                        '${item.label}: ${item.value}',
                        style: const TextStyle(fontSize: 12),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _ReportInsights extends StatelessWidget {
  final Map<String, dynamic> resumen;
  final String focus;

  const _ReportInsights({
    required this.resumen,
    required this.focus,
  });

  int _value(String key) => int.tryParse(resumen[key]?.toString() ?? '') ?? 0;

  @override
  Widget build(BuildContext context) {
    final groups = <String, Map<String, int>>{
      'Usuarios': {
        'Usuarios': _value('usuarios'),
        'Mascotas': _value('mascotas'),
        'Notificaciones': _value('notificaciones'),
      },
      'Mascotas': {
        'Registradas': _value('mascotas'),
        'Adopción': _value('mascotas_adopcion'),
        'Perdidas': _value('mascotas_perdidas'),
        'Vacunas': _value('vacunas'),
      },
      'Operaciones': {
        'Citas': _value('citas'),
        'Emergencias': _value('emergencias'),
        'Reservas hotel': _value('hoteles'),
        'Peluquerías': _value('peluquerias'),
      },
      'Comunidad': {
        'Eventos': _value('eventos'),
        'Campañas': _value('campanias'),
        'Donaciones': _value('donaciones'),
        'Refugios': _value('refugios'),
      },
      'Ventas': {
        'Tiendas': _value('tiendas'),
        'Productos': _value('productos'),
        'Pedidos': _value('pedidos'),
      },
    };

    final selected = focus == 'General' ? groups : {focus: groups[focus] ?? {}};

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Reportes visuales básicos',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Text('Indicadores calculados con los datos disponibles del dashboard.'),
            const SizedBox(height: 16),
            for (final entry in selected.entries) ...[
              Text(
                entry.key,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              _HorizontalBars(values: entry.value),
              const SizedBox(height: 16),
            ],
          ],
        ),
      ),
    );
  }
}

class _AdminActions extends StatelessWidget {
  final void Function(String title, String path) open;

  const _AdminActions({required this.open});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InfoCard(
          icon: Icons.people,
          title: 'Usuarios',
          subtitle: 'Activar, desactivar y revisar cuentas',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const UsuariosAdminScreen()),
            );
          },
        ),
        InfoCard(
          icon: Icons.home_work,
          title: 'Refugios',
          subtitle: 'Refugios registrados',
          onTap: () => open('Refugios', '/admin/refugios'),
        ),
        InfoCard(
          icon: Icons.local_hospital,
          title: 'Veterinarias',
          subtitle: 'Veterinarias registradas',
          onTap: () => open('Veterinarias', '/admin/veterinarias'),
        ),
        InfoCard(
          icon: Icons.store,
          title: 'Tiendas',
          subtitle: 'Tiendas registradas',
          onTap: () => open('Tiendas', '/admin/tiendas'),
        ),
        InfoCard(
          icon: Icons.shopping_bag,
          title: 'Productos',
          subtitle: 'Productos registrados',
          onTap: () => open('Productos', '/admin/productos'),
        ),
        InfoCard(
          icon: Icons.receipt,
          title: 'Pedidos',
          subtitle: 'Pedidos realizados',
          onTap: () => open('Pedidos', '/admin/pedidos'),
        ),
        InfoCard(
          icon: Icons.volunteer_activism,
          title: 'Donaciones',
          subtitle: 'Donaciones registradas',
          onTap: () => open('Donaciones', '/admin/donaciones'),
        ),
        InfoCard(
          icon: Icons.warning,
          title: 'Emergencias',
          subtitle: 'Emergencias veterinarias',
          onTap: () => open('Emergencias', '/admin/emergencias'),
        ),
        InfoCard(
          icon: Icons.calendar_month,
          title: 'Citas',
          subtitle: 'Citas veterinarias',
          onTap: () => open('Citas', '/admin/citas'),
        ),
        InfoCard(
          icon: Icons.favorite,
          title: 'Adopciones',
          subtitle: 'Publicaciones de adopción',
          onTap: () => open('Adopciones', '/admin/adopciones'),
        ),
        InfoCard(
          icon: Icons.search,
          title: 'Mascotas perdidas',
          subtitle: 'Reportes de mascotas perdidas',
          onTap: () => open('Mascotas perdidas', '/admin/mascotas-perdidas'),
        ),
      ],
    );
  }
}
