import 'package:material_ui/material_ui.dart';

import '../../core/widgets/siata_cards.dart';

class MenuItem {
  const MenuItem(
    this.label,
    this.icon, {
    this.tooltip,
    this.route,
    this.tint = SiataCategoryTint.neutral,
    this.isLegacy = true,
  });

  final String label;
  final IconData icon;
  final String? tooltip;

  /// Null means a built-in action (Calculator).
  final String? route;
  final SiataCategoryTint tint;

  /// Whether this entry belongs to the original 23 ribbon items (`AUDIT-MENU`).
  final bool isLegacy;
}

class MenuCategory {
  const MenuCategory(this.title, this.items);

  final String title;
  final List<MenuItem> items;
}

const String calculatorLabel = 'Calculator';

/// Task-grouped Menu sections (`Balance`, `Pinjaman`, `Cetak & perangkat`,
/// `Pengaturan`, `Aplikasi`, plus shortcuts for `Tabungan & Nasabah` and all 6
/// `Laporan` screens) so every one of the 23 legacy menu items + direct Cetak
/// tools is reachable from the Menu tab as well as bottom navigation.
const List<MenuCategory> menuCategories = <MenuCategory>[
  MenuCategory('Balance', <MenuItem>[
    MenuItem(
      'Bank',
      Icons.account_balance_outlined,
      tooltip: 'Form Transaksi ke Bank / Bendahara Tabungan',
      route: '/bank',
      tint: SiataCategoryTint.saldo,
    ),
    MenuItem(
      'Neraca',
      Icons.balance_outlined,
      tooltip: 'Form untuk mengetahui keadaan keuangan',
      route: '/neraca',
      tint: SiataCategoryTint.setoran,
    ),
    MenuItem(
      'Grafik',
      Icons.bar_chart_rounded,
      tooltip: 'Jumlah saldo Nasabah dalam Grafik',
      route: '/grafik',
      tint: SiataCategoryTint.saldo,
    ),
  ]),
  MenuCategory('Pinjaman', <MenuItem>[
    MenuItem(
      'Peminjam',
      Icons.badge_outlined,
      tooltip: 'Input Data Peminjam',
      route: '/peminjam',
      tint: SiataCategoryTint.pinjaman,
    ),
    MenuItem(
      'Transaksi Pinjaman',
      Icons.request_quote_outlined,
      route: '/pinjaman',
      tint: SiataCategoryTint.pinjaman,
    ),
    MenuItem(
      'Pembayaran',
      Icons.payments_outlined,
      tooltip: 'Form untuk membayar pinjaman',
      route: '/bayar',
      tint: SiataCategoryTint.pinjaman,
    ),
  ]),
  MenuCategory('Cetak & perangkat', <MenuItem>[
    MenuItem(
      'Master Buku',
      Icons.menu_book_outlined,
      tooltip: 'Cetak Master Buku Tabungan',
      route: '/cetak/master',
      tint: SiataCategoryTint.saldo,
    ),
    MenuItem(
      'Cetak Buku',
      Icons.print_outlined,
      tooltip: 'Cetak mutasi tabungan ke buku',
      route: '/cetak/buku',
      tint: SiataCategoryTint.saldo,
      isLegacy: false,
    ),
    MenuItem(
      'Print Struk',
      Icons.receipt_outlined,
      tooltip: 'Cetak struk transaksi thermal',
      route: '/cetak/struk',
      tint: SiataCategoryTint.saldo,
      isLegacy: false,
    ),
    MenuItem(
      calculatorLabel,
      Icons.calculate_outlined,
      tooltip: 'Calculator Windows',
      tint: SiataCategoryTint.neutral,
    ),
    MenuItem(
      'Backup Restore',
      Icons.backup_outlined,
      tooltip: 'Untuk buat file cadangan & mengembalikannya',
      route: '/backup',
      tint: SiataCategoryTint.setoran,
    ),
  ]),
  MenuCategory('Pengaturan', <MenuItem>[
    MenuItem(
      'Pengaturan',
      Icons.settings_outlined,
      tooltip: 'Ganti Password, Setting Sekolah',
      route: '/pengaturan',
    ),
    MenuItem(
      'Setting Print',
      Icons.tune_outlined,
      tooltip: 'Setting Print dan Cetakan',
      route: '/setting-print',
    ),
    MenuItem(
      'Thema',
      Icons.palette_outlined,
      tooltip: 'Ganti Warna Thema',
      route: '/tema',
    ),
    MenuItem(
      'Skin',
      Icons.style_outlined,
      tooltip: 'Tampilan Skin Form',
      route: '/tema',
    ),
  ]),
  MenuCategory('Aplikasi', <MenuItem>[
    MenuItem(
      'ABOUT',
      Icons.info_outline_rounded,
      route: '/about',
      tint: SiataCategoryTint.saldo,
    ),
    MenuItem(
      'Exit',
      Icons.logout_rounded,
      tooltip: 'Keluar dari Program',
      route: '/exit',
      tint: SiataCategoryTint.penarikan,
    ),
  ]),
  MenuCategory('Tabungan & Nasabah', <MenuItem>[
    MenuItem(
      'Nasabah',
      Icons.people_outline_rounded,
      tooltip: 'Tambah Nasabah & Kelas',
      route: '/nasabah',
      tint: SiataCategoryTint.saldo,
    ),
    MenuItem(
      'Tabungan',
      Icons.account_balance_wallet_outlined,
      tooltip: 'Form untuk transaksi Setoran,Penarikan,Koreksi',
      route: '/tabungan',
      tint: SiataCategoryTint.setoran,
    ),
  ]),
  MenuCategory('Laporan', <MenuItem>[
    MenuItem(
      'Harian',
      Icons.today_outlined,
      tooltip: 'Laporan Transaksi Harian',
      route: '/laporan/harian',
      tint: SiataCategoryTint.saldo,
    ),
    MenuItem(
      'Laporan Transakssi Pernasabah',
      Icons.person_search_outlined,
      route: '/laporan/siswa',
      tint: SiataCategoryTint.saldo,
    ),
    MenuItem(
      'Kelas',
      Icons.class_outlined,
      tooltip: 'Laporan Transaksi Perkelas',
      route: '/laporan/kelas',
      tint: SiataCategoryTint.saldo,
    ),
    MenuItem(
      'Laporan Transaksi Bank',
      Icons.account_balance_wallet_outlined,
      route: '/laporan/bank',
      tint: SiataCategoryTint.saldo,
    ),
    MenuItem(
      'Laporan Pinjaman',
      Icons.summarize_outlined,
      route: '/laporan/pinjaman',
      tint: SiataCategoryTint.pinjaman,
    ),
    MenuItem(
      'Laporan Pembayaran',
      Icons.receipt_long_outlined,
      route: '/laporan/bayar',
      tint: SiataCategoryTint.pinjaman,
    ),
  ]),
];

/// The 6 report destinations displayed inside the `Laporan` bottom-nav tab.
const List<MenuCategory> laporanCategories = <MenuCategory>[
  MenuCategory('Laporan Tabungan', <MenuItem>[
    MenuItem(
      'Harian',
      Icons.today_outlined,
      tooltip: 'Laporan Transaksi Harian',
      route: '/laporan/harian',
      tint: SiataCategoryTint.setoran,
    ),
    MenuItem(
      'Laporan Transakssi Pernasabah',
      Icons.person_search_outlined,
      route: '/laporan/siswa',
      tint: SiataCategoryTint.saldo,
    ),
    MenuItem(
      'Kelas',
      Icons.class_outlined,
      tooltip: 'Laporan Transaksi Perkelas',
      route: '/laporan/kelas',
      tint: SiataCategoryTint.saldo,
    ),
    MenuItem(
      'Laporan Transaksi Bank',
      Icons.account_balance_wallet_outlined,
      route: '/laporan/bank',
      tint: SiataCategoryTint.penarikan,
    ),
  ]),
  MenuCategory('Laporan Pinjaman', <MenuItem>[
    MenuItem(
      'Laporan Pinjaman',
      Icons.summarize_outlined,
      route: '/laporan/pinjaman',
      tint: SiataCategoryTint.pinjaman,
    ),
    MenuItem(
      'Laporan Pembayaran',
      Icons.receipt_long_outlined,
      route: '/laporan/bayar',
      tint: SiataCategoryTint.pinjaman,
    ),
  ]),
];

/// Exact 23 legacy menu entries preserved from the classic ribbon UI.
final List<MenuItem> allLegacyMenuItems = List<MenuItem>.unmodifiable(
  <MenuItem>[
    for (final cat in menuCategories)
      for (final item in cat.items)
        if (item.isLegacy) item,
  ],
);
