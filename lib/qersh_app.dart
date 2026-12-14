import 'package:flutter/material.dart';

import 'core/qersh_controller.dart';
import 'features/budget/presentation/budget_screen.dart';
import 'features/home/presentation/home_screen.dart';
import 'features/splash/presentation/splash_screen.dart';
import 'features/transactions/domain/qersh_transaction.dart';
import 'features/transactions/presentation/transaction_form_screen.dart';
import 'features/transactions/presentation/transactions_screen.dart';

class QershApp extends StatelessWidget {
  const QershApp({super.key, required this.controller});

  final QershController controller;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'قرش',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF176B55)),
        scaffoldBackgroundColor: const Color(0xFFF6F8F7),
        appBarTheme: const AppBarTheme(backgroundColor: Color(0xFFF6F8F7)),
        cardTheme: CardTheme(
          color: Colors.white,
          elevation: 0,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      home: _QershRoot(controller: controller),
    );
  }
}

/// بيعرض الـ Splash وفي نفس الوقت بيحمّل البيانات، وبعدها بيفتح التطبيق.
class _QershRoot extends StatefulWidget {
  const _QershRoot({required this.controller});

  final QershController controller;

  @override
  State<_QershRoot> createState() => _QershRootState();
}

class _QershRootState extends State<_QershRoot> {
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    // load() بتمسك أخطاءها جوه الـ controller، فالانتظار ده مش بيرمي استثناء.
    await Future.wait([
      widget.controller.load(),
      Future<void>.delayed(SplashScreen.duration),
    ]);
    if (mounted) setState(() => _ready = true);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 450),
      child: _ready
          ? _QershShell(
              key: const ValueKey('shell'),
              controller: widget.controller,
            )
          : const SplashScreen(key: ValueKey('splash')),
    );
  }
}

class _QershShell extends StatefulWidget {
  const _QershShell({super.key, required this.controller});

  final QershController controller;

  @override
  State<_QershShell> createState() => _QershShellState();
}

class _QershShellState extends State<_QershShell> {
  int _selectedIndex = 0;

  QershController get controller => widget.controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final titles = ['قرش', 'العمليات', 'الميزانية'];
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            appBar: AppBar(title: Text(titles[_selectedIndex])),
            body: _buildBody(),
            bottomNavigationBar: NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) =>
                  setState(() => _selectedIndex = index),
              destinations: const [
                NavigationDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon: Icon(Icons.home),
                    label: 'الرئيسية'),
                NavigationDestination(
                    icon: Icon(Icons.receipt_long_outlined),
                    selectedIcon: Icon(Icons.receipt_long),
                    label: 'العمليات'),
                NavigationDestination(
                    icon: Icon(Icons.savings_outlined),
                    selectedIcon: Icon(Icons.savings),
                    label: 'الميزانية'),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBody() {
    if (controller.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (controller.loadError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('حصلت مشكلة في فتح بيانات قرش.'),
              const SizedBox(height: 12),
              FilledButton(
                  onPressed: controller.load,
                  child: const Text('إعادة المحاولة')),
            ],
          ),
        ),
      );
    }

    switch (_selectedIndex) {
      case 1:
        return TransactionsScreen(
          controller: controller,
          onEdit: (transaction) => _openTransaction(transaction: transaction),
          onDelete: _confirmDelete,
        );
      case 2:
        return BudgetScreen(controller: controller);
      default:
        return HomeScreen(
          controller: controller,
          onAdd: () => _openTransaction(),
          onSeeAll: () => setState(() => _selectedIndex = 1),
          onEdit: (transaction) => _openTransaction(transaction: transaction),
        );
    }
  }

  Future<void> _openTransaction({QershTransaction? transaction}) async {
    final result = await Navigator.push<QershTransaction>(
      context,
      MaterialPageRoute(
        builder: (_) => TransactionFormScreen(initialTransaction: transaction),
      ),
    );
    if (result == null || !mounted) return;

    try {
      await controller.saveTransaction(result);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ماقدرناش نحفظ العملية. حاول تاني.')),
        );
      }
    }
  }

  Future<void> _confirmDelete(QershTransaction transaction) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف العملية؟'),
        content: const Text('مش هتظهر العملية دي في ملخصاتك بعد الحذف.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (shouldDelete != true) return;
    try {
      await controller.deleteTransaction(transaction.id);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ماقدرناش نحذف العملية. حاول تاني.')),
        );
      }
    }
  }
}
