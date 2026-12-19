import 'training_item.dart';

class Exercise extends TrainingItem {
  Exercise({
    required String id,
    required this.name,
    required this.category,
    required this.equipment,
    required this.imageUrl,
  }) : super(id: id);

  final String name;
  final String category;
  final String equipment;
  final String imageUrl;

  @override
  String get title => name;

  @override
  String get subtitle =>
      equipment.isEmpty ? category : '$category  •  $equipment';

  static Exercise fromMap(Map<String, dynamic> data) {
    String name = '';
    List<dynamic> translations = data['translations'] ?? [];
    for (int i = 0; i < translations.length; i++) {
      Map<String, dynamic> translation = translations[i];
      if (translation['language'] == 2 && name.isEmpty) {
        name = translation['name'] ?? '';
      }
    }

    String category = '';
    if (data['category'] != null) {
      category = data['category']['name'] ?? '';
    }

    String equipment = '';
    List<dynamic> equipmentList = data['equipment'] ?? [];
    for (int i = 0; i < equipmentList.length; i++) {
      String piece = equipmentList[i]['name'] ?? '';
      if (piece.startsWith('none')) {
        piece = 'Bodyweight';
      }
      if (equipment.isEmpty) {
        equipment = piece;
      } else {
        equipment = '$equipment, $piece';
      }
    }

    String imageUrl = '';
    List<dynamic> images = data['images'] ?? [];
    if (images.isNotEmpty) {
      imageUrl = images[0]['image'] ?? '';
    }

    return Exercise(
      id: '${data['id']}',
      name: name,
      category: category,
      equipment: equipment,
      imageUrl: imageUrl,
    );
  }
}
