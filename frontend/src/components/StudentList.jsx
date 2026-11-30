import { useEffect, useState } from 'react';
import { api } from '../api';
import { errorText } from '../utils';

// Shows the students enrolled in the selected course. Reloads whenever the course changes.
export default function StudentList({ course }) {
  const [students, setStudents] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  useEffect(() => {
    setLoading(true);
    setError('');
    api.getEnrolledStudents(course.courseId)
      .then(setStudents)
      .catch((err) => setError(errorText(err)))
      .finally(() => setLoading(false));
  }, [course.courseId]);

  return (
    <section className="card">
      <h2>Students enrolled in {course.courseCode} · {course.courseName}</h2>

      {loading && <p className="muted">Loading...</p>}
      {error && <p className="error">{error}</p>}
      {!loading && !error && students.length === 0 && (
        <p className="muted">No students are enrolled in this course yet.</p>
      )}

      {!loading && students.length > 0 && (
        <table className="table">
          <thead>
            <tr>
              <th>Roll number</th>
              <th>Name</th>
              <th>Email</th>
              <th>Domain</th>
            </tr>
          </thead>
          <tbody>
            {students.map((student) => (
              <tr key={student.studentId}>
                <td>{student.rollNumber}</td>
                <td>{student.name}</td>
                <td>{student.email}</td>
                <td>{student.domainName}</td>
              </tr>
            ))}
          </tbody>
        </table>
      )}
    </section>
  );
}
