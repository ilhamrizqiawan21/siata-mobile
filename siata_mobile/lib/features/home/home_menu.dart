import 'package:material_ui/material_ui.dart';

class MenuItem {
  const MenuItem(this.label, this.icon, {this.tooltip, this.route});

  final String label;
  final IconData icon;
  final String? tooltip;

  /// Null means a built-in action (Calculator).
  final String? route;
}

class MenuCategory {
  const MenuCategory(this.title, this.items);

  final String title;
  final List<MenuItem> items;
}

class MenuTab {
  const MenuTab(this.title, this.categories);

  final String title;
  final List<MenuCategory> categories;
}

const String calculatorLabel = 'Calculator';

/// Ribbon layout (ARCHITECTURE §8.1, SPEC §4).
const List<MenuTab> menuTabs = <MenuTab>[
  MenuTab('File', <MenuCategory>[
    MenuCategory('TABUNGAN', <MenuItem>[
      MenuItem(
        'Nasabah',
        Icons.people,
        tooltip: 'Tambah Nasabah & Kelas',
        route: '/nasabah',
      ),
      MenuItem(
        'Tabungan',
        Icons.savings,
        tooltip: 'Form untuk transaksi Setoran,Penarikan,Koreksi',
        route: '/tabungan',
      ),
    ]),
    MenuCategory('BALANCE', <MenuItem>[
      MenuItem(
        'Bank',
        Icons.account_balance,
        tooltip: 'Form Transaksi ke Bank / Bendahara Tabungan',
        route: '/bank',
      ),
      MenuItem(
        'Neraca',
        Icons.balance,
        tooltip: 'Form untuk mengetahui keadaan keuangan',
        route: '/neraca',
      ),
      MenuItem(
        'Grafik',
        Icons.bar_chart,
        tooltip: 'Jumlah saldo Nasabah dalam Grafik',
        route: '/grafik',
      ),
    ]),
    MenuCategory('EXIT', <MenuItem>[
      MenuItem(
        'Exit',
        Icons.logout,
        tooltip: 'Keluar dari Program',
        route: '/exit',
      ),
    ]),
  ]),
  MenuTab('Pinjaman', <MenuCategory>[
    MenuCategory('PINJAMAN', <MenuItem>[
      MenuItem(
        'Peminjam',
        Icons.badge,
        tooltip: 'Input Data Peminjam',
        route: '/peminjam',
      ),
      MenuItem('Transaksi Pinjaman', Icons.request_quote, route: '/pinjaman'),
      MenuItem(
        'Pembayaran',
        Icons.payments,
        tooltip: 'Form untuk membayar pinjaman',
        route: '/bayar',
      ),
    ]),
  ]),
  MenuTab('Setting', <MenuCategory>[
    MenuCategory('PENGATURAN', <MenuItem>[
      MenuItem(
        'Pengaturan',
        Icons.settings,
        tooltip: 'Ganti Password, Setting Sekolah',
        route: '/pengaturan',
      ),
      MenuItem(
        'Setting Print',
        Icons.print,
        tooltip: 'Setting Print dan Cetakan',
        route: '/setting-print',
      ),
      MenuItem(
        'Thema',
        Icons.palette,
        tooltip: 'Ganti Warna Thema',
        route: '/tema',
      ),
      MenuItem(
        'Skin',
        Icons.style,
        tooltip: 'Tampilan Skin Form',
        route: '/pengaturan',
      ),
    ]),
  ]),
  MenuTab('Tools', <MenuCategory>[
    MenuCategory('TOOLS', <MenuItem>[
      MenuItem(
        'Master Buku',
        Icons.menu_book,
        tooltip: 'Cetak Master Buku Tabungan',
        route: '/cetak/master',
      ),
      MenuItem(calculatorLabel, Icons.calculate, tooltip: 'Calculator Windows'),
      MenuItem(
        'Backup Restore',
        Icons.backup,
        tooltip: 'Untuk buat file cadangan & mengembalikannya',
        route: '/backup',
      ),
    ]),
  ]),
  MenuTab('Laporan', <MenuCategory>[
    MenuCategory('LAPORAN TABUNGAN', <MenuItem>[
      MenuItem(
        'Harian',
        Icons.today,
        tooltip: 'Laporan Transaksi Harian',
        route: '/laporan/harian',
      ),
      MenuItem(
        'Laporan Transakssi Pernasabah',
        Icons.person_search,
        route: '/laporan/siswa',
      ),
      MenuItem(
        'Kelas',
        Icons.class_,
        tooltip: 'Laporan Transaksi Perkelas',
        route: '/laporan/kelas',
      ),
      MenuItem(
        'Laporan Transaksi Bank',
        Icons.account_balance_wallet,
        route: '/laporan/bank',
      ),
    ]),
    MenuCategory('LAPORAN PINJAMAN', <MenuItem>[
      MenuItem('Laporan Pinjaman', Icons.summarize, route: '/laporan/pinjaman'),
      MenuItem(
        'Laporan Pembayaran',
        Icons.receipt_long,
        route: '/laporan/bayar',
      ),
    ]),
  ]),
  MenuTab('About', <MenuCategory>[
    MenuCategory('ABOUT', <MenuItem>[
      MenuItem('ABOUT', Icons.info, route: '/about'),
    ]),
  ]),
];
