import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/favourites_service.dart';

class FavouriteButton extends StatelessWidget {
  final Product product;
  final FavouritesService favourites;
  final bool overlay;

  const FavouriteButton({
    super.key,
    required this.product,
    required this.favourites,
    this.overlay = false,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: favourites,
      builder: (context, child) {
        final selected = favourites.contains(product.id);

        return IconButton(
          tooltip: selected
              ? 'Remove ${product.name} from favourites'
              : 'Add ${product.name} to favourites',
          style: overlay
              ? IconButton.styleFrom(
                  backgroundColor: Colors.black54,
                  minimumSize: const Size(34, 34),
                  padding: EdgeInsets.zero,
                )
              : null,
          iconSize: overlay ? 20 : 24,
          color: selected ? Colors.pinkAccent : (overlay ? Colors.white : null),
          icon: Icon(selected ? Icons.favorite : Icons.favorite_border),
          onPressed: () => favourites.toggle(product),
        );
      },
    );
  }
}
