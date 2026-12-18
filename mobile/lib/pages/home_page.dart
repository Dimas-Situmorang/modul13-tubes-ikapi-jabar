import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../config/api_config.dart';
import '../cubits/auth_cubit.dart';
import '../cubits/book_cubit.dart';
import '../cubits/connectivity_cubit.dart';
import '../cubits/loan_cubit.dart';
import '../cubits/publisher_cubit.dart';
import '../cubits/theme_cubit.dart';
import '../data/local_db.dart';
import '../models/book.dart';
import '../services/api_service.dart';
import 'auth_page.dart';
import 'book_detail_page.dart';
import 'book_form_page.dart';
import 'loans_page.dart';
import 'publishers_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.api, required this.db});
  final ApiService api;
  final LocalDb? db;
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tab = 0;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.read<ConnectivityCubit>().start();
      await context.read<ThemeCubit>().load();
      await context.read<AuthCubit>().bootstrap();
      if (!mounted) return;
      context.read<BookCubit>().load();
      if (ApiConfig.isIkapi) {
        context.read<PublisherCubit>().load();
      } else {
        context.read<LoanCubit>().load();
      }
    });
  }

  bool _canCreateBook() {
    final user = context.watch<AuthCubit>().state.user;
    return ApiConfig.isIkapi ? user?.publisherId != null : user != null;
  }

  @override
  Widget build(BuildContext context) => BlocListener<ConnectivityCubit, bool>(
    listener: (context, online) {
      if (!online) return;
      context.read<BookCubit>().load();
      if (ApiConfig.isIkapi) {
        context.read<PublisherCubit>().load();
      } else if (context.read<AuthCubit>().state.user != null) {
        context.read<LoanCubit>().load();
      }
    },
    child: Scaffold(
      appBar: AppBar(
        title: Text(ApiConfig.appTitle),
        actions: [
          if (ApiConfig.offlineFirst)
            IconButton(
              tooltip: 'Mode terang/gelap',
              onPressed: () => context.read<ThemeCubit>().toggle(),
              icon: Icon(
                Theme.of(context).brightness == Brightness.dark
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined,
              ),
            ),
          BlocBuilder<AuthCubit, AuthState>(
            builder: (context, state) => state.user == null
                ? IconButton(
                    tooltip: 'Masuk',
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AuthPage()),
                    ),
                    icon: const Icon(Icons.login),
                  )
                : PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'logout') context.read<AuthCubit>().logout();
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: 'account',
                        enabled: false,
                        child: Text(state.user!.name),
                      ),
                      const PopupMenuItem(
                        value: 'logout',
                        child: Text('Keluar'),
                      ),
                    ],
                    child: const Padding(
                      padding: EdgeInsets.all(12),
                      child: Icon(Icons.account_circle_outlined),
                    ),
                  ),
          ),
        ],
      ),
      body: Column(
        children: [
          if (ApiConfig.offlineFirst) _OfflineBanner(db: widget.db),
          Expanded(
            child: IndexedStack(
              index: _tab,
              children: [
                _BookList(
                  onOpen: (book) => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BookDetailPage(book: book, api: widget.api),
                    ),
                  ),
                ),
                ApiConfig.isIkapi ? const PublishersPage() : const LoansPage(),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: _tab == 0 && _canCreateBook()
          ? FloatingActionButton.extended(
              onPressed: () async {
                final saved = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(builder: (_) => const BookFormPage()),
                );
                if (saved == true && context.mounted)
                  context.read<BookCubit>().load();
              },
              icon: const Icon(Icons.add),
              label: const Text('Tambah buku'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            label: 'Buku',
          ),
          NavigationDestination(
            icon: Icon(
              ApiConfig.isIkapi
                  ? Icons.storefront_outlined
                  : Icons.assignment_outlined,
            ),
            label: ApiConfig.isIkapi ? 'Penerbit' : 'Peminjaman',
          ),
        ],
      ),
    ),
  );
}

class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner({required this.db});
  final LocalDb? db;
  @override
  Widget build(BuildContext context) => BlocBuilder<ConnectivityCubit, bool>(
    builder: (context, online) => Container(
      width: double.infinity,
      color: online
          ? Theme.of(context).colorScheme.surfaceContainerHighest
          : Theme.of(context).colorScheme.errorContainer,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      child: Row(
        children: [
          Icon(
            online ? Icons.cloud_done_outlined : Icons.cloud_off_outlined,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              online
                  ? 'Online · sinkronisasi aktif'
                  : 'Offline · menampilkan cache lokal',
            ),
          ),
          if (db != null)
            BlocBuilder<BookCubit, BookState>(
              builder: (context, _) => FutureBuilder<String?>(
                future: db!.getSetting('last_sync'),
                builder: (context, snapshot) => Text(
                  snapshot.data == null
                      ? ''
                      : 'Sync ${snapshot.data!.substring(0, 16).replaceFirst('T', ' ')}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

class _BookList extends StatelessWidget {
  const _BookList({required this.onOpen});
  final ValueChanged<Book> onOpen;
  @override
  Widget build(BuildContext context) => BlocBuilder<BookCubit, BookState>(
    builder: (context, state) {
      if (state.loading && state.books.isEmpty)
        return const Center(child: CircularProgressIndicator());
      if (state.books.isEmpty)
        return Center(child: Text(state.error ?? 'Belum ada buku.'));
      return RefreshIndicator(
        onRefresh: () => context.read<BookCubit>().load(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 90),
          children: [
            ...state.books.map(
              (book) => Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  leading: CircleAvatar(
                    child: Text(
                      book.title.isNotEmpty ? book.title[0].toUpperCase() : 'B',
                    ),
                  ),
                  title: Text(
                    book.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    '${book.author} · ${ApiConfig.isIkapi ? book.publisher : 'Stok ${book.stock}'}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => onOpen(book),
                ),
              ),
            ),
            if (state.offline)
              const Padding(
                padding: EdgeInsets.all(12),
                child: Text('Data ditampilkan dari cache SQLite.'),
              ),
          ],
        ),
      );
    },
  );
}
