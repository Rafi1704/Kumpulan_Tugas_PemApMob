import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';

import 'l10n/app_localizations.dart';
import 'savings.dart';

void main() => runApp(const SavingsApp());

extension SavingsStrings on BuildContext {
  AppLocalizations get strings => AppLocalizations.of(this)!;

  String rupiah(int amount) => NumberFormat.currency(
    locale: Localizations.localeOf(this).toLanguageTag(),
    symbol: 'Rp ',
    decimalDigits: 0,
  ).format(amount);
}

class SavingsApp extends StatefulWidget {
  const SavingsApp({super.key, this.repository});

  final SavingsRepository? repository;

  @override
  State<SavingsApp> createState() => _SavingsAppState();
}

class _SavingsAppState extends State<SavingsApp> {
  late final _repository = widget.repository ?? SavingsRepository();
  final _settings = ValueNotifier((locale: const Locale('en'), dark: false));

  @override
  void dispose() {
    _settings.dispose();
    if (widget.repository == null) _repository.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: _settings,
      builder: (context, settings, _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        onGenerateTitle: (context) => context.strings.appTitle,
        locale: settings.locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: _theme(Brightness.light),
        darkTheme: _theme(Brightness.dark),
        themeMode: settings.dark ? ThemeMode.dark : ThemeMode.light,
        home: const WelcomePage(),
        routes: {
          '/savings': (_) => SavingsPage(
            repository: _repository,
            changeLanguage: (locale) {
              _settings.value = (locale: locale, dark: _settings.value.dark);
            },
            toggleTheme: (dark) {
              _settings.value = (locale: _settings.value.locale, dark: dark);
            },
          ),
        },
      ),
    );
  }

  ThemeData _theme(Brightness brightness) => ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.deepPurple,
      brightness: brightness,
    ),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
    ),
  );
}

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 46,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  foregroundColor: theme.colorScheme.onPrimaryContainer,
                  child: const Icon(Icons.savings_outlined, size: 48),
                ),
                const SizedBox(height: 24),
                Text(
                  strings.appTitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                const Text('NIM $studentId'),
                const SizedBox(height: 28),
                FilledButton.icon(
                  onPressed: () =>
                      Navigator.pushReplacementNamed(context, '/savings'),
                  icon: const Icon(Icons.arrow_forward),
                  label: Text(strings.start),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SavingsPage extends StatefulWidget {
  const SavingsPage({
    super.key,
    required this.repository,
    required this.toggleTheme,
    required this.changeLanguage,
  });

  final SavingsRepository repository;
  final ValueChanged<bool> toggleTheme;
  final ValueChanged<Locale> changeLanguage;

  @override
  State<SavingsPage> createState() => _SavingsPageState();
}

class _SavingsPageState extends State<SavingsPage> {
  List<SavingEntry> _entries = [];
  int _tab = 0;
  bool _loading = true;
  bool _loadFailed = false;
  bool _deleting = false;

  int get _total => totalSavings(_entries);

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadFailed = false;
    });
    try {
      final entries = await widget.repository.load();
      if (mounted) setState(() => _entries = entries);
    } catch (_) {
      if (mounted) setState(() => _loadFailed = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _notify(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _delete(SavingEntry entry) async {
    final strings = context.strings;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.deletePrompt),
        content: Text(entry.goalTitle),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(strings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(strings.delete),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true || _deleting) return;

    setState(() => _deleting = true);
    try {
      final updated = await widget.repository.delete(_entries, entry.id);
      if (!mounted) return;
      setState(() => _entries = updated);
      _notify(context.strings.deleted);
    } catch (_) {
      if (mounted) _notify(context.strings.deleteError);
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  Future<void> _selectTab(int index) async {
    if (index != 1) {
      setState(() => _tab = index);
      return;
    }

    final entries = await Navigator.push<List<SavingEntry>>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            AddDepositPage(repository: widget.repository, entries: _entries),
      ),
    );
    if (!mounted || entries == null) return;
    setState(() {
      _entries = entries;
      _tab = 0;
    });
    _notify(context.strings.saved);
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _tab == 0
              ? '${strings.appTitle} #${studentId.substring(studentId.length - 3)}'
              : strings.settings,
        ),
        actions: [
          Tooltip(
            message: strings.darkMode,
            child: Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Switch(
                value: dark,
                onChanged: widget.toggleTheme,
                thumbIcon: WidgetStatePropertyAll(
                  Icon(dark ? Icons.dark_mode : Icons.light_mode),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_loading || _deleting) const LinearProgressIndicator(),
          Expanded(
            child: _loading
                ? const SizedBox.shrink()
                : _loadFailed
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(strings.loadError, textAlign: TextAlign.center),
                          const SizedBox(height: 12),
                          FilledButton(
                            onPressed: _load,
                            child: Text(strings.retry),
                          ),
                        ],
                      ),
                    ),
                  )
                : _tab == 0
                ? _depositList(context)
                : _summary(context),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tab,
        onTap: _loading || _loadFailed || _deleting ? null : _selectTab,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.account_balance_wallet_outlined),
            label: strings.deposits,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.add_circle_outline),
            label: strings.addDeposit,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.insights_outlined),
            label: strings.summary,
          ),
        ],
      ),
    );
  }

  Widget _depositList(BuildContext context) {
    final strings = context.strings;
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: _entries.isEmpty ? 2 : _entries.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: BalanceCard(total: _total),
          );
        }
        if (_entries.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Center(child: Text(strings.empty)),
          );
        }
        final entry = _entries[index - 1];
        return Card(
          child: ListTile(
            leading: const Icon(Icons.savings_outlined),
            title: Text(entry.goalTitle),
            subtitle: Text(
              entry.simulated
                  ? '${context.rupiah(entry.depositAmount)} · ${strings.simulation}'
                  : context.rupiah(entry.depositAmount),
            ),
            onTap: () => Navigator.push<void>(
              context,
              MaterialPageRoute(
                builder: (_) => DepositDetailPage(entry: entry),
              ),
            ),
            trailing: IconButton(
              tooltip: strings.delete,
              onPressed: _deleting ? null : () => _delete(entry),
              icon: const Icon(Icons.delete_outline),
            ),
          ),
        );
      },
    );
  }

  Widget _summary(BuildContext context) {
    final strings = context.strings;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        BalanceCard(total: _total),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.language),
            title: Text(strings.language),
            trailing: DropdownButton<String>(
              value: Localizations.localeOf(context).languageCode,
              items: const [
                DropdownMenuItem(value: 'id', child: Text('Indonesia')),
                DropdownMenuItem(value: 'en', child: Text('English')),
              ],
              onChanged: (code) {
                if (code != null) widget.changeLanguage(Locale(code));
              },
            ),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.school_outlined),
            title: Text(strings.profile),
            subtitle: const Text('NIM $studentId'),
          ),
        ),
      ],
    );
  }
}

class BalanceCard extends StatelessWidget {
  const BalanceCard({super.key, required this.total});

  final int total;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final progress = total / targetAmount;
    final percent = NumberFormat.percentPattern(
      Localizations.localeOf(context).toLanguageTag(),
    )..maximumFractionDigits = 1;

    return Card(
      color: colors.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: DefaultTextStyle.merge(
          style: TextStyle(color: colors.onPrimaryContainer),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(strings.totalSavings),
              Text(
                context.rupiah(total),
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: colors.onPrimaryContainer,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Text('${strings.progress} · ${percent.format(progress)}'),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: progress.clamp(0.0, 1.0),
                semanticsLabel: strings.progress,
                borderRadius: BorderRadius.circular(8),
              ),
              const SizedBox(height: 14),
              Text('${strings.target} · ${context.rupiah(targetAmount)}'),
              Text(
                '${strings.remainingTarget} · '
                '${context.rupiah(remainingTarget(total))}',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DepositDetailPage extends StatelessWidget {
  const DepositDetailPage({super.key, required this.entry});

  final SavingEntry entry;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return Scaffold(
      appBar: AppBar(title: Text(strings.detail)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Column(
              children: [
                if (entry.simulated) Chip(label: Text(strings.simulation)),
                ListTile(
                  title: Text(strings.goalTitle),
                  subtitle: Text(entry.goalTitle),
                ),
                ListTile(
                  title: Text(strings.depositAmount),
                  subtitle: Text(context.rupiah(entry.depositAmount)),
                ),
                ListTile(
                  leading: const Icon(Icons.location_on_outlined),
                  title: Text(strings.location),
                  subtitle: Text(
                    entry.simulated
                        ? strings.noLocation
                        : '${entry.campusFallback ? strings.campusLocation : strings.deviceLocation}\n'
                              '${entry.latitude.toStringAsFixed(6)}, ${entry.longitude.toStringAsFixed(6)}',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AddDepositPage extends StatefulWidget {
  const AddDepositPage({
    super.key,
    required this.repository,
    required this.entries,
  });

  final SavingsRepository repository;
  final List<SavingEntry> entries;

  @override
  State<AddDepositPage> createState() => _AddDepositPageState();
}

class _AddDepositPageState extends State<AddDepositPage> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _amount = TextEditingController();
  ({double latitude, double longitude, bool fallback})? _location;
  bool _locating = false;
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _notify(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _getLocation() async {
    setState(() => _locating = true);
    Position? position;
    try {
      if (await Geolocator.isLocationServiceEnabled()) {
        var permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
        }
        if (permission == LocationPermission.always ||
            permission == LocationPermission.whileInUse) {
          position = await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              timeLimit: Duration(seconds: 10),
            ),
          );
        }
      }
    } on Exception {
      // A disabled or unavailable provider uses the same campus fallback.
    }
    if (!mounted) return;
    setState(() {
      _location = (
        latitude: position?.latitude ?? campusLatitude,
        longitude: position?.longitude ?? campusLongitude,
        fallback: position == null,
      );
      _locating = false;
    });
    if (position == null) _notify(context.strings.campusLocation);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final location = _location;
    if (location == null) {
      _notify(context.strings.locationRequired);
      return;
    }

    setState(() => _saving = true);
    try {
      final updated = await widget.repository.add(
        widget.entries,
        _title.text.trim(),
        int.parse(_amount.text),
        location.latitude,
        location.longitude,
        location.fallback,
      );
      if (!mounted) return;
      setState(() => _saving = false);
      Navigator.pop(context, updated);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      _notify(context.strings.saveError);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final location = _location;
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(title: Text(strings.addDeposit)),
        body: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (_locating || _saving) ...[
                const LinearProgressIndicator(),
                const SizedBox(height: 16),
              ],
              TextFormField(
                controller: _title,
                enabled: !_saving,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: strings.goalTitle,
                  hintText: strings.enterGoalTitle,
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? strings.enterGoalTitle
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amount,
                enabled: !_saving,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: strings.depositAmount,
                  prefixText: 'Rp ',
                ),
                validator: (value) => (int.tryParse(value ?? '') ?? 0) <= 0
                    ? strings.amountError
                    : null,
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _locating || _saving ? null : _getLocation,
                icon: const Icon(Icons.my_location),
                label: Text(strings.getLocation),
              ),
              if (location != null)
                ListTile(
                  title: Text(
                    location.fallback
                        ? strings.campusLocation
                        : strings.deviceLocation,
                  ),
                  subtitle: Text(
                    '${location.latitude.toStringAsFixed(6)}, '
                    '${location.longitude.toStringAsFixed(6)}',
                  ),
                ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _locating || _saving ? null : _save,
                icon: const Icon(Icons.check),
                label: Text(strings.save),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
