import { useEffect, useState } from 'react';
import { api } from '../api';
import { errorText, formatDay, formatTime } from '../utils';
import TimetableGrid from '../components/TimetableGrid';
import CourseList from '../components/CourseList';
import StudentList from '../components/StudentList';
import AddSlotForm from '../components/AddSlotForm';

// Module 2.5 flow:
// 1. Pick a domain  ->  2. See its timetable + faculty  ->  3. Click a course  ->  4. See enrolled students
export default function TimetablePage({ isAdmin }) {
  const [domains, setDomains] = useState([]);
  const [domainId, setDomainId] = useState('');
  const [timetable, setTimetable] = useState(null);
  const [selectedCourse, setSelectedCourse] = useState(null);
  const [error, setError] = useState('');

  // Load the domain drop-down once, when the page opens
  useEffect(() => {
    api.getDomains()
      .then(setDomains)
      .catch((err) => setError(errorText(err)));
  }, []);

  function loadTimetable(id) {
    setError('');
    if (!id) {
      setTimetable(null);
      return;
    }
    api.getTimetable(id)
      .then(setTimetable)
      .catch((err) => {
        setTimetable(null);
        setError(errorText(err));
      });
  }

  function handleDomainChange(event) {
    const id = event.target.value;
    setDomainId(id);
    setSelectedCourse(null);
    loadTimetable(id);
  }

  async function handleDeleteSlot(slot) {
    const label = `${slot.courseCode} on ${formatDay(slot.day)} ${formatTime(slot.startTime)}`;
    if (!window.confirm(`Remove the class ${label}?`)) return;
    try {
      await api.deleteSlot(slot.scheduleId);
      loadTimetable(domainId);
    } catch (err) {
      setError(errorText(err));
    }
  }

  return (
    <main className="container">
      <section className="card">
        <label className="field">
          <span>Domain</span>
          <select value={domainId} onChange={handleDomainChange}>
            <option value="">-- Select a domain --</option>
            {domains.map((domain) => (
              <option key={domain.domainId} value={domain.domainId}>{domain.name}</option>
            ))}
          </select>
        </label>
      </section>

      {error && <p className="error">{error}</p>}

      {timetable && (
        <>
          <section className="card">
            <h2>Weekly timetable · {timetable.domainName}</h2>
            <p className="muted">Click a class to see the students enrolled in that course.</p>
            <TimetableGrid
              slots={timetable.slots}
              selectedCourseId={selectedCourse?.courseId}
              onSelectCourse={setSelectedCourse}
              onDeleteSlot={isAdmin ? handleDeleteSlot : null}
            />
          </section>

          <section className="card">
            <h2>Courses and faculty</h2>
            <CourseList
              courses={timetable.courses}
              selectedCourseId={selectedCourse?.courseId}
              onSelectCourse={setSelectedCourse}
            />
          </section>

          {selectedCourse && <StudentList course={selectedCourse} />}

          {isAdmin && (
            <AddSlotForm courses={timetable.courses} onSlotAdded={() => loadTimetable(domainId)} />
          )}
        </>
      )}
    </main>
  );
}
