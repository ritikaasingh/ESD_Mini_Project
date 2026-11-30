export default function LoginPage({ serverError }) {
  // Spring Boot sends us back to "/?loginError=true" if the email is not in app_users
  const loginFailed = new URLSearchParams(window.location.search).has('loginError');

  return (
    <div className="login-page">
      <div className="card login-card">
        <h1>Academic ERP</h1>
        <p className="muted">Module 2.5 · Course Timetable</p>

        {loginFailed && (
          <p className="error">
            Login failed: this Google account is not registered in the system. Please use an
            account that the admin has added.
          </p>
        )}
        {serverError && <p className="error">{serverError}</p>}

        {/* This link starts the Google login flow handled by Spring Security */}
        <a className="button" href="/oauth2/authorization/google">Sign in with Google</a>
      </div>
    </div>
  );
}
