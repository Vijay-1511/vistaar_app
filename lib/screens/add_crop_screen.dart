import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/crop_provider.dart';

class AddCropScreen extends ConsumerStatefulWidget {
  static const routeName = '/add-crop';
  const AddCropScreen({super.key});

  @override
  ConsumerState<AddCropScreen> createState() => _AddCropScreenState();
}

class _AddCropScreenState extends ConsumerState<AddCropScreen> {
  final _nameCtrl = TextEditingController();
  final _typeCtrl = TextEditingController();
  final _seasonCtrl = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _typeCtrl.dispose();
    _seasonCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter crop name')));
      return;
    }
    setState(() => _loading = true);
    try {
      await ref.read(cropProvider.notifier).addCrop({
        'name': name,
        'type': _typeCtrl.text.trim(),
        'season': _seasonCtrl.text.trim(),
      });
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Crop added')));
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Crop')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          elevation: 4,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Crop name', border: OutlineInputBorder())),
                const SizedBox(height: 10),
                TextField(controller: _typeCtrl, decoration: const InputDecoration(labelText: 'Type (e.g. Vegetable, Fruit)', border: OutlineInputBorder())),
                const SizedBox(height: 10),
                TextField(controller: _seasonCtrl, decoration: const InputDecoration(labelText: 'Season', border: OutlineInputBorder())),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _loading ? null : _save,
                    child: _loading ? const CircularProgressIndicator(color: Colors.white) : const Text('Save Crop'),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
