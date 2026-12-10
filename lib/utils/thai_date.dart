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
