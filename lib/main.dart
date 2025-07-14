import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Verificador de Peso',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const WeightCheckerScreen(),
    );
  }
}

class WeightCheckerScreen extends StatefulWidget {
  const WeightCheckerScreen({super.key});

  @override
  State<WeightCheckerScreen> createState() => _WeightCheckerScreenState();
}

class _WeightCheckerScreenState extends State<WeightCheckerScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _weightController = TextEditingController();
  String? _imagePath;
  bool _showImage = false;
  final AudioPlayer _audioPlayer = AudioPlayer();
  late AnimationController _rotationController;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    );
    _audioPlayer.setReleaseMode(ReleaseMode.loop);
  }

  @override
  void dispose() {
    _weightController.dispose();
    _audioPlayer.dispose();
    _rotationController.dispose();
    super.dispose();
  }

  void _verifyWeight() async {
    final weight = double.tryParse(_weightController.text) ?? 0;
    final isGolda = weight >= 90;
    final isSospecha = weight > 60 && weight < 90;

    setState(() {
      _showImage = true;

      if (weight <= 60) {
        _imagePath = 'assets/images/like.webp';
      } else if (isSospecha) {
        _imagePath = 'assets/images/sospecha.jpg';
      } else {
        _imagePath = 'assets/images/golda.png';
      }

      // Controlar animación solo para golda
      if (isGolda) {
        _rotationController.repeat();
      } else {
        _rotationController.stop();
      }
    });

    // Controlar audio
    if (isGolda) {
      await _audioPlayer.play(AssetSource('audios/oye_gelda.mp3'));
    } else {
      await _audioPlayer.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Verificador de Peso')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _weightController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Ingresa tu peso en kg',
                border: OutlineInputBorder(),
                hintText: 'Ejemplo: 60',
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _verifyWeight,
              child: const Text('Verificar'),
            ),
            const SizedBox(height: 30),
            if (_showImage && _imagePath != null)
              _imagePath == 'assets/images/golda.png'
                  ? AnimatedBuilder(
                      animation: _rotationController,
                      builder: (context, child) {
                        return Transform.rotate(
                          angle: _rotationController.value * 2 * 3.1416,
                          child: Image.asset(
                            _imagePath!,
                            width: 200,
                            height: 200,
                            fit: BoxFit.contain,
                          ),
                        );
                      },
                    )
                  : Image.asset(
                      _imagePath!,
                      width: 200,
                      height: 200,
                      fit: BoxFit.contain,
                    ),
          ],
        ),
      ),
    );
  }
}
