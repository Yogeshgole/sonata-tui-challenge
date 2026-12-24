import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../domain/entities/city.dart';

class DestinationCarousel extends StatelessWidget {
  const DestinationCarousel({
    super.key,
    required this.cities,
    required this.selectedCity,
    required this.onSelected,
  });

  final List<City> cities;
  final String? selectedCity;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 158,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: cities.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final city = cities[index];
          final selected = city.name == selectedCity;
          return InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => onSelected(city.name),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 142,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: selected ? const Color(0xFFE6F3EF) : Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: selected ? const Color(0xFF087F68) : const Color(0xFFE7EAE9),
                  width: selected ? 2 : 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: SvgPicture.network(
                        city.imageUrl,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        placeholderBuilder: (_) => Container(
                          color: const Color(0xFFF1F4F3),
                          alignment: Alignment.center,
                          child: const Icon(Icons.location_city, size: 34),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(city.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                      ),
                      if (selected) const Icon(Icons.check_circle, color: Color(0xFF087F68), size: 18),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
