class InputValidators {
  InputValidators._();

  static final RegExp emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

  static double? parseDecimal(String? raw) {
    if (raw == null) return null;
    return double.tryParse(raw.replaceAll(',', '.').trim());
  }

  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Alamat email wajib diisi';
    }
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Masukkan format email yang valid';
    }
    return null;
  }

  static String? validateAge(String? value) {
    final age = int.tryParse((value ?? '').trim());
    if (age == null || age < 10 || age > 100) {
      return '10–100 thn';
    }
    return null;
  }

  static String? validateHeightCm(String? value) {
    final h = parseDecimal(value);
    if (h == null || h < 100 || h > 250) {
      return '100–250 cm';
    }
    return null;
  }

  static String? validateWeightKg(String? value) {
    final w = parseDecimal(value);
    if (w == null || w < 30 || w > 300) {
      return '30–300 kg';
    }
    return null;
  }

  static String? validateCalories(String? value) {
    final cal = int.tryParse((value ?? '').trim());
    if (cal == null || cal <= 0 || cal > 10000) {
      return '1–10.000 kcal';
    }
    return null;
  }

  static String? validateOptionalMacro(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) return null;
    final parsed = int.tryParse(trimmed);
    if (parsed == null || parsed < 0 || parsed > 1000) {
      return '0–1000 g';
    }
    return null;
  }
}
