// Table of the domain's courses with the faculty who teaches each one.
export default function CourseList({ courses, selectedCourseId, onSelectCourse }) {
  if (courses.length === 0) {
    return <p className="muted">No courses are offered to this domain.</p>;
  }

  return (
    <table className="table clickable">
      <thead>
        <tr>
          <th>Code</th>
          <th>Course</th>
          <th>Credits</th>
          <th>Faculty</th>
        </tr>
      </thead>
      <tbody>
        {courses.map((course) => (
          <tr
            key={course.courseId}
            className={course.courseId === selectedCourseId ? 'selected' : ''}
            onClick={() => onSelectCourse(course)}
          >
            <td>{course.courseCode}</td>
            <td>{course.courseName}</td>
            <td>{course.credits}</td>
            <td>{course.facultyName}</td>
          </tr>
        ))}
      </tbody>
    </table>
  );
}
