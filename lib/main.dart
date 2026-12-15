import 'package:flutter/material.dart';

void main() => runApp(const SvitokApp());

/// «Свиток» — каркас приложения для создания первого персонажа D&D 5e.
/// Каркас: пошаговый мастер (раса -> класс -> характеристики) и итоговый лист.
/// Автор: Корнеев Д. А.

const appGold = Color(0xFFC9A227);
const appDark = Color(0xFF1C1710);

class SvitokApp extends StatelessWidget {
  const SvitokApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Свиток',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: appDark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: appGold,
          brightness: Brightness.dark,
        ),
      ),
      home: const WelcomeScreen(),
    );
  }
}


class CharacterData {
  String name = '';
  String race = '';
  String klass = '';
  final Map<String, int> abilities = {
    'Сила': 10,
    'Ловкость': 10,
    'Телосложение': 10,
    'Интеллект': 10,
    'Мудрость': 10,
    'Харизма': 10,
  };

 
  int modifier(int value) => (value - 10) ~/ 2;


  int hitPoints() {
    const hitDie = {
      'Воин': 10, 'Плут': 8, 'Волшебник': 6, 'Жрец': 8, 'Следопыт': 10,
    };
    return (hitDie[klass] ?? 8) + modifier(abilities['Телосложение']!);
  }

  int armorClass() => 10 + modifier(abilities['Ловкость']!);
}



const races = {
  'Человек': 'Универсалы: +1 ко всем характеристикам',
  'Дварф': 'Крепкие как скала: +2 к Телосложению',
  'Эльф': 'Быстрые и зоркие: +2 к Ловкости',
  'Халфлинг': 'Маленькие и везучие: +2 к Ловкости',
};

const classes = {
  'Воин': 'Мастер оружия и брони — надёжный выбор для новичка',
  'Плут': 'Хитрость, ловушки и меткие удары',
  'Волшебник': 'Заклинания, но мало хитов — сложнее для старта',
  'Жрец': 'Лечение и поддержка группы',
};



class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Свиток',
                style: TextStyle(fontSize: 40, color: appGold, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                'Создай первого персонажа D&D быстро и без ошибок',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
            ),
            const SizedBox(height: 40),
            FilledButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const WizardScreen()),
              ),
              child: const Text('Создать первого персонажа'),
            ),
          ],
        ),
      ),
    );
  }
}



class WizardScreen extends StatefulWidget {
  const WizardScreen({super.key});

  @override
  State<WizardScreen> createState() => _WizardScreenState();
}

class _WizardScreenState extends State<WizardScreen> {
  final CharacterData character = CharacterData();
  int step = 0; // 0 раса, 1 класс, 2 характеристики, 3 итог

  void next() => setState(() => step = (step + 1).clamp(0, 3));
  void back() => setState(() => step = (step - 1).clamp(0, 3));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Шаг ${step + 1} из 4'),
        backgroundColor: appDark,
        leading: step > 0 ? BackButton(onPressed: back) : null,
      ),
      body: IndexedStack(
        index: step,
        children: [
          _RaceStep(character: character, onNext: next),
          _ClassStep(character: character, onNext: next),
          _AbilitiesStep(character: character, onNext: next),
          _ResultScreen(character: character),
        ],
      ),
    );
  }
}

class _RaceStep extends StatelessWidget {
  final CharacterData character;
  final VoidCallback onNext;
  const _RaceStep({required this.character, required this.onNext});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: races.entries.map((e) => Card(
        color: const Color(0xFF2A2318),
        child: ListTile(
          title: Text(e.key, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(e.value),
          onTap: () {
            character.race = e.key;
            onNext();
          },
        ),
      )).toList(),
    );
  }
}

class _ClassStep extends StatelessWidget {
  final CharacterData character;
  final VoidCallback onNext;
  const _ClassStep({required this.character, required this.onNext});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: classes.entries.map((e) => Card(
        color: const Color(0xFF2A2318),
        child: ListTile(
          title: Text(e.key, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(e.value),
          onTap: () {
            character.klass = e.key;
            onNext();
          },
        ),
      )).toList(),
    );
  }
}

class _AbilitiesStep extends StatefulWidget {
  final CharacterData character;
  final VoidCallback onNext;
  const _AbilitiesStep({required this.character, required this.onNext});

  @override
  State<_AbilitiesStep> createState() => _AbilitiesStepState();
}

class _AbilitiesStepState extends State<_AbilitiesStep> {
  // TODO(Спринт 1): бросок 4к6 — самый низкий из четырёх, шесть раз.
  // Пока заглушка: кнопка ставит стартовый набор 15/14/13/12/10/8.

  void roll4d6() {
    final preset = [15, 14, 13, 12, 10, 8];
    final keys = widget.character.abilities.keys.toList();
    for (var i = 0; i < keys.length; i++) {
      widget.character.abilities[keys[i]] = preset[i];
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final ch = widget.character;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        FilledButton(onPressed: roll4d6, child: const Text('Бросить 4к6')),
        const SizedBox(height: 12),
        ...ch.abilities.entries.map((e) => ListTile(
          title: Text(e.key),
          trailing: Text(
            '${e.value} (${e.value >= 10 ? '+' : ''}${ch.modifier(e.value)})',
            style: TextStyle(color: ch.modifier(e.value) >= 0 ? Colors.green : Colors.red),
          ),
        )),
        const SizedBox(height: 12),
        FilledButton(onPressed: widget.onNext, child: const Text('Итоговый лист')),
      ],
    );
  }
}

class _ResultScreen extends StatelessWidget {
  final CharacterData character;
  const _ResultScreen({required this.character});

  @override
  Widget build(BuildContext context) {
    final ch = character;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: const Color(0xFF2A2318),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ch.name.isEmpty ? 'Безымянный' : ch.name,
                    style: const TextStyle(fontSize: 24, color: appGold, fontWeight: FontWeight.bold)),
                Text('${ch.race} • ${ch.klass} • 1 уровень'),
                const SizedBox(height: 12),
                ...ch.abilities.entries.map((e) => Text(
                  '${e.key}: ${e.value} (${e.value >= 10 ? '+' : ''}${ch.modifier(e.value)})',
                )),
                Text('Хиты: ${ch.hitPoints()}'),
                Text('Класс брони: ${ch.armorClass()}'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        // TODO(Спринт 2): экспорт листа в PDF и отправка мастеру.
        const Text('Экспорт в PDF и отправка мастеру — в разработке'),
      ],
    );
  }
}
