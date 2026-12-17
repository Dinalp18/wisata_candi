import 'package:flutter/material.dart';
import 'package:wisata_candi/data/candi_data.dart';
import 'package:wisata_candi/data/user_session.dart';
import 'package:wisata_candi/models/candi.dart';
import 'package:wisata_candi/screens/detrial_screen.dart';
import 'package:wisata_candi/widget/candi_image.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Candi> _filteredCandi = List<Candi>.from(candiList);
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_filterCandi);
  }

  void _filterCandi() {
    final query = _searchController.text.trim().toLowerCase();
    setState(() {
      _searchQuery = _searchController.text;
      if (query.isEmpty) {
        _filteredCandi = List<Candi>.from(candiList);
      } else {
        _filteredCandi = candiList.where((candi) {
          return candi.name.toLowerCase().contains(query) ||
              candi.location.toLowerCase().contains(query) ||
              candi.type.toLowerCase().contains(query);
        }).toList();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pencarian Candi'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: Colors.deepPurple.shade50,
              ),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Cari nama, lokasi, atau tipe candi...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    transitionBuilder: (child, animation) =>
                        ScaleTransition(scale: animation, child: child),
                    child: _searchQuery.isNotEmpty
                        ? IconButton(
                            key: const ValueKey('clear_button'),
                            icon: const Icon(Icons.clear),
                            onPressed: () => _searchController.clear(),
                            tooltip: 'Hapus pencarian',
                          )
                        : const SizedBox.shrink(key: ValueKey('empty_clear')),
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: UserSession.instance,
              builder: (context, _) {
                return AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: _filteredCandi.isEmpty
                      ? Center(
                          key: ValueKey('empty_$_searchQuery'),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.search_off,
                                size: 56,
                                color: Colors.deepPurple.shade200,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Candi "$_searchQuery" tidak ditemukan',
                                style: TextStyle(
                                  fontSize: 15,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          key: const ValueKey('search_results'),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _filteredCandi.length,
                          itemBuilder: (context, index) {
                            final candi = _filteredCandi[index];
                            return TweenAnimationBuilder<double>(
                              key: ValueKey(candi.name),
                              tween: Tween(begin: 0, end: 1),
                              duration: Duration(
                                milliseconds: 250 + (index.clamp(0, 6) * 50),
                              ),
                              curve: Curves.easeOutCubic,
                              builder: (context, value, child) {
                                return Opacity(
                                  opacity: value,
                                  child: Transform.translate(
                                    offset: Offset(0, 16 * (1 - value)),
                                    child: child,
                                  ),
                                );
                              },
                              child: Card(
                                margin: const EdgeInsets.only(bottom: 10),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(12),
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            DetailScreen(candi: candi),
                                      ),
                                    );
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.all(10),
                                    child: Row(
                                      children: [
                                        Hero(
                                          tag: candi.imageAsset,
                                          child: CandiImage(
                                            imageUrl: candi.imageAsset,
                                            width: 88,
                                            height: 88,
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                candi.name,
                                                style: const TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                candi.location,
                                                style: TextStyle(
                                                  fontSize: 13,
                                                  color: Colors.grey.shade700,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                candi.type,
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.deepPurple,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        if (candi.isFavorite)
                                          const Icon(
                                            Icons.favorite,
                                            color: Colors.red,
                                            size: 20,
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
