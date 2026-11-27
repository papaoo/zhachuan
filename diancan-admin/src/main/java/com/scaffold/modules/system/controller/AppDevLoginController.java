package com.scaffold.modules.system.controller;

import cn.dev33.satoken.stp.SaLoginModel;
import cn.dev33.satoken.stp.StpUtil;
import cn.hutool.crypto.digest.BCrypt;
import com.baomidou.mybatisplus.core.toolkit.Wrappers;
import com.scaffold.common.enums.StatusEnum;
import com.scaffold.common.exception.BusinessException;
import com.scaffold.common.result.Result;
import com.scaffold.common.result.ResultCode;
import com.scaffold.framework.satoken.LocalDevLoginPolicy;
import com.scaffold.modules.system.entity.SysUser;
import com.scaffold.modules.system.service.SysUserService;
import com.scaffold.modules.system.vo.LoginVO;
import jakarta.servlet.http.HttpServletRequest;
import lombok.RequiredArgsConstructor;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.context.annotation.Profile;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@Profile("dev & !prod & !test")
@ConditionalOnProperty(name = "diancan.dev-login.enabled", havingValue = "true")
@RequiredArgsConstructor
public class AppDevLoginController {

    private static final String USERNAME = "diancan_local_demo_customer";
    private static final String OPENID = "local:diancan-demo-customer";
    private static final String NICKNAME = "本地测试顾客";
    private static final String USER_TYPE = "APP";

    private final LocalDevLoginPolicy policy;
    private final SysUserService userService;

    @PostMapping(LocalDevLoginPolicy.LOGIN_PATH)
    public Result<LoginVO> login(HttpServletRequest request) {
        if (!policy.allowsRequest(request)) {
            throw new BusinessException(ResultCode.FORBIDDEN, "模拟登录仅可连接本机开发后端");
        }
        SysUser user = getOrCreateDemoUser();
        if (user == null
                || !OPENID.equals(user.getOpenid())
                || !USER_TYPE.equals(user.getUserType())
                || user.getPhone() != null
                || !StatusEnum.isEnabled(user.getStatus())
                || !userService.getUserRoles(user.getId()).isEmpty()) {
            throw new BusinessException(ResultCode.FORBIDDEN, "模拟顾客账号不符合开发环境要求");
        }

        String token = StpUtil.createLoginSession(user.getId(), new SaLoginModel()
                .setDevice(LocalDevLoginPolicy.DEVICE)
                .setTimeout(8 * 60 * 60));
        StpUtil.getSessionByLoginId(user.getId()).set("openid", OPENID);

        LoginVO login = new LoginVO();
        login.setUserId(user.getId());
        login.setUsername(user.getUsername());
        login.setNickname(user.getNickname());
        login.setAvatar(user.getAvatar());
        login.setToken(token);
        return Result.success(login);
    }

    private final com.scaffold.modules.order.service.OrderService orderService;
    private final com.scaffold.modules.payment.service.PaymentService paymentService;

    @PostMapping("/app/order/{id}/dev-pay")
    @org.springframework.transaction.annotation.Transactional
    public Result<com.scaffold.modules.order.vo.OrderVO> devPay(
            @org.springframework.web.bind.annotation.PathVariable Long id, HttpServletRequest request) {
        if (!policy.allowsRequest(request) || !LocalDevLoginPolicy.DEVICE.equals(StpUtil.getLoginDevice())) {
            throw new BusinessException(ResultCode.FORBIDDEN);
        }
        orderService.checkCustomerAccess(id, OPENID);
        var order = orderService.getOrderDetail(id);
        if (order.getPickupNo() == null) throw new BusinessException(ResultCode.ORDER_STATUS_ERROR);
        if (order.getStatus() == 0) {
            var pay = new com.scaffold.modules.payment.dto.CashPayDTO();
            pay.setOrderId(id);
            pay.setReceivedAmount(order.getActualAmount());
            paymentService.cashPay(pay);
        }
        return Result.success(orderService.getOrderDetail(id));
    }

    private SysUser getOrCreateDemoUser() {
        SysUser existing = findDemoUser();
        if (existing != null) {
            return existing;
        }
        SysUser user = new SysUser();
        user.setUsername(USERNAME);
        user.setNickname(NICKNAME);
        user.setPassword(BCrypt.hashpw(UUID.randomUUID().toString()));
        user.setOpenid(OPENID);
        user.setUserType(USER_TYPE);
        user.setStatus(StatusEnum.ENABLED.getValue());
        try {
            userService.save(user);
            return user;
        } catch (DuplicateKeyException e) {
            return findDemoUser();
        }
    }

    private SysUser findDemoUser() {
        return userService.getOne(Wrappers.<SysUser>lambdaQuery().eq(SysUser::getUsername, USERNAME));
    }
}
