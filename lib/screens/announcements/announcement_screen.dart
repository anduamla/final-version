import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mobile_app/providers/announcement_provider.dart';
import 'package:mobile_app/providers/user_provider.dart';
import 'package:mobile_app/theme/app_colors.dart';
import 'package:mobile_app/l10n/app_localizations.dart';

class AnnouncementScreen extends StatefulWidget {
  final bool showAppBar;
  const AnnouncementScreen({super.key, this.showAppBar = true});

  @override
  State<AnnouncementScreen> createState() => _AnnouncementScreenState();
}

class _AnnouncementScreenState extends State<AnnouncementScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = Provider.of<UserProvider>(
        context,
        listen: false,
      ).currentUser;
      if (user != null) {
        Provider.of<AnnouncementProvider>(
          context,
          listen: false,
        ).fetchAnnouncements(user.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final announcementProvider = Provider.of<AnnouncementProvider>(context);
    final user = Provider.of<UserProvider>(context).currentUser;

    return Scaffold(
      appBar: widget.showAppBar
          ? AppBar(
              title: Text(l10n.announcements),
              backgroundColor: const Color.fromARGB(255, 83, 98, 230),
              foregroundColor: Colors.black,
            )
          : null,
      body: announcementProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : announcementProvider.announcements.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.campaign_outlined,
                    size: 64,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.noDataPosted,
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: announcementProvider.announcements.length,
              itemBuilder: (context, index) {
                final announcement = announcementProvider.announcements[index];
                final bool isNew =
                    announcement['is_seen'] == 0 ||
                    announcement['is_seen'] == false ||
                    announcement['is_seen'] == "0";

                return Card(
                  elevation: 2,
                  margin: const EdgeInsets.only(bottom: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: isNew
                        ? const BorderSide(
                            color: AppColors.primaryGreen,
                            width: 1,
                          )
                        : BorderSide.none,
                  ),
                  child: InkWell(
                    onTap: () {
                      if (isNew && user != null) {
                        announcementProvider.markAsSeen(
                          user.id,
                          int.parse(announcement['id'].toString()),
                        );
                      }
                      _showAnnouncementDialog(context, announcement);
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.campaign,
                                    color: AppColors.primaryGreen,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'System Announcement',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: isNew
                                          ? AppColors.primaryGreen
                                          : Colors.black87,
                                    ),
                                  ),
                                ],
                              ),
                              if (isNew)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryGreen,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Text(
                                    'NEW',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            announcement['message'] ?? '',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 14),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            announcement['created_at'] != null
                                ? announcement['created_at']
                                      .toString()
                                      .substring(0, 16)
                                : '',
                            style: TextStyle(
                              color: Colors.grey[500],
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }

  void _showAnnouncementDialog(
    BuildContext context,
    Map<String, dynamic> announcement,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.campaign, color: AppColors.primaryGreen),
            SizedBox(width: 8),
            Text('Announcement'),
          ],
        ),
        content: SingleChildScrollView(
          child: Text(announcement['message'] ?? ''),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}





