package com.akbo.auth.api.oauth.publicclient;

import org.springframework.security.authentication.AuthenticationProvider;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.AuthenticationException;
import org.springframework.security.oauth2.core.ClientAuthenticationMethod;
import org.springframework.security.oauth2.core.OAuth2AuthenticationException;
import org.springframework.security.oauth2.core.OAuth2Error;
import org.springframework.security.oauth2.core.OAuth2ErrorCodes;
import org.springframework.security.oauth2.server.authorization.authentication.OAuth2ClientAuthenticationToken;
import org.springframework.security.oauth2.server.authorization.client.RegisteredClient;
import org.springframework.security.oauth2.server.authorization.client.RegisteredClientRepository;

/**
 * Authenticates a public client by {@code client_id} alone for refresh and revocation requests (see
 * {@link PublicClientRefreshAuthenticationConverter}). Only clients registered with the {@code
 * none} authentication method qualify, so confidential clients can never be reduced to an id-only
 * login. The token and revocation providers still verify that the token belongs to this client.
 */
public class PublicClientRefreshAuthenticationProvider implements AuthenticationProvider {

    /** Marker method so the standard client authentication providers ignore these requests. */
    static final ClientAuthenticationMethod METHOD =
            new ClientAuthenticationMethod("public_client_refresh");

    private final RegisteredClientRepository registeredClientRepository;

    public PublicClientRefreshAuthenticationProvider(
            final RegisteredClientRepository registeredClientRepository) {
        this.registeredClientRepository = registeredClientRepository;
    }

    @Override
    public Authentication authenticate(final Authentication authentication)
            throws AuthenticationException {
        final OAuth2ClientAuthenticationToken clientAuthentication =
                (OAuth2ClientAuthenticationToken) authentication;
        if (!METHOD.equals(clientAuthentication.getClientAuthenticationMethod())) {
            return null;
        }

        final RegisteredClient registeredClient =
                registeredClientRepository.findByClientId(
                        clientAuthentication.getPrincipal().toString());
        if (registeredClient == null
                || !registeredClient
                        .getClientAuthenticationMethods()
                        .contains(ClientAuthenticationMethod.NONE)) {
            throw new OAuth2AuthenticationException(
                    new OAuth2Error(OAuth2ErrorCodes.INVALID_CLIENT));
        }

        return new OAuth2ClientAuthenticationToken(
                registeredClient, ClientAuthenticationMethod.NONE, null);
    }

    @Override
    public boolean supports(final Class<?> authentication) {
        return OAuth2ClientAuthenticationToken.class.isAssignableFrom(authentication);
    }
}
