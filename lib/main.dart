import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

// ============================================================================
// CONFIGURACIÓN INICIAL
// ============================================================================
// IMPORTANTE: Reemplaza con tus credenciales de Supabase
const supabaseUrl = 'https://umqeaxsnlmitmyapobxd.supabase.co';
const supabaseAnonKey =
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVtcWVheHNubG1pdG15YXBvYnhkIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjA3MjY4MDUsImV4cCI6MjA3NjMwMjgwNX0.kaladTypZbMkFN5Llu8pYCgmmuk7gJ1Ac10hfr7uhxw';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);

  runApp(const MamaMechiApp());
}

final supabase = Supabase.instance.client;

// ============================================================================
// MODELOS
// ============================================================================
class Mesa {
  final int id;
  final int numero;
  final int capacidad;
  final String estado;

  Mesa({
    required this.id,
    required this.numero,
    required this.capacidad,
    required this.estado,
  });

  factory Mesa.fromJson(Map<String, dynamic> json) {
    return Mesa(
      id: json['id'],
      numero: json['numero'],
      capacidad: json['capacidad'],
      estado: json['estado'],
    );
  }
}

class Pedido {
  final int id;
  final int mesaId;
  final String estado;
  final double total;
  final DateTime createdAt;

  Pedido({
    required this.id,
    required this.mesaId,
    required this.estado,
    required this.total,
    required this.createdAt,
  });

  factory Pedido.fromJson(Map<String, dynamic> json) {
    return Pedido(
      id: json['id'],
      mesaId: json['mesa_id'],
      estado: json['estado'],
      total: double.parse(json['total'].toString()),
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}

class ItemPedido {
  final int? id;
  final int? pedidoId;
  final String nombre;
  final int cantidad;
  final double precio;

  ItemPedido({
    this.id,
    this.pedidoId,
    required this.nombre,
    required this.cantidad,
    required this.precio,
  });

  factory ItemPedido.fromJson(Map<String, dynamic> json) {
    return ItemPedido(
      id: json['id'],
      pedidoId: json['pedido_id'],
      nombre: json['nombre'],
      cantidad: json['cantidad'],
      precio: double.parse(json['precio'].toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'pedido_id': pedidoId,
      'nombre': nombre,
      'cantidad': cantidad,
      'precio': precio,
    };
  }
}

// ============================================================================
// APP PRINCIPAL
// ============================================================================
class MamaMechiApp extends StatelessWidget {
  const MamaMechiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mamá Mechi',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFFE8732B),
        scaffoldBackgroundColor: const Color(0xFF1A1A1A),
        textTheme: GoogleFonts.poppinsTextTheme(
          Theme.of(context).textTheme.apply(
            bodyColor: Colors.white,
            displayColor: Colors.white,
          ),
        ),
        colorScheme: ColorScheme.dark(
          primary: const Color(0xFFE8732B),
          secondary: const Color(0xFF4CAF50),
          surface: const Color(0xFF2A2A2A),
        ),
      ),
      home: const LoginScreen(),
    );
  }
}

// ============================================================================
// PANTALLA DE LOGIN
// ============================================================================
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  Future<void> _login() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      _showError('Por favor completa todos los campos');
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Buscar usuario en la base de datos
      final response = await supabase
          .from('usuarios')
          .select()
          .eq('email', _emailController.text)
          .single();

      // En producción, aquí validarías el password_hash con bcrypt
      // Por ahora, simulamos login exitoso
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      }
    } catch (e) {
      _showError('Credenciales incorrectas');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: const NetworkImage(
              'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=800',
            ),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(0.6),
              BlendMode.darken,
            ),
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFFE8732B),
                        width: 4,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        'MM',
                        style: TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFFE8732B),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Título
                  Text(
                    'MAMA-MECHI',
                    style: GoogleFonts.poppins(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'PIZZERIA ESTILO NAPOLITANO CON\nUN TOQUE CRIOLLO COCHABAMBINO',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ),
                  const SizedBox(height: 48),

                  // Formulario
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Bienvenido de vuelta! Por favor Inicie Sesión',
                          style: TextStyle(
                            color: Colors.black87,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Campo Email
                        TextField(
                          controller: _emailController,
                          decoration: InputDecoration(
                            labelText: 'ID Usuario',
                            filled: true,
                            fillColor: Colors.grey[200],
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          style: const TextStyle(color: Colors.black),
                        ),
                        const SizedBox(height: 16),

                        // Campo Password
                        TextField(
                          controller: _passwordController,
                          obscureText: true,
                          decoration: InputDecoration(
                            labelText: 'Contraseña',
                            filled: true,
                            fillColor: Colors.grey[200],
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          style: const TextStyle(color: Colors.black),
                        ),
                        const SizedBox(height: 8),

                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () {},
                            child: const Text(
                              'Olvidó su contraseña?',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Botón Login
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _login,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFE8732B),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: _isLoading
                                ? const CircularProgressIndicator(
                                    color: Colors.white,
                                  )
                                : const Text(
                                    'Ingresar',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// PANTALLA PRINCIPAL (HOME)
// ============================================================================
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const MesasScreen(),
    const MenuScreen(),
    const PedidosScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        backgroundColor: const Color(0xFF2A2A2A),
        selectedItemColor: const Color(0xFFE8732B),
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.table_restaurant),
            label: 'Mesas',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.restaurant_menu),
            label: 'Menú',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long),
            label: 'Pedidos',
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// PANTALLA DE MESAS
// ============================================================================
class MesasScreen extends StatefulWidget {
  const MesasScreen({super.key});

  @override
  State<MesasScreen> createState() => _MesasScreenState();
}

class _MesasScreenState extends State<MesasScreen> {
  List<Mesa> _mesas = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMesas();
  }

  Future<void> _loadMesas() async {
    try {
      final response = await supabase.from('mesas').select().order('numero');

      setState(() {
        _mesas = (response as List).map((e) => Mesa.fromJson(e)).toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      _showError('Error al cargar mesas');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mesas'),
        backgroundColor: const Color(0xFF2A2A2A),
        actions: [
          IconButton(icon: const Icon(Icons.settings), onPressed: () {}),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _mesas.length,
              itemBuilder: (context, index) {
                final mesa = _mesas[index];
                final isOcupado = mesa.estado == 'ocupado';

                return Card(
                  color: const Color(0xFF2A2A2A),
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.grey[800],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.table_restaurant,
                        color: Colors.white,
                      ),
                    ),
                    title: Text(
                      'Mesa ${mesa.numero}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text('${mesa.capacidad} Asistentes'),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: isOcupado ? Colors.red : Colors.green,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        isOcupado ? 'Ocupado' : 'Libre',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    onTap: () {
                      if (isOcupado) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PedidoMesaScreen(mesa: mesa),
                          ),
                        );
                      }
                    },
                  ),
                );
              },
            ),
    );
  }
}

// ============================================================================
// PANTALLA DE MENÚ
// ============================================================================
class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  String _categoria = 'Pizzas';

  final Map<String, List<Map<String, dynamic>>> _menu = {
    'Pizzas': [
      {'nombre': 'Margherita', 'precio': 65.0, 'personas': 8},
      {'nombre': 'Prosciutto', 'precio': 40.0, 'personas': 4},
      {'nombre': 'Hawaiana', 'precio': 65.0, 'personas': 6},
      {'nombre': 'Siciliana', 'precio': 80.0, 'personas': 8},
    ],
    'Bebidas': [
      {'nombre': 'Coca Cola', 'precio': 10.0, 'personas': 1},
      {'nombre': 'Fanta', 'precio': 10.0, 'personas': 1},
    ],
  };

  @override
  Widget build(BuildContext context) {
    final items = _menu[_categoria] ?? [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mesa 2'),
        backgroundColor: const Color(0xFF2A2A2A),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {},
        ),
        actions: [
          IconButton(icon: const Icon(Icons.settings), onPressed: () {}),
        ],
      ),
      body: Column(
        children: [
          // Categorías
          Container(
            height: 50,
            color: const Color(0xFF2A2A2A),
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: ['Bebidas', 'Café', 'Pizzas', 'Postres', 'Saladas']
                  .map(
                    (cat) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: ChoiceChip(
                        label: Text(cat),
                        selected: _categoria == cat,
                        onSelected: (selected) {
                          if (selected) {
                            setState(() => _categoria = cat);
                          }
                        },
                        selectedColor: const Color(0xFFE8732B),
                        backgroundColor: Colors.grey[800],
                        labelStyle: TextStyle(
                          color: _categoria == cat ? Colors.white : Colors.grey,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),

          // Lista de productos
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return Card(
                  color: const Color(0xFF2A2A2A),
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: Colors.grey[800],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.local_pizza, size: 40),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item['nombre'],
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '${item['precio']} Bs.',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: const Color(0xFFE8732B),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8732B),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${item['personas']}P',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(Icons.add_circle),
                          color: const Color(0xFFE8732B),
                          iconSize: 32,
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// PANTALLA DE PEDIDO DE MESA
// ============================================================================
class PedidoMesaScreen extends StatefulWidget {
  final Mesa mesa;

  const PedidoMesaScreen({super.key, required this.mesa});

  @override
  State<PedidoMesaScreen> createState() => _PedidoMesaScreenState();
}

class _PedidoMesaScreenState extends State<PedidoMesaScreen> {
  List<ItemPedido> _items = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPedido();
  }

  Future<void> _loadPedido() async {
    try {
      // Buscar pedido activo de la mesa
      final pedidoResponse = await supabase
          .from('pedidos')
          .select()
          .eq('mesa_id', widget.mesa.id)
          .eq('estado', 'pendiente')
          .maybeSingle();

      if (pedidoResponse != null) {
        final pedidoId = pedidoResponse['id'];

        // Cargar items del pedido
        final itemsResponse = await supabase
            .from('items_pedido')
            .select()
            .eq('pedido_id', pedidoId);

        setState(() {
          _items = (itemsResponse as List)
              .map((e) => ItemPedido.fromJson(e))
              .toList();
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  double get _total {
    return _items.fold(0, (sum, item) => sum + (item.precio * item.cantidad));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Pedido Mesa ${widget.mesa.numero}'),
        backgroundColor: const Color(0xFF2A2A2A),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: _items.isEmpty
                      ? const Center(child: Text('No hay items en este pedido'))
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _items.length,
                          itemBuilder: (context, index) {
                            final item = _items[index];
                            return Card(
                              color: const Color(0xFF2A2A2A),
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                title: Text(item.nombre),
                                subtitle: Text('${item.precio} Bs.'),
                                trailing: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE8732B),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    '${item.cantidad}x',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
                Container(
                  padding: const EdgeInsets.all(24),
                  color: const Color(0xFF2A2A2A),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total:',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '${_total.toStringAsFixed(2)} Bs.',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFE8732B),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFE8732B),
                          ),
                          child: const Text(
                            'Enviar',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

// ============================================================================
// PANTALLA DE PEDIDOS (ADMIN)
// ============================================================================
class PedidosScreen extends StatefulWidget {
  const PedidosScreen({super.key});

  @override
  State<PedidosScreen> createState() => _PedidosScreenState();
}

class _PedidosScreenState extends State<PedidosScreen> {
  List<Pedido> _pedidos = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPedidos();
  }

  Future<void> _loadPedidos() async {
    try {
      final response = await supabase
          .from('pedidos')
          .select()
          .order('created_at', ascending: false);

      setState(() {
        _pedidos = (response as List).map((e) => Pedido.fromJson(e)).toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _updateEstado(Pedido pedido, String nuevoEstado) async {
    try {
      await supabase
          .from('pedidos')
          .update({'estado': nuevoEstado})
          .eq('id', pedido.id);

      _loadPedidos();

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Estado actualizado')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error al actualizar'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _deletePedido(int pedidoId) async {
    try {
      await supabase.from('pedidos').delete().eq('id', pedidoId);
      _loadPedidos();

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Pedido eliminado')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error al eliminar'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showPedidoDetails(Pedido pedido) async {
    // Cargar items del pedido
    final itemsResponse = await supabase
        .from('items_pedido')
        .select()
        .eq('pedido_id', pedido.id);

    final items = (itemsResponse as List)
        .map((e) => ItemPedido.fromJson(e))
        .toList();

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2A2A2A),
        title: Text('Pedido #${pedido.id}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Mesa: ${pedido.mesaId}'),
            Text('Estado: ${pedido.estado}'),
            Text('Total: ${pedido.total} Bs.'),
            const SizedBox(height: 16),
            const Text('Items:', style: TextStyle(fontWeight: FontWeight.bold)),
            ...items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('${item.cantidad}x ${item.nombre}'),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
          if (pedido.estado == 'pendiente')
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _updateEstado(pedido, 'completado');
              },
              child: const Text('Completar'),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lista de Pedidos'),
        backgroundColor: const Color(0xFF2A2A2A),
        actions: [
          IconButton(icon: const Icon(Icons.settings), onPressed: () {}),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Botón Nuevo Pedido
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CrearPedidoScreen(),
                        ),
                      ).then((_) => _loadPedidos());
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE8732B),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text(
                      'Nuevo Pedido',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),

                // Lista de Pedidos
                if (_pedidos.isEmpty)
                  const Expanded(child: Center(child: Text('No hay pedidos')))
                else
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _pedidos.length,
                      itemBuilder: (context, index) {
                        final pedido = _pedidos[index];
                        final isPendiente = pedido.estado == 'pendiente';

                        return Card(
                          color: const Color(0xFF2A2A2A),
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            title: Text('Pedido #${pedido.id}'),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Mesa ${pedido.mesaId}'),
                                Text(
                                  DateFormat(
                                    'dd/MM/yyyy HH:mm',
                                  ).format(pedido.createdAt),
                                  style: const TextStyle(fontSize: 12),
                                ),
                                Text(
                                  '${pedido.total.toStringAsFixed(2)} Bs.',
                                  style: const TextStyle(
                                    color: Color(0xFFE8732B),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                TextButton(
                                  onPressed: () => _showPedidoDetails(pedido),
                                  child: const Text('Editar'),
                                ),
                                TextButton(
                                  onPressed: () {
                                    if (isPendiente) {
                                      _updateEstado(pedido, 'completado');
                                    }
                                  },
                                  child: Text(
                                    isPendiente ? 'Cobrar' : 'Completado',
                                    style: TextStyle(
                                      color: isPendiente
                                          ? const Color(0xFFE8732B)
                                          : Colors.grey,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            onTap: () => _showPedidoDetails(pedido),
                          ),
                        );
                      },
                    ),
                  ),

                // Sección Pedidos Completados
                Container(
                  padding: const EdgeInsets.all(16),
                  color: const Color(0xFF2A2A2A),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Pedidos Completados',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${_pedidos.where((p) => p.estado == 'completado').length} pedidos completados hoy',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

// ============================================================================
// PANTALLA CREAR PEDIDO
// ============================================================================
class CrearPedidoScreen extends StatefulWidget {
  const CrearPedidoScreen({super.key});

  @override
  State<CrearPedidoScreen> createState() => _CrearPedidoScreenState();
}

class _CrearPedidoScreenState extends State<CrearPedidoScreen> {
  List<Mesa> _mesas = [];
  Mesa? _mesaSeleccionada;
  final List<ItemPedido> _items = [];
  bool _isLoading = true;

  final Map<String, double> _productos = {
    'Margherita': 65.0,
    'Prosciutto': 40.0,
    'Hawaiana': 65.0,
    'Siciliana': 80.0,
    'Coca Cola': 10.0,
    'Fanta': 10.0,
  };

  @override
  void initState() {
    super.initState();
    _loadMesas();
  }

  Future<void> _loadMesas() async {
    try {
      final response = await supabase
          .from('mesas')
          .select()
          .eq('estado', 'libre')
          .order('numero');

      setState(() {
        _mesas = (response as List).map((e) => Mesa.fromJson(e)).toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _agregarItem(String nombre, double precio) {
    setState(() {
      final index = _items.indexWhere((i) => i.nombre == nombre);
      if (index >= 0) {
        _items[index] = ItemPedido(
          nombre: nombre,
          cantidad: _items[index].cantidad + 1,
          precio: precio,
        );
      } else {
        _items.add(ItemPedido(nombre: nombre, cantidad: 1, precio: precio));
      }
    });
  }

  double get _total {
    return _items.fold(0, (sum, item) => sum + (item.precio * item.cantidad));
  }

  Future<void> _crearPedido() async {
    if (_mesaSeleccionada == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecciona una mesa'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Agrega al menos un item'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      // Crear pedido
      final pedidoResponse = await supabase
          .from('pedidos')
          .insert({
            'mesa_id': _mesaSeleccionada!.id,
            'total': _total,
            'estado': 'pendiente',
          })
          .select()
          .single();

      final pedidoId = pedidoResponse['id'];

      // Insertar items
      for (var item in _items) {
        await supabase.from('items_pedido').insert({
          'pedido_id': pedidoId,
          'nombre': item.nombre,
          'cantidad': item.cantidad,
          'precio': item.precio,
        });
      }

      // Actualizar estado de mesa
      await supabase
          .from('mesas')
          .update({'estado': 'ocupado'})
          .eq('id', _mesaSeleccionada!.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pedido creado exitosamente')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nuevo Pedido'),
        backgroundColor: const Color(0xFF2A2A2A),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Selector de Mesa
                Container(
                  padding: const EdgeInsets.all(16),
                  color: const Color(0xFF2A2A2A),
                  child: DropdownButtonFormField<Mesa>(
                    value: _mesaSeleccionada,
                    decoration: const InputDecoration(
                      labelText: 'Seleccionar Mesa',
                      border: OutlineInputBorder(),
                    ),
                    dropdownColor: const Color(0xFF2A2A2A),
                    items: _mesas.map((mesa) {
                      return DropdownMenuItem(
                        value: mesa,
                        child: Text('Mesa ${mesa.numero}'),
                      );
                    }).toList(),
                    onChanged: (mesa) {
                      setState(() => _mesaSeleccionada = mesa);
                    },
                  ),
                ),

                // Lista de productos
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: _productos.entries.map((entry) {
                      return Card(
                        color: const Color(0xFF2A2A2A),
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          title: Text(entry.key),
                          subtitle: Text('${entry.value} Bs.'),
                          trailing: IconButton(
                            icon: const Icon(Icons.add_circle),
                            color: const Color(0xFFE8732B),
                            onPressed: () =>
                                _agregarItem(entry.key, entry.value),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),

                // Items agregados
                if (_items.isNotEmpty)
                  Container(
                    constraints: const BoxConstraints(maxHeight: 200),
                    color: const Color(0xFF2A2A2A),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.all(16),
                          child: Text(
                            'Items agregados:',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Expanded(
                          child: ListView.builder(
                            itemCount: _items.length,
                            itemBuilder: (context, index) {
                              final item = _items[index];
                              return ListTile(
                                dense: true,
                                title: Text(item.nombre),
                                subtitle: Text(
                                  '${item.precio} Bs. x ${item.cantidad}',
                                ),
                                trailing: IconButton(
                                  icon: const Icon(Icons.remove_circle),
                                  color: Colors.red,
                                  onPressed: () {
                                    setState(() => _items.removeAt(index));
                                  },
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),

                // Total y botón
                Container(
                  padding: const EdgeInsets.all(24),
                  color: const Color(0xFF2A2A2A),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total:',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '${_total.toStringAsFixed(2)} Bs.',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFE8732B),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.pop(context),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                side: const BorderSide(
                                  color: Color(0xFFE8732B),
                                ),
                              ),
                              child: const Text(
                                'Cancelar',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Color(0xFFE8732B),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _crearPedido,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFE8732B),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                              ),
                              child: const Text(
                                'Crear Pedido',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
