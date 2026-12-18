import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../config/api_config.dart';
import '../cubits/book_cubit.dart';
import '../models/book.dart';

class BookFormPage extends StatefulWidget {
  const BookFormPage({super.key, this.book});
  final Book? book;
  @override
  State<BookFormPage> createState() => _BookFormPageState();
}

class _BookFormPageState extends State<BookFormPage> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _title,
      _author,
      _publisher,
      _year,
      _price,
      _stock,
      _description;
  String? _file;
  bool _saving = false;
  @override
  void initState() {
    super.initState();
    final b = widget.book;
    _title = TextEditingController(text: b?.title ?? '');
    _author = TextEditingController(text: b?.author ?? '');
    _publisher = TextEditingController(text: b?.publisher ?? '');
    _year = TextEditingController(text: b?.year?.toString() ?? '2026');
    _price = TextEditingController(text: b?.price?.toString() ?? '');
    _stock = TextEditingController(text: b?.stock.toString() ?? '1');
    _description = TextEditingController(text: b?.description ?? '');
  }

  @override
  void dispose() {
    for (final c in [
      _title,
      _author,
      _publisher,
      _year,
      _price,
      _stock,
      _description,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'Wajib diisi' : null;
  String? _number(String? value) =>
      int.tryParse(value ?? '') == null ? 'Masukkan angka yang valid' : null;
  Future<void> _chooseCover() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (picked != null) setState(() => _file = picked.path);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final fields = ApiConfig.isIkapi
        ? {
            'title': _title.text.trim(),
            'author_name': _author.text.trim(),
            'description': _description.text.trim(),
            'price': _price.text.trim(),
            'stock': _stock.text.trim(),
          }
        : {
            'judul': _title.text.trim(),
            'penulis': _author.text.trim(),
            'penerbit': _publisher.text.trim(),
            'tahun_terbit': _year.text.trim(),
            'stok': _stock.text.trim(),
          };
    final ok = await context.read<BookCubit>().save(
      fields,
      filePath: _file,
      id: widget.book?.id,
    );
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context, true);
    } else {
      setState(() => _saving = false);
    }
  }

  List<Widget> _fields() {
    final fields = <Widget>[
      TextFormField(
        controller: _title,
        decoration: const InputDecoration(
          labelText: 'Judul buku',
          border: OutlineInputBorder(),
        ),
        validator: _required,
      ),
      const SizedBox(height: 12),
      TextFormField(
        controller: _author,
        decoration: const InputDecoration(
          labelText: 'Penulis',
          border: OutlineInputBorder(),
        ),
        validator: _required,
      ),
      const SizedBox(height: 12),
    ];
    if (ApiConfig.isIkapi) {
      fields.addAll([
        TextFormField(
          controller: _description,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Deskripsi',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _price,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Harga (rupiah)',
            border: OutlineInputBorder(),
          ),
          validator: _number,
        ),
        const SizedBox(height: 12),
      ]);
    } else {
      fields.addAll([
        TextFormField(
          controller: _publisher,
          decoration: const InputDecoration(
            labelText: 'Penerbit',
            border: OutlineInputBorder(),
          ),
          validator: _required,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _year,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Tahun terbit',
            border: OutlineInputBorder(),
          ),
          validator: _number,
        ),
        const SizedBox(height: 12),
      ]);
    }
    fields.addAll([
      TextFormField(
        controller: _stock,
        keyboardType: TextInputType.number,
        decoration: const InputDecoration(
          labelText: 'Stok',
          border: OutlineInputBorder(),
        ),
        validator: _number,
      ),
      const SizedBox(height: 14),
      OutlinedButton.icon(
        onPressed: _chooseCover,
        icon: const Icon(Icons.image_outlined),
        label: const Text('Pilih sampul JPG/PNG (maks. 2 MB)'),
      ),
    ]);
    if (_file != null)
      fields.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Image.file(File(_file!), height: 160, fit: BoxFit.contain),
        ),
      );
    fields.add(const SizedBox(height: 12));
    fields.add(
      FilledButton(
        onPressed: _saving ? null : _save,
        child: _saving
            ? const CircularProgressIndicator()
            : Text(widget.book == null ? 'Simpan buku' : 'Simpan perubahan'),
      ),
    );
    return fields;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.book == null ? 'Tambah buku' : 'Ubah buku'),
    ),
    body: BlocListener<BookCubit, BookState>(
      listener: (context, state) {
        if (state.error != null && _saving) {
          setState(() => _saving = false);
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.error!)));
        }
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: _fields(),
          ),
        ),
      ),
    ),
  );
}
