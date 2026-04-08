import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:universal_html/html.dart' as html;
import 'package:nintendo/screens/character_info_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nintendo Characters',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.red),
        useMaterial3: true,
      ),
      home: const CharacterSelectionPage(),
    );
  }
}

// Shared audio element reused across taps (web only)
final html.AudioElement _listAudio = html.AudioElement();

/// Plays the appropriate list soundtrack and navigates to the character page.
/// Stops audio when the user comes back.
Future<void> _navigateWithSound(
  BuildContext context, {
  required bool isMario,
  required Widget page,
}) async {
  if (kIsWeb) {
    const marioSfx =
        'assets/soundtrack/Super Mario Bros. - Mushroom Sound Effect.mp3';
    const reSfx =
        'assets/soundtrack/Pokemon (A Button) - Sound Effect (HD) (1).mp3';

    _listAudio.pause();
    _listAudio.src = isMario ? marioSfx : reSfx;
    _listAudio.currentTime = 0;
    _listAudio.play();
  }

  await Navigator.push(
    context,
    MaterialPageRoute(builder: (context) => page),
  );

  // Stop soundtrack once user returns from the info page
  if (kIsWeb) {
    _listAudio.pause();
    _listAudio.currentTime = 0;
  }
}

class CharacterSelectionPage extends StatelessWidget {
  const CharacterSelectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nintendo Characters'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CharacterCard(
            name: 'Mario',
            game: 'Super Mario Series',
            image: '🍄',
            onTap: () => _navigateWithSound(
              context,
              isMario: true,
              page: const CharacterInfoPage(
                characterName: 'Mario',
                modelPath: 'assets/model/mario_obj.glb',
                game: 'Super Mario Series',
                description:
                    'Mario is the main protagonist of the Super Mario franchise. '
                    'He is a plumber with extraordinary jumping ability who battles '
                    'Bowser to rescue Princess Peach. Known for his red cap, red shirt, '
                    'and mustache, Mario has been a gaming icon since 1981.',
              ),
            ),
          ),
          const SizedBox(height: 12),
          CharacterCard(
            name: 'Luigi',
            game: 'Super Mario Series',
            image: '👨',
            onTap: () => _navigateWithSound(
              context,
              isMario: true, // Luigi is Mario-related
              page: const CharacterInfoPage(
                characterName: 'Luigi',
                modelPath: 'assets/model/luigi_trophy.glb',
                game: 'Super Mario Series',
                description:
                    'Luigi is Mario\'s younger twin brother and the secondary protagonist of the Super Mario franchise. '
                    'Wearing his signature green clothing, Luigi is just as heroic as Mario. '
                    'He is known for his high jump and has often been featured as an equal hero in many Mario adventures.',
              ),
            ),
          ),
          const SizedBox(height: 12),
          CharacterCard(
            name: 'Link',
            game: 'The Legend of Zelda',
            image: '⚔️',
            onTap: () => _navigateWithSound(
              context,
              isMario: false,
              page: const CharacterInfoPage(
                characterName: 'Link',
                modelPath: 'assets/model/link.glb',
                game: 'The Legend of Zelda',
                description:
                    'Link is the courageous hero of Hyrule and the protagonist of The Legend of Zelda series. '
                    'With his iconic green tunic and Master Sword, Link embarks on epic quests to save Princess Zelda and the kingdom of Hyrule. '
                    'Though he rarely speaks, his heroic actions speak volumes.',
              ),
            ),
          ),
          const SizedBox(height: 12),
          CharacterCard(
            name: 'Pikachu',
            game: 'Pokémon Series',
            image: '⚡',
            onTap: () => _navigateWithSound(
              context,
              isMario: false,
              page: const CharacterInfoPage(
                characterName: 'Pikachu',
                modelPath: 'assets/model/pikachu.glb',
                game: 'Pokémon Series',
                description:
                    'Pikachu is an iconic Electric-type Pokémon and the face of the Pokémon franchise. '
                    'Known for its cute appearance and signature "Pika Pika" cry, Pikachu has captured the hearts of fans worldwide. '
                    'As the partner Pokémon of Ash Ketchum, Pikachu represents friendship, loyalty, and the adventurous spirit of Pokémon trainers.',
              ),
            ),
          ),
          const SizedBox(height: 12),
          CharacterCard(
            name: 'Zelda',
            game: 'The Legend of Zelda: Ocarina of Time',
            image: '👸',
            onTap: () => _navigateWithSound(
              context,
              isMario: false,
              page: const CharacterInfoPage(
                characterName: 'Zelda',
                modelPath: 'assets/model/ocarina_of_time_zelda.glb',
                game: 'The Legend of Zelda: Ocarina of Time',
                description:
                    'Princess Zelda is the princess of Hyrule and a central figure in The Legend of Zelda series. '
                    'In Ocarina of Time, she is a powerful and intelligent leader who must protect her kingdom from evil forces. '
                    'With her magical abilities and wisdom, Zelda plays a crucial role in the salvation of Hyrule alongside Link.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CharacterCard extends StatelessWidget {
  final String name;
  final String game;
  final String image;
  final VoidCallback onTap;

  const CharacterCard({
    super.key,
    required this.name,
    required this.game,
    required this.image,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: Text(
          image,
          style: const TextStyle(fontSize: 40),
        ),
        title: Text(name),
        subtitle: Text(game),
        trailing: const Icon(Icons.arrow_forward_ios),
      ),
    );
  }
}
