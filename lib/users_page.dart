import 'package:material_ui/material_ui.dart';

import 'controller.dart';

class UsersPage extends StatefulWidget {
  const UsersPage({
    required this.controller,
    required this.isEmulator,
    super.key,
  });

  final Controller controller;
  final bool isEmulator;

  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  late final _users = widget.controller.StreamUsers();

  /// Membuka formulir tambah pengguna dan menampilkan konfirmasi saat tersimpan.
  Future<void> _openForm() async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      isDismissible: false,
      enableDrag: false,
      builder: (context) => _UserForm(controller: widget.controller),
    );
    if (saved == true && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Pengguna tersimpan.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(
        leading: Icon(Icons.contacts_outlined, color: colors.primary),
        title: Text('Modul 13', style: theme.textTheme.titleMedium),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 20),
            child: Text(
              widget.isEmulator ? 'Firebase Lokal' : 'Firebase Cloud',
              style: theme.textTheme.labelMedium?.copyWith(
                color: colors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        // StreamBuilder menggambar ulang daftar saat Firestore mengirim data baru.
        child: StreamBuilder<List<ProfilPengguna>>(
          stream: _users,
          builder: (context, snapshot) {
            final users = snapshot.data ?? const <ProfilPengguna>[];
            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Direktori Pengguna',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (snapshot.hasData) ...[
                          const SizedBox(height: 6),
                          Text(
                            '${users.length} pengguna tersimpan',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (users.isEmpty || snapshot.hasError)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 0, 24, 80),
                        child:
                            snapshot.connectionState == ConnectionState.waiting
                            ? const CircularProgressIndicator(
                                semanticsLabel: 'Memuat daftar pengguna',
                              )
                            : Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  CircleAvatar(
                                    radius: 32,
                                    backgroundColor: colors.primaryContainer,
                                    foregroundColor: colors.onPrimaryContainer,
                                    child: Icon(
                                      snapshot.hasError
                                          ? Icons.cloud_off_outlined
                                          : Icons.person_outline_rounded,
                                      size: 30,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    snapshot.hasError
                                        ? 'Daftar gagal dimuat'
                                        : 'Belum ada pengguna',
                                    style: theme.textTheme.titleMedium,
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    snapshot.hasError
                                        ? 'Periksa koneksi dan aturan Firestore.'
                                        : 'Tambahkan pengguna pertama ke direktori.',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 88),
                    sliver: SliverList.separated(
                      itemCount: users.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final user = users[index];
                        return Card.outlined(
                          key: ValueKey(user.id),
                          margin: EdgeInsets.zero,
                          color: colors.surface,
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            leading: CircleAvatar(
                              backgroundColor: colors.primaryContainer,
                              foregroundColor: colors.onPrimaryContainer,
                              child: const Icon(Icons.person_outline_rounded),
                            ),
                            title: Text(
                              user.nama,
                              style: theme.textTheme.titleMedium,
                            ),
                            subtitle: user.catatan.isEmpty
                                ? null
                                : Text(user.catatan),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openForm,
        icon: const Icon(Icons.add),
        label: const Text('Tambah pengguna'),
      ),
    );
  }
}

class _UserForm extends StatefulWidget {
  const _UserForm({required this.controller});

  final Controller controller;

  @override
  State<_UserForm> createState() => _UserFormState();
}

class _UserFormState extends State<_UserForm> {
  final _nama = TextEditingController();
  final _catatan = TextEditingController();
  bool _saving = false;
  String? _namaError;
  String? _error;

  @override
  void dispose() {
    _nama.dispose();
    _catatan.dispose();
    super.dispose();
  }

  /// Memvalidasi isian, menyimpan profil melalui Controller, dan menutup
  /// formulir setelah Firestore mengonfirmasi penyimpanan.
  Future<void> _save() async {
    if (_saving) return;
    final nama = _nama.text.trim();
    if (nama.isEmpty) {
      setState(() {
        _namaError = 'Nama wajib diisi.';
      });
      return;
    }

    setState(() {
      _saving = true;
      _namaError = null;
      _error = null;
    });
    FocusScope.of(context).unfocus();
    try {
      await widget.controller.createUsers(
        nama: nama,
        catatan: _catatan.text.trim(),
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error =
            'Pengguna gagal disimpan. Periksa koneksi dan aturan Firestore.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PopScope(
      canPop: !_saving,
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            24,
            12,
            24,
            24 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Tambah pengguna',
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Tutup formulir',
                    onPressed: _saving
                        ? null
                        : () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _nama,
                enabled: !_saving,
                maxLength: 80,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: 'Nama',
                  errorText: _namaError,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _catatan,
                enabled: !_saving,
                minLines: 2,
                maxLines: 4,
                maxLength: 240,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Catatan (opsional)',
                  alignLabelWithHint: true,
                ),
              ),
              if (_error case final message?) ...[
                const SizedBox(height: 8),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    message,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: Text(_saving ? 'Menyimpan…' : 'Simpan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
