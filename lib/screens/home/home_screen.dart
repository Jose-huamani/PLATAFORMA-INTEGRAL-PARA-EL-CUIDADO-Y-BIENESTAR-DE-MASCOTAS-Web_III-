import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import '../../services/auth_service.dart';
import '../../services/storage_service.dart';
import '../business/business_profile_screen.dart';
import '../business/owned_items_screen.dart';
import '../business/received_requests_screen.dart';
import '../../widgets/generic_list_screen.dart';
import '../admin/admin_dashboard_screen.dart';
import '../admin/usuarios_admin_screen.dart';
import '../mascotas/mascotas_screen.dart';
import '../perfil/perfil_screen.dart';
import '../veterinarias/veterinarias_screen.dart';
import '../citas/mis_citas_screen.dart';
import '../adopciones/adopciones_screen.dart';
import '../adopciones/mis_solicitudes_adopcion_screen.dart';
import '../tienda/productos_screen.dart';
import '../tienda/mis_pedidos_screen.dart';
import '../hoteles/hoteles_screen.dart';
import '../hoteles/mis_reservas_hotel_screen.dart';
import '../peluquerias/peluquerias_screen.dart';
import '../peluquerias/mis_reservas_peluqueria_screen.dart';
import '../mascotas_perdidas/mascotas_perdidas_screen.dart';
import '../notificaciones/notificaciones_screen.dart';
import '../agenda/agenda_screen.dart';
import '../eventos/eventos_screen.dart';
import '../emergencias/emergencias_screen.dart';
import '../mapa/mapa_servicios_screen.dart';
import '../public/public_landing_screen.dart';

class _HomeOption {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final Widget Function() builder;

  const _HomeOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.builder,
  });
}

class _HomeSection {
  final String title;
  final List<_HomeOption> options;

  const _HomeSection({
    required this.title,
    required this.options,
  });
}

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
      MaterialPageRoute(builder: (_) => const PublicLandingScreen()),
      (_) => false,
    );
  }

  void _open(Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  Widget _genericList(String title, String path) {
    return GenericListScreen(title: title, path: path);
  }

  Widget _businessProfile({
    required String title,
    required String subtitle,
    required String getPath,
    required String createPath,
    required String updatePath,
    required IconData icon,
    required Color color,
    required List<BusinessField> fields,
  }) {
    return BusinessProfileScreen(
      title: title,
      subtitle: subtitle,
      getPath: getPath,
      createPath: createPath,
      updatePath: updatePath,
      icon: icon,
      color: color,
      fields: fields,
    );
  }

  Widget _ownedItems({
    required String title,
    required String emptyMessage,
    required String listPath,
    required String createPath,
    required String updatePathTemplate,
    required String deletePathTemplate,
    required String idKey,
    required IconData icon,
    required Color color,
    required List<BusinessField> fields,
    String? prerequisitePath,
    String? prerequisiteMessage,
  }) {
    return OwnedItemsScreen(
      title: title,
      emptyMessage: emptyMessage,
      listPath: listPath,
      createPath: createPath,
      updatePathTemplate: updatePathTemplate,
      deletePathTemplate: deletePathTemplate,
      idKey: idKey,
      icon: icon,
      color: color,
      fields: fields,
      prerequisitePath: prerequisitePath,
      prerequisiteMessage: prerequisiteMessage,
    );
  }

  Widget _received({
    required String title,
    required String listPath,
    required String idKey,
    required IconData icon,
    required Color color,
    required List<String> titleKeys,
    required List<String> detailKeys,
    required String statusKey,
    required List<ReceivedAction> actions,
  }) {
    return ReceivedRequestsScreen(
      title: title,
      listPath: listPath,
      idKey: idKey,
      icon: icon,
      color: color,
      titleKeys: titleKeys,
      detailKeys: detailKeys,
      statusKey: statusKey,
      actions: actions,
    );
  }

  List<BusinessField> get _commonBusinessFields => const [
        BusinessField(
          name: 'nombre',
          label: 'Nombre',
          icon: Icons.badge,
          required: true,
        ),
        BusinessField(
          name: 'descripcion',
          label: 'Descripción',
          icon: Icons.description,
          multiline: true,
        ),
        BusinessField(
          name: 'telefono',
          label: 'Teléfono',
          icon: Icons.phone,
        ),
        BusinessField(
          name: 'direccion',
          label: 'Dirección',
          icon: Icons.location_on,
        ),
        BusinessField(
          name: 'latitud',
          label: 'Latitud',
          icon: Icons.map,
          isNumber: true,
        ),
        BusinessField(
          name: 'longitud',
          label: 'Longitud',
          icon: Icons.map_outlined,
          isNumber: true,
        ),
      ];

  List<BusinessField> get _businessWithScheduleFields => [
        ..._commonBusinessFields,
        const BusinessField(
          name: 'horario_atencion',
          label: 'Horario de atención',
          icon: Icons.schedule,
        ),
      ];

  String _normalizarRol(String value) {
    return value.trim().toLowerCase();
  }

  List<_HomeSection> _sectionsForRole(String role) {
    final normalizedRole = _normalizarRol(role);

    switch (normalizedRole) {
      case 'administrador':
        return [
          _HomeSection(
            title: 'Administración',
            options: [
              _option(
                Icons.dashboard,
                'Panel administrativo',
                'Resumen general del sistema',
                Colors.indigo,
                () => const AdminDashboardScreen(),
              ),
              _option(
                Icons.people,
                'Usuarios',
                'Activar o desactivar cuentas',
                Colors.blue,
                () => const UsuariosAdminScreen(),
              ),
              _option(
                Icons.home_work,
                'Refugios',
                'Registros de refugios',
                Colors.orange,
                () => _genericList('Refugios', '/admin/refugios'),
              ),
              _option(
                Icons.local_hospital,
                'Veterinarias',
                'Registros veterinarios',
                Colors.red,
                () => _genericList('Veterinarias', '/admin/veterinarias'),
              ),
              _option(
                Icons.store,
                'Tiendas',
                'Tiendas registradas',
                Colors.green,
                () => _genericList('Tiendas', '/admin/tiendas'),
              ),
              _option(
                Icons.receipt,
                'Pedidos',
                'Pedidos del sistema',
                Colors.teal,
                () => _genericList('Pedidos', '/admin/pedidos'),
              ),
            ],
          ),
        ];

      case 'propietario':
        return [
          _HomeSection(
            title: 'Mis Mascotas',
            options: [
              _option(
                Icons.pets,
                'Mascotas',
                'Registrar y gestionar mascotas',
                Colors.teal,
                () => const MascotasScreen(),
              ),
              _option(
                Icons.calendar_month,
                'Mis citas',
                'Citas veterinarias agendadas',
                Colors.deepPurple,
                () => const MisCitasScreen(),
              ),
              _option(
                Icons.event_note,
                'Agenda',
                'Recordatorios por mascota',
                Colors.cyan,
                () => const AgendaScreen(),
              ),
              _option(
                Icons.warning,
                'Mascotas perdidas',
                'Reportes y búsquedas',
                Colors.deepOrange,
                () => const MascotasPerdidasScreen(),
              ),
            ],
          ),
          _HomeSection(
            title: 'Servicios',
            options: [
              _option(
                Icons.local_hospital,
                'Veterinarias',
                'Buscar y agendar atención',
                Colors.red,
                () => const VeterinariasScreen(),
              ),
              _option(
                Icons.favorite,
                'Adopciones',
                'Mascotas disponibles',
                Colors.pink,
                () => const AdopcionesScreen(),
              ),
              _option(
                Icons.assignment,
                'Mis solicitudes',
                'Seguimiento de adopciones',
                Colors.purple,
                () => const MisSolicitudesAdopcionScreen(),
              ),
              _option(
                Icons.hotel,
                'Hoteles',
                'Reservar estadías',
                Colors.brown,
                () => const HotelesScreen(),
              ),
              _option(
                Icons.book_online,
                'Reservas hotel',
                'Mis reservas de hotel',
                Colors.blueGrey,
                () => const MisReservasHotelScreen(),
              ),
              _option(
                Icons.content_cut,
                'Peluquería',
                'Reservar servicios',
                Colors.lightBlue,
                () => const PeluqueriasScreen(),
              ),
              _option(
                Icons.spa,
                'Reservas peluquería',
                'Mis reservas de peluquería',
                Colors.lightGreen,
                () => const MisReservasPeluqueriaScreen(),
              ),
            ],
          ),
          _HomeSection(
            title: 'Compras Y Comunidad',
            options: [
              _option(
                Icons.store,
                'Tienda',
                'Comprar productos',
                Colors.green,
                () => const ProductosScreen(),
              ),
              _option(
                Icons.receipt_long,
                'Mis pedidos',
                'Historial de compras',
                Colors.teal,
                () => const MisPedidosScreen(),
              ),
              _option(
                Icons.event,
                'Eventos',
                'Actividades disponibles',
                Colors.indigo,
                () => const EventosScreen(),
              ),
            ],
          ),
        ];

      case 'refugio':
        return [
          _HomeSection(
            title: 'Gestión Del Refugio',
            options: [
              _option(
                Icons.home_work,
                'Mi refugio',
                'Registrar o editar datos',
                Colors.orange,
                () => _businessProfile(
                  title: 'Mi refugio',
                  subtitle: 'Perfil público de tu refugio',
                  getPath: '/refugios/mi-refugio',
                  createPath: '/refugios',
                  updatePath: '/refugios/mi-refugio',
                  icon: Icons.home_work,
                  color: Colors.orange,
                  fields: _commonBusinessFields,
                ),
              ),
              _option(
                Icons.pets,
                'Mis publicaciones',
                'Crear y editar adopciones',
                Colors.teal,
                () => _ownedItems(
                  title: 'Mascotas en adopción',
                  emptyMessage:
                      'Registra mascotas disponibles para que los propietarios puedan solicitarlas.',
                  listPath: '/adopciones/mis-publicaciones',
                  createPath: '/adopciones',
                  updatePathTemplate: '/adopciones/{id}',
                  deletePathTemplate: '/adopciones/{id}',
                  idKey: 'id_mascota_adopcion',
                  icon: Icons.pets,
                  color: Colors.teal,
                  prerequisitePath: '/refugios/mi-refugio',
                  prerequisiteMessage:
                      'Primero registra tu refugio para publicar mascotas en adopción.',
                  fields: const [
                    BusinessField(
                      name: 'nombre',
                      label: 'Nombre',
                      icon: Icons.pets,
                      required: true,
                    ),
                    BusinessField(
                      name: 'especie',
                      label: 'Especie',
                      icon: Icons.category,
                      required: true,
                    ),
                    BusinessField(name: 'raza', label: 'Raza', icon: Icons.label),
                    BusinessField(
                      name: 'sexo',
                      label: 'Sexo (Macho o Hembra)',
                      icon: Icons.wc,
                      required: true,
                    ),
                    BusinessField(
                      name: 'edad',
                      label: 'Edad',
                      icon: Icons.cake,
                      isNumber: true,
                    ),
                    BusinessField(
                      name: 'color',
                      label: 'Color',
                      icon: Icons.palette,
                    ),
                    BusinessField(
                      name: 'descripcion',
                      label: 'Descripción',
                      icon: Icons.description,
                      multiline: true,
                    ),
                    BusinessField(
                      name: 'foto',
                      label: 'URL de foto',
                      icon: Icons.image,
                    ),
                    BusinessField(
                      name: 'estado_adopcion',
                      label: 'Estado (Disponible, En proceso, Adoptada)',
                      icon: Icons.flag,
                    ),
                  ],
                ),
              ),
              _option(
                Icons.assignment_turned_in,
                'Solicitudes recibidas',
                'Aprobar o rechazar adopciones',
                Colors.purple,
                () => _received(
                  title: 'Solicitudes de adopción',
                  listPath: '/solicitudes-adopcion/recibidas',
                  idKey: 'id_solicitud',
                  icon: Icons.assignment_turned_in,
                  color: Colors.purple,
                  titleKeys: const ['mascota', 'solicitante'],
                  detailKeys: const [
                    'solicitante',
                    'correo',
                    'telefono',
                    'motivo',
                    'observacion',
                  ],
                  statusKey: 'estado_solicitud',
                  actions: [
                    ReceivedAction(
                      label: 'Aprobar',
                      icon: Icons.check_circle,
                      color: Colors.green,
                      onlyPending: true,
                      pathBuilder: (item) =>
                          '/solicitudes-adopcion/${item['id_solicitud']}/aprobar',
                      bodyBuilder: (note) => {'observacion': note},
                    ),
                    ReceivedAction(
                      label: 'Rechazar',
                      icon: Icons.cancel,
                      color: Colors.red,
                      onlyPending: true,
                      pathBuilder: (item) =>
                          '/solicitudes-adopcion/${item['id_solicitud']}/rechazar',
                      bodyBuilder: (note) => {'observacion': note},
                    ),
                  ],
                ),
              ),
              _option(
                Icons.favorite,
                'Adopciones públicas',
                'Ver catálogo de adopción',
                Colors.pink,
                () => const AdopcionesScreen(),
              ),
            ],
          ),
        ];

      case 'veterinaria':
        return [
          _HomeSection(
            title: 'Gestión Veterinaria',
            options: [
              _option(
                Icons.local_hospital,
                'Mi veterinaria',
                'Registrar o editar clínica',
                Colors.red,
                () => _businessProfile(
                  title: 'Mi veterinaria',
                  subtitle: 'Perfil público de la clínica veterinaria',
                  getPath: '/veterinarias/mi-veterinaria',
                  createPath: '/veterinarias',
                  updatePath: '/veterinarias/mi-veterinaria',
                  icon: Icons.local_hospital,
                  color: Colors.red,
                  fields: [
                    ..._businessWithScheduleFields,
                    const BusinessField(
                      name: 'atiende_24h',
                      label: 'Atiende 24 horas',
                      icon: Icons.access_time_filled,
                      isBool: true,
                    ),
                  ],
                ),
              ),
              _option(
                Icons.medical_services,
                'Veterinarios',
                'Crear y editar equipo',
                Colors.deepPurple,
                () => _ownedItems(
                  title: 'Mis veterinarios',
                  emptyMessage:
                      'Agrega veterinarios a tu clínica para asignarlos a las citas.',
                  listPath: '/veterinarios/mis-veterinarios',
                  createPath: '/veterinarios',
                  updatePathTemplate: '/veterinarios/{id}',
                  deletePathTemplate: '/veterinarios/{id}',
                  idKey: 'id_veterinario',
                  icon: Icons.medical_services,
                  color: Colors.deepPurple,
                  prerequisitePath: '/veterinarias/mi-veterinaria',
                  prerequisiteMessage:
                      'Primero registra tu veterinaria para agregar veterinarios.',
                  fields: const [
                    BusinessField(
                      name: 'nombre',
                      label: 'Nombre',
                      icon: Icons.person,
                      required: true,
                    ),
                    BusinessField(
                      name: 'especialidad',
                      label: 'Especialidad',
                      icon: Icons.workspace_premium,
                    ),
                    BusinessField(
                      name: 'telefono',
                      label: 'Teléfono',
                      icon: Icons.phone,
                    ),
                    BusinessField(
                      name: 'correo',
                      label: 'Correo',
                      icon: Icons.email,
                    ),
                    BusinessField(
                      name: 'id_usuario',
                      label: 'ID usuario veterinario (opcional)',
                      icon: Icons.badge,
                      isNumber: true,
                    ),
                  ],
                ),
              ),
              _option(
                Icons.calendar_month,
                'Citas recibidas',
                'Aceptar o rechazar citas',
                Colors.indigo,
                () => _received(
                  title: 'Citas recibidas',
                  listPath: '/citas-veterinarias/recibidas',
                  idKey: 'id_cita',
                  icon: Icons.calendar_month,
                  color: Colors.indigo,
                  titleKeys: const ['mascota', 'propietario'],
                  detailKeys: const [
                    'propietario',
                    'correo',
                    'telefono',
                    'fecha',
                    'hora',
                    'motivo',
                    'veterinario',
                  ],
                  statusKey: 'estado_cita',
                  actions: [
                    ReceivedAction(
                      label: 'Aceptar',
                      icon: Icons.check_circle,
                      color: Colors.green,
                      onlyPending: true,
                      pathBuilder: (item) =>
                          '/citas-veterinarias/${item['id_cita']}/confirmar',
                      bodyBuilder: (note) => {'observacion': note},
                    ),
                    ReceivedAction(
                      label: 'Rechazar',
                      icon: Icons.cancel,
                      color: Colors.red,
                      onlyPending: true,
                      pathBuilder: (item) =>
                          '/citas-veterinarias/${item['id_cita']}/cancelar-veterinaria',
                      bodyBuilder: (note) => {'observacion': note},
                    ),
                    ReceivedAction(
                      label: 'Finalizar',
                      icon: Icons.done_all,
                      color: Colors.blue,
                      onlyConfirmed: true,
                      pathBuilder: (item) =>
                          '/citas-veterinarias/${item['id_cita']}/finalizar',
                      bodyBuilder: (note) => {'observacion': note},
                    ),
                  ],
                ),
              ),
              _option(
                Icons.content_cut,
                'Centro peluquería',
                'Registrar centro asociado',
                Colors.lightBlue,
                () => _businessProfile(
                  title: 'Mi centro',
                  subtitle: 'Centro de baño y peluquería asociado',
                  getPath: '/peluquerias/mi-centro',
                  createPath: '/peluquerias',
                  updatePath: '/peluquerias/mi-centro',
                  icon: Icons.content_cut,
                  color: Colors.lightBlue,
                  fields: _businessWithScheduleFields,
                ),
              ),
              _option(
                Icons.spa,
                'Servicios',
                'Crear y editar servicios',
                Colors.lightGreen,
                () => _ownedItems(
                  title: 'Mis servicios',
                  emptyMessage:
                      'Agrega servicios de baño y peluquería para recibir reservas.',
                  listPath: '/servicios-peluqueria/mis-servicios',
                  createPath: '/servicios-peluqueria',
                  updatePathTemplate: '/servicios-peluqueria/{id}',
                  deletePathTemplate: '/servicios-peluqueria/{id}',
                  idKey: 'id_servicio_peluqueria',
                  icon: Icons.spa,
                  color: Colors.lightGreen,
                  prerequisitePath: '/peluquerias/mi-centro',
                  prerequisiteMessage:
                      'Primero registra tu centro de peluquería para crear servicios.',
                  fields: const [
                    BusinessField(
                      name: 'nombre',
                      label: 'Nombre del servicio',
                      icon: Icons.spa,
                      required: true,
                    ),
                    BusinessField(
                      name: 'descripcion',
                      label: 'Descripción',
                      icon: Icons.description,
                      multiline: true,
                    ),
                    BusinessField(
                      name: 'precio',
                      label: 'Precio',
                      icon: Icons.payments,
                      required: true,
                      isNumber: true,
                    ),
                    BusinessField(
                      name: 'duracion_minutos',
                      label: 'Duración en minutos',
                      icon: Icons.timer,
                      isNumber: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ];

      case 'veterinario':
        return [
          _HomeSection(
            title: 'Consulta Profesional',
            options: [
              _option(
                Icons.local_hospital,
                'Veterinarias',
                'Directorio de clínicas',
                Colors.red,
                () => const VeterinariasScreen(),
              ),
              _option(
                Icons.map,
                'Mapa de servicios',
                'Ubicación de servicios',
                Colors.blue,
                () => const MapaServiciosScreen(),
              ),
            ],
          ),
        ];

      case 'tienda':
        return [
          _HomeSection(
            title: 'Gestión De Tienda',
            options: [
              _option(
                Icons.store,
                'Mi tienda',
                'Registrar o editar tienda',
                Colors.green,
                () => _businessProfile(
                  title: 'Mi tienda',
                  subtitle: 'Perfil público de tu tienda',
                  getPath: '/tiendas/mi-tienda',
                  createPath: '/tiendas',
                  updatePath: '/tiendas/mi-tienda',
                  icon: Icons.store,
                  color: Colors.green,
                  fields: _commonBusinessFields,
                ),
              ),
              _option(
                Icons.shopping_bag,
                'Mis productos',
                'Crear y editar inventario',
                Colors.teal,
                () => _ownedItems(
                  title: 'Mis productos',
                  emptyMessage:
                      'Publica productos para que los propietarios puedan comprarlos.',
                  listPath: '/productos/mis-productos',
                  createPath: '/productos',
                  updatePathTemplate: '/productos/{id}',
                  deletePathTemplate: '/productos/{id}',
                  idKey: 'id_producto',
                  icon: Icons.shopping_bag,
                  color: Colors.teal,
                  prerequisitePath: '/tiendas/mi-tienda',
                  prerequisiteMessage:
                      'Primero registra tu tienda para publicar productos.',
                  fields: const [
                    BusinessField(
                      name: 'id_categoria',
                      label: 'ID categoría',
                      icon: Icons.category,
                      required: true,
                      isNumber: true,
                    ),
                    BusinessField(
                      name: 'nombre',
                      label: 'Nombre',
                      icon: Icons.shopping_bag,
                      required: true,
                    ),
                    BusinessField(
                      name: 'descripcion',
                      label: 'Descripción',
                      icon: Icons.description,
                      multiline: true,
                    ),
                    BusinessField(
                      name: 'precio',
                      label: 'Precio',
                      icon: Icons.payments,
                      required: true,
                      isNumber: true,
                    ),
                    BusinessField(
                      name: 'stock',
                      label: 'Stock',
                      icon: Icons.inventory,
                      required: true,
                      isNumber: true,
                    ),
                    BusinessField(
                      name: 'imagen',
                      label: 'URL de imagen',
                      icon: Icons.image,
                    ),
                  ],
                ),
              ),
              _option(
                Icons.receipt_long,
                'Pedidos recibidos',
                'Actualizar estado de ventas',
                Colors.indigo,
                () => _received(
                  title: 'Pedidos recibidos',
                  listPath: '/pedidos/tienda/mis-pedidos',
                  idKey: 'id_pedido',
                  icon: Icons.receipt_long,
                  color: Colors.indigo,
                  titleKeys: const ['cliente', 'id_pedido'],
                  detailKeys: const [
                    'cliente',
                    'correo',
                    'telefono',
                    'total',
                    'metodo_pago',
                    'direccion_entrega',
                  ],
                  statusKey: 'estado_pedido',
                  actions: [
                    ReceivedAction(
                      label: 'Marcar pagado',
                      icon: Icons.payments,
                      color: Colors.green,
                      pathBuilder: (item) =>
                          '/pedidos/${item['id_pedido']}/estado',
                      bodyBuilder: (_) => {'estado_pedido': 'Pagado'},
                    ),
                    ReceivedAction(
                      label: 'Enviar',
                      icon: Icons.local_shipping,
                      color: Colors.blue,
                      pathBuilder: (item) =>
                          '/pedidos/${item['id_pedido']}/estado',
                      bodyBuilder: (_) => {'estado_pedido': 'Enviado'},
                    ),
                    ReceivedAction(
                      label: 'Entregar',
                      icon: Icons.done_all,
                      color: Colors.teal,
                      pathBuilder: (item) =>
                          '/pedidos/${item['id_pedido']}/estado',
                      bodyBuilder: (_) => {'estado_pedido': 'Entregado'},
                    ),
                    ReceivedAction(
                      label: 'Cancelar',
                      icon: Icons.cancel,
                      color: Colors.red,
                      pathBuilder: (item) =>
                          '/pedidos/${item['id_pedido']}/estado',
                      bodyBuilder: (_) => {'estado_pedido': 'Cancelado'},
                    ),
                  ],
                ),
              ),
              _option(
                Icons.category,
                'Categorías',
                'Categorías de productos',
                Colors.orange,
                () => _genericList('Categorías', '/categorias-productos'),
              ),
              _option(
                Icons.storefront,
                'Catálogo público',
                'Vista de productos publicados',
                Colors.blue,
                () => const ProductosScreen(),
              ),
            ],
          ),
        ];

      case 'peluqueria':
      case 'peluquería':
        return [
          _HomeSection(
            title: 'Gestión De Peluquería',
            options: [
              _option(
                Icons.content_cut,
                'Mi centro',
                'Registrar o editar centro',
                Colors.lightBlue,
                () => _businessProfile(
                  title: 'Mi centro',
                  subtitle: 'Perfil público de peluquería',
                  getPath: '/peluquerias/mi-centro',
                  createPath: '/peluquerias',
                  updatePath: '/peluquerias/mi-centro',
                  icon: Icons.content_cut,
                  color: Colors.lightBlue,
                  fields: _businessWithScheduleFields,
                ),
              ),
              _option(
                Icons.spa,
                'Mis servicios',
                'Crear y editar servicios',
                Colors.lightGreen,
                () => _ownedItems(
                  title: 'Mis servicios',
                  emptyMessage:
                      'Agrega servicios para que los propietarios puedan reservar.',
                  listPath: '/servicios-peluqueria/mis-servicios',
                  createPath: '/servicios-peluqueria',
                  updatePathTemplate: '/servicios-peluqueria/{id}',
                  deletePathTemplate: '/servicios-peluqueria/{id}',
                  idKey: 'id_servicio_peluqueria',
                  icon: Icons.spa,
                  color: Colors.lightGreen,
                  prerequisitePath: '/peluquerias/mi-centro',
                  prerequisiteMessage:
                      'Primero registra tu centro de peluquería para crear servicios.',
                  fields: const [
                    BusinessField(
                      name: 'nombre',
                      label: 'Nombre del servicio',
                      icon: Icons.spa,
                      required: true,
                    ),
                    BusinessField(
                      name: 'descripcion',
                      label: 'Descripción',
                      icon: Icons.description,
                      multiline: true,
                    ),
                    BusinessField(
                      name: 'precio',
                      label: 'Precio',
                      icon: Icons.payments,
                      required: true,
                      isNumber: true,
                    ),
                    BusinessField(
                      name: 'duracion_minutos',
                      label: 'Duración en minutos',
                      icon: Icons.timer,
                      isNumber: true,
                    ),
                  ],
                ),
              ),
              _option(
                Icons.book_online,
                'Reservas recibidas',
                'Aceptar y finalizar reservas',
                Colors.deepPurple,
                () => _received(
                  title: 'Reservas de peluquería',
                  listPath: '/reservas-peluqueria/recibidas',
                  idKey: 'id_reserva_peluqueria',
                  icon: Icons.book_online,
                  color: Colors.deepPurple,
                  titleKeys: const ['mascota', 'propietario'],
                  detailKeys: const [
                    'propietario',
                    'correo',
                    'telefono',
                    'servicio',
                    'fecha',
                    'hora',
                    'observacion',
                  ],
                  statusKey: 'estado_reserva',
                  actions: [
                    ReceivedAction(
                      label: 'Aceptar',
                      icon: Icons.check_circle,
                      color: Colors.green,
                      onlyPending: true,
                      pathBuilder: (item) =>
                          '/reservas-peluqueria/${item['id_reserva_peluqueria']}/confirmar',
                      bodyBuilder: (note) => {'observacion': note},
                    ),
                    ReceivedAction(
                      label: 'Finalizar',
                      icon: Icons.done_all,
                      color: Colors.blue,
                      onlyConfirmed: true,
                      pathBuilder: (item) =>
                          '/reservas-peluqueria/${item['id_reserva_peluqueria']}/finalizar',
                      bodyBuilder: (note) => {'observacion': note},
                    ),
                  ],
                ),
              ),
              _option(
                Icons.list_alt,
                'Centros públicos',
                'Vista pública del módulo',
                Colors.blue,
                () => const PeluqueriasScreen(),
              ),
            ],
          ),
        ];

      case 'hotel':
        return [
          _HomeSection(
            title: 'Gestión De Hotel',
            options: [
              _option(
                Icons.hotel,
                'Mi hotel',
                'Registrar o editar hotel',
                Colors.brown,
                () => _businessProfile(
                  title: 'Mi hotel',
                  subtitle: 'Hotel o guardería para mascotas',
                  getPath: '/hoteles/mi-hotel',
                  createPath: '/hoteles',
                  updatePath: '/hoteles/mi-hotel',
                  icon: Icons.hotel,
                  color: Colors.brown,
                  fields: [
                    ..._businessWithScheduleFields,
                    const BusinessField(
                      name: 'capacidad',
                      label: 'Capacidad',
                      icon: Icons.groups,
                      isNumber: true,
                    ),
                    const BusinessField(
                      name: 'precio_por_dia',
                      label: 'Precio por día',
                      icon: Icons.payments,
                      isNumber: true,
                    ),
                  ],
                ),
              ),
              _option(
                Icons.book_online,
                'Reservas recibidas',
                'Aceptar y finalizar reservas',
                Colors.indigo,
                () => _received(
                  title: 'Reservas de hotel',
                  listPath: '/reservas-hotel/recibidas',
                  idKey: 'id_reserva_hotel',
                  icon: Icons.book_online,
                  color: Colors.indigo,
                  titleKeys: const ['mascota', 'propietario'],
                  detailKeys: const [
                    'propietario',
                    'correo',
                    'telefono',
                    'fecha_inicio',
                    'fecha_fin',
                    'cantidad_dias',
                    'precio_total',
                    'observacion',
                  ],
                  statusKey: 'estado_reserva',
                  actions: [
                    ReceivedAction(
                      label: 'Aceptar',
                      icon: Icons.check_circle,
                      color: Colors.green,
                      onlyPending: true,
                      pathBuilder: (item) =>
                          '/reservas-hotel/${item['id_reserva_hotel']}/confirmar',
                      bodyBuilder: (note) => {'observacion': note},
                    ),
                    ReceivedAction(
                      label: 'Finalizar',
                      icon: Icons.done_all,
                      color: Colors.blue,
                      onlyConfirmed: true,
                      pathBuilder: (item) =>
                          '/reservas-hotel/${item['id_reserva_hotel']}/finalizar',
                      bodyBuilder: (note) => {'observacion': note},
                    ),
                  ],
                ),
              ),
              _option(
                Icons.list_alt,
                'Hoteles públicos',
                'Vista pública del módulo',
                Colors.blue,
                () => const HotelesScreen(),
              ),
            ],
          ),
        ];

      default:
        return [
          _HomeSection(
            title: 'Opciones Disponibles',
            options: [
              _option(
                Icons.map,
                'Mapa de servicios',
                'Explorar servicios cercanos',
                Colors.blue,
                () => const MapaServiciosScreen(),
              ),
              _option(
                Icons.event,
                'Eventos',
                'Actividades de la comunidad',
                Colors.indigo,
                () => const EventosScreen(),
              ),
            ],
          ),
        ];
    }
  }

  List<_HomeOption> _commonOptionsForRole(String role) {
    final normalizedRole = _normalizarRol(role);
    final options = <_HomeOption>[
      _option(
        Icons.person,
        'Perfil',
        'Datos de mi cuenta',
        Colors.blueGrey,
        () => const PerfilScreen(),
      ),
    ];

    if (normalizedRole != 'administrador') {
      options.insert(
        0,
        _option(
          Icons.map,
          'Mapa',
          'Servicios disponibles',
          Colors.blue,
          () => const MapaServiciosScreen(),
        ),
      );
      options.insert(
        1,
        _option(
          Icons.warning,
          'Emergencias',
          'Atención urgente',
          Colors.redAccent,
          () => const EmergenciasScreen(),
        ),
      );
    }

    return options;
  }

  _HomeOption _option(
    IconData icon,
    String title,
    String subtitle,
    Color color,
    Widget Function() builder,
  ) {
    return _HomeOption(
      icon: icon,
      title: title,
      subtitle: subtitle,
      color: color,
      builder: builder,
    );
  }

  @override
  Widget build(BuildContext context) {
    final sections = [
      ..._sectionsForRole(rol),
      _HomeSection(
        title: 'Cuenta',
        options: _commonOptionsForRole(rol),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('PetHome'),
        actions: [
          IconButton(
            tooltip: 'Notificaciones',
            onPressed: () => _open(const NotificacionesScreen()),
            icon: const Icon(Icons.notifications),
          ),
          IconButton(onPressed: _logout, icon: const Icon(Icons.logout)),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildHeader(),
              const SizedBox(height: 20),
              for (final section in sections) ...[
                _sectionTitle(section.title),
                const SizedBox(height: 10),
                _shouldUseCarousel(section)
                    ? _optionsCarousel(section.options)
                    : _optionsGrid(section.options),
                const SizedBox(height: 20),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final roleText = rol.isEmpty ? 'Sin rol asignado' : rol;

    return Container(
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
            'Panel de $roleText',
            style: const TextStyle(
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  bool _shouldUseCarousel(_HomeSection section) {
    return _normalizarRol(rol) == 'propietario' &&
        (section.title == 'Servicios' || section.title == 'Compras Y Comunidad');
  }

  Widget _optionsCarousel(List<_HomeOption> options) {
    return CarouselSlider(
      items: options.map(_menuTile).toList(),
      options: CarouselOptions(
        height: 178,
        viewportFraction: MediaQuery.of(context).size.width >= 900 ? 0.28 : 0.68,
        enlargeCenterPage: true,
        enableInfiniteScroll: false,
      ),
    );
  }

  Widget _optionsGrid(List<_HomeOption> options) {
    final width = MediaQuery.of(context).size.width;
    final crossAxisCount = width > 1200
        ? 4
        : width > 700
            ? 3
            : 2;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: options.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: width > 700 ? 1.35 : 1.05,
      ),
      itemBuilder: (context, index) {
        final option = options[index];
        return _menuTile(option);
      },
    );
  }

  Widget _menuTile(_HomeOption option) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => _open(option.builder()),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: option.color.withOpacity(0.15),
              child: Icon(
                option.icon,
                color: option.color,
                size: 30,
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                option.title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                option.subtitle,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.grey,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
