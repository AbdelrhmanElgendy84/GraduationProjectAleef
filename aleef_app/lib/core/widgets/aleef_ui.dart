import "package:flutter/material.dart";
import "../theme/app_theme.dart";

/// Aleef crest + wordmark matching the Figma splash screen.
class AleefLogo extends StatelessWidget {
  final double size;
  final bool showWordmark;
  const AleefLogo({super.key, this.size = 136, this.showWordmark = true});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size,
          height: size,
          child: CustomPaint(painter: _AleefCrestPainter()),
        ),
        if (showWordmark) ...[
          const SizedBox(height: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Text(
                "A",
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                  letterSpacing: 1.5,
                  fontFamily: "Georgia",
                ),
              ),
              Stack(
                alignment: Alignment.topRight,
                children: [
                  const Text(
                    "L",
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                      letterSpacing: 1.5,
                      fontFamily: "Georgia",
                    ),
                  ),
                  Transform.translate(
                    offset: const Offset(3, 2),
                    child: const Icon(
                      Icons.eco,
                      size: 16,
                      color: Color(0xFF47B3BE),
                    ),
                  ),
                ],
              ),
              const Text(
                "EEF",
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                  letterSpacing: 2,
                  fontFamily: "Georgia",
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _AleefCrestPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final teal = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.032
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fillTeal = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.fill;

    final softCyan = Paint()
      ..color = const Color(0xFF72CBD3)
      ..style = PaintingStyle.fill;

    // Outer botanical arc
    final arcRect = Rect.fromCircle(
      center: Offset(w * 0.48, h * 0.54),
      radius: w * 0.38,
    );
    canvas.drawArc(arcRect, 1.35, 3.85, false, teal);

    // Leaves on left
    void leaf(Offset c, double rx, double ry, double angle, Paint p) {
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(angle);
      canvas.drawOval(
          Rect.fromCenter(center: Offset.zero, width: rx, height: ry), p);
      canvas.restore();
    }

    leaf(Offset(w * 0.14, h * 0.34), w * 0.08, w * 0.16, -0.7, fillTeal);
    leaf(Offset(w * 0.24, h * 0.25), w * 0.07, w * 0.15, -0.3, softCyan);
    leaf(Offset(w * 0.84, h * 0.52), w * 0.06, w * 0.13, 0.5, softCyan);
    leaf(Offset(w * 0.80, h * 0.68), w * 0.07, w * 0.14, 0.9, fillTeal);

    // Cat silhouette
    final catBody = Path()
      ..moveTo(w * 0.40, h * 0.78)
      ..quadraticBezierTo(w * 0.30, h * 0.72, w * 0.35, h * 0.52)
      ..quadraticBezierTo(w * 0.42, h * 0.36, w * 0.45, h * 0.28)
      ..lineTo(w * 0.48, h * 0.18)
      ..lineTo(w * 0.55, h * 0.24)
      ..lineTo(w * 0.61, h * 0.19)
      ..lineTo(w * 0.63, h * 0.29)
      ..quadraticBezierTo(w * 0.70, h * 0.36, w * 0.66, h * 0.45)
      ..quadraticBezierTo(w * 0.61, h * 0.50, w * 0.60, h * 0.60)
      ..lineTo(w * 0.63, h * 0.78)
      ..close();

    canvas.drawPath(
      catBody,
      Paint()
        ..color = const Color(0xFFE7F7F8)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(catBody, teal);

    // Crown above cat head
    final crown = Path()
      ..moveTo(w * 0.49, h * 0.14)
      ..lineTo(w * 0.46, h * 0.06)
      ..lineTo(w * 0.53, h * 0.10)
      ..lineTo(w * 0.57, h * 0.04)
      ..lineTo(w * 0.61, h * 0.10)
      ..lineTo(w * 0.67, h * 0.07)
      ..lineTo(w * 0.63, h * 0.15)
      ..close();
    canvas.drawPath(crown, softCyan);

    // Circuit nodes inside cat
    final nodePaint = Paint()
      ..color = const Color(0xFF47B3BE)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.018;
    canvas.drawLine(
      Offset(w * 0.48, h * 0.46),
      Offset(w * 0.48, h * 0.66),
      nodePaint,
    );
    canvas.drawLine(
      Offset(w * 0.48, h * 0.55),
      Offset(w * 0.56, h * 0.49),
      nodePaint,
    );
    canvas.drawCircle(Offset(w * 0.48, h * 0.46), w * 0.022, softCyan);
    canvas.drawCircle(Offset(w * 0.48, h * 0.66), w * 0.022, softCyan);
    canvas.drawCircle(Offset(w * 0.56, h * 0.49), w * 0.022, softCyan);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Top teal cat-ears header used on Login, Sign Up, Forgot Password & Reset Password screens.
class AuthWaveHeader extends StatelessWidget {
  final double height;
  final Widget? topBar;
  static const _headerTeal = Color(0xFF117D88);

  const AuthWaveHeader({super.key, this.height = 148, this.topBar});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: double.infinity,
          color: _headerTeal,
          child: SafeArea(
            bottom: false,
            child: topBar != null
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(14, 6, 14, 4),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: topBar,
                    ),
                  )
                : const SizedBox(height: 6),
          ),
        ),
        Transform.translate(
          offset: const Offset(0, -1),
          child: Image.asset(
            "assets/images/auth_header.png",
            width: double.infinity,
            fit: BoxFit.fitWidth,
          ),
        ),
      ],
    );
  }
}

/// Solid teal top bar matching Figma inner pages (circular `<` back button + centered title + optional action).
class AleefTopBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showBack;
  final VoidCallback? onBack;
  final List<Widget>? actions;
  final bool centerTitle;

  const AleefTopBar({
    super.key,
    required this.title,
    this.showBack = true,
    this.onBack,
    this.actions,
    this.centerTitle = true,
  });

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.primary,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 60,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                if (showBack)
                  AleefBackCircleButton(
                    onTap: onBack ?? () => Navigator.maybePop(context),
                  )
                else if (centerTitle && actions != null && actions!.isNotEmpty)
                  const SizedBox(width: 36),
                if (showBack && centerTitle) const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    textAlign: centerTitle ? TextAlign.center : TextAlign.start,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (actions != null && actions!.isNotEmpty)
                  Row(mainAxisSize: MainAxisSize.min, children: actions!)
                else if (showBack && centerTitle)
                  const SizedBox(width: 36),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AleefBackCircleButton extends StatelessWidget {
  final VoidCallback onTap;
  const AleefBackCircleButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white70, width: 1.4),
        ),
        child: const Icon(
          Icons.chevron_left,
          color: Colors.white,
          size: 22,
        ),
      ),
    );
  }
}

/// Labeled text field matching the Figma design (bold teal label above + teal-outlined white box + suffix icon).
class AleefLabeledField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? hint;
  final IconData? suffixIcon;
  final VoidCallback? onSuffixTap;
  final bool obscureText;
  final TextInputType? keyboardType;
  final bool enabled;
  final int maxLines;
  final ValueChanged<String>? onSubmitted;

  const AleefLabeledField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.suffixIcon,
    this.onSuffixTap,
    this.obscureText = false,
    this.keyboardType,
    this.enabled = true,
    this.maxLines = 1,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          enabled: enabled,
          maxLines: maxLines,
          onSubmitted: onSubmitted,
          style: const TextStyle(fontSize: 14, color: AppColors.ink900),
          decoration: InputDecoration(
            hintText: hint,
            suffixIcon: suffixIcon == null
                ? null
                : IconButton(
                    icon: Icon(suffixIcon, color: AppColors.ink600, size: 20),
                    onPressed: onSuffixTap,
                  ),
          ),
        ),
      ],
    );
  }
}

/// Labeled dropdown field matching the Figma Vaccinations & Appointment Booking forms.
class AleefLabeledDropdown<T> extends StatelessWidget {
  final String label;
  final T? value;
  final String hint;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;

  const AleefLabeledDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.hint,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: AppColors.ink900,
          ),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<T>(
          initialValue: value,
          isExpanded: true,
          hint: Text(hint,
              style: const TextStyle(color: AppColors.ink400, fontSize: 14)),
          icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.primary),
          items: items,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

/// Labeled tap-to-pick field (date or time) matching Figma.
class AleefLabeledPickerField extends StatelessWidget {
  final String label;
  final String text;
  final bool isPlaceholder;
  final IconData icon;
  final VoidCallback onTap;

  const AleefLabeledPickerField({
    super.key,
    required this.label,
    required this.text,
    required this.icon,
    required this.onTap,
    this.isPlaceholder = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: AppColors.ink900,
          ),
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.field),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppRadius.field),
              border: Border.all(color: AppColors.primary, width: 1.2),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    text,
                    style: TextStyle(
                      fontSize: 14,
                      color: isPlaceholder ? AppColors.ink400 : AppColors.ink900,
                    ),
                  ),
                ),
                Icon(icon, color: AppColors.primary, size: 20),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Soft gray search field matching Figma (`Search medicine`, `Search Clinics`, etc.).
class AleefSearchBar extends StatelessWidget {
  final TextEditingController? controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final bool readOnly;

  const AleefSearchBar({
    super.key,
    this.controller,
    required this.hint,
    this.onChanged,
    this.onTap,
    this.readOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.searchFill,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        controller: controller,
        readOnly: readOnly,
        onTap: onTap,
        onChanged: onChanged,
        style: const TextStyle(fontSize: 14, color: AppColors.ink900),
        decoration: InputDecoration(
          hintText: hint,
          filled: false,
          prefixIcon:
              const Icon(Icons.search, color: AppColors.ink400, size: 22),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        ),
      ),
    );
  }
}

/// Pill filter chip strip matching Figma.
class AleefFilterChips extends StatelessWidget {
  final List<String> items;
  final String selected;
  final ValueChanged<String> onSelected;
  final bool roundedRect;

  const AleefFilterChips({
    super.key,
    required this.items,
    required this.selected,
    required this.onSelected,
    this.roundedRect = false,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: items.map((item) {
          final isSel = item == selected;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InkWell(
              onTap: () => onSelected(item),
              borderRadius: BorderRadius.circular(roundedRect ? 8 : 999),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                decoration: BoxDecoration(
                  color: isSel ? AppColors.primary : Colors.white,
                  border: Border.all(
                    color: AppColors.primary,
                    width: 1.2,
                  ),
                  borderRadius: BorderRadius.circular(roundedRect ? 8 : 999),
                ),
                child: Text(
                  item,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: isSel ? Colors.white : AppColors.primary,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// Status badge pill (`Taken`, `In Stock`, `Open`, `Up Coming`, `Overdue`).
class AleefStatusBadge extends StatelessWidget {
  final String text;
  final Color bg;
  final Color fg;
  final IconData? icon;

  const AleefStatusBadge({
    super.key,
    required this.text,
    required this.bg,
    required this.fg,
    this.icon,
  });

  factory AleefStatusBadge.teal(String text, {IconData? icon}) =>
      AleefStatusBadge(
        text: text,
        bg: AppColors.primaryLite,
        fg: AppColors.primaryDark,
        icon: icon,
      );

  factory AleefStatusBadge.amber(String text, {IconData? icon}) =>
      AleefStatusBadge(
        text: text,
        bg: AppColors.warningSoft,
        fg: AppColors.warningText,
        icon: icon,
      );

  factory AleefStatusBadge.danger(String text, {IconData? icon}) =>
      AleefStatusBadge(
        text: text,
        bg: AppColors.errorSoft,
        fg: AppColors.error,
        icon: icon,
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom Calendar Modal matching Figma screenshots (014311.png & 014345.png).
Future<DateTime?> showAleefCalendarDialog(
  BuildContext context, {
  DateTime? initialDate,
  DateTime? firstDate,
  DateTime? lastDate,
}) {
  return showDialog<DateTime>(
    context: context,
    builder: (_) => _AleefCalendarDialog(
      initialDate: initialDate ?? DateTime.now(),
      firstDate: firstDate ?? DateTime(2015),
      lastDate: lastDate ?? DateTime(2035),
    ),
  );
}

class _AleefCalendarDialog extends StatefulWidget {
  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;
  const _AleefCalendarDialog({
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
  });

  @override
  State<_AleefCalendarDialog> createState() => _AleefCalendarDialogState();
}

class _AleefCalendarDialogState extends State<_AleefCalendarDialog> {
  late DateTime _month;
  late DateTime _selected;

  static const _months = [
    "Jan",
    "Feb",
    "Mar",
    "Apr",
    "May",
    "Jun",
    "Jul",
    "Aug",
    "Sep",
    "Oct",
    "Nov",
    "Dec",
  ];

  @override
  void initState() {
    super.initState();
    _selected = DateTime(
      widget.initialDate.year,
      widget.initialDate.month,
      widget.initialDate.day,
    );
    _month = DateTime(_selected.year, _selected.month, 1);
  }

  void _shiftMonth(int delta) {
    final next = DateTime(_month.year, _month.month + delta, 1);
    if (next.isBefore(DateTime(widget.firstDate.year, widget.firstDate.month)) ||
        next.isAfter(DateTime(widget.lastDate.year, widget.lastDate.month))) {
      return;
    }
    setState(() => _month = next);
  }

  @override
  Widget build(BuildContext context) {
    final firstWeekday = _month.weekday; // 1 = Mon .. 7 = Sun
    final leading = firstWeekday - 1;
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final prevMonthDays = DateTime(_month.year, _month.month, 0).day;
    final totalCells = ((leading + daysInMonth + 6) ~/ 7) * 7;
    final today = DateTime.now();

    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Text(
                  "${_months[_month.month - 1]} ${_month.year}",
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink900,
                  ),
                ),
                const Spacer(),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: () => _shiftMonth(-1),
                  icon: const Icon(Icons.keyboard_arrow_up,
                      color: AppColors.primary),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: () => _shiftMonth(1),
                  icon: const Icon(Icons.keyboard_arrow_down,
                      color: AppColors.primary),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Row(
              children: [
                _DayHeader("Mo"),
                _DayHeader("Tu"),
                _DayHeader("We"),
                _DayHeader("Th"),
                _DayHeader("Fr"),
                _DayHeader("Sa"),
                _DayHeader("Su"),
              ],
            ),
            const SizedBox(height: 6),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: totalCells,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 4,
                crossAxisSpacing: 4,
              ),
              itemBuilder: (_, idx) {
                int dayNum;
                bool inMonth = true;
                DateTime date;
                if (idx < leading) {
                  dayNum = prevMonthDays - leading + idx + 1;
                  inMonth = false;
                  date = DateTime(_month.year, _month.month - 1, dayNum);
                } else if (idx >= leading + daysInMonth) {
                  dayNum = idx - leading - daysInMonth + 1;
                  inMonth = false;
                  date = DateTime(_month.year, _month.month + 1, dayNum);
                } else {
                  dayNum = idx - leading + 1;
                  date = DateTime(_month.year, _month.month, dayNum);
                }

                final isSel = date.year == _selected.year &&
                    date.month == _selected.month &&
                    date.day == _selected.day;
                final isToday = date.year == today.year &&
                    date.month == today.month &&
                    date.day == today.day;
                final isDisabled = date.isBefore(DateTime(
                      widget.firstDate.year,
                      widget.firstDate.month,
                      widget.firstDate.day,
                    )) ||
                    date.isAfter(DateTime(
                      widget.lastDate.year,
                      widget.lastDate.month,
                      widget.lastDate.day,
                    ));

                return InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: isDisabled
                      ? null
                      : () => setState(() {
                            _selected = date;
                            if (!inMonth) {
                              _month = DateTime(date.year, date.month, 1);
                            }
                          }),
                  child: Center(
                    child: Container(
                      width: 34,
                      height: 34,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isSel ? AppColors.primary : Colors.transparent,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        "$dayNum",
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: isSel || isToday
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: isSel
                              ? Colors.white
                              : isDisabled || !inMonth
                                  ? AppColors.ink400.withValues(alpha: 0.6)
                                  : isToday
                                      ? AppColors.primary
                                      : AppColors.ink900,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(44),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Cancel"),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(44),
                    ),
                    onPressed: () => Navigator.pop(context, _selected),
                    child: const Text("Apply"),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DayHeader extends StatelessWidget {
  final String text;
  const _DayHeader(this.text);
  @override
  Widget build(BuildContext context) => Expanded(
        child: Center(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.ink600,
            ),
          ),
        ),
      );
}

/// Success modal matching Figma (`password Save` & `Success! Added to cart`).
class AleefSuccessDialog extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget? preview;
  final String primaryLabel;
  final VoidCallback onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  const AleefSuccessDialog({
    super.key,
    required this.title,
    required this.subtitle,
    this.preview,
    required this.primaryLabel,
    required this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.primary, width: 1.4),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 28),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(
                color: AppColors.primaryLite,
                shape: BoxShape.circle,
              ),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, color: Colors.white, size: 28),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: AppColors.ink400),
            ),
            if (preview != null) ...[
              const SizedBox(height: 16),
              preview!,
            ],
            const SizedBox(height: 20),
            if (secondaryLabel != null && onSecondary != null) ...[
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(46),
                ),
                onPressed: onSecondary,
                child: Text(secondaryLabel!),
              ),
              const SizedBox(height: 10),
            ],
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(46),
              ),
              onPressed: onPrimary,
              child: Text(primaryLabel),
            ),
          ],
        ),
      ),
    );
  }
}
