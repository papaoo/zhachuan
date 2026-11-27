package com.scaffold.framework.satoken;

import com.scaffold.modules.system.controller.AppDevLoginController;
import com.scaffold.modules.system.service.SysUserService;
import org.junit.jupiter.api.Test;
import org.springframework.boot.test.context.runner.ApplicationContextRunner;
import org.springframework.mock.web.MockHttpServletRequest;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.mock;

class LocalDevLoginPolicyTest {

    private final ApplicationContextRunner contextRunner = new ApplicationContextRunner()
            .withBean(SysUserService.class, () -> mock(SysUserService.class))
            .withUserConfiguration(LocalDevLoginPolicy.class, AppDevLoginController.class);

    @Test
    void defaultsToDisabledAndNeverRegistersInProductionOrTest() {
        contextRunner.withPropertyValues("spring.profiles.active=dev")
                .run(context -> assertThat(context).doesNotHaveBean(AppDevLoginController.class));
        contextRunner.withPropertyValues("spring.profiles.active=dev,prod", "diancan.dev-login.enabled=true")
                .run(context -> assertThat(context).doesNotHaveBean(AppDevLoginController.class));
        contextRunner.withPropertyValues("spring.profiles.active=dev,test", "diancan.dev-login.enabled=true")
                .run(context -> assertThat(context).doesNotHaveBean(AppDevLoginController.class));
        contextRunner.withPropertyValues("spring.profiles.active=dev,preview", "diancan.dev-login.enabled=true")
                .run(context -> assertThat(context).hasSingleBean(AppDevLoginController.class));
    }

    @Test
    void acceptsOnlyDirectLoopbackRequestsWithoutUnrelatedBrowserOrigins() {
        LocalDevLoginPolicy policy = new LocalDevLoginPolicy("127.0.0.1", "none");
        assertThat(policy.allowsRequest(loopbackRequest())).isTrue();
        assertThat(new LocalDevLoginPolicy("0.0.0.0", "none").allowsRequest(loopbackRequest())).isFalse();
        assertThat(new LocalDevLoginPolicy("127.0.0.1", "native").allowsRequest(loopbackRequest())).isFalse();

        MockHttpServletRequest remote = loopbackRequest();
        remote.setRemoteAddr("192.0.2.51");
        assertThat(policy.allowsRequest(remote)).isFalse();

        MockHttpServletRequest proxy = loopbackRequest();
        proxy.addHeader("Forwarded", "for=127.0.0.1");
        assertThat(policy.allowsRequest(proxy)).isFalse();

        MockHttpServletRequest outsideOrigin = loopbackRequest();
        outsideOrigin.addHeader("Origin", "https://external.example");
        assertThat(policy.allowsRequest(outsideOrigin)).isFalse();

        MockHttpServletRequest outsideHost = loopbackRequest();
        outsideHost.setServerName("external.example");
        assertThat(policy.allowsRequest(outsideHost)).isFalse();

        MockHttpServletRequest devtools = loopbackRequest();
        devtools.addHeader("Origin", "https://servicewechat.com");
        assertThat(policy.allowsRequest(devtools)).isTrue();
    }

    @Test
    void scopesDemoSessionsToCustomerApisWithoutStartingRealPayments() {
        LocalDevLoginPolicy policy = new LocalDevLoginPolicy("127.0.0.1", "none");
        MockHttpServletRequest request = loopbackRequest();
        assertThat(policy.allowsCustomerApi(request, "/app/cart/item")).isTrue();
        assertThat(policy.allowsCustomerApi(request, "/app/order")).isTrue();
        assertThat(policy.allowsCustomerApi(request, "/admin/order")).isFalse();
        assertThat(policy.allowsCustomerApi(request, "/app/kitchen/orders")).isFalse();
        assertThat(policy.allowsCustomerApi(request, "/app/payment/wechat")).isFalse();
        request.setMethod("GET");
        assertThat(policy.allowsCustomerApi(request, "/app/payment/1/status")).isTrue();
    }

    private MockHttpServletRequest loopbackRequest() {
        MockHttpServletRequest request = new MockHttpServletRequest("POST", LocalDevLoginPolicy.LOGIN_PATH);
        request.setRemoteAddr("127.0.0.1");
        request.setLocalAddr("127.0.0.1");
        request.setServerName("127.0.0.1");
        return request;
    }
}
