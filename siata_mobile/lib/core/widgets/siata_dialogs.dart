import 'package:material_ui/material_ui.dart';

Future<void> _show(
  BuildContext context,
  String judul,
  String pesan,
  Icon icon,
) {
  return showDialog<void>(
    context: context,
    builder: (BuildContext ctx) => AlertDialog(
      title: Row(
        children: <Widget>[
          icon,
          const SizedBox(width: 8),
          Expanded(child: Text(judul)),
        ],
      ),
      content: Text(pesan),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}

Future<void> showInfo(BuildContext context, String judul, String pesan) =>
    _show(context, judul, pesan, const Icon(Icons.info, color: Colors.blue));

Future<void> showError(BuildContext context, String judul, String pesan) =>
    _show(context, judul, pesan, const Icon(Icons.error, color: Colors.red));

Future<bool> showConfirm(
  BuildContext context,
  String judul,
  String pesan,
) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (BuildContext ctx) => AlertDialog(
      title: Row(
        children: <Widget>[
          const Icon(Icons.help, color: Colors.orange),
          const SizedBox(width: 8),
          Expanded(child: Text(judul)),
        ],
      ),
      content: Text(pesan),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          child: const Text('Ya'),
        ),
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('Tidak'),
        ),
      ],
    ),
  );
  return result ?? false;
}
