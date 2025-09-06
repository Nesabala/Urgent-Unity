import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

class EmergencyTranslatorPage extends StatefulWidget {
  const EmergencyTranslatorPage({Key? key}) : super(key: key);

  @override
  _EmergencyTranslatorPageState createState() => _EmergencyTranslatorPageState();
}

class _EmergencyTranslatorPageState extends State<EmergencyTranslatorPage> {
  String selectedLanguage = 'English';
  final FlutterTts flutterTts = FlutterTts();

  final Map<String, Map<String, String>> translations = {
    'English': {
      'medical': 'I need medical help.',
      'police': 'Where is the police?',
      'ambulance': 'Call an ambulance.',
      'injured': 'I am injured.',
      'lost': 'I am lost.',
      'help': 'Please help me.',
      'fire': 'There is a fire.',
      'breathe': 'I can\'t breathe.',
      'danger': 'This place is dangerous.',
      'hospital': 'Where is the nearest hospital?',
      'water': 'I need clean water.',
      'food': 'I need food.',
      'family': 'I lost my family.',
      'child': 'I lost my child.',
      'safe': 'Is this place safe?',
      'earthquake': 'There was an earthquake.',
      'flood': 'There is a flood.',
      'stampede': 'There is a stampede.',
      'unconscious': 'Someone is unconscious.',
      'accident': 'There is an accident.',
      'contact': 'Please contact my family.',
      'medicine': 'I need medicine.',
      'toilet': 'Where is the toilet?',
      'phone': 'Can I use your phone?',
      'translator': 'I need a translator.',
    },
    'Hindi': {
      'medical': 'मुझे चिकित्सकीय मदद चाहिए।',
      'police': 'पुलिस कहाँ है?',
      'ambulance': 'एम्बुलेंस बुलाइए।',
      'injured': 'मैं घायल हूँ।',
      'lost': 'मैं खो गया हूँ।',
      'help': 'कृपया मेरी मदद कीजिए।',
      'fire': 'आग लग गई है।',
      'breathe': 'मुझे सांस नहीं आ रही।',
      'danger': 'यह जगह खतरनाक है।',
      'hospital': 'निकटतम अस्पताल कहाँ है?',
      'water': 'मुझे साफ पानी चाहिए।',
      'food': 'मुझे खाना चाहिए।',
      'family': 'मैं अपने परिवार से बिछड़ गया हूँ।',
      'child': 'मेरा बच्चा खो गया है।',
      'safe': 'क्या यह जगह सुरक्षित है?',
      'earthquake': 'यहाँ भूकंप आया था।',
      'flood': 'यहाँ बाढ़ है।',
      'stampede': 'यहाँ भगदड़ है।',
      'unconscious': 'कोई बेहोश है।',
      'accident': 'यहाँ एक दुर्घटना हुई है।',
      'contact': 'कृपया मेरे परिवार से संपर्क करें।',
      'medicine': 'मुझे दवा चाहिए।',
      'toilet': 'शौचालय कहाँ है?',
      'phone': 'क्या मैं आपका फोन उपयोग कर सकता हूँ?',
      'translator': 'मुझे अनुवादक की आवश्यकता है।',
    },
    'Marathi': {
      'medical': 'मला वैद्यकीय मदत हवी आहे.',
      'police': 'पोलीस कुठे आहेत?',
      'ambulance': 'ॲम्ब्युलन्सला कॉल करा.',
      'injured': 'मी जखमी आहे.',
      'lost': 'मी हरवलेलो आहे.',
      'help': 'कृपया माझी मदत करा.',
      'fire': 'आग लागली आहे.',
      'breathe': 'मला श्वास घेता येत नाही.',
      'danger': 'हे ठिकाण धोकादायक आहे.',
      'hospital': 'सर्वात जवळचे रुग्णालय कुठे आहे?',
      'water': 'मला स्वच्छ पाणी हवे आहे.',
      'food': 'मला अन्न हवे आहे.',
      'family': 'माझा परिवार सापडत नाही.',
      'child': 'माझे मूल हरवले आहे.',
      'safe': 'हे ठिकाण सुरक्षित आहे का?',
      'earthquake': 'भूकंप झाला आहे.',
      'flood': 'पूर आला आहे.',
      'stampede': 'इथे गोंधळ झाला आहे.',
      'unconscious': 'कोणी तरी बेशुद्ध आहे.',
      'accident': 'इथे अपघात झाला आहे.',
      'contact': 'कृपया माझ्या कुटुंबाशी संपर्क करा.',
      'medicine': 'मला औषध हवे आहे.',
      'toilet': 'शौचालय कुठे आहे?',
      'phone': 'मी तुमचा फोन वापरू शकतो का?',
      'translator': 'मला अनुवादक हवा आहे.',
    },
  };

  Future<void> _speak(String text) async {
    await flutterTts.setLanguage(
      selectedLanguage == 'Hindi'
          ? 'hi-IN'
          : selectedLanguage == 'Marathi'
              ? 'mr-IN'
              : 'en-US',
    );
    await flutterTts.setPitch(1);
    await flutterTts.speak(text);
  }

  @override
  void dispose() {
    flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentPhrases = translations[selectedLanguage]!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('🚨 Emergency Translator'),
        backgroundColor: Colors.redAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            DropdownButton<String>(
              value: selectedLanguage,
              items: translations.keys
                  .map((lang) => DropdownMenuItem(
                        value: lang,
                        child: Text(lang),
                      ))
                  .toList(),
              onChanged: (lang) {
                setState(() {
                  selectedLanguage = lang!;
                });
              },
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView(
                children: currentPhrases.entries.map((entry) {
                  return Card(
                    color: Colors.red[50],
                    child: ListTile(
                      leading: const Icon(Icons.emergency, color: Colors.red),
                      title: Text(entry.value),
                      trailing: IconButton(
                        icon: const Icon(Icons.volume_up, color: Colors.red),
                        onPressed: () => _speak(entry.value),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            ElevatedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text("Phrases in $selectedLanguage"),
                ));
              },
              icon: const Icon(Icons.sos),
              label: const Text("One-Tap Help"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
              ),
            ),
          ],
        ),
      ),
    );
  }
}