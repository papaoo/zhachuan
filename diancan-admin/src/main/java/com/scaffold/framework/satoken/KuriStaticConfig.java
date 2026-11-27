package com.scaffold.framework.satoken;

import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.apache.catalina.Host;
import org.apache.catalina.Lifecycle;
import org.apache.catalina.startup.Tomcat;
import org.springframework.boot.web.embedded.tomcat.TomcatServletWebServerFactory;
import org.springframework.boot.web.server.WebServerFactoryCustomizer;
import org.springframework.stereotype.Component;
import java.io.IOException;

/** Serve packaged menu assets alongside the legacy /api servlet context. */
@Component
public class KuriStaticConfig implements WebServerFactoryCustomizer<TomcatServletWebServerFactory> {
    @Override
    public void customize(TomcatServletWebServerFactory factory) {
        factory.addContextCustomizers(api -> api.addLifecycleListener(event -> {
            if (!Lifecycle.BEFORE_START_EVENT.equals(event.getType())) return;
            var assets = new org.apache.catalina.core.StandardContext();
            assets.setPath("/kuri");
            assets.setDocBase(api.getDocBase());
            assets.addLifecycleListener(new Tomcat.FixContextListener());
            Tomcat.addServlet(assets, "webp", new HttpServlet() {
                @Override
                protected void doGet(HttpServletRequest req, HttpServletResponse res) throws IOException {
                    String path = req.getServletPath();
                    if (!path.matches("/(skus|ui)/[a-z0-9-]+[.]webp")) {
                        res.sendError(404);
                        return;
                    }
                    try (var in = KuriStaticConfig.class.getResourceAsStream("/static/kuri" + path)) {
                        if (in == null) {
                            res.sendError(404);
                            return;
                        }
                        res.setContentType("image/webp");
                        in.transferTo(res.getOutputStream());
                    }
                }
            });
            assets.addServletMappingDecoded("/", "webp");
            ((Host) api.getParent()).addChild(assets);
        }));
    }
}
