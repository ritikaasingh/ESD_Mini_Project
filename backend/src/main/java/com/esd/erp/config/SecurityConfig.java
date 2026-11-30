package com.esd.erp.config;

import com.esd.erp.security.GoogleUserService;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpMethod;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.HttpStatusEntryPoint;
import org.springframework.security.web.authentication.logout.HttpStatusReturningLogoutSuccessHandler;

/**
 * ALL login and role (RBAC) rules are in this one file.
 *
 *   GET  /api/**          -> any logged-in user (ADMIN or USER)
 *   POST / DELETE /api/** -> ADMIN only
 *   everything else       -> open (Google login redirects etc.)
 */
@Configuration
@EnableWebSecurity
public class SecurityConfig {

    private final GoogleUserService googleUserService;
    private final String frontendUrl;

    public SecurityConfig(GoogleUserService googleUserService,
                          @Value("${app.frontend-url}") String frontendUrl) {
        this.googleUserService = googleUserService;
        this.frontendUrl = frontendUrl;
    }

    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
        http
            // Turned off to keep the project simple. The session cookie is SameSite=Lax
            // (see application.properties), so other websites cannot send our cookie on POST/DELETE.
            .csrf(csrf -> csrf.disable())

            // ---- Who can call which URL ----
            .authorizeHttpRequests(auth -> auth
                .requestMatchers(HttpMethod.GET, "/api/**").authenticated()
                .requestMatchers("/api/**").hasRole("ADMIN")
                .anyRequest().permitAll())

            // ---- "Sign in with Google" ----
            .oauth2Login(oauth -> oauth
                .userInfoEndpoint(userInfo -> userInfo.oidcUserService(googleUserService))
                .defaultSuccessUrl(frontendUrl, true)
                .failureUrl(frontendUrl + "?loginError=true"))

            // ---- Logout: POST /api/logout -> 200 OK ----
            .logout(logout -> logout
                .logoutUrl("/api/logout")
                .logoutSuccessHandler(new HttpStatusReturningLogoutSuccessHandler()))

            // ---- Errors as status codes instead of HTML redirects ----
            .exceptionHandling(errors -> errors
                // not logged in -> 401
                .authenticationEntryPoint(new HttpStatusEntryPoint(HttpStatus.UNAUTHORIZED))
                // logged in but not ADMIN -> 403 with a JSON message
                .accessDeniedHandler((request, response, ex) -> {
                    response.setStatus(HttpStatus.FORBIDDEN.value());
                    response.setContentType(MediaType.APPLICATION_JSON_VALUE);
                    response.getWriter().write(
                        "{\"status\":403,\"message\":\"Only an admin can perform this action\",\"details\":[]}");
                }));

        return http.build();
    }
}
