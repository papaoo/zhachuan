# 库里卤炸串 · Wave 2 对接契约

本机 API 基址为 `http://127.0.0.1:18942/api`。静态图片路径相对于 `http://127.0.0.1:18942` 解析。请求体使用 JSON。成功包为 `{"code":200,"message":"操作成功","data":…}`，以业务码判断成功。登录后发送 `Authorization: <token>`，值为原始 token。雪花 ID 和长整型字段按字符串传输，保留 ID 的原始字符串以避免精度丢失。

## 顾客端

| 方法与路径（相对于 API 基址） | 请求 | 成功时的 data |
|---|---|---|
| POST `/app/auth/dev-login` | 无请求体。本机 dev 环境的固定测试顾客 | `{userId,username,nickname,avatar,token}` |
| POST `/app/auth/silent-login` | `{"code":"wx.login 返回的一次性 code"}`，需要配置微信凭证 | 与开发登录相同。该入口未用真实微信凭证联调 |
| GET `/app/dish/category/list` | 匿名，无参数 | 按 sort 排序的分类数组，使用 `id,name,nameEn,sort` |
| GET `/app/dish/list` | 匿名，无参数 | 以分类 id 字符串为键，值为该组在售可点的菜品数组。每项含 `id,name,nameEn,description,descriptionEn,price,imageUrl,thumbnail,unitLabel,unitLabelEn,isSignature,soldOut`。价格以元计，标记为数字 0/1 |
| GET `/app/dish/search?keyword=…` | 匿名，关键词 URL 编码，支持中英文名 | 菜品详情数组，含 `categoryId`、双语字段、`image,imageUrl,thumbnail` |
| GET `/app/dish/{dishId}` | 登录，无请求体 | 单个菜品详情，与搜索项同形 |
| POST `/app/order` | 登录。窗口单省略 tableId，直接提交 items，见下例 | 单个订单，含明细、取餐号及队列 |
| GET `/app/order/mine` | 登录，无参数 | 当前 openid 的订单数组，最新订单在前，含历史堂食单 |
| GET `/app/order/{id}` | 登录，无参数 | 单个订单。其他顾客的窗口单返回业务码 4001 |
| POST `/app/order/{id}/dev-pay` | 本机模拟顾客登录，无请求体 | 订单，成功后 `status=1,paidAmount=actualAmount`。本机复用现金结算，不向支付平台扣款 |
| PUT `/app/order/{id}/collect` | 登录，无请求体。限本人已支付且 READY 的窗口单 | 订单，`progressStatus="COMPLETED"`。已取餐单可重复确认 |

### 窗口建单

```json
{
  "items": [{"dishId":"926001","quantity":1,"remark":"单品备注，可省略"}],
  "paymentMode":1,
  "flavorSnapshot":{
    "sauce":"老式甜辣酱",
    "spice":"东北中辣",
    "options":["酱料分袋"],
    "note":"炸老一点"
  }
}
```

items 为 1–100 行，每行 quantity 为正整数。支付模式默认为 1（餐后付）。价格和菜名由服务端读取。整单 remark 可省略。窗口单暂不使用优惠券、积分或旧桌台购物车。省略整个 flavorSnapshot 时默认老式甜辣酱、东北中辣、空选项和空备注。酱底、辣度、选项直接保存展示文本，建议 Wave 2 存中文标准值，在英文界面做本地翻译。sauce、spice、note 长度上限分别为 60、40、240 个字符。options 最多 8 项，每项最长 40 字。

订单字段包括 `id,orderNo,tableId,tableCode,pickupNo,fulfillmentMode,progressStatus,flavorSnapshot,aheadCount,createTime,originalAmount,actualAmount,paidAmount,paymentMode,status,items`。窗口单 tableId 为 null，tableCode 为「窗口自取」。flavorSnapshot 为 JSON 对象。aheadCount 的实际线格式为字符串，例如 `"0"`，显示或比较时使用 `Number(order.aheadCount)`。订单项字段为 `id,orderId,dishId,dishName,dishImage,price,quantity,amount,remark,status,paymentStatus,isGift,addedAt`。历史菜名为中文快照，英文可按 dishId 对应菜单。旧堂食单允许 pickupNo、flavorSnapshot 和 progressStatus 为空。

制作状态依次为 `PENDING_ACCEPT → FRYING → READY → COMPLETED`。开启自动接单时从 FRYING 开始。订单 status 单独表示支付状态（0 待支付、1 已支付），制作状态更新后重新读取订单。当前制作卡筛选 fulfillmentMode 为 WINDOW_PICKUP、progressStatus 尚未 COMPLETED 的有效订单。

## 工作台与后厨

| 方法与路径 | 请求 | 成功时的 data |
|---|---|---|
| POST `/auth/login` | `{username,password}` | 含 token 的登录对象，后续请求使用工作台 token |
| GET `/admin/order/list` | 查询参数 `fulfillmentMode=WINDOW_PICKUP`，可选 `status,pageNum,pageSize` | 分页对象，`list` 为订单数组 |
| GET `/admin/order/{id}` | 无请求体 | 订单详情，另含 operationLogs |
| GET `/app/kitchen/tasks` | 无参数 | 在制菜品数组，含 `id,orderId,orderNo,tableCode,dishId,dishName,dishImage,quantity,remark,status,pickupNo,progressStatus,fulfillmentMode,flavorSnapshot` |
| PUT `/app/kitchen/task/{itemId}/accept` | 后厨任务项 id，无请求体 | 空。首项接单推进整单到 FRYING |
| PUT `/app/kitchen/task/{itemId}/complete` | 后厨任务项 id，无请求体 | 空。最后一项完成推进整单到 READY |
| PUT `/admin/order/{id}/collect` | 后台账号，无请求体 | 已支付、已出餐的窗口单推进到 COMPLETED，返回订单 |
