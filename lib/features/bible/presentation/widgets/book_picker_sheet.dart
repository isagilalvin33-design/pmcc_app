import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/pmcc_colors.dart';
import '../../../../core/theme/pmcc_theme.dart';
import '../../data/bible_database_helper.dart';
import '../../domain/models/bible_book.dart';
import '../providers/bible_providers.dart';

class BookPickerSheet extends ConsumerStatefulWidget {
  const BookPickerSheet({super.key});

  @override
  ConsumerState<BookPickerSheet> createState() => _BookPickerSheetState();
}

class _BookPickerSheetState extends ConsumerState<BookPickerSheet>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Widget _buildBookGrid(List<BibleBook> books) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (books.isEmpty) {
      return Center(
        child: Text('No Bible books found matching query.', style: TextStyle(color: isDark ? PMCCColors.textDarkMuted : PMCCColors.textSecondary)),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: books.length,
      itemBuilder: (context, index) {
        final book = books[index];
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 5),
          color: isDark ? PMCCColors.darkCard : PMCCColors.cleanWhite,
          shape: RoundedRectangleBorder(
            borderRadius: PMCCCorners.cardRadius,
            side: BorderSide(
              color: isDark ? PMCCColors.borderDark : PMCCColors.borderLight,
              width: 1,
            ),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            leading: CircleAvatar(
              backgroundColor: isDark
                  ? PMCCColors.deepAubergine
                  : (book.testament == 'OT' ? PMCCColors.softLavender : PMCCColors.paleLavender),
              child: Text(
                book.abbreviation,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: isDark ? PMCCColors.warmGold : PMCCColors.brandPurple,
                ),
              ),
            ),
            title: Text(
              book.name,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: isDark ? PMCCColors.textDarkPrimary : PMCCColors.textPrimary),
            ),
            subtitle: Text(
              '${book.category} • ${book.totalChapters} Chapters',
              style: TextStyle(fontSize: 12, color: isDark ? PMCCColors.textDarkMuted : PMCCColors.textSecondary),
            ),
            trailing: Icon(Icons.arrow_forward_ios_rounded, size: 14, color: isDark ? PMCCColors.softLavender : PMCCColors.brandPurple),
            onTap: () {
              ref.read(selectedBookProvider.notifier).state = book;
              ref.read(selectedChapterProvider.notifier).state = 1;
              ref.read(selectedVersesProvider.notifier).state = {};
              ref.read(userHistoryProvider.notifier).addHistory(book, 1);
              Navigator.pop(context);
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final otBooks = BibleDatabaseHelper.instance.getBooks(testament: 'OT', query: _searchQuery);
    final ntBooks = BibleDatabaseHelper.instance.getBooks(testament: 'NT', query: _searchQuery);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: isDark ? PMCCColors.darkSurface : PMCCColors.cleanWhite,
            borderRadius: PMCCCorners.sheetRadius,
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.4),
                  borderRadius: PMCCCorners.badgeRadius,
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Icon(Icons.menu_book_rounded, color: isDark ? PMCCColors.warmGold : PMCCColors.brandPurple),
                    const SizedBox(width: 8),
                    Text(
                      'Select Bible Book',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: isDark ? PMCCColors.textDarkPrimary : PMCCColors.textPrimary,
                          ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: Icon(Icons.close_rounded, color: isDark ? PMCCColors.cleanWhite : PMCCColors.textPrimary),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Search input
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  controller: _searchController,
                  style: TextStyle(color: isDark ? PMCCColors.textDarkPrimary : PMCCColors.textPrimary),
                  onChanged: (val) {
                    setState(() => _searchQuery = val);
                  },
                  decoration: InputDecoration(
                    hintText: 'Search 66 Books (e.g., Genesis, John)...',
                    hintStyle: TextStyle(color: isDark ? PMCCColors.textDarkMuted : PMCCColors.textSecondary),
                    prefixIcon: Icon(Icons.search_rounded, color: PMCCColors.brandPurple),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: Icon(Icons.clear_rounded, color: isDark ? PMCCColors.cleanWhite : PMCCColors.textPrimary),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: isDark ? PMCCColors.darkCard : PMCCColors.lightBackground,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    border: OutlineInputBorder(
                      borderRadius: PMCCCorners.inputRadius,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: PMCCCorners.inputRadius,
                      borderSide: BorderSide(color: isDark ? PMCCColors.borderDark : PMCCColors.borderLight, width: 1),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Old Testament / New Testament Tabs
              TabBar(
                controller: _tabController,
                indicatorColor: isDark ? PMCCColors.warmGold : PMCCColors.brandPurple,
                labelColor: isDark ? PMCCColors.warmGold : PMCCColors.brandPurple,
                unselectedLabelColor: isDark ? PMCCColors.textDarkMuted : PMCCColors.textSecondary,
                labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                tabs: [
                  Tab(text: 'Old Testament (${otBooks.length})'),
                  Tab(text: 'New Testament (${ntBooks.length})'),
                ],
              ),

              // Tab Views
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildBookGrid(otBooks),
                    _buildBookGrid(ntBooks),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
