const List<String> _monthsFull = [
  'มกราคม', 'กุมภาพันธ์', 'มีนาคม', 'เมษายน', 'พฤษภาคม', 'มิถุนายน',
  'กรกฎาคม', 'สิงหาคม', 'กันยายน', 'ตุลาคม', 'พฤศจิกายน', 'ธันวาคม',
];

const List<String> _monthsShort = [
  'ม.ค.', 'ก.พ.', 'มี.ค.', 'เม.ย.', 'พ.ค.', 'มิ.ย.',
  'ก.ค.', 'ส.ค.', 'ก.ย.', 'ต.ค.', 'พ.ย.', 'ธ.ค.',
];

/// 7 ธันวาคม 2569
String thaiFullDate(DateTime d) =>
    '${d.day} ${_monthsFull[d.month - 1]} ${d.year + 543}';

/// 8 ธ.ค.
String thaiShortDate(DateTime d) => '${d.day} ${_monthsShort[d.month - 1]}';

/// 12 ธ.ค. 2569
String thaiDateWithYear(DateTime d) =>
    '${d.day} ${_monthsShort[d.month - 1]} ${d.year + 543}';

const List<String> _weekdaysShort = ['จ', 'อ', 'พ', 'พฤ', 'ศ', 'ส', 'อา'];
const List<String> _weekdaysFull = [
  'จันทร์', 'อังคาร', 'พุธ', 'พฤหัสบดี', 'ศุกร์', 'เสาร์', 'อาทิตย์',
];

/// จ อ พ พฤ ศ ส อา
String thaiWeekdayShort(DateTime d) => _weekdaysShort[d.weekday - 1];

/// จันทร์ อังคาร ...
String thaiWeekdayFull(DateTime d) => _weekdaysFull[d.weekday - 1];

/// ธันวาคม 2569
String thaiMonthYear(DateTime d) => '${_monthsFull[d.month - 1]} ${d.year + 543}';

/// จันทร์ 7 ธ.ค. 2569
String thaiDateWithWeekday(DateTime d) =>
    '${thaiWeekdayFull(d)} ${thaiDateWithYear(d)}';

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;
