import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'dart:convert';
import 'dart:ui_web' as ui_web;
import 'package:universal_html/html.dart' as html;
import 'package:webview_flutter/webview_flutter.dart';
import 'package:audioplayers/audioplayers.dart';

class CharacterInfoPage extends StatefulWidget {
  final String characterName;
  final String modelPath;
  final String description;
  final String game;

  const CharacterInfoPage({
    super.key,
    required this.characterName,
    required this.modelPath,
    required this.description,
    required this.game,
  });

  @override
  State<CharacterInfoPage> createState() => _CharacterInfoPageState();
}

class _CharacterInfoPageState extends State<CharacterInfoPage> {
  late WebViewController _webViewController;
  late String _iframeElementId;
  String? _htmlContent;
  late AudioPlayer _audioPlayer;

  // Map character names to their theme songs
  String _getThemeSongPath(String characterName) {
    const Map<String, String> characterThemeSongs = {
      'Mario': 'assets/audio/Super Mario Bros. Theme Song.mp3',
      'Luigi': 'assets/audio/Luigi\'s Mansion theme song.mp3',
      'Pikachu': 'assets/audio/Pokemon RubySapphireEmerald- Littleroot Town.mp3',
      'Link': 'assets/audio/Zelda Original Soundtrack - Saria\'s Song (The Lost Woods).mp3',
      'Zelda': 'assets/audio/Zelda\'s Lullaby - The Legend of Zelda_ Skyward Sword.mp3',
    };
    
    final path = characterThemeSongs[characterName] ?? '';
    debugPrint('Character: $characterName -> Audio path: $path');
    return path;
  }

  Future<void> _playThemeSong() async {
    try {
      String audioPath = _getThemeSongPath(widget.characterName);
      debugPrint('=== Audio Playback Debug ===');
      debugPrint('Character Name: ${widget.characterName}');
      debugPrint('Audio Path: $audioPath');
      
      if (audioPath.isEmpty) {
        debugPrint('ERROR: No audio path found for character ${widget.characterName}');
        return;
      }

      debugPrint('Playing audio: $audioPath');
      
      // Use platform-specific audio source
      if (kIsWeb) {
        // On web, use UrlSource with the correct path
        await _audioPlayer.play(UrlSource(audioPath));
      } else {
        // On mobile, use AssetSource
        await _audioPlayer.play(AssetSource(audioPath));
      }
      debugPrint('Playback started successfully');
    } catch (e) {
      debugPrint('ERROR playing audio: $e');
      debugPrintStack(label: 'Audio Error Stack Trace');
    }
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    // Create a unique ID for each character to avoid factory conflicts
    _iframeElementId = 'model-viewer-${widget.characterName.toLowerCase()}';
    
    // Initialize audio player
    _audioPlayer = AudioPlayer();
    
    // Play theme song after a short delay to ensure widget is ready
    Future.delayed(const Duration(milliseconds: 300), () {
      _playThemeSong();
    });
    
    if (!kIsWeb) {
      _initializeWebView();
    } else {
      _initializeWebContent();
    }
  }

  void _initializeWebView() async {
    _webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            debugPrint('Page started loading');
          },
          onPageFinished: (String url) {
            debugPrint('Page finished loading');
          },
          onWebResourceError: (WebResourceError error) {
            debugPrint('Web resource error: ${error.description}');
          },
        ),
      );

    try {
      // Remove 'assets/' prefix for web loading
      String modelPathForWeb = widget.modelPath;
      if (modelPathForWeb.startsWith('assets/')) {
        modelPathForWeb = modelPathForWeb.substring(7);
      }
      
      // Load the GLB file and convert to base64
      final ByteData glbData = await rootBundle.load(modelPathForWeb);
      final String base64Glb = base64Encode(glbData.buffer.asUint8List());
      
      // Create data URL for the model
      final String modelDataUrl = 'data:model/gltf-binary;base64,$base64Glb';
      
      // Load HTML from assets
      String htmlFile = await rootBundle.loadString('model_viewer.html');
      
      // Replace placeholder with actual model URL
      htmlFile = htmlFile.replaceAll('./mario_obj.glb', modelDataUrl);
      
      _webViewController.loadHtmlString(htmlFile);
    } catch (e) {
      debugPrint('Error initializing web view: $e');
    }
  }

  void _initializeWebContent() async {
    try {
      // Remove 'assets/' prefix for web loading
      String modelPathForWeb = widget.modelPath;
      if (modelPathForWeb.startsWith('assets/')) {
        modelPathForWeb = modelPathForWeb.substring(7);
      }
      
      // Load the GLB file and convert to base64
      final ByteData glbData = await rootBundle.load(modelPathForWeb);
      final String base64Glb = base64Encode(glbData.buffer.asUint8List());
      
      // Create data URL for the model
      final String modelDataUrl = 'data:model/gltf-binary;base64,$base64Glb';
      
      // Load base HTML template
      String htmlTemplate = await rootBundle.loadString('model_viewer.html');
      
      // Replace the model path with the base64 data URL
      _htmlContent = htmlTemplate.replaceAll('./mario_obj.glb', modelDataUrl);
      
      // Register the view factory with unique ID per character
      try {
        ui_web.platformViewRegistry.registerViewFactory(
          _iframeElementId,
          (viewId) {
            final iframe = html.IFrameElement()
              ..srcdoc = _htmlContent
              ..style.border = 'none'
              ..style.width = '100%'
              ..style.height = '100%';
            return iframe;
          },
        );
      } catch (e) {
        // Factory already registered, continue
        debugPrint('View factory already registered: $e');
      }
      
      setState(() {});
    } catch (e) {
      debugPrint('Error initializing web content: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.characterName),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 3D Model Viewer Section
            Container(
              height: 400,
              color: Colors.grey[100],
              child: kIsWeb
                  ? (_htmlContent != null
                      ? HtmlElementView(viewType: _iframeElementId)
                      : const Center(child: CircularProgressIndicator()))
                  : WebViewWidget(controller: _webViewController),
            ),
            // Character Info Section
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Character Name
                  Text(
                    widget.characterName,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  
                  // Game/Series Info
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.red.shade100,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      widget.game,
                      style: TextStyle(
                        color: Colors.red.shade700,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Description
                  Text(
                    'About',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.description,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                  
                  // Audio Controls
                  StreamBuilder<PlayerState>(
                    stream: _audioPlayer.onPlayerStateChanged,
                    builder: (context, snapshot) {
                      final playerState = snapshot.data ?? PlayerState.stopped;
                      final isPlaying = playerState == PlayerState.playing;
                      
                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.purple.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.purple.shade200),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '🎵 Theme Song',
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.purple.shade700,
                                  ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                ElevatedButton.icon(
                                  icon: Icon(isPlaying ? Icons.pause : Icons.play_arrow),
                                  label: Text(isPlaying ? 'Pause' : 'Play'),
                                  onPressed: () async {
                                    if (isPlaying) {
                                      await _audioPlayer.pause();
                                    } else {
                                      await _playThemeSong();
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.purple,
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                ElevatedButton.icon(
                                  icon: const Icon(Icons.stop),
                                  label: const Text('Stop'),
                                  onPressed: () async {
                                    await _audioPlayer.stop();
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red.shade600,
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  
                  // Controls Info
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.blue.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '3D Model Controls',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.blue.shade700,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '• Drag to rotate\n• Pinch to zoom\n• Auto-rotates continuously',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.blue.shade600,
                          ),
                        ),
                      ],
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
