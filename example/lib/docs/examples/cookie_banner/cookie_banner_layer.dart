import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class CookieBannerLayerExample extends StatefulWidget {
  const CookieBannerLayerExample({super.key});

  @override
  State<CookieBannerLayerExample> createState() => _CookieBannerLayerExampleState();
}

class _CookieBannerLayerExampleState extends State<CookieBannerLayerExample> {
  bool _decided = false;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    return SizedBox(
      height: 400,
      child: NdsCookieBannerLayer(
        placement: NdsCookieBannerPlacement.bottomLeft,
        banner: _decided
            ? null
            : NdsCookieBanner(
                onAccept: () => setState(() => _decided = true),
                onReject: () => setState(() => _decided = true),
                onPrivacy: () {},
              ),
        child: ColoredBox(
          color: theme.colors.surfaceSubtle,
          child: Center(
            child: _decided
                ? NdsButton(
                    label: 'Cookie settings',
                    variant: NdsButtonVariant.tertiary,
                    onPressed: () => setState(() => _decided = false),
                  )
                : Text('The page', style: theme.typography.bodyMedium),
          ),
        ),
      ),
    );
  }
}
