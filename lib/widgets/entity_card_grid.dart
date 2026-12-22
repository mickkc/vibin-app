import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'entity_card.dart';

class EntityCardGrid extends StatelessWidget {
  final List<dynamic> items;
  final EntityCardType type;
  final double maxWidthPerColumn;

  const EntityCardGrid({
    super.key,
    required this.items,
    this.maxWidthPerColumn = 150,
    required this.type
  });

  @override
  Widget build(BuildContext context) {

    return LayoutBuilder(
      builder: (context, constraints) {

        if (items.isEmpty) {
          return const SizedBox.shrink();
        }

        final width = constraints.maxWidth;
        final cols = max((width / 150).floor(), 2);
        final widthPerCol = (width - ((cols - 1) * 8)) / cols;
        final height = (widthPerCol - 16) + 75;

        return SizedBox(
          height: (items.length / cols).ceil() * height + ((items.length / cols).ceil() - 1) * 8,
          child: Center(
            child: GridView.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: cols,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                mainAxisExtent: height,
              ),
              itemCount: items.length,
              physics: const NeverScrollableScrollPhysics(),
              itemBuilder: (context, index) {
                return EntityCard(
                  entity: items[index],
                  coverSize: widthPerCol - 16,
                  type: type
                );
              }
            ),
          ),
        );
      },
    );
  }
}