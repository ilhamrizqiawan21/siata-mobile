import 'package:material_ui/material_ui.dart';

import '../theme/design_tokens.dart';

enum SiataCategoryTint { setoran, penarikan, saldo, pinjaman, neutral }

/// Surface card container matching Garuda's clean 1px-bordered 8dp surface.
class SiataSectionCard extends StatelessWidget {
  const SiataSectionCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(SiataSpacing.s4),
    this.onTap,
    this.color,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tokens = SiataTokens.of(context);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(SiataRadius.card),
      side: BorderSide(color: tokens.border),
    );
    return Material(
      color: color ?? tokens.card,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? Padding(padding: padding, child: child)
          : InkWell(
              onTap: onTap,
              child: Padding(padding: padding, child: child),
            ),
    );
  }
}

/// Primary KPI card displaying total balance or highlighted summary metrics.
class SiataBalanceCard extends StatelessWidget {
  const SiataBalanceCard({
    super.key,
    required this.label,
    required this.value,
    this.subtitle,
    this.icon = Icons.account_balance_wallet_outlined,
    this.tint = SiataCategoryTint.saldo,
    this.trailing,
  });

  final String label;
  final String value;
  final String? subtitle;
  final IconData icon;
  final SiataCategoryTint tint;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final tokens = SiataTokens.of(context);
    final (bg, fg) = _resolveTint(tokens, tint);
    return SiataSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  label,
                  style: SiataTypography.sm.copyWith(
                    color: tokens.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (trailing != null)
                trailing!
              else
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(SiataRadius.control),
                  ),
                  alignment: Alignment.center,
                  child: Icon(icon, size: 20, color: fg),
                ),
            ],
          ),
          const SizedBox(height: SiataSpacing.s2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: SiataTypography.kpi.copyWith(color: tokens.text),
            ),
          ),
          if (subtitle != null && subtitle!.isNotEmpty) ...<Widget>[
            const SizedBox(height: SiataSpacing.s1),
            Text(
              subtitle!,
              style: SiataTypography.xs.copyWith(color: tokens.textMuted),
            ),
          ],
        ],
      ),
    );
  }
}

/// Compact summary tile used inside `Transaksi hari ini` or secondary KPI pairs.
class SiataMetricTile extends StatelessWidget {
  const SiataMetricTile({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.tint,
    this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final SiataCategoryTint tint;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = SiataTokens.of(context);
    final (bg, fg) = _resolveTint(tokens, tint);
    return SiataSectionCard(
      padding: const EdgeInsets.all(SiataSpacing.s3),
      onTap: onTap,
      child: Row(
        children: <Widget>[
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(SiataRadius.control),
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 18, color: fg),
          ),
          const SizedBox(width: SiataSpacing.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SiataTypography.xs.copyWith(color: tokens.textMuted),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: SiataTypography.base.copyWith(
                      color: tokens.text,
                      fontWeight: FontWeight.w700,
                      fontFeatures: SiataTypography.tabularFeatures,
                    ),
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

/// Navigational action row used in `Akses cepat`, `Menu`, and `Laporan`.
class SiataMenuTile extends StatelessWidget {
  const SiataMenuTile({
    super.key,
    required this.title,
    required this.icon,
    required this.onTap,
    this.subtitle,
    this.tooltip,
    this.tint = SiataCategoryTint.neutral,
    this.trailing,
  });

  final String title;
  final IconData icon;
  final VoidCallback onTap;
  final String? subtitle;
  final String? tooltip;
  final SiataCategoryTint tint;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final tokens = SiataTokens.of(context);
    final (bg, fg) = _resolveTint(tokens, tint);
    final tile = InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: SiataSpacing.s4,
            vertical: SiataSpacing.s3,
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(SiataRadius.control),
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: 18, color: fg),
              ),
              const SizedBox(width: SiataSpacing.s3),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: SiataTypography.sm.copyWith(
                        color: tokens.text,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: SiataTypography.xs.copyWith(
                          color: tokens.textMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: SiataSpacing.s2),
              trailing ??
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: tokens.textSubtle,
                  ),
            ],
          ),
        ),
      ),
    );
    if (tooltip != null && tooltip!.isNotEmpty) {
      return Tooltip(message: tooltip!, child: tile);
    }
    return tile;
  }
}

(Color bg, Color fg) _resolveTint(SiataTokens tokens, SiataCategoryTint tint) {
  switch (tint) {
    case SiataCategoryTint.setoran:
      return (tokens.catSetoranBg, tokens.catSetoranFg);
    case SiataCategoryTint.penarikan:
      return (tokens.catPenarikanBg, tokens.catPenarikanFg);
    case SiataCategoryTint.saldo:
      return (tokens.catSaldoBg, tokens.catSaldoFg);
    case SiataCategoryTint.pinjaman:
      return (tokens.catPinjamanBg, tokens.catPinjamanFg);
    case SiataCategoryTint.neutral:
      return (tokens.primarySoft, tokens.primary);
  }
}
