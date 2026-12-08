
import 'package:example/docs/docs.dart';
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

final playgroundDoc = ComponentDoc(
  slug: 'playground',
  title: 'Playground',
  description:
      'A government service as people will see it, to judge a theme by. '
      'Open Customise and change the brand, font, text size or device: every card follows.',
  body: (context) => const _Playground(),
);

class _Playground extends StatelessWidget {
  const _Playground();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 760 ? 2 : 1;
        const cards = <Widget>[
          _ApplyCard(),
          _StatusCard(),
          _PaymentCard(),
          _NoticesCard(),
          _FiguresCard(),
          _SettingsCard(),
          _OfficesCard(),
          _FaqCard(),
        ];
        final lists = List.generate(columns, (_) => <Widget>[]);
        for (var i = 0; i < cards.length; i++) {
          lists[i % columns].add(cards[i]);
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var col = 0; col < columns; col++) ...[
              if (col > 0) const SizedBox(width: NdsSpacing.s200),
              Expanded(
                child: Column(
                  children: [
                    for (final card in lists[col]) ...[card, const SizedBox(height: NdsSpacing.s200)],
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.title, this.caption, required this.child});

  final String title;
  final String? caption;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(theme.layout.cardPadding),
      decoration: BoxDecoration(
        color: c.surfaceCanvas,
        border: Border.all(color: c.borderSubtle),
        borderRadius: const BorderRadius.all(Radius.circular(NdsRadius.r050)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (caption != null) ...[
            Text(caption!.toUpperCase(), style: theme.typography.utilityOverline.copyWith(color: c.textSecondary)),
            const SizedBox(height: NdsSpacing.s050),
          ],
          Text(title, style: theme.typography.titleMedium),
          const SizedBox(height: NdsSpacing.s200),
          child,
        ],
      ),
    );
  }
}

class _ApplyCard extends StatefulWidget {
  const _ApplyCard();

  @override
  State<_ApplyCard> createState() => _ApplyCardState();
}

class _ApplyCardState extends State<_ApplyCard> {
  String? _type = 'standard';
  String? _office;
  bool _agree = false;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      caption: 'Step 1 of 4',
      title: 'Apply for a passport',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const NdsTextInput(label: 'Full name', required: true, initialValue: 'Adaeze Okafor'),
          const SizedBox(height: NdsSpacing.s300),
          const NdsTextInput(label: 'Phone number', type: NdsTextInputType.phone, initialValue: '8031234567'),
          const SizedBox(height: NdsSpacing.s300),
          NdsRadioGroup<String>(
            legend: 'Passport type',
            options: const [
              NdsRadioOption(value: 'standard', label: 'Standard, 32 pages'),
              NdsRadioOption(value: 'large', label: 'Large, 64 pages'),
            ],
            value: _type,
            onChanged: (v) => setState(() => _type = v),
          ),
          const SizedBox(height: NdsSpacing.s300),
          NdsSelect<String>(
            label: 'Office for your capture appointment',
            options: const [
              NdsOption(value: 'ikoyi', label: 'Ikoyi, Lagos'),
              NdsOption(value: 'garki', label: 'Garki, Abuja'),
              NdsOption(value: 'kano', label: 'Kano'),
            ],
            value: _office,
            onChanged: (v) => setState(() => _office = v),
          ),
          const SizedBox(height: NdsSpacing.s300),
          NdsCheckbox(
            label: 'The information I have given is correct',
            value: _agree,
            onChanged: (v) => setState(() => _agree = v),
          ),
          const SizedBox(height: NdsSpacing.s300),
          Wrap(
            spacing: NdsSpacing.s200,
            runSpacing: NdsSpacing.s200,
            children: [
              NdsButton(
                label: 'Continue',
                trailingIcon: NdsIcons.arrowRight,
                onPressed: _agree ? () => NdsToast.show(context, status: NdsStatus.success, message: 'Your details are saved.') : null,
              ),
              NdsButton(label: 'Save and come back later', variant: NdsButtonVariant.tertiary, onPressed: () {}),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard();

  @override
  Widget build(BuildContext context) {
    final c = NdsTheme.of(context).colors;
    return _Panel(
      caption: 'Reference NDS-2026-0042',
      title: 'Your application',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
         Wrap(spacing: NdsSpacing.s100, children: [
            NdsBadge(label: 'In review', variant: NdsBadgeVariant.info),
            NdsBadge(label: 'Paid', variant: NdsBadgeVariant.success, icon: NdsIcons.success),
          ]),
          const SizedBox(height: NdsSpacing.s300),
          const NdsStepper(
            layout: NdsStepperLayout.vertical,
            currentStep: 2,
            steps: [
              NdsStep(label: 'Application received', description: '2 December'),
              NdsStep(label: 'Payment confirmed', description: '2 December'),
              NdsStep(label: 'Capture appointment', description: 'Ikoyi office, 9 December at 10:30'),
              NdsStep(label: 'Ready to collect'),
            ],
          ),
          NdsLink(label: 'Change your appointment', size: NdsLinkSize.lg, onPressed: () {}),
          const SizedBox(height: NdsSpacing.s100),
          Text('We will text you when your passport is ready.', style: NdsTheme.of(context).typography.bodySmall.copyWith(color: c.textSecondary)),
        ],
      ),
    );
  }
}

class _PaymentCard extends StatelessWidget {
  const _PaymentCard();

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final t = theme.typography;
    Widget row(String label, String value, {bool total = false}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: NdsSpacing.s100),
          child: Row(
            children: [
              Expanded(child: Text(label, style: total ? t.bodyMediumEmphasized : t.bodyMedium)),
              Text(
                value,
                style: (total ? t.titleMedium : t.bodyMedium).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
              ),
            ],
          ),
        );
    return _Panel(
      title: 'Payment',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          row('Passport fee, 32 pages', '₦50,000'),
          row('Service charge', '₦1,500'),
          const NdsDivider(),
          row('Total', '₦51,500', total: true),
          const SizedBox(height: NdsSpacing.s200),
          const NdsAlert(
            status: NdsStatus.success,
            layout: NdsAlertLayout.compact,
            message: 'Paid by card on 2 December. We have emailed your receipt.',
          ),
          const SizedBox(height: NdsSpacing.s200),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: NdsButton(label: 'Download receipt', leadingIcon: NdsIcons.download, variant: NdsButtonVariant.tertiary, onPressed: () {}),
          ),
        ],
      ),
    );
  }
}

class _NoticesCard extends StatelessWidget {
  const _NoticesCard();

  @override
  Widget build(BuildContext context) {
    return const _Panel(
      title: 'Notices',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NdsAlert(title: 'New offices in Kano and Enugu', message: 'Choose them when you book your capture appointment.'),
          SizedBox(height: NdsSpacing.s200),
          NdsAlert(
            status: NdsStatus.warning,
            title: 'Bring your NIN slip',
            message: 'We cannot capture you without it. A photocopy is not enough.',
          ),
        ],
      ),
    );
  }
}

class _FiguresCard extends StatelessWidget {
  const _FiguresCard();

  @override
  Widget build(BuildContext context) {
    return const _Panel(
      title: 'This year',
      child: NdsKeyFigures(
        alignStart: true,
        figures: [
          NdsKeyFigure(value: '1,284,301', label: 'Passports issued'),
          NdsKeyFigure(value: '96%', label: 'Within six weeks'),
        ],
        source: 'January to November 2026.',
      ),
    );
  }
}

class _SettingsCard extends StatefulWidget {
  const _SettingsCard();

  @override
  State<_SettingsCard> createState() => _SettingsCardState();
}

class _SettingsCardState extends State<_SettingsCard> {
  bool _sms = true;
  bool _email = false;
  bool _yoruba = false;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      title: 'Notifications',
      child: Column(
        children: [
          NdsToggle(label: 'Text messages', value: _sms, onChanged: (v) => setState(() => _sms = v)),
          const SizedBox(height: NdsSpacing.s200),
          NdsToggle(label: 'Email', value: _email, onChanged: (v) => setState(() => _email = v)),
          const SizedBox(height: NdsSpacing.s200),
          NdsToggle(
            label: 'Messages in Yorùbá',
            value: _yoruba,
            hint: 'We will also send each message in English.',
            onChanged: (v) => setState(() => _yoruba = v),
          ),
        ],
      ),
    );
  }
}

class _OfficesCard extends StatefulWidget {
  const _OfficesCard();

  @override
  State<_OfficesCard> createState() => _OfficesCardState();
}

class _OfficesCardState extends State<_OfficesCard> {
  int _page = 1;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      title: 'Find an office',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NdsSearchField(placeholder: 'Search by state or town', onSubmitted: (_) {}),
          const SizedBox(height: NdsSpacing.s200),
          NdsDataTable<(String, String, int)>(
            caption: 'Waiting times, December 2026',
            minWidth: 320,
            columns: [
              NdsTableColumn(label: 'Office', cell: (r) => r.$1, sortKey: (r) => r.$1, flex: 2),
              NdsTableColumn(label: 'State', cell: (r) => r.$2, sortKey: (r) => r.$2),
              NdsTableColumn(label: 'Wait', cell: (r) => '${r.$3} days', sortKey: (r) => r.$3, numeric: true),
            ],
            rows: const [('Ikoyi', 'Lagos', 12), ('Garki', 'FCT', 7), ('Kano', 'Kano', 15)],
          ),
          const SizedBox(height: NdsSpacing.s200),
          NdsPagination(
            type: NdsPaginationType.prevNext,
            currentPage: _page,
            totalPages: 5,
            onPageChanged: (p) => setState(() => _page = p),
          ),
        ],
      ),
    );
  }
}

class _FaqCard extends StatelessWidget {
  const _FaqCard();

  @override
  Widget build(BuildContext context) {
    return const _Panel(
      title: 'Questions',
      child: NdsAccordionGroup(
        children: [
          NdsAccordion(title: 'Can someone collect it for me?', content: 'No. You must collect it in person.'),
          NdsAccordion(title: 'What if I miss my appointment?', content: 'Book a new one online. There is no extra fee.'),
        ],
      ),
    );
  }
}
