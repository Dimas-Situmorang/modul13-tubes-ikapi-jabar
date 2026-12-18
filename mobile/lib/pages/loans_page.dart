import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/auth_cubit.dart';
import '../cubits/loan_cubit.dart';

class LoansPage extends StatelessWidget {
  const LoansPage({super.key});
  @override
  Widget build(BuildContext context) {
    if (context.watch<AuthCubit>().state.user == null)
      return const Center(child: Text('Masuk untuk melihat peminjaman.'));
    return BlocBuilder<LoanCubit, LoanState>(
      builder: (context, state) {
        if (state.loading && state.loans.isEmpty)
          return const Center(child: CircularProgressIndicator());
        if (state.loans.isEmpty)
          return Center(child: Text(state.error ?? 'Belum ada peminjaman.'));
        return RefreshIndicator(
          onRefresh: () => context.read<LoanCubit>().load(),
          child: ListView.builder(
            itemCount: state.loans.length,
            itemBuilder: (context, index) {
              final loan = state.loans[index];
              return ListTile(
                leading: const Icon(Icons.menu_book_outlined),
                title: Text(
                  loan.bookTitle.isEmpty
                      ? 'Buku #${loan.bookId}'
                      : loan.bookTitle,
                ),
                subtitle: Text('${loan.status} · ${loan.borrowedAt}'),
                trailing: PopupMenuButton<String>(
                  onSelected: (value) async {
                    final cubit = context.read<LoanCubit>();
                    final ok = value == 'delete'
                        ? await cubit.delete(loan.id)
                        : await cubit.update(loan.id, 'Dikembalikan');
                    if (!context.mounted) return;
                    final error = context.read<LoanCubit>().state.error;
                    if (!ok && error != null)
                      ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(content: Text(error)));
                  },
                  itemBuilder: (_) => [
                    if (loan.status == 'Dipinjam')
                      const PopupMenuItem(
                        value: 'return',
                        child: Text('Tandai dikembalikan'),
                      ),
                    const PopupMenuItem(value: 'delete', child: Text('Hapus')),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}
