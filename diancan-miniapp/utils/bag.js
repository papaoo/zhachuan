const { get, set } = require('./storage');

const BAG_KEY = 'kuri_bag';
const RECENT_ORDER_KEY = 'kuri_recent_order_id';
const MAX_LINES = 100;
const MAX_QUANTITY = 2147483647;

function getBag() {
  const bag = get(BAG_KEY);
  return Array.isArray(bag) ? bag : [];
}

function saveBag(bag) {
  set(BAG_KEY, bag);
}

function changeBag(bag, dishId, delta, remark) {
  const line = bag.find(item => item.dishId === dishId);
  const quantity = (line?.quantity || 0) + delta;
  if (quantity > MAX_QUANTITY || (!line && bag.length >= MAX_LINES)) return null;
  if (quantity <= 0) return bag.filter(item => item.dishId !== dishId);
  const next = { dishId, quantity, remark: remark ?? line?.remark ?? '' };
  return line ? bag.map(item => item === line ? next : item) : [...bag, next];
}

module.exports = { getBag, saveBag, changeBag, RECENT_ORDER_KEY };
