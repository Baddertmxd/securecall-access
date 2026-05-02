import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const SecureCallAccessApp());
}

class SecureCallAccessApp extends StatelessWidget {
  const SecureCallAccessApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SecureCall Access',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
      ),
      home: const EmpleadosScreen(),
    );
  }
}

class EmpleadosScreen extends StatefulWidget {
  const EmpleadosScreen({super.key});

  @override
  State<EmpleadosScreen> createState() => _EmpleadosScreenState();
}

class _EmpleadosScreenState extends State<EmpleadosScreen> {
  final CollectionReference empleados =
      FirebaseFirestore.instance.collection('empleados');

  final TextEditingController nombreController = TextEditingController();
  final TextEditingController areaController = TextEditingController();

  Future<void> agregarEmpleado() async {
    if (nombreController.text.isEmpty || areaController.text.isEmpty) {
      return;
    }

    await empleados.add({
      'idEmpleado': 'AUTO',
      'nombre': nombreController.text,
      'area': areaController.text,
      'estadoAcceso': 'Pendiente',
      'vpnActiva': false,
      'dispositivo': 'Android corporativo',
    });

    nombreController.clear();
    areaController.clear();
  }

  Future<void> actualizarEmpleado(String id) async {
    await empleados.doc(id).update({
      'estadoAcceso': 'Acceso validado',
      'vpnActiva': true,
    });
  }

  Future<void> eliminarEmpleado(String id) async {
    await empleados.doc(id).delete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SecureCall Access'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Icon(Icons.fingerprint, size: 70),
            const Text(
              'Administración de empleados',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: nombreController,
              decoration: const InputDecoration(
                labelText: 'Nombre del empleado',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: areaController,
              decoration: const InputDecoration(
                labelText: 'Área',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: agregarEmpleado,
              icon: const Icon(Icons.add),
              label: const Text('Agregar empleado'),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: empleados.snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Text('Error al cargar los datos');
                  }

                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const CircularProgressIndicator();
                  }

                  final datos = snapshot.data!.docs;

                  return ListView.builder(
                    itemCount: datos.length,
                    itemBuilder: (context, index) {
                      final empleado = datos[index];
                      final data = empleado.data() as Map<String, dynamic>;

                      return Card(
                        child: ListTile(
                          title: Text(data['nombre'] ?? 'Sin nombre'),
                          subtitle: Text(
                            'Área: ${data['area'] ?? 'Sin área'}\n'
                            'Estado: ${data['estadoAcceso'] ?? 'Sin estado'}\n'
                            'Dispositivo: ${data['dispositivo'] ?? 'Sin dispositivo'}\n'
                            'VPN activa: ${data['vpnActiva']}',
                          ),
                          isThreeLine: true,
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'Validar acceso',
                                icon: const Icon(Icons.check_circle),
                                onPressed: () => actualizarEmpleado(empleado.id),
                              ),
                              IconButton(
                                tooltip: 'Eliminar empleado',
                                icon: const Icon(Icons.delete),
                                onPressed: () => eliminarEmpleado(empleado.id),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}