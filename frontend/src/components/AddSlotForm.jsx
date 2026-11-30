import { useState } from 'react';
import { api } from '../api';
import { ALL_DAYS, errorText, formatDay } from '../utils';

const EMPTY_FORM = { courseId: '', day: 'MONDAY', startTime: '09:00', endTime: '10:30', room: '' };

// ADMIN only. Validation is done on the backend on purpose, so the demo can show
// how the server rejects bad input (end before start, room already booked, blank room...).
export default function AddSlotForm({ courses, onSlotAdded }) {
  const [form, setForm] = useState(EMPTY_FORM);
  const [error, setError] = useState('');
  const [success, setSuccess] = useState('');

  function handleChange(event) {
    setForm({ ...form, [event.target.name]: event.target.value });
  }

  async function handleSubmit(event) {
    event.preventDefault();
    setError('');
    setSuccess('');

    if (!form.courseId) {
      setError('Please choose a course');
      return;
    }

    try {
      const { courseId, ...slot } = form; // slot = { day, startTime, endTime, room }
      await api.addSlot(courseId, slot);
      setSuccess('Class added to the timetable');
      setForm(EMPTY_FORM);
      onSlotAdded();
    } catch (err) {
      setError(errorText(err));
    }
  }

  return (
    <section className="card">
      <h2>Add a class (admin)</h2>
      <form className="form-row" onSubmit={handleSubmit}>
        <label className="field">
          <span>Course</span>
          <select name="courseId" value={form.courseId} onChange={handleChange}>
            <option value="">-- Select --</option>
            {courses.map((course) => (
              <option key={course.courseId} value={course.courseId}>
                {course.courseCode} · {course.courseName}
              </option>
            ))}
          </select>
        </label>

        <label className="field">
          <span>Day</span>
          <select name="day" value={form.day} onChange={handleChange}>
            {ALL_DAYS.map((day) => <option key={day} value={day}>{formatDay(day)}</option>)}
          </select>
        </label>

        <label className="field">
          <span>Start</span>
          <input type="time" name="startTime" value={form.startTime} onChange={handleChange} />
        </label>

        <label className="field">
          <span>End</span>
          <input type="time" name="endTime" value={form.endTime} onChange={handleChange} />
        </label>

        <label className="field">
          <span>Room</span>
          <input name="room" value={form.room} onChange={handleChange} placeholder="e.g. R101" />
        </label>

        <button type="submit" className="button">Add class</button>
      </form>

      {error && <p className="error">{error}</p>}
      {success && <p className="success">{success}</p>}
    </section>
  );
}
