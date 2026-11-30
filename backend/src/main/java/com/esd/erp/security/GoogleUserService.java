package com.esd.erp.security;

import com.esd.erp.entity.AppUser;
import com.esd.erp.repository.AppUserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.oauth2.client.oidc.userinfo.OidcUserRequest;
import org.springframework.security.oauth2.client.oidc.userinfo.OidcUserService;
import org.springframework.security.oauth2.core.OAuth2AuthenticationException;
import org.springframework.security.oauth2.core.OAuth2Error;
import org.springframework.security.oauth2.core.oidc.user.DefaultOidcUser;
import org.springframework.security.oauth2.core.oidc.user.OidcUser;
import org.springframework.stereotype.Service;

import java.util.List;

/**
 * Runs once, right after Google confirms who the user is.
 *
 * 1. Google gives us the user's email.
 * 2. We look that email up in the app_users table.
 * 3. Found     -> the user gets ROLE_ADMIN or ROLE_USER.
 *    Not found -> login is rejected (they are not part of this system).
 */
@Service
@RequiredArgsConstructor
public class GoogleUserService extends OidcUserService {

    private final AppUserRepository appUserRepository;

    @Override
    public OidcUser loadUser(OidcUserRequest userRequest) throws OAuth2AuthenticationException {
        OidcUser googleUser = super.loadUser(userRequest);
        String email = googleUser.getEmail();

        AppUser appUser = appUserRepository.findByEmailIgnoreCase(email)
                .orElseThrow(() -> new OAuth2AuthenticationException(
                        new OAuth2Error("not_registered"),
                        "The email " + email + " is not registered in Academic ERP"));

        var authorities = List.of(new SimpleGrantedAuthority("ROLE_" + appUser.getRole().name()));

        // Same Google user, but with our role attached
        return new DefaultOidcUser(authorities, googleUser.getIdToken(), googleUser.getUserInfo(), "email");
    }
}
