library;

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

DateTime today() => dateOnly(DateTime.now());

String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${_two(d.month)}-${_two(d.day)}';

String _two(int v) => v.toString().padLeft(2, '0');

DateTime weekStart(DateTime d) =>
    dateOnly(d).subtract(Duration(days: d.weekday - DateTime.monday));

DateTime monthStart(DateTime d) => DateTime(d.year, d.month);

int daysInMonth(DateTime d) => DateTime(d.year, d.month + 1, 0).day;

DateTime addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

const monthsNom = [
  'Січень',
  'Лютий',
  'Березень',
  'Квітень',
  'Травень',
  'Червень',
  'Липень',
  'Серпень',
  'Вересень',
  'Жовтень',
  'Листопад',
  'Грудень',
];

const monthsGen = [
  'січня',
  'лютого',
  'березня',
  'квітня',
  'травня',
  'червня',
  'липня',
  'серпня',
  'вересня',
  'жовтня',
  'листопада',
  'грудня',
];

const weekdaysShort = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Нд'];

const weekdaysFull = [
  'понеділок',
  'вівторок',
  'середа',
  'четвер',
  'пʼятниця',
  'субота',
  'неділя',
];

String longDate(DateTime d) =>
    '${d.day} ${monthsGen[d.month - 1]}, ${weekdaysFull[d.weekday - 1]}';

String shortDate(DateTime d) => '${_two(d.day)}.${_two(d.month)}.${d.year}';
