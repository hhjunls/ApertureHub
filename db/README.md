# ApertureHub 数据库说明

## 实例信息

| 项 | 值 |
| --- | --- |
| 地址 | `127.0.0.1:3307` |
| 数据库 | `ApertureHub`（Windows 下库名不区分大小写） |
| 版本 | MySQL 9.7.4（兼容 8.0.16+） |
| 字符集 | `utf8mb4` / `utf8mb4_0900_ai_ci` |

## 初始化顺序

两个脚本都只对**空库**执行一次：

```bash
mysql -h 127.0.0.1 -P 3307 -u root -p --default-character-set=utf8mb4 < 01-schema.sql
mysql -h 127.0.0.1 -P 3307 -u root -p --default-character-set=utf8mb4 < 02-demo-data.sql
```

`01-schema.sql` 只建七张表，不含数据；`02-demo-data.sql` 写入演示数据。重复执行会因主键/唯一键冲突中止，不会静默覆盖。

## 教学账号

密码统一为 `123456`，仅限本地教学。

| 用户名 | 角色 | 状态 | 用途 |
| --- | --- | --- | --- |
| `alice` | CUSTOMER | ENABLED | 正常下单、五状态订单、购物车演示 |
| `bob` | CUSTOMER | ENABLED | 跨账号隔离演示 |
| `admin` | ADMIN | ENABLED | 管理端登录 |
| `frozen` | CUSTOMER | DISABLED | 禁用账号拦截演示 |

## 数据规模

| 表 | 行数 | 说明 |
| --- | --- | --- |
| `store_user` | 4 | 2 个普通用户、1 个管理员、1 个禁用账号 |
| `category` | 16 | 4 个一级 × 3 个二级 |
| `product` | 19 | 上架 17、下架 2；售罄 3；低库存 2；无相册 1 |
| `product_image` | 36 | 每个商品 2 张，`FOTOPRO-X4C` 故意不配 |
| `sales_order` | 10 | alice/bob 各 5 张，覆盖五种状态 |
| `sales_order_item` | 19 | 含 `spec_snapshot` 规格快照 |
| `cart_item` | 6 | alice 4 条（含 1 条售罄失效条目）、bob 2 条 |

## 可直接演示的边界数据

| 场景 | 数据 |
| --- | --- |
| 售罄不可加购 | `FUJI-X100VI`、`DJI-RS3MINI`（stock=0，仍 ON_SALE） |
| 库存不足 | `NIKON-D850`、`SIGMA-1835T2`（stock=2）；`NIKON-Z24120`（stock=0） |
| 已下架 | `CANON-LPE6NH`（DRAFT，用户端不应出现） |
| 无相册回退封面 | `FOTOPRO-X4C` |
| 购物车失效条目 | alice 的 `DJI-RS3MINI`（售罄，不可结算） |
| 五状态订单 | `DEMO-202611-AL-01`~`AL-05`、`BO-01`~`BO-05` |
| 快照不随商品变化 | 修改商品价格/名称后，历史订单明细不变 |
| 库存预警（P1） | `NIKON-D850`、`SIGMA-1835T2`（stock=2） |

订单 `DEMO-202611-*` 专用于教学样例。订单金额与明细一致，非取消订单已扣库存并递增 `version`；取消订单净影响为 0。

## 图片路径约定

`cover_image` 与 `product_image.image_path` 统一为：

```
images/products/<SKU>/1.jpg
images/products/<SKU>/2.jpg
```

对应 `src/main/resources/static/images/products/<SKU>/`。当前工程尚未放入图片文件，页面加载不到时会走占位图逻辑；补充素材时按上述目录放置即可，无需改数据。

## 重置方法

```sql
DROP DATABASE ApertureHub;
```

然后重新执行两个脚本。不要在应用运行中重置。
