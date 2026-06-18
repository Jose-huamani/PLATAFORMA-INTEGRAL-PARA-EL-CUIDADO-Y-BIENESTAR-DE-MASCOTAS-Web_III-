import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class PedidoFormScreen extends StatefulWidget {
  final Map<String, dynamic> producto;

  const PedidoFormScreen({
    super.key,
    required this.producto,
  });

  @override
  State<PedidoFormScreen> createState() => _PedidoFormScreenState();
}

class _PedidoFormScreenState extends State<PedidoFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _cantidadController = TextEditingController(text: '1');
  final _direccionController = TextEditingController();
  final _observacionController = TextEditingController();

  String _metodoPago = 'QR';
  bool _guardando = false;

  @override
  void dispose() {
    _cantidadController.dispose();
    _direccionController.dispose();
    _observacionController.dispose();
    super.dispose();
  }

  String _texto(dynamic valor) {
    if (valor == null) return 'No registrado';
    final texto = valor.toString();
    return texto.trim().isEmpty ? 'No registrado' : texto;
  }

  double _precio(dynamic valor) {
    return double.tryParse(valor.toString()) ?? 0;
  }

  int _stock(dynamic valor) {
    return int.tryParse(valor.toString()) ?? 0;
  }

  Future<void> _crearPedido() async {
    if (!_formKey.currentState!.validate()) return;

    final idProducto = widget.producto['id_producto'];
    final cantidad = int.parse(_cantidadController.text.trim());

    setState(() {
      _guardando = true;
    });

    try {
      await ApiService.post(
        '/pedidos',
        {
          'productos': [
            {
              'id_producto': idProducto,
              'cantidad': cantidad,
            }
          ],
          'metodo_pago': _metodoPago,
          'direccion_entrega': _direccionController.text.trim(),
          'observacion': _observacionController.text.trim(),
        },
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pedido realizado correctamente'),
        ),
      );

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _guardando = false;
        });
      }
    }
  }

  InputDecoration _decoracion(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nombre = _texto(widget.producto['nombre']);
    final descripcion = _texto(widget.producto['descripcion']);
    final precio = _precio(widget.producto['precio']);
    final stock = _stock(widget.producto['stock']);
    final cantidad = int.tryParse(_cantidadController.text) ?? 1;
    final total = precio * cantidad;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Crear pedido'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: Colors.blue.withOpacity(0.15),
                            child: const Icon(
                              Icons.shopping_bag,
                              color: Colors.blue,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              nombre,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      Text(descripcion),

                      const SizedBox(height: 12),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Precio: Bs. ${precio.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Stock: $stock',
                            style: TextStyle(
                              color: stock > 0 ? Colors.green : Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _cantidadController,
                keyboardType: TextInputType.number,
                decoration: _decoracion('Cantidad', Icons.numbers),
                onChanged: (_) {
                  setState(() {});
                },
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'La cantidad es obligatoria';
                  }

                  final numero = int.tryParse(value.trim());

                  if (numero == null || numero <= 0) {
                    return 'La cantidad debe ser mayor a 0';
                  }

                  if (numero > stock) {
                    return 'No puedes pedir más que el stock disponible';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 14),

              DropdownButtonFormField<String>(
                value: _metodoPago,
                decoration: _decoracion('Método de pago', Icons.payment),
                items: const [
                  DropdownMenuItem(
                    value: 'QR',
                    child: Text('QR'),
                  ),
                  DropdownMenuItem(
                    value: 'Efectivo',
                    child: Text('Efectivo'),
                  ),
                  DropdownMenuItem(
                    value: 'Transferencia',
                    child: Text('Transferencia'),
                  ),
                ],
                onChanged: _guardando
                    ? null
                    : (value) {
                        setState(() {
                          _metodoPago = value ?? 'QR';
                        });
                      },
              ),

              const SizedBox(height: 14),

              TextFormField(
                controller: _direccionController,
                maxLines: 2,
                decoration: _decoracion(
                  'Dirección de entrega',
                  Icons.location_on,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'La dirección es obligatoria';
                  }

                  if (value.trim().length < 5) {
                    return 'La dirección es muy corta';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 14),

              TextFormField(
                controller: _observacionController,
                maxLines: 3,
                decoration: _decoracion(
                  'Observación',
                  Icons.notes,
                ),
              ),

              const SizedBox(height: 18),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total estimado',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        'Bs. ${total.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 22),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _guardando || stock <= 0 ? null : _crearPedido,
                  icon: _guardando
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.check),
                  label: Text(
                    _guardando ? 'Guardando...' : 'Confirmar pedido',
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