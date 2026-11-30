import { formatDay, formatTime } from '../utils';

const WEEKDAYS = ['MONDAY', 'TUESDAY', 'WEDNESDAY', 'THURSDAY', 'FRIDAY'];
const WEEKEND = ['SATURDAY', 'SUNDAY'];

// One column per day; each class is a box showing course, time, faculty and room.
// onDeleteSlot is only passed for ADMIN, so only admins see the "Remove" button.
export default function TimetableGrid({ slots, selectedCourseId, onSelectCourse, onDeleteSlot }) {
  if (slots.length === 0) {
    return <p className="muted">No classes are scheduled for this domain yet.</p>;
  }

  // Always show Mon-Fri; show Sat/Sun only if something is scheduled then
  const days = [...WEEKDAYS, ...WEEKEND.filter((day) => slots.some((slot) => slot.day === day))];

  return (
    <div className="timetable" style={{ gridTemplateColumns: `repeat(${days.length}, 1fr)` }}>
      {days.map((day) => (
        <div key={day} className="day-column">
          <h3>{formatDay(day)}</h3>

          {slots
            .filter((slot) => slot.day === day)
            .map((slot) => (
              <div
                key={slot.scheduleId}
                className={slot.courseId === selectedCourseId ? 'slot selected' : 'slot'}
                onClick={() => onSelectCourse(slot)}
              >
                <div className="slot-time">{formatTime(slot.startTime)} – {formatTime(slot.endTime)}</div>
                <div className="slot-course"><strong>{slot.courseCode}</strong> {slot.courseName}</div>
                <div className="slot-meta">{slot.facultyName}</div>
                <div className="slot-meta">Room {slot.room}</div>

                {onDeleteSlot && (
                  <button
                    className="link-danger"
                    onClick={(event) => {
                      event.stopPropagation(); // don't also select the course
                      onDeleteSlot(slot);
                    }}
                  >
                    Remove
                  </button>
                )}
              </div>
            ))}
        </div>
      ))}
    </div>
  );
}
