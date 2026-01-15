import 'package:flutter/material.dart';
import '../../../core/api_service.dart';
import 'package:dio/dio.dart';
import '../../../shared/models/category_model.dart';

class ManageCategoryPage extends StatefulWidget {
  const ManageCategoryPage({super.key});
  @override
  State<ManageCategoryPage> createState() => _ManageCategoryPageState();
}
class _ManageCategoryPageState extends State<ManageCategoryPage> {
  List<Category> categories = [];
  final TextEditingController controller = TextEditingController();
  bool _loading = false;
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
  @override
  void initState() {
    super.initState();
    fetchCategories();
  }
  Future<void> fetchCategories() async {
    setState(() { _loading = true; });
    try {
      final data = await ApiService.getList("api/categories");
      final List<Category> parsed = [];
      for (var e in data) {
        try {
          parsed.add(Category.fromJson(e));
        } catch (err) {
          // skip malformed item
        }
      }
      setState(() => categories = parsed);
    } catch (e) {
      String msg = e.toString();
      if (e is DioException) {
        final req = e.requestOptions;
        final uri = req.uri;
        final code = e.response?.statusCode;
        final body = e.response?.data;
        msg = 'Request ${req.method} $uri failed: status=$code body=$body';
      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to load categories: $msg')));
    } finally {
      setState(() { _loading = false; });
    }
  }
  Future<void> addCategory() async {
    final name = controller.text.trim();
    if (name.isEmpty) return;
    setState(() { _loading = true; });
    try {
      await ApiService.post("api/categories", {"name": name});
      controller.clear();
      await fetchCategories();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Category added')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Add failed: $e')));
    } finally {
      setState(() { _loading = false; });
    }
  }
  Future<void> deleteCategory(String id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm delete'),
        content: const Text('Are you sure you want to delete this category?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok != true) return;
    setState(() { _loading = true; });
    try {
      await ApiService.delete("api/categories/$id");
      await fetchCategories();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Category deleted')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Delete failed: $e')));
    } finally {
      setState(() { _loading = false; });
    }
  }
  Future<void> editCategory(String id, String currentName) async {
    final TextEditingController editController = TextEditingController(text: currentName);
    final result = await showDialog<String?>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit category'),
        content: TextField(controller: editController, decoration: const InputDecoration(labelText: 'Name')),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(null), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.of(ctx).pop(editController.text.trim()), child: const Text('Save')),
        ],
      ),
    );
    if (result == null || result.isEmpty) return;
    setState(() { _loading = true; });
    try {
      await ApiService.put('api/categories/$id', {'name': result});
      await fetchCategories();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Category updated')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Update failed: $e')));
    } finally {
      setState(() { _loading = false; });
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Manage Categories")),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: controller,
                          decoration: const InputDecoration(labelText: "Category name"),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add),
                        onPressed: addCategory,
                        tooltip: 'Add category',
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: fetchCategories,
                    child: categories.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: [
                              SizedBox(
                                height: MediaQuery.of(context).size.height * 0.5,
                                child: const Center(child: Text('No categories yet')),
                              )
                            ],
                          )
                        : ListView.builder(
                            itemCount: categories.length,
                            itemBuilder: (_, i) {
                              final cat = categories[i];
                              return ListTile(
                                leading: CircleAvatar(
                                  child: Text(cat.name.isNotEmpty ? cat.name[0].toUpperCase() : '?'),
                                ),
                                title: Text(cat.name),
                              
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit),
                                      onPressed: () => editCategory(cat.id, cat.name),
                                      tooltip: 'Edit',
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete),
                                      onPressed: () => deleteCategory(cat.id),
                                      tooltip: 'Delete',
                                    ),
                                  ],
                                ),
                                onTap: () => editCategory(cat.id, cat.name),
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
