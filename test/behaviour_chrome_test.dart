import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nds_flutter/nds_flutter.dart';

Widget host(Widget child) => NdsApp(
  home: SingleChildScrollView(
    child: Padding(padding: const .all(16), child: child),
  ),
);

const _lockup = NdsLockup(
  type: .agency,
  name: 'Corporate Affairs Commission',
  coatOfArms: SizedBox(width: 66, height: 56),
);

NdsHeader header(NdsDevice device) => NdsHeader(
  device: device,
  lockup: _lockup,
  navigation: [
    NdsNavItem(label: 'Home', current: true, onPressed: () {}),
    NdsNavItem(
      label: 'Services',
      links: [
        NdsNavLink(label: 'Passports', onPressed: () {}),
        NdsNavLink(label: 'Visas', onPressed: () {}),
      ],
    ),
    NdsNavItem(label: 'Contact', onPressed: () {}),
  ],
);

/// The focus node of the control that draws [text].
FocusNode nodeOf(WidgetTester tester, String text) => Focus.of(tester.element(find.text(text).first));

void main() {
  setUp(() => FocusManager.instance.highlightStrategy = .alwaysTraditional);
  tearDown(() => FocusManager.instance.highlightStrategy = .automatic);

  group('header', () {
    testWidgets('Escape closes a desktop submenu and returns focus to its trigger', (tester) async {
      tester.view.physicalSize = const Size(1400, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(host(header(.desktop)));

      nodeOf(tester, 'Services').requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(.enter);
      await tester.pumpAndSettle();
      expect(find.text('Passports'), findsOneWidget);

      // Tab from the trigger goes into the open panel.
      await tester.sendKeyEvent(.tab);
      await tester.pump();
      expect(nodeOf(tester, 'Passports').hasPrimaryFocus, isTrue);

      await tester.sendKeyEvent(.escape);
      await tester.pumpAndSettle();
      expect(find.text('Passports'), findsNothing);
      expect(nodeOf(tester, 'Services').hasPrimaryFocus, isTrue);
    });

    testWidgets('Tab past the last submenu link closes it and moves on', (tester) async {
      tester.view.physicalSize = const Size(1400, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(host(header(.desktop)));

      nodeOf(tester, 'Services').requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(.enter);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(.tab);
      await tester.sendKeyEvent(.tab);
      await tester.pump();
      expect(nodeOf(tester, 'Visas').hasPrimaryFocus, isTrue);

      await tester.sendKeyEvent(.tab);
      await tester.pumpAndSettle();
      expect(find.text('Visas'), findsNothing);
      expect(nodeOf(tester, 'Contact').hasPrimaryFocus, isTrue);
    });

    testWidgets('Escape closes the mobile menu and focuses the Menu button', (tester) async {
      await tester.pumpWidget(host(header(.mobile)));
      await tester.tap(find.text('Menu'));
      await tester.pumpAndSettle();
      expect(find.text('Contact'), findsOneWidget);

      nodeOf(tester, 'Contact').requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(.escape);
      await tester.pumpAndSettle();
      expect(find.text('Contact'), findsNothing);
      expect(nodeOf(tester, 'Menu').hasPrimaryFocus, isTrue);
    });

    testWidgets('drilling in focuses Back; going back focuses the section', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(host(header(.mobile)));
      await tester.tap(find.text('Menu'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Services'));
      await tester.pumpAndSettle();
      expect(nodeOf(tester, 'Back').hasPrimaryFocus, isTrue);
      expect(find.bySemanticsLabel('Back from Services'), findsOneWidget);

      await tester.sendKeyEvent(.enter);
      await tester.pumpAndSettle();
      expect(find.text('Back'), findsNothing);
      expect(nodeOf(tester, 'Services').hasPrimaryFocus, isTrue);
      semantics.dispose();
    });

    testWidgets('the brand rule is off by default and loading keeps the coat of arms', (tester) async {
      expect(header(.desktop).brandRule, isFalse);
      const arms = Key('arms');
      await tester.pumpWidget(
        host(
          NdsHeader(
            device: .desktop,
            loading: true,
            lockup: const NdsLockup(
              type: .ministry,
              name: 'Health',
              coatOfArms: SizedBox(key: arms, width: 66, height: 56),
            ),
            navigation: const [],
          ),
        ),
      );
      expect(find.byKey(arms), findsOneWidget);
      expect(find.text('Health'), findsNothing);
    });
  });

  group('footer', () {
    testWidgets('a button entry is announced as a button, and the footer is named', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          NdsFooter(
            name: 'Ministry',
            copyright: '© 2026 Ministry',
            layout: .compact,
            legal: [
              NdsFooterLink(label: 'Privacy policy', onPressed: () {}),
              NdsFooterLink(label: 'Cookie settings', isButton: true, onPressed: () {}),
            ],
          ),
        ),
      );
      expect(
        tester.getSemantics(find.text('Cookie settings')),
        isSemantics(label: 'Cookie settings', isButton: true, isLink: false),
      );
      expect(
        tester.getSemantics(find.text('Privacy policy')),
        isSemantics(label: 'Privacy policy', isLink: true, isButton: false),
      );
      expect(find.bySemanticsLabel('Site footer'), findsOneWidget);
      semantics.dispose();
    });
  });

  group('map embed', () {
    testWidgets('the interactive map is out of the Tab order; directions say they leave the app', (tester) async {
      final semantics = tester.ensureSemantics();
      final mapNode = FocusNode();
      addTearDown(mapNode.dispose);
      await tester.pumpWidget(
        host(
          NdsMapEmbed(
            title: 'Map of the ministry',
            onDirections: () {},
            map: Focus(focusNode: mapNode, child: const SizedBox.expand()),
          ),
        ),
      );
      expect(find.byType(ExcludeFocus), findsOneWidget);
      expect(mapNode.canRequestFocus, isFalse);
      expect(
        tester.getSemantics(find.text('Get directions in Google Maps')),
        isSemantics(label: 'Get directions in Google Maps\n(opens in your maps app)', isLink: true),
      );
      semantics.dispose();
    });
  });

  group('lockup', () {
    testWidgets('without onPressed it is not a link', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(host(_lockup));
      expect(
        tester.getSemantics(find.text('Corporate Affairs Commission')),
        isSemantics(label: 'Corporate Affairs Commission', isLink: false, isButton: false),
      );

      await tester.pumpWidget(
        host(
          NdsLockup(
            type: .agency,
            name: 'Corporate Affairs Commission',
            coatOfArms: const SizedBox(width: 66, height: 56),
            onPressed: () {},
          ),
        ),
      );
      expect(
        tester.getSemantics(find.text('Corporate Affairs Commission')),
        isSemantics(label: 'Corporate Affairs Commission, home', isLink: true),
      );
      semantics.dispose();
    });
  });

  group('people', () {
    testWidgets('the card is named by the person; the role is the hint', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        host(NdsPersonCard(name: 'Dr Ada Obi', role: 'Minister', mobile: false, onPressed: () {})),
      );
      expect(
        tester.getSemantics(find.text('Dr Ada Obi')),
        isSemantics(label: 'Dr Ada Obi', hint: 'Minister', isLink: true),
      );
      semantics.dispose();
    });
  });

  group('cookie banner', () {
    testWidgets('the banner comes first in Tab order, and focus survives a choice', (tester) async {
      var decided = false;
      await tester.pumpWidget(
        NdsApp(
          home: StatefulBuilder(
            builder: (context, setState) => NdsCookieBannerLayer(
              banner: decided
                  ? null
                  : NdsCookieBanner(
                      onAccept: () => setState(() => decided = true),
                      onReject: () => setState(() => decided = true),
                      onPrivacy: () {},
                    ),
              child: Align(
                alignment: .topLeft,
                child: NdsButton(label: 'Page action', onPressed: () {}),
              ),
            ),
          ),
        ),
      );
      await tester.sendKeyEvent(.tab);
      await tester.pump();
      expect(nodeOf(tester, 'Accept').hasPrimaryFocus, isTrue);

      await tester.sendKeyEvent(.enter);
      await tester.pumpAndSettle();
      expect(find.text('Accept'), findsNothing);
      expect(FocusManager.instance.primaryFocus, isNot(FocusManager.instance.rootScope));

      await tester.sendKeyEvent(.tab);
      await tester.pump();
      expect(nodeOf(tester, 'Page action').hasPrimaryFocus, isTrue);
    });
  });

  testWidgets('a keyboard-opened language menu focuses the list and closes on Tab out', (tester) async {
    await tester.pumpWidget(
      host(
        NdsLanguageSwitcher(
          mobile: false,
          current: 'en',
          languages: const [
            NdsLanguage(code: 'en', name: 'English'),
            NdsLanguage(code: 'ha', name: 'Hausa'),
          ],
          onChanged: (_) {},
        ),
      ),
    );
    final trigger = Focus.of(tester.element(find.text('English')));
    trigger.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(.enter);
    await tester.pumpAndSettle();
    expect(nodeOf(tester, 'Hausa'), isNotNull);
    expect(Focus.of(tester.element(find.text('English').last)).hasPrimaryFocus, isTrue);

    await tester.sendKeyEvent(.tab);
    await tester.pump();
    expect(nodeOf(tester, 'Hausa').hasPrimaryFocus, isTrue);
    await tester.sendKeyEvent(.tab);
    await tester.pumpAndSettle();
    expect(find.text('Hausa'), findsNothing);
  });

  testWidgets('an FAQ item can start open', (tester) async {
    await tester.pumpWidget(
      host(
        const NdsFaq(
          items: [
            NdsFaqItem(question: 'Who can apply?', answer: 'Any citizen.', initiallyOpen: true),
            NdsFaqItem(question: 'How long?', answer: 'Ten days.'),
          ],
        ),
      ),
    );
    expect(find.text('Any citizen.'), findsOneWidget);
    expect(find.text('Ten days.'), findsNothing);
  });
}
