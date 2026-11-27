const { env, getBaseURL } = require('../config/env');
const { getSessionToken } = require('./storage');

const LOCAL_IMAGE_FIELDS = new Set(['image', 'imageUrl', 'imageView', 'thumbnail', 'dishImage', 'icon']);
const REQUEST_TIMEOUT = 10000;
const NETWORK_ERROR_MESSAGE = '接口连接失败，请检查后端服务和小程序服务地址配置';

function serializeQuery(params) {
  if (!params) return '';
  const query = Object.keys(params)
    .filter((key) => params[key] !== undefined && params[key] !== null && params[key] !== '')
    .map((key) => `${encodeURIComponent(key)}=${encodeURIComponent(params[key])}`)
    .join('&');
  return query ? `?${query}` : '';
}

function resolveLocalImages(value, apiHost) {
  if (!value || typeof value !== 'object') return value;

  for (const [key, entry] of Object.entries(value)) {
    if (LOCAL_IMAGE_FIELDS.has(key) && typeof entry === 'string' && /^\/(?:api\/)?kuri\//.test(entry)) {
      value[key] = `${apiHost}${entry.startsWith('/api/') ? entry : `/api${entry}`}`;
    } else if (entry && typeof entry === 'object') {
      resolveLocalImages(entry, apiHost);
    }
  }
  return value;
}

function normalizeError(err) {
  if (typeof err === 'string') return new Error(err);
  if (err instanceof Error) {
    if (/timeout|timed out|connection|request:fail/i.test(err.message || '')) {
      return new Error(NETWORK_ERROR_MESSAGE);
    }
    return err;
  }
  if (err && typeof err === 'object') {
    const errMsg = err.errMsg || err.message || '';
    if (errMsg) {
      if (/timeout|timed out|connection|request:fail/i.test(errMsg)) {
        return new Error(NETWORK_ERROR_MESSAGE);
      }
      return new Error(String(errMsg));
    }
  }
  return new Error('请求失败');
}

async function requestRaw({ url, method = 'GET', data, params, header = {}, withPrefix = true }) {
  const apiHost = env.apiHost;
  const token = getSessionToken(apiHost);
  const baseURL = getBaseURL(withPrefix);
  const appPrefix = withPrefix ? '/app' : '';
  const fullUrl = `${baseURL}${appPrefix}${url}${serializeQuery(params)}`;

  return new Promise((resolve, reject) => {
    wx.request({
      url: fullUrl,
      method,
      data,
      header: {
        'Content-Type': 'application/json',
        ...(token ? { Authorization: token } : {}),
        ...header
      },
      timeout: REQUEST_TIMEOUT,
      success: (res) => {
        const payload = res.data || {};
        const httpError = res.statusCode < 200 || res.statusCode >= 300;
        if (httpError || (payload.code !== undefined && payload.code !== 200)) {
          const error = new Error(payload.message || '请求失败');
          error.code = Number(payload.code ?? res.statusCode);
          error.statusCode = res.statusCode;
          reject(error);
          return;
        }
        resolve(resolveLocalImages(payload, apiHost));
      },
      fail: (err) => {
        console.error('小程序请求失败', { url: fullUrl, err });
        reject(normalizeError(err));
      }
    });
  });
}

function request(options) {
  return requestRaw(options).then((res) => (res.data !== undefined ? res.data : res));
}

module.exports = {
  request,
  requestRaw
};
