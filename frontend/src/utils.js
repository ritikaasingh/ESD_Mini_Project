export const ALL_DAYS = ['MONDAY', 'TUESDAY', 'WEDNESDAY', 'THURSDAY', 'FRIDAY', 'SATURDAY', 'SUNDAY'];

// "09:00:00" -> "09:00"
export function formatTime(time) {
  return time ? time.slice(0, 5) : '';
}

// "MONDAY" -> "Monday"
export function formatDay(day) {
  return day.charAt(0) + day.slice(1).toLowerCase();
}

// Turns an API error into one readable line, including field details if any
export function errorText(error) {
  return [error.message, ...(error.details || [])].join(' • ');
}
