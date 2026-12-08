import 'package:material_ui/material_ui.dart';

import '../../configs/app_colors.dart';
import '../../configs/app_constants.dart';
import '../../configs/formatters.dart';
import '../../configs/kenya_counties.dart';

Future<String?> showCountyPicker(BuildContext context, String? current) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.cream,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _CountySheet(current: current),
  );
}

class _CountySheet extends StatefulWidget {
  final String? current;
  const _CountySheet({required this.current});

  @override
  State<_CountySheet> createState() => _CountySheetState();
}

class _CountySheetState extends State<_CountySheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final matches = kenyaCounties
        .where((c) => c.toLowerCase().contains(_query.toLowerCase().trim()))
        .toList();

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.75,
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.black26,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Event county',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Free in ${AppConstants.homeCounty}. ${formatKes(AppConstants.transportFee)} transport anywhere else.',
                  style: const TextStyle(color: AppColors.grey, fontSize: 13),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: TextField(
                decoration: const InputDecoration(
                  hintText: 'Search county',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
            Expanded(
              child: matches.isEmpty
                  ? const Center(
                      child: Text(
                        'No county found',
                        style: TextStyle(color: AppColors.grey),
                      ),
                    )
                  : ListView.builder(
                      itemCount: matches.length,
                      itemBuilder: (_, i) {
                        final c = matches[i];
                        final isHome = c == AppConstants.homeCounty;
                        return ListTile(
                          title: Text(
                            c,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            isHome
                                ? 'No transport charge'
                                : 'Transport ${formatKes(AppConstants.transportFee)}',
                            style: TextStyle(
                              color: isHome
                                  ? AppColors.success
                                  : AppColors.grey,
                              fontSize: 12.5,
                            ),
                          ),
                          trailing: c == widget.current
                              ? const Icon(
                                  Icons.check_circle,
                                  color: AppColors.orange,
                                )
                              : null,
                          onTap: () => Navigator.pop(context, c),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
