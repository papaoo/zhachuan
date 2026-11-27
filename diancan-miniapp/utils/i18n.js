const { get, set } = require('./storage');

const labels = {
  tabMenu: ['点单', 'Order'],
  tabOrders: ['订单', 'Orders'],
  brand: ['库里卤炸串', 'KURI SKEWERS'],
  brandStatus: ['现炸 · 窗口自取', 'Fresh · Window Pickup'],
  ordersTitle: ['我的取餐', 'Orders'],
  search: ['搜菜名', 'Search skewers'],
  clearSearch: ['清除搜索', 'Clear search'],
  signature: ['招牌', 'Top'],
  add: ['加一份', 'Add one'],
  minus: ['减一份', 'Remove one'],
  soldOut: ['售罄', 'Sold out'],
  emptyBag: ['选几串热乎的', 'Pick your skewers'],
  bag: ['已选串品', 'Your bag'],
  checkout: ['选口味下单', 'Checkout'],
  close: ['关闭', 'Close'],
  clearBag: ['清空', 'Clear bag'],
  itemNote: ['单品备注（可选）', 'Item note (optional)'],
  addToBag: ['加入购物袋', 'Add to bag'],
  flavorTitle: ['整单口味', 'Season your order'],
  sauce: ['灵魂酱底', 'Sauce'],
  spice: ['辣度', 'Spice level'],
  options: ['小窗口贴心选项', 'Extras'],
  orderNote: ['整单备注（可选）', 'Order note (optional)'],
  place: ['立即下单', 'Place Order'],
  placing: ['正在下单…', 'Placing order…'],
  retry: ['重试', 'Retry'],
  loading: ['加载中…', 'Loading…'],
  menuError: ['菜单加载失败，请重试', 'Could not load the menu. Try again.'],
  removeSoldOut: ['请移除售罄串品后再下单', 'Remove sold-out items before ordering.'],
  noResults: ['没有找到匹配的串品', 'No matching skewers'],
  emptyMenu: ['现在没有可点的串品', 'No skewers available right now'],
  orderError: ['下单失败，请稍后重试', 'Could not place your order. Try again.'],
  orderLoadError: ['订单加载失败，请重试', 'Could not load orders. Try again.'],
  actionError: ['操作未完成，请刷新后重试', 'Refresh and try again.'],
  cartLimit: ['购物袋最多放 100 种串品', 'Your bag can hold 100 different items.'],
  emptyOrders: ['还没点过串，去选几串热乎的？', 'No orders yet. Pick some hot skewers?'],
  browse: ['去点单', 'Browse Menu'],
  pickupNo: ['取餐号', 'Pickup number'],
  history: ['历史订单', 'Order History'],
  again: ['再来一单', 'Order Again'],
  reorderEmpty: ['这些串品暂时点不了', 'These items are currently unavailable.'],
  reorderPartial: ['已加入可点串品', 'Available items added to your bag.'],
  qty: ['件', 'items'],
  oneItem: ['件', 'item'],
  total: ['合计', 'Total'],
  paidTotal: ['实付', 'Paid'],
  pendingPayment: ['待支付', 'Payment due'],
  paid: ['已支付', 'Paid'],
  cancelled: ['已取消', 'Cancelled'],
  accepted: ['已接单', 'Accepted'],
  frying: ['现炸中', 'Frying'],
  ready: ['请到窗口取餐', 'Ready'],
  collected: ['已取餐', 'Picked Up'],
  readyHint: ['请凭取餐号到窗口取餐', 'Show your pickup number at the window'],
  queue: ['前面还有 {count} 单正在炸', '{count} orders ahead'],
  queueOne: ['前面还有 {count} 单正在炸', '{count} order ahead'],
  demoPay: ['立即模拟支付', 'Demo Pay'],
  collect: ['我已取餐', 'Mark Collected'],
  sauceClassic: ['老式甜辣酱', 'Classic Sweet-Spicy'],
  sauceSesame: ['浓郁麻酱', 'Rich Sesame Paste'],
  sauceGarlic: ['蒜蓉辣酱', 'Garlic Chili Sauce'],
  sauceDuo: ['甜辣+麻酱双拼', 'Sweet-Spicy + Sesame'],
  sauceDry: ['只要干料（孜然芝麻）', 'Dry Cumin Rub Only'],
  spiceNone: ['不辣', 'No Spice'],
  spiceMild: ['微辣', 'Mild'],
  spiceMedium: ['东北中辣', 'Medium'],
  spiceExtra: ['特辣', 'Extra Hot'],
  extraSauce: ['多刷酱', 'Extra Sauce'],
  lightSauce: ['少刷酱', 'Light Sauce'],
  sauceOnSide: ['酱料分袋', 'Sauce on Side'],
  crispy: ['炸老一点', 'Extra Crispy']
};

function getLang() {
  return get('kuri_lang') === 'en' ? 'en' : 'zh';
}

function setLang(lang) {
  set('kuri_lang', lang === 'en' ? 'en' : 'zh');
}

function t(key, lang = getLang()) {
  return labels[key]?.[lang === 'en' ? 1 : 0] || key;
}

function dictionary(lang) {
  return Object.fromEntries(Object.keys(labels).map(key => [key, t(key, lang)]));
}

function syncTabBar(lang = getLang()) {
  ['tabMenu', 'tabOrders'].forEach((key, index) => {
    wx.setTabBarItem({ index, text: t(key, lang), fail: () => {} });
  });
}

module.exports = { getLang, setLang, t, dictionary, syncTabBar };
