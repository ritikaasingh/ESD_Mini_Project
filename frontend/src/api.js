// Every call to the backend goes through this file.
// If an endpoint changes, this is the only frontend file to update.

async function request(path, options = {}) {
  const response = await fetch(path, {
    ...options,
    headers: { 'Content-Type': 'application/json', ...options.headers },
  });

  // 204 No Content (e.g. after DELETE) has no body
  if (response.status === 204) return null;

  const data = await response.json().catch(() => null);

  if (!response.ok) {
    // The backend always sends { status, message, details } for errors
    const error = new Error(data?.message || `Request failed (${response.status})`);
    error.status = response.status;
    error.details = data?.details || [];
    throw error;
  }
  return data;
}

export const api = {
  getCurrentUser: () => request('/api/me'),
  logout: () => request('/api/logout', { method: 'POST' }),

  getDomains: () => request('/api/domains'),
  getTimetable: (domainId) => request(`/api/domains/${domainId}/timetable`),
  getEnrolledStudents: (courseId) => request(`/api/courses/${courseId}/students`),

  // ADMIN only
  addSlot: (courseId, slot) =>
    request(`/api/courses/${courseId}/schedule`, { method: 'POST', body: JSON.stringify(slot) }),
  deleteSlot: (scheduleId) => request(`/api/schedule/${scheduleId}`, { method: 'DELETE' }),
};
