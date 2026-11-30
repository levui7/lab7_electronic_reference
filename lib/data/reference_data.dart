import '../models/reference_item.dart';

const List<Map<String, dynamic>> kReferenceItemsJson = <Map<String, dynamic>>[
  <String, dynamic>{
    'id': 1,
    'title': 'Фотосинтез',
    'category': 'Биология',
    'description': 'Растения превращают солнечный свет в энергию.',
  },
  <String, dynamic>{
    'id': 2,
    'title': 'Митохондрии',
    'category': 'Биология',
    'description': 'Органеллы, которые вырабатывают энергию для клетки.',
  },
  <String, dynamic>{
    'id': 3,
    'title': 'ДНК',
    'category': 'Биология',
    'description': 'Молекула, хранящая наследственную информацию.',
  },
  <String, dynamic>{
    'id': 4,
    'title': 'Древний Египет',
    'category': 'История',
    'description': 'Цивилизация у реки Нил, известная пирамидами.',
  },
  <String, dynamic>{
    'id': 5,
    'title': 'Римская империя',
    'category': 'История',
    'description': 'Государство, объединившее Средиземноморье.',
  },
  <String, dynamic>{
    'id': 6,
    'title': 'Печатный станок',
    'category': 'История',
    'description': 'Изобретение, ускорившее распространение книг.',
  },
  <String, dynamic>{
    'id': 7,
    'title': 'Компилятор',
    'category': 'Техника',
    'description': 'Программа, переводящая код в машинные инструкции.',
  },
  <String, dynamic>{
    'id': 8,
    'title': 'Блокчейн',
    'category': 'Техника',
    'description': 'Распределённый журнал записей без центрального сервера.',
  },
  <String, dynamic>{
    'id': 9,
    'title': 'Беспроводная связь',
    'category': 'Техника',
    'description': 'Передача данных с помощью радиоволн.',
  },
  <String, dynamic>{
    'id': 10,
    'title': 'Вулканы',
    'category': 'География',
    'description': 'Места выхода магмы на земную поверхность.',
  },
  <String, dynamic>{
    'id': 11,
    'title': 'Гольфстрим',
    'category': 'География',
    'description': 'Тёплое океаническое течение у берегов Европы.',
  },
  <String, dynamic>{
    'id': 12,
    'title': 'Пустыни',
    'category': 'География',
    'description': 'Районы с очень малым количеством осадков.',
  },
];

final List<ReferenceItem> kReferenceItems = kReferenceItemsJson
    .map(ReferenceItem.fromJson)
    .toList();
