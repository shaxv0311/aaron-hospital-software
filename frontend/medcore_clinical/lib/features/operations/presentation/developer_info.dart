// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class DeveloperInfo extends StatelessWidget {
  const DeveloperInfo({super.key});

  static const _solutions = {
    'CRM Software': Icons.people,
    'ERP Software': Icons.account_tree,
    'Accounting Software': Icons.calculate,
    'E-Commerce Software': Icons.shopping_bag,
    'Billing Software': Icons.receipt_long,
    'Matrimony Software': Icons.favorite,
    'School & Collage EMS': Icons.school,
    'Inventory & POS Software': Icons.inventory_2,
    'HRM & Payroll Systems': Icons.badge,
    'Hospital Management': Icons.local_hospital,
    'Custom Enterprise Workflows': Icons.hub,
  };

  Widget _contact(
    BuildContext context,
    IconData icon,
    String label,
    String target,
  ) {
    return OutlinedButton.icon(
      icon: Icon(icon, size: 16),
      label: Text(label),
      onPressed: () async {
        try {
          if (await launchUrl(Uri.parse(target))) return;
        } catch (_) {
          // A platform may have no handler for this contact method.
        }
        if (context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text('Could not open $label')));
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final heading = theme.textTheme.titleSmall?.copyWith(color: colors.primary);
    final detail = theme.textTheme.bodySmall?.copyWith(
      color: colors.onSurfaceVariant,
    );

    Widget line(Widget icon, String text, TextStyle? style) => Row(
      children: [
        icon,
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: style)),
      ],
    );

    Widget panel(Widget child) => Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: child,
    );

    Widget service(
      IconData icon,
      Color color,
      String title,
      String description,
      List<String> features,
    ) => panel(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          line(
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(7),
              ),
              child: Icon(icon, color: Colors.white, size: 20),
            ),
            title,
            theme.textTheme.titleSmall,
          ),
          const SizedBox(height: 10),
          Text(description, style: detail),
          const Divider(height: 24),
          for (final feature in features)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: line(
                Icon(Icons.check_circle, color: color, size: 15),
                feature,
                theme.textTheme.bodySmall,
              ),
            ),
        ],
      ),
    );

    final company = Row(
      children: [
        Image.asset(
          'assets/loopspring.png',
          width: 48,
          excludeFromSemantics: true,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'LoopSpring Technologies & Consultancy Pvt Ltd',
                style: theme.textTheme.titleMedium,
              ),
              Text(
                'Architecture System Design & Full-Stack Digital Innovation Partner',
                style: detail,
              ),
            ],
          ),
        ),
      ],
    );
    final contacts = Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        _contact(
          context,
          Icons.language,
          'www.loopspring.in',
          'https://www.loopspring.in',
        ),
        _contact(context, Icons.phone, '+91 9894365935', 'tel:+919894365935'),
        _contact(
          context,
          Icons.email,
          'loopspring2@gmail.com',
          'mailto:loopspring2@gmail.com',
        ),
      ],
    );

    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'About the Software Developer',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  final columns = width >= 1000
                      ? 4
                      : width >= 500
                      ? 2
                      : 1;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (width >= 1100)
                        Row(
                          children: [
                            Expanded(child: company),
                            const SizedBox(width: 12),
                            Flexible(flex: 2, child: contacts),
                          ],
                        )
                      else ...[
                        company,
                        const SizedBox(height: 12),
                        contacts,
                      ],
                      const Divider(height: 32),
                      Text('WHAT WE BUILD & CORE TECHNOLOGIES', style: heading),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          for (final card in [
                            service(
                              Icons.web,
                              Colors.blue,
                              'Website & Web App Development',
                              'Custom high-performance platforms, interactive portals, and scalable cloud applications.',
                              [
                                'Full-Stack React & Next.js',
                                'Modern Responsive UI/UX',
                                'Cloud & Database Scaling',
                              ],
                            ),
                            service(
                              Icons.install_mobile,
                              Colors.deepPurpleAccent,
                              'Mobile App Development',
                              'Delightful native & cross-platform IOS and Android mobile software',
                              [
                                'Flutter & Native Apps',
                                'High-Speed Offline Cache',
                                'App Store Deployment',
                              ],
                            ),
                            service(
                              Icons.desktop_windows,
                              Colors.green,
                              'Desktop Application Development',
                              'Enterprise cross-platform desktop POS, billing and system software.',
                              [
                                'Windows, macOS & Linux',
                                'Hardware & Printer POS',
                                'Fast Local DB Integration',
                              ],
                            ),
                            service(
                              Icons.campaign,
                              Colors.orange,
                              'Digital Marketing',
                              'Strategic SEO, targeted marketing campaigns, and data-driven brand acceleration.',
                              [
                                'Search Engine Optimization',
                                'Brand & Growth Campaigns',
                                'Targeted Lead Generation',
                              ],
                            ),
                          ])
                            SizedBox(
                              width: (width - 12 * (columns - 1)) / columns,
                              child: card,
                            ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      panel(
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            line(
                              Icon(
                                Icons.auto_awesome,
                                color: colors.primary,
                                size: 20,
                              ),
                              'SPECIALIZED ENTERPRISE SOFTWARE SUITE & CUSTOM SYSTEMS',
                              theme.textTheme.titleSmall,
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final solution in _solutions.entries)
                                  Chip(
                                    backgroundColor: colors.primaryContainer,
                                    avatar: Icon(
                                      solution.value,
                                      size: 16,
                                      color: colors.onPrimaryContainer,
                                    ),
                                    label: Text(
                                      solution.key,
                                      style: theme.textTheme.labelMedium
                                          ?.copyWith(
                                            color: colors.onPrimaryContainer,
                                          ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      line(
                        Icon(
                          Icons.location_on,
                          size: 16,
                          color: colors.onSurfaceVariant,
                        ),
                        '13, EJM Complex, Opp. RTO office, Kozhiporvilai, Mulagumoodu (PO), Kanyakumari District. Pin - 629167',
                        detail,
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
