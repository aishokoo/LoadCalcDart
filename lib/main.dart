import 'package:flutter/material.dart';
import 'load_calculator.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Калькулятор навантажень',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        useMaterial3: true,
      ),
      home: const LoadCalculatorScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class LoadCalculatorScreen extends StatefulWidget {
  const LoadCalculatorScreen({super.key});

  @override
  State<LoadCalculatorScreen> createState() => _LoadCalculatorScreenState();
}

class _LoadCalculatorScreenState extends State<LoadCalculatorScreen> {
  // Створюємо контролери для 10 ЕП по 7 параметрів кожен
  late List<List<TextEditingController>> controllers;

  String _results = '';

  @override
  void initState() {
    super.initState();
    // Ініціалізуємо контролери: 10 ЕП, кожен з 7 параметрами
    controllers = List.generate(10, (_) => List.generate(7, (_) => TextEditingController()));
  }

  void calculateAndDisplay() {
    // Збираємо дані з контролерів
    List<EPData> epDataList = [];

    for (int i = 0; i < 10; i++) {
      epDataList.add(EPData(
        efficiency: double.tryParse(controllers[i][0].text) ?? 0,
        cosPhi: double.tryParse(controllers[i][1].text) ?? 0,
        voltage: double.tryParse(controllers[i][2].text) ?? 0,
        quantity: double.tryParse(controllers[i][3].text) ?? 0,
        power: double.tryParse(controllers[i][4].text) ?? 0,
        utilizationFactor: double.tryParse(controllers[i][5].text) ?? 0,
        tgPhi: double.tryParse(controllers[i][6].text) ?? 0,
      ));
    }

    LoadResults results = LoadCalculator.calculate(epDataList);

    setState(() {
      _results = '''
Розрахункові струми на І рівні електропостачання:

Шліфувальний верстат: ${results.ip1} A
Свердлильний верстат: ${results.ip2} A
Фигувальний верстат: ${results.ip3} A
Циркулярна пила: ${results.ip4} A
Прес: ${results.ip5} A
Полірувальний верстат: ${results.ip6} A
Фрезерний верстат: ${results.ip7} A
Вентилятор: ${results.ip8} A
Зварювальний трансформатор: ${results.ip9} A
Сушильна шафа: ${results.ip10} A

Всього ШР1 (аналогічно ШР2 та ШР3)

Груповий коефіцієнт використання (ШР1): ${results.kv}
Ефективна кількість ЕП (ШР1): ${results.ne}
Розрахункове активне навантаження (ШР1): ${results.pp}
Розрахункове реактивне навантаження (ШР1): ${results.qp}
Повна потужність (ШР1): ${results.sp}
Розрахунковий груповий струм (ШР1): ${results.ipShr}

Крупні ЕП, що живляться від ТП (трансформаторної підстанції)

Груповий коефіцієнт використання: ${results.kv2}
Ефективна кількість ЕП: ${results.ne2}
Розрахункове активне навантаження: ${results.pp2}
Розрахункове реактивне навантаження: ${results.qp2}
Повна потужність: ${results.sp2}
Розрахунковий груповий струм: ${results.ipShr2}

Всього, навантаження цеху

Груповий коефіцієнт використання: ${results.kvAll}
Ефективна кількість ЕП: ${results.neAll}
Розрахункове активне навантаження: ${results.ppAll}
Розрахункове реактивне навантаження: ${results.qpAll}
Повна потужність: ${results.spAll}
Розрахунковий груповий струм: ${results.ipShrAll}
''';
    });
  }

  void clearAllFields() {
    setState(() {
      for (var epControllers in controllers) {
        for (var controller in epControllers) {
          controller.clear();
        }
      }
      _results = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Калькулятор електричних навантажень',
          style: TextStyle(fontSize: 16),
        ),
        backgroundColor: Colors.indigo.shade700,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.indigo.shade50, Colors.white],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Введіть дані для 10 електроприймачів:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),

              // Список ЕП
              _buildEPCard(0, 'Шліфувальний верстат'),
              _buildEPCard(1, 'Свердлильний верстат'),
              _buildEPCard(2, 'Фигувальний верстат'),
              _buildEPCard(3, 'Циркулярна пила'),
              _buildEPCard(4, 'Прес'),
              _buildEPCard(5, 'Полірувальний верстат'),
              _buildEPCard(6, 'Фрезерний верстат'),
              _buildEPCard(7, 'Вентилятор'),
              _buildEPCard(8, 'Зварювальний трансформатор'),
              _buildEPCard(9, 'Сушильна шафа'),

              const SizedBox(height: 20),

              // Кнопки
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    onPressed: calculateAndDisplay,
                    icon: const Icon(Icons.calculate),
                    label: const Text('Розрахувати'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.indigo.shade700,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: clearAllFields,
                    icon: const Icon(Icons.clear_all),
                    label: const Text('Очистити все'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Результати
              if (_results.isNotEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: Colors.indigo.shade300, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.3),
                        spreadRadius: 2,
                        blurRadius: 5,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Text(
                    _results,
                    style: const TextStyle(fontSize: 14, height: 1.6),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEPCard(int index, String title) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            _buildSmallInputField('ηн', controllers[index][0]),
            _buildSmallInputField('cos φ', controllers[index][1]),
            _buildSmallInputField('Uн (кВ)', controllers[index][2]),
            _buildSmallInputField('n (шт)', controllers[index][3]),
            _buildSmallInputField('Рн (кВт)', controllers[index][4]),
            _buildSmallInputField('Кв', controllers[index][5]),
            _buildSmallInputField('tgφ', controllers[index][6]),
          ],
        ),
      ),
    );
  }

  Widget _buildSmallInputField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(
            width: 60,
            child: Text(label, style: const TextStyle(fontSize: 12)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                isDense: true,
              ),
              style: const TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    for (var epControllers in controllers) {
      for (var controller in epControllers) {
        controller.dispose();
      }
    }
    super.dispose();
  }
}