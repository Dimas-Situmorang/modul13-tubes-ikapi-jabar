import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/publisher_cubit.dart';
import '../models/publisher.dart';

class PublisherFormPage extends StatefulWidget {
  const PublisherFormPage({super.key, this.publisher});
  final Publisher? publisher;
  @override
  State<PublisherFormPage> createState() => _PublisherFormPageState();
}

class _PublisherFormPageState extends State<PublisherFormPage> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name, _city, _description;
  bool _saving = false;
  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.publisher?.name ?? '');
    _city = TextEditingController(text: widget.publisher?.city ?? 'Bandung');
    _description = TextEditingController(
      text: widget.publisher?.description ?? '',
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _city.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final ok = await context.read<PublisherCubit>().save({
      'nama': _name.text.trim(),
      'kota': _city.text.trim(),
      'deskripsi': _description.text.trim(),
    }, id: widget.publisher?.id);
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context, true);
    } else {
      setState(() => _saving = false);
      final error = context.read<PublisherCubit>().state.error;
      if (error != null)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.publisher == null ? 'Tambah penerbit' : 'Ubah profil penerbit',
      ),
    ),
    body: Padding(
      padding: const EdgeInsets.all(18),
      child: Form(
        key: _form,
        child: Column(
          children: [
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(
                labelText: 'Nama penerbit',
                border: OutlineInputBorder(),
              ),
              validator: (v) => v == null || v.isEmpty ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _city,
              decoration: const InputDecoration(
                labelText: 'Kota',
                border: OutlineInputBorder(),
              ),
              validator: (v) => v == null || v.isEmpty ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _description,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Deskripsi',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(_saving ? 'Menyimpan...' : 'Simpan'),
            ),
          ],
        ),
      ),
    ),
  );
}
