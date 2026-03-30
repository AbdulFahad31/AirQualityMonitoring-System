import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/aqi_viewmodel.dart';

class SearchView extends StatefulWidget {
  const SearchView({Key? key}) : super(key: key);

  @override
  _SearchViewState createState() => _SearchViewState();
}

class _SearchViewState extends State<SearchView> {
  final TextEditingController _searchController = TextEditingController();

  void _performSearch(String query) async {
    if (query.isNotEmpty) {
      await Provider.of<AqiViewModel>(context, listen: false).searchCity(query);
      if (mounted) {
        Navigator.pop(context); // Go back home with new data
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search City'),
      ),
      body: Consumer<AqiViewModel>(
        builder: (context, viewModel, child) {
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Enter city name...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                      },
                    ),
                  ),
                  onSubmitted: _performSearch,
                ),
                const SizedBox(height: 32),
                if (viewModel.isLoading) 
                  const Center(child: CircularProgressIndicator())
                else ...[
                  if (viewModel.recentSearches.isNotEmpty) ...[
                    const Text(
                      'Recent Searches',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: ListView.builder(
                        itemCount: viewModel.recentSearches.length,
                        itemBuilder: (context, index) {
                          final city = viewModel.recentSearches[index];
                          return ListTile(
                            leading: const Icon(Icons.history),
                            title: Text(city),
                            onTap: () {
                              _searchController.text = city;
                              _performSearch(city);
                            },
                          );
                        },
                      ),
                    ),
                  ] else
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.only(top: 32),
                        child: Text('No recent searches'),
                      ),
                    ),
                ]
              ],
            ),
          );
        },
      ),
    );
  }
}
