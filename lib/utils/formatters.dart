const _weekdays = [
  'lundi',
  'mardi',
  'mercredi',
  'jeudi',
  'vendredi',
  'samedi',
  'dimanche',
];

const _shortWeekdays = ['lun.', 'mar.', 'mer.', 'jeu.', 'ven.', 'sam.', 'dim.'];

const _months = [
  'janvier',
  'février',
  'mars',
  'avril',
  'mai',
  'juin',
  'juillet',
  'août',
  'septembre',
  'octobre',
  'novembre',
  'décembre',
];

const _shortMonths = [
  'janv.',
  'févr.',
  'mars',
  'avr.',
  'mai',
  'juin',
  'juil.',
  'août',
  'sept.',
  'oct.',
  'nov.',
  'déc.',
];

String weekdayGreeting(DateTime date) =>
    '${_capitalize(_weekdays[date.weekday - 1])} ${date.day} ${_months[date.month - 1]}';

String longDate(DateTime date) =>
    '${_capitalize(_weekdays[date.weekday - 1])} ${date.day} '
    '${_months[date.month - 1]} ${date.year}';

String shortDate(DateTime date) =>
    '${_shortWeekdays[date.weekday - 1]} ${date.day} ${_shortMonths[date.month - 1]}';

String timeOfDay(DateTime date) =>
    '${date.hour.toString().padLeft(2, '0')}:'
    '${date.minute.toString().padLeft(2, '0')}';

String _capitalize(String value) =>
    '${value[0].toUpperCase()}${value.substring(1)}';
