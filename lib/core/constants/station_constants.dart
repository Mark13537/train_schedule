const Map<String, String> stationNameMap = {
  'MMCT': 'Mumbai Central',
  'BDTS': 'Bandra Ter',
  'ADH': 'Andheri',
  'BVI': 'Borivali',
  'VR': 'Virar',
  'SAH': 'Saphale',
  'PLG': 'Palghar',
  'BOR': 'Boisar',
  'DRD': 'Dahanu Rd',
  'UBR': 'Umbargam Rd',
  'VAPI': 'Vapi',
  'BL': 'Valsad',
  'BIM': 'Bilimora Jn',
  'AML': 'Amalsad',
  'NVS': 'Navsari',
  'MRL': 'Maroli',
  'SCH': 'Sayan',
  'UDN': 'Udhna Jn',
  'ST': 'Surat',
};

const Map<String, String> berthCodes = {
  'U': 'Upper',
  'M': 'Middle',
  'L': 'Lower',
  'P': 'Side Upper',
  'R': 'Side Lower',
};

const Map<int, String> stationCodeSequence = {
  0: 'MMCT',
  1: 'BDTS',
  2: 'ADH',
  3: 'BVI',
  4: 'VR',
  5: 'SAH',
  6: 'PLG',
  7: 'BOR',
  8: 'DRD',
  9: 'UBR',
  10: 'VAPI',
  11: 'BL',
  12: 'BIM',
  13: 'AML',
  14: 'NVS',
  15: 'MRL',
  16: 'SCH',
  17: 'UDN',
  18: 'ST',
};

const Map<int, String> berthNumberAndType = {
  1: 'L',
  2: 'M',
  3: 'U',
  4: 'L',
  5: 'M',
  6: 'U',
  7: 'R',
  8: 'P',
};

String berthTypeCode(String? berthCode) {
  if (berthCode == null || berthCode.isEmpty) return '';
  if (berthCodes.containsKey(berthCode)) return berthCode;
  const reverse = {
    'Lower': 'L',
    'Middle': 'M',
    'Upper': 'U',
    'Side Upper': 'P',
    'Side Lower': 'R',
  };
  return reverse[berthCode.replaceAll(' *', '').trim()] ?? '';
}
