const { getBaseURL } = require('../config/env');
const { getLang, setLang, dictionary, syncTabBar } = require('./i18n');

function navLayout() {
  let info = {};
  let capsule = {};
  try {
    info = wx.getWindowInfo ? wx.getWindowInfo() : wx.getSystemInfoSync();
  } catch (error) {
    try { info = wx.getSystemInfoSync(); } catch (fallbackError) {}
  }
  try { capsule = wx.getMenuButtonBoundingClientRect() || {}; } catch (error) {}
  const width = info.windowWidth || info.screenWidth || 375;
  const statusBarHeight = info.statusBarHeight ?? Math.max(0, (capsule.top || 28) - 8);
  const gap = Math.max(0, capsule.top - statusBarHeight);
  return {
    statusBarHeight,
    navHeight: capsule.height > 0 && Number.isFinite(gap) ? capsule.height + 2 * gap : 44,
    capsuleRightPadding: (capsule.left > 0 ? width - capsule.left : 96) + width * 16 / 750
  };
}

function languageData(lang = getLang()) {
  syncTabBar(lang);
  return { lang, ui: dictionary(lang) };
}

function changeLanguage(event) {
  const lang = event.currentTarget.dataset.lang;
  setLang(lang);
  this.setData(languageData(lang));
  this.renderContent(lang);
}

function assetURL(path) {
  if (!path || /^https?:\/\//i.test(path)) return path || '';
  try {
    return getBaseURL(false) + '/' + path.replace(/^\/+/, '');
  } catch (error) {
    return '';
  }
}

function money(value) {
  return Number(value || 0).toFixed(2).replace(/\.00$/, '');
}

function vibrate() {
  try { wx.vibrateShort({ type: 'light', fail: () => {} }); } catch (error) {}
}

function toast(title) {
  wx.showToast({ title, icon: 'none' });
}

module.exports = { navLayout, languageData, changeLanguage, assetURL, money, vibrate, toast };
