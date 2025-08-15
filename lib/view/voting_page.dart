import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:google_ml_kit/google_ml_kit.dart';
import 'package:go_router/go_router.dart';
import 'dart:io';

class VotingPage extends StatefulWidget {
  const VotingPage({super.key});

  static String routeName = 'VotingPage';
  static String routePath = '/votingPage';

  @override
  State<VotingPage> createState() => _VotingPageState();
}

class _VotingPageState extends State<VotingPage> {
  CameraController? _cameraController;
  List<CameraDescription>? _cameras;
  bool _isInitialized = false;
  bool _isTakingPhoto = false;
  
  // Состояние фотографий
  List<File> _photos = [];
  List<String> _recognizedWords = [];
  bool _isProcessing = false;
  bool _showResults = false;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  Future<void> _initializeCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras != null && _cameras!.isNotEmpty) {
        _cameraController = CameraController(
          _cameras![0],
          ResolutionPreset.high,
          enableAudio: false,
        );
        
        await _cameraController!.initialize();
        setState(() {
          _isInitialized = true;
        });
      }
    } catch (e) {
      print('Ошибка инициализации камеры: $e');
    }
  }

  Future<void> _takePhoto() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }

    setState(() {
      _isTakingPhoto = true;
    });

    try {
      final XFile photo = await _cameraController!.takePicture();
      setState(() {
        _photos.add(File(photo.path));
        _isTakingPhoto = false;
      });

      // Если сделали две фотографии, начинаем обработку
      if (_photos.length == 2) {
        _processPhotos();
      }
    } catch (e) {
      setState(() {
        _isTakingPhoto = false;
      });
      print('Ошибка при съемке: $e');
    }
  }

  Future<void> _processPhotos() async {
    setState(() {
      _isProcessing = true;
    });

    final textRecognizer = GoogleMlKit.vision.textRecognizer();
    List<String> allWords = [];

    try {
      for (final photo in _photos) {
        final inputImage = InputImage.fromFile(photo);
        final recognizedText = await textRecognizer.processImage(inputImage);
        
        for (final block in recognizedText.blocks) {
          for (final line in block.lines) {
            for (final element in line.elements) {
              allWords.add(element.text);
            }
          }
        }
      }
    } catch (e) {
      print('Ошибка распознавания текста: $e');
    } finally {
      await textRecognizer.close();
    }

    setState(() {
      _recognizedWords = allWords;
      _isProcessing = false;
      _showResults = true;
    });
  }

  void _resetVoting() {
    setState(() {
      _photos.clear();
      _recognizedWords.clear();
      _showResults = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Голосование'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            context.pushNamed('DashboardPage');
          },
        ),
      ),
      body: _showResults ? _buildResultsView() : _buildCameraView(),
    );
  }

  Widget _buildCameraView() {
    if (!_isInitialized) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Инициализация камеры...'),
          ],
        ),
      );
    }

    return Column(
      children: [
        // Камера
        Expanded(
          flex: 3,
          child: Container(
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CameraPreview(_cameraController!),
            ),
          ),
        ),
        
        // Инструкции
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(
                'Сделайте ${_photos.length}/2 фотографий',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Сфотографируйте карты для голосования',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
        
        // Кнопка съемки
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Показать сделанные фотографии
              if (_photos.isNotEmpty)
                Expanded(
                  child: Container(
                    height: 80,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        _photos[0],
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              
              // Кнопка съемки
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _photos.length < 2 ? Colors.orange : Colors.grey,
                ),
                child: IconButton(
                  onPressed: _photos.length < 2 ? _takePhoto : null,
                  icon: _isTakingPhoto
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Icon(
                          Icons.camera_alt,
                          color: Colors.white,
                          size: 32,
                        ),
                ),
              ),
              
              // Показать вторую фотографию
              if (_photos.length > 1)
                Expanded(
                  child: Container(
                    height: 80,
                    margin: const EdgeInsets.only(left: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        _photos[1],
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        
        // Кнопка обработки
        if (_photos.length == 2)
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isProcessing ? null : _processPhotos,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isProcessing
                    ? const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(width: 8),
                          Text('Обработка...'),
                        ],
                      )
                    : const Text(
                        'Распознать текст',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildResultsView() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Заголовок
          Row(
            children: [
              const Icon(Icons.text_fields, color: Colors.orange),
              const SizedBox(width: 8),
              const Text(
                'Распознанные слова',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: _resetVoting,
                icon: const Icon(Icons.refresh),
                tooltip: 'Начать заново',
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Список слов
          Expanded(
            child: _recognizedWords.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.text_fields,
                          size: 64,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Текст не найден',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: _recognizedWords.length,
                    itemBuilder: (context, index) {
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.orange.shade100,
                            child: Text(
                              '${index + 1}',
                              style: TextStyle(
                                color: Colors.orange.shade800,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          title: Text(
                            _recognizedWords[index],
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          trailing: IconButton(
                            onPressed: () {
                              // Здесь можно добавить логику для голосования
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Проголосовано за: ${_recognizedWords[index]}'),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            },
                            icon: const Icon(Icons.how_to_vote, color: Colors.orange),
                            tooltip: 'Проголосовать',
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
