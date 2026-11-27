const DEVTOOLS_API_HOST = 'http://127.0.0.1:18942';
// 发布或体验版接入真服务时，填写已登记为 request 合法域名的 HTTPS 地址。
const PRODUCTION_API_HOST = '';
const DEV_API_HOST_STORAGE_KEY = 'diancan.localPreviewApiHost';
const LOOPBACK_API_HOST = /^https?:\/\/(?:127\.0\.0\.1|localhost|\[::1\])(?::\d+)?$/i;

const staticEnv = {
  apiPrefix: '/api',
  // 小程序端默认关闭 WebSocket：当前后端是 STOMP 端点，未适配小程序原生 ws 协议
  enableSocket: false,
  // 小程序手机号登录接口
  loginPath: '/api/app/auth/phone-login'
};

function normalizeHost(host) {
  const raw = String(host || '').trim().replace(/\/+$/, '');
  if (!raw) return '';
  if (/^https?:\/\//i.test(raw)) return raw;
  return `http://${raw}`;
}

function getRuntimePlatform() {
  try {
    const info = typeof wx.getDeviceInfo === 'function' ? wx.getDeviceInfo() : wx.getSystemInfoSync();
    return info.platform || 'unknown';
  } catch (err) {
    return 'unknown';
  }
}

function isDevelopmentBuild() {
  try {
    return wx.getAccountInfoSync().miniProgram.envVersion === 'develop';
  } catch (err) {
    return false;
  }
}

function getStoredApiHost() {
  if (typeof wx === 'undefined' || typeof wx.getStorageSync !== 'function') {
    return '';
  }

  try {
    return normalizeHost(wx.getStorageSync(DEV_API_HOST_STORAGE_KEY));
  } catch (err) {
    return '';
  }
}

function resolveApiHost() {
  if (!isDevelopmentBuild()) {
    return PRODUCTION_API_HOST;
  }

  return getStoredApiHost() || (getRuntimePlatform() === 'devtools' ? DEVTOOLS_API_HOST : PRODUCTION_API_HOST);
}

function canUseDevLogin(apiHost = resolveApiHost()) {
  return isDevelopmentBuild() && getRuntimePlatform() === 'devtools' && LOOPBACK_API_HOST.test(apiHost);
}

function resolveWsUrl() {
  return `${resolveApiHost().replace(/^http/i, 'ws')}/ws`;
}

const env = {};

Object.defineProperties(env, {
  apiHost: {
    enumerable: true,
    get: resolveApiHost
  },
  apiPrefix: {
    enumerable: true,
    get: () => staticEnv.apiPrefix
  },
  wsUrl: {
    enumerable: true,
    get: resolveWsUrl
  },
  enableSocket: {
    enumerable: true,
    get: () => staticEnv.enableSocket
  },
  loginPath: {
    enumerable: true,
    get: () => staticEnv.loginPath
  }
});

function getBaseURL(withPrefix = true) {
  const host = resolveApiHost();
  if (!host) throw new Error('请配置当前小程序环境的服务地址');
  return withPrefix ? `${host}${env.apiPrefix}` : host;
}

module.exports = {
  env,
  getBaseURL,
  canUseDevLogin,
  DEV_API_HOST_STORAGE_KEY
};
