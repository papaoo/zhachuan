const { env, canUseDevLogin } = require('../config/env');
const { requestRaw } = require('./request');
const { KEYS, get, set, remove, getSessionToken } = require('./storage');

/**
 * 调用 wx.login 获取临时凭证 code
 */
function wxLogin() {
  return new Promise((resolve, reject) => {
    wx.login({
      success: (res) => {
        if (res.code) resolve(res.code);
        else reject(new Error('获取微信登录 code 失败'));
      },
      fail: reject
    });
  });
}

/**
 * 从本地存储恢复登录态
 */
function restoreSession() {
  const token = getSessionToken();
  return {
    token,
    openid: token ? get(KEYS.OPENID) : ''
  };
}

/**
 * 检查是否有有效 token
 */
function isLoggedIn() {
  return !!getSessionToken();
}

function getSessionUser() {
  return isLoggedIn() ? get(KEYS.USER_INFO) || null : null;
}

function phonePermissionMessage(detail = {}) {
  const message = detail.errMsg || '';
  if (Number(detail.errno) === 112 || /privacy agreement/i.test(message)) {
    return '微信隐私指引尚未声明手机号权限';
  }
  return message || '请授权手机号';
}

function clearSession() {
  remove(KEYS.TOKEN);
  remove(KEYS.OPENID);
  remove(KEYS.USER_INFO);
  remove(KEYS.DEV_SESSION_HOST);
}

function saveSession(data, devHost = '') {
  if (!data || !data.token) throw new Error('登录服务未返回有效凭证');

  if (devHost) {
    set(KEYS.DEV_SESSION_HOST, devHost);
  } else {
    remove(KEYS.DEV_SESSION_HOST);
  }
  set(KEYS.USER_INFO, {
    userId: data.userId,
    username: data.username,
    nickname: data.nickname,
    avatar: data.avatar,
    localPreview: Boolean(devHost)
  });
  set(KEYS.TOKEN, data.token);
  return data.token;
}

/**
 * 手机号登录：将 code 和 phoneCode 发给后端换取 token
 *
 * @param {string} code       wx.login 返回的临时凭证
 * @param {string} phoneCode  getPhoneNumber 按钮返回的 code
 * @returns {Promise<string>} token
 */
async function phoneLogin(code, phoneCode) {
  const res = await requestRaw({
    url: env.loginPath,
    method: 'POST',
    data: { code, phoneCode },
    withPrefix: false
  });
  return saveSession(res.data);
}

async function devLogin() {
  const apiHost = env.apiHost;
  if (!canUseDevLogin(apiHost)) throw new Error('请在微信开发者工具中连接本机后端');

  const res = await requestRaw({
    url: '/auth/dev-login',
    method: 'POST'
  });
  return saveSession(res.data, apiHost);
}

let pendingLogin;

async function silentLogin() {
  if (canUseDevLogin()) return devLogin();
  const code = await wxLogin();
  const res = await requestRaw({ url: '/auth/silent-login', method: 'POST', data: { code } });
  return saveSession(res.data);
}

async function ensureSession() {
  const token = getSessionToken();
  if (token) return token;
  if (!pendingLogin) {
    pendingLogin = silentLogin().finally(() => { pendingLogin = null; });
  }
  return pendingLogin;
}

async function withSession(action) {
  const token = await ensureSession();
  try {
    return await action();
  } catch (error) {
    if (error.code !== 401 && error.statusCode !== 401) throw error;
    if (getSessionToken() === token) clearSession();
    await ensureSession();
    return action();
  }
}

module.exports = {
  withSession,
  wxLogin,
  restoreSession,
  isLoggedIn,
  getSessionUser,
  phonePermissionMessage,
  clearSession,
  phoneLogin,
  devLogin
};
