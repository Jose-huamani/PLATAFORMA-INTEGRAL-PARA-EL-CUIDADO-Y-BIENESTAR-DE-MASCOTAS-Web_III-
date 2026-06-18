import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/app_error.dart';

class MapaServiciosScreen extends StatefulWidget {
  const MapaServiciosScreen({super.key});

  @override
  State<MapaServiciosScreen> createState() =>
      _MapaServiciosScreenState();
}

class _MapaServiciosScreenState
    extends State<MapaServiciosScreen> {

  late Future<dynamic> _future;

  @override
  void initState() {
    super.initState();

    _future = ApiService.get(
      '/mapa/servicios',
    );
  }

  List normalizar(dynamic data) {

    if (data is List) {
      return data;
    }

    if (data is Map &&
        data['data'] is List) {
      return data['data'];
    }

    return [];
  }

  IconData icono(String tipo) {

    switch (tipo) {

      case 'Veterinaria':
        return Icons.local_hospital;

      case 'Refugio':
        return Icons.home;

      case 'Hotel':
        return Icons.hotel;

      case 'Peluqueria':
        return Icons.content_cut;

      case 'Tienda':
        return Icons.store;

      default:
        return Icons.location_on;
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title:
            const Text(
          'Mapa de Servicios',
        ),
      ),
      body: FutureBuilder(
        future: _future,
        builder:
            (context, snapshot) {

          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const LoadingView();
          }

          if (snapshot.hasError) {
            return AppError(
              message:
                  snapshot.error.toString(),
            );
          }

          final servicios =
              normalizar(
            snapshot.data,
          );

          return ListView.builder(
            padding:
                const EdgeInsets.all(12),
            itemCount:
                servicios.length,
            itemBuilder:
                (context, index) {

              final s =
                  Map<String,
                      dynamic>.from(
                servicios[index],
              );

              return Card(
                child: ListTile(

                  leading:
                      CircleAvatar(
                    child: Icon(
                      icono(
                        s['tipo'],
                      ),
                    ),
                  ),

                  title: Text(
                    s['nombre'],
                  ),

                  subtitle: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment
                            .start,
                    children: [

                      Text(
                        s['tipo'],
                      ),

                      Text(
                        s['direccion'] ??
                            '',
                      ),

                      Text(
                        s['telefono'] ??
                            '',
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}