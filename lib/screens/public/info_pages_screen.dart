import 'package:flutter/material.dart';
import '../../widgets/app_ui.dart';

class InfoPagesScreen extends StatelessWidget {
  const InfoPagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sections = [
      _InfoSection(
        icon: Icons.info,
        title: 'Sobre PetHome',
        color: Colors.blue,
        content:
            'PetHome reúne servicios, adopciones, reportes, agenda y comercio para apoyar el cuidado integral de mascotas.',
      ),
      _InfoSection(
        icon: Icons.help,
        title: 'Ayuda rápida',
        color: Colors.green,
        content:
            'Explora servicios sin iniciar sesión. Para solicitar adopciones, comprar, reservar o crear reportes necesitas entrar como propietario.',
      ),
      _InfoSection(
        icon: Icons.quiz,
        title: 'FAQ',
        color: Colors.orange,
        content:
            '¿Puedo ver servicios sin cuenta? Sí. ¿Puedo comprar desde público? No, debes iniciar sesión. ¿El mapa es Google Maps? No, es una vista referencial con servicios registrados.',
      ),
      _InfoSection(
        icon: Icons.description,
        title: 'Términos y condiciones',
        color: Colors.purple,
        content:
            'La información publicada debe ser real y respetuosa. Las solicitudes, compras y reservas dependen de la confirmación de los negocios registrados.',
      ),
      _InfoSection(
        icon: Icons.contact_support,
        title: 'Contacto',
        color: Colors.cyan,
        content:
            'Para soporte, reportes o dudas del sistema, comunícate con el equipo administrador de PetHome.',
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Información PetHome')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 920),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const AppSectionHeader(
                icon: Icons.pets,
                title: 'Guía de uso',
                subtitle: 'Información general para usar PetHome con seguridad',
                color: Colors.teal,
              ),
              const SizedBox(height: 14),
              for (final section in sections)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          backgroundColor: section.color.withOpacity(0.16),
                          child: Icon(section.icon, color: section.color),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                section.title,
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(section.content),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoSection {
  final IconData icon;
  final String title;
  final Color color;
  final String content;

  const _InfoSection({
    required this.icon,
    required this.title,
    required this.color,
    required this.content,
  });
}
