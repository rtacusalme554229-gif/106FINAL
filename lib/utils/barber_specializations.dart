class BarberSpecializations {
  static const List<String> options = [
    'Classic Haircut',
    'Fade',
    'Taper',
    'Perm',
    'Hair Straightening',
    'Hair Coloring',
    'Bleaching',
    'Beard Trim',
    'Hair Design',
    'Buzz Cut',
    'Kids Haircut',
    'Traditional Shave',
    'Textured Crop',
  ];

  static const Map<String, List<String>> aliases = {
    'Classic Haircut': [
      'classic haircut',
      'classic cuts',
      'traditional haircuts',
      'regular haircut',
      'standard haircut',
    ],
    'Fade': ['fade', 'fades'],
    'Taper': ['taper', 'tapers'],
    'Perm': ['perm', 'perms', 'perming'],
    'Hair Straightening': [
      'hair straightening',
      'straightening',
      'rebond',
      'rebonding',
      'hair relaxing',
    ],
    'Hair Coloring': [
      'hair coloring',
      'hair color',
      'hair colour',
      'colouring',
      'coloring',
      'hair dye',
    ],
    'Bleaching': ['bleaching', 'bleach'],
    'Beard Trim': [
      'beard trim',
      'beard trimming',
      'beard trims',
      'beard grooming',
      'beard shaping',
      'beard',
    ],
    'Hair Design': ['hair design', 'hair designs', 'hair art'],
    'Buzz Cut': ['buzz cut', 'buzz cuts'],
    'Kids Haircut': [
      'kids haircut',
      'kids cut',
      'children haircut',
      'children',
    ],
    'Traditional Shave': ['traditional shave', 'shaving', 'shave'],
    'Textured Crop': ['textured crop', 'textured cuts'],
  };

  static String normalize(String value) {
    return value
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static bool matches(String value, String skill) {
    if (skill == 'All') return true;

    final text = normalize(value);

    final keywords = aliases[skill] ?? [skill];

    return keywords.any((keyword) {
      final normalizedKeyword = normalize(keyword);

      final pattern = RegExp(r'\b' + RegExp.escape(normalizedKeyword) + r'\b');

      return pattern.hasMatch(text);
    });
  }

  static List<String> selectedSkills(String specialization) {
    return options.where((skill) {
      return matches(specialization, skill);
    }).toList();
  }

  static String serialize(List<String> skills) {
    return skills.toSet().join(', ');
  }
}
