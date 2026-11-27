package com.scaffold.framework.satoken;

import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Component;
import org.springframework.util.AntPathMatcher;

import java.net.URI;
import java.util.Collections;
import java.util.Locale;
import java.util.Set;

@Component
@Profile("dev & !prod & !test")
@ConditionalOnProperty(name = "diancan.dev-login.enabled", havingValue = "true")
public class LocalDevLoginPolicy {

    public static final String LOGIN_PATH = "/app/auth/dev-login";
    public static final String DEVICE = "local-demo-customer";
    private static final Set<String> LOOPBACK_ADDRESSES = Set.of("127.0.0.1", "::1", "0:0:0:0:0:0:0:1");
    private static final AntPathMatcher PATH_MATCHER = new AntPathMatcher();

    private final boolean loopbackBinding;

    public LocalDevLoginPolicy(@Value("${server.address:}") String serverAddress,
                               @Value("${server.forward-headers-strategy:none}") String forwardHeadersStrategy) {
        this.loopbackBinding = isLoopbackAddress(serverAddress) && "none".equalsIgnoreCase(forwardHeadersStrategy);
    }

    public boolean allowsRequest(HttpServletRequest request) {
        return loopbackBinding
                && isLoopbackAddress(request.getLocalAddr())
                && isLoopbackAddress(request.getRemoteAddr())
                && isLocalHost(request.getServerName())
                && !hasProxyHeaders(request)
                && isAllowedOrigin(request.getHeader("Origin"));
    }

    public boolean allowsCustomerApi(HttpServletRequest request, String path) {
        return allowsRequest(request)
                && PATH_MATCHER.match("/app/**", path)
                && !PATH_MATCHER.match("/app/kitchen/**", path)
                && (!PATH_MATCHER.match("/app/payment/**", path)
                    || ("GET".equals(request.getMethod()) && PATH_MATCHER.match("/app/payment/*/status", path)));
    }

    private static boolean isLoopbackAddress(String address) {
        return address != null && LOOPBACK_ADDRESSES.contains(address);
    }

    private static boolean isLocalHost(String host) {
        return host != null && ("localhost".equalsIgnoreCase(host)
                || isLoopbackAddress(host)
                || "[::1]".equals(host));
    }

    private static boolean hasProxyHeaders(HttpServletRequest request) {
        return Collections.list(request.getHeaderNames()).stream()
                .map(name -> name.toLowerCase(Locale.ROOT))
                .anyMatch(name -> name.equals("forwarded") || name.equals("x-real-ip") || name.startsWith("x-forwarded-"));
    }

    private static boolean isAllowedOrigin(String origin) {
        if (origin == null) {
            return true;
        }
        try {
            URI uri = URI.create(origin);
            return "https://servicewechat.com".equalsIgnoreCase(origin)
                    || (isLocalHost(uri.getHost()) && ("http".equals(uri.getScheme()) || "https".equals(uri.getScheme())));
        } catch (IllegalArgumentException e) {
            return false;
        }
    }
}
