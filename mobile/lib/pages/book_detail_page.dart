import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../config/api_config.dart';
import '../cubits/auth_cubit.dart';
import '../cubits/book_cubit.dart';
import '../cubits/loan_cubit.dart';
import '../models/book.dart';
import '../services/api_service.dart';
import 'book_form_page.dart';

class BookDetailPage extends StatelessWidget {
  const BookDetailPage({super.key, required this.book, required this.api});
  final Book book;
  final ApiService api;
  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthCubit>().state.user;
    final canEdit = ApiConfig.isIkapi
        ? user?.publisherId == book.publisherId
        : user != null;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail buku'),
        actions: [
          if (canEdit)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () async {
                final ok = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(builder: (_) => BookFormPage(book: book)),
                );
                if (ok == true) {
                  await context.read<BookCubit>().load();
                  if (context.mounted) Navigator.pop(context);
                }
              },
            ),
          if (canEdit)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                final yes = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Hapus buku?'),
                    content: Text(book.title),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Batal'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Hapus'),
                      ),
                    ],
                  ),
                );
                if (yes == true) {
                  final ok = await context.read<BookCubit>().delete(book.id);
                  if (context.mounted) {
                    if (ok)
                      Navigator.pop(context);
                    else {
                      final error = context.read<BookCubit>().state.error;
                      if (error != null)
                        ScaffoldMessenger.of(context)
                            .showSnackBar(SnackBar(content: Text(error)));
                    }
                  }
                }
              },
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (book.coverUrl != null)
            Image.network(
              api.coverUri(book.id),
              height: 230,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) =>
                  const Icon(Icons.menu_book, size: 90),
            )
          else
            const Icon(Icons.menu_book, size: 90),
          const SizedBox(height: 20),
          Text(book.title, style: Theme.of(context).textTheme.headlineSmall),
          Text(book.author, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Text(
            ApiConfig.isIkapi
                ? 'Penerbit: ${book.publisher}'
                : 'Penerbit: ${book.publisher}',
          ),
          if (book.year != null) Text('Tahun terbit: ${book.year}'),
          if (book.price != null) Text('Harga: Rp ${book.price}'),
          Text('Stok tersedia: ${book.stock}'),
          if (book.description?.isNotEmpty == true)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(book.description!),
            ),
          if (!ApiConfig.isIkapi)
            Padding(
              padding: const EdgeInsets.only(top: 18),
              child: FilledButton.icon(
                onPressed: user == null
                    ? null
                    : () async {
                        final ok = await context.read<LoanCubit>().borrow(
                          book.id,
                        );
                        if (context.mounted) {
                          final error = context.read<LoanCubit>().state.error;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                ok
                                    ? 'Peminjaman berhasil.'
                                    : error ?? 'Gagal meminjam buku.',
                              ),
                            ),
                          );
                        }
                      },
                icon: const Icon(Icons.bookmark_add_outlined),
                label: const Text('Pinjam buku'),
              ),
            ),
        ],
      ),
    );
  }
}
