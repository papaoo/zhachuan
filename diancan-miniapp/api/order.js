const { request } = require('../utils/request');

function createOrder(payload) {
  return request({ url: '/order', method: 'POST', data: payload });
}

function addOrderItem(id, payload) {
  return request({ url: `/order/${id}/add-item`, method: 'POST', data: payload });
}

function rushItem(orderId, itemId) {
  return request({ url: `/order/${orderId}/rush/${itemId}`, method: 'POST' });
}

function getOrder(id) {
  return request({ url: `/order/${id}` });
}

function getTableOrders(tableId) {
  return request({ url: `/order/table/${tableId}` });
}

function getMyOrders() {
  return request({ url: '/order/mine' });
}

function demoPay(id) {
  return request({ url: `/order/${encodeURIComponent(id)}/dev-pay`, method: 'POST' });
}

function collectOrder(id) {
  return request({ url: `/order/${encodeURIComponent(id)}/collect`, method: 'PUT' });
}

module.exports = {
  getMyOrders,
  demoPay,
  collectOrder,
  createOrder,
  addOrderItem,
  rushItem,
  getOrder,
  getTableOrders
};
