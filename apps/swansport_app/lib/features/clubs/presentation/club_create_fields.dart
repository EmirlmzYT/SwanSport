import 'package:flutter/material.dart';
import 'package:swansport_data/swansport_data.dart';

import '../../../app/design/swan_shape.dart';
import '../../../app/widgets/swan_city_picker.dart';

/// The existing club identity fields shared by official and academy creation.
class ClubCreateFields extends StatelessWidget {
  const ClubCreateFields({
    required this.nameController,
    required this.shortNameController,
    required this.selectedCity,
    required this.onCityChanged,
    super.key,
  });

  final TextEditingController nameController;
  final TextEditingController shortNameController;
  final CityRow? selectedCity;
  final ValueChanged<CityRow?> onCityChanged;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          TextFormField(
            controller: nameController,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: 'Kulüp Adı *',
              hintText: 'Örn: Kadıköy Basketbol Spor Kulübü',
              prefixIcon: const Icon(Icons.business_rounded, size: 20),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(SwanRadius.md),
              ),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Lütfen kulüp adını giriniz';
              }
              if (value.trim().length < 3) {
                return 'Kulüp adı en az 3 karakter olmalıdır';
              }
              if (value.trim().length > 120) {
                return 'Kulüp adı en fazla 120 karakter olabilir';
              }
              return null;
            },
          ),
          const SizedBox(height: SwanSpace.md),
          TextFormField(
            controller: shortNameController,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: 'Kısa Ad / Kod (opsiyonel)',
              hintText: 'Örn: KBSK',
              prefixIcon: const Icon(Icons.tag_rounded, size: 20),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(SwanRadius.md),
              ),
            ),
          ),
          const SizedBox(height: SwanSpace.md),
          SwanCityFormField(
            label: 'Kulüp Şehri (81 İl)',
            hint: 'Şehir seçiniz (örn: 34 İstanbul)',
            selectedCity: selectedCity?.name,
            selectedCode: selectedCity?.code,
            onChanged: onCityChanged,
          ),
        ],
      );
}
