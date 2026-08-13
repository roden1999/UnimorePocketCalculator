import 'package:flutter/widgets.dart';

import '../state/app_controller.dart';

const _filipino = <String, String>{
  'Home': 'Tahanan',
  'Calculator Menu': 'Menu ng Calculator',
  'Gauge Chart': 'Talaan ng Gauge',
  'Roof Length': 'Haba ng Bubong',
  'History': 'Kasaysayan',
  'Quotation': 'Presyo at Quotation',
  'Settings': 'Mga Setting',
  'Explore calculators': 'Tingnan ang mga calculator',
  'What do you need to calculate?': 'Ano ang kailangan mong kalkulahin?',
  'Search calculators': 'Maghanap ng calculator',
  'Favorites': 'Mga Paborito',
  'Recent tools': 'Kamakailang ginamit',
  'Save result': 'I-save ang resulta',
  'Copy': 'Kopyahin',
  'Share': 'Ibahagi',
  'Reset': 'I-reset',
  'Calculate': 'Kalkulahin',
  'Project name': 'Pangalan ng proyekto',
  'Dark mode': 'Madilim na tema',
  'Language': 'Wika',
  'Unit system': 'Sistema ng sukat',
  'Basic Calculator': 'Pangunahing Calculator',
  'Coil Weight': 'Timbang ng Coil',
  'Weight': 'Timbang',
  'Length': 'Haba',
  'Width': 'Lapad',
  'Thickness': 'Kapal',
  'Material Shapes': 'Mga Hugis ng Materyal',
  'Currency': 'Palitan ng Pera',
  'Age': 'Edad',
  'Metric': 'Metriko',
  'Imperial': 'Imperyal',
  'No saved calculations yet.': 'Wala pang naka-save na kalkulasyon.',
};

String tr(BuildContext context, String english) {
  final controller = AppScope.of(context);
  return controller.isFilipino ? _filipino[english] ?? english : english;
}
