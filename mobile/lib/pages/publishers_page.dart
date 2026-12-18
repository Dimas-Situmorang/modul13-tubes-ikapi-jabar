import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/auth_cubit.dart';
import '../cubits/book_cubit.dart';
import '../cubits/publisher_cubit.dart';
import '../models/publisher.dart';
import 'publisher_form_page.dart';

class PublishersPage extends StatelessWidget {
  const PublishersPage({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<PublisherCubit, PublisherState>(
        builder: (context, state) {
          final user = context.watch<AuthCubit>().state.user;
          if (state.loading && state.items.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          return Column(
            children: [
              if (state.error != null)
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(
                    state.error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              Expanded(
                child: state.items.isEmpty
                    ? const Center(child: Text('Belum ada penerbit.'))
                    : RefreshIndicator(
                        onRefresh: () => context.read<PublisherCubit>().load(),
                        child: ListView.builder(
                          itemCount: state.items.length,
                          itemBuilder: (context, index) => _publisherCard(
                            context,
                            state.items[index],
                            user?.publisherId == state.items[index].id,
                          ),
                        ),
                      ),
              ),
              if (user != null && user.publisherId == null)
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: FilledButton.icon(
                    onPressed: () async {
                      final saved = await Navigator.push<bool>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const PublisherFormPage(),
                        ),
                      );
                      if (saved == true && context.mounted) {
                        await context.read<PublisherCubit>().load();
                        await context.read<AuthCubit>().bootstrap();
                      }
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Daftarkan penerbit'),
                  ),
                ),
            ],
          );
        },
      );

  Widget _publisherCard(
    BuildContext context,
    Publisher publisher,
    bool own,
  ) => Card(
    margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
    child: ListTile(
      leading: const CircleAvatar(child: Icon(Icons.storefront_outlined)),
      title: Text(publisher.name),
      subtitle: Text('${publisher.city} · ${publisher.bookCount} buku'),
      onTap: () => showModalBottomSheet<void>(
        context: context,
        builder: (sheetContext) {
          final related = context
              .read<BookCubit>()
              .state
              .books
              .where((book) => book.publisherId == publisher.id)
              .map((book) => book.title)
              .join(', ');
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    publisher.name,
                    style: Theme.of(sheetContext).textTheme.titleLarge,
                  ),
                  Text(publisher.city),
                  Text(publisher.description),
                  const SizedBox(height: 8),
                  Text(
                    'Buku terkait: ${related.isEmpty ? 'Belum ada buku' : related}',
                  ),
                ],
              ),
            ),
          );
        },
      ),
      trailing: own
          ? PopupMenuButton<String>(
              onSelected: (value) async {
                if (value == 'edit') {
                  final saved = await Navigator.push<bool>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PublisherFormPage(publisher: publisher),
                    ),
                  );
                  if (saved == true && context.mounted)
                    await context.read<PublisherCubit>().load();
                } else {
                  final sure = await showDialog<bool>(
                    context: context,
                    builder: (dialogContext) => AlertDialog(
                      title: const Text('Hapus penerbit?'),
                      content: const Text(
                        'Penerbit yang masih memiliki buku tidak dapat dihapus.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(dialogContext, false),
                          child: const Text('Batal'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(dialogContext, true),
                          child: const Text('Hapus'),
                        ),
                      ],
                    ),
                  );
                  if (sure == true) {
                    final ok = await context.read<PublisherCubit>().delete(
                      publisher.id,
                    );
                    if (!ok && context.mounted) {
                      final error = context.read<PublisherCubit>().state.error;
                      if (error != null)
                        ScaffoldMessenger.of(context)
                            .showSnackBar(SnackBar(content: Text(error)));
                    }
                  }
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'edit', child: Text('Ubah')),
                PopupMenuItem(value: 'delete', child: Text('Hapus')),
              ],
            )
          : null,
    ),
  );
}
