import 'package:flutter/material.dart';
import 'package:festou/src/features/space%20card/widgets/locador_space_card.dart';
import 'package:festou/src/features/space%20card/widgets/new_space_card.dart';
import 'package:festou/src/models/space_model.dart';

class MySliverListToCardInfo extends StatelessWidget {
  final List<SpaceModel> spaces;
  final bool x;
  final bool isLocadorFlow;

  MySliverListToCardInfo({
    super.key,
    required this.spaces,
    required this.x,
    this.isLocadorFlow = false,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      padding: const EdgeInsets.only(top: 8),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: spaces.length,
      itemBuilder: (context, index) {
        final isLastItem = index == spaces.length - 1;

        if (isLocadorFlow) {
          return Padding(
            padding: EdgeInsets.only(bottom: isLastItem ? 8 : 14),
            child: LocadorSpaceCard(space: spaces[index]),
          );
        }

        return Padding(
          padding: EdgeInsets.only(bottom: isLastItem ? 8 : 14),
          child: NewSpaceCard(
            isLocadorFlow: isLocadorFlow,
            hasHeart: x,
            space: spaces[index],
            isReview: false,
          ),
        );
      },
    );
  }
}
