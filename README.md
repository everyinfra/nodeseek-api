# NodeSeek API

[English](#english) · [中文](#中文)

## English

This repo reads public NodeSeek data with Python or curl. You can read the latest posts and a board's posts, plus a post's full text and its comments. You need one EveryInfra API key. You do not need a NodeSeek account or cookie. The same API also works as an MCP tool in Claude and Cursor. Billing is per call: these 4 capabilities cost $0.79 per 1,000 calls (about $0.00079 per call). Failed calls and empty results are not charged. The EveryInfra NodeSeek API has 4 capabilities, all listed on the platform page: <https://everyinfra.com/en/nodeseek-api?utm_source=github&utm_medium=example_repo&utm_campaign=nodeseek-api&utm_content=en_intro>

### Quick start

```bash
git clone https://github.com/everyinfra/nodeseek-api.git
cd nodeseek-api
pip install -r requirements.txt
export EVERYINFRA_API_KEY=<your API key>
python main.py latest --out latest.csv
python main.py board daily --out board.csv
python main.py post "<post url>" --out post.json
python main.py comments https://www.nodeseek.com/post-1098962-1 --out comments.csv
```

- For `board`, pass a board slug such as daily or trade.
- For `post` and `comments`, pass a link like https://www.nodeseek.com/post-<id>-1, or just the id; the `url` from a list row works.
- Without `--out`, the command prints the first 3 rows as JSON. With `--out`, it saves a .csv or .json file. The CSV has a BOM, so Excel opens it without garbled text.
- `--pages N` follows `next_page_token` for N pages. Each page counts as one call.
- Register at everyinfra.com, then create the API key in the console. Steps: <https://everyinfra.com/en/docs?utm_source=github&utm_medium=example_repo&utm_campaign=nodeseek-api&utm_content=en_quickstart#quickstart>

### curl

```bash
curl -X POST https://api.everyinfra.com/api/v1/social \
  -H "Authorization: Bearer $EVERYINFRA_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"platform":"nodeseek","action":"latest_posts","params":{}}'
```

All capabilities use the same URL. Change `action` and `params` to call another one. Examples for `category_posts`, `post_detail`, and `comments` are in [examples/curl.sh](examples/curl.sh).

### Claude and Cursor (MCP)

The remote MCP URL is <https://api.everyinfra.com/mcp>. Add the `Authorization: Bearer` header with your API key. EveryInfra runs the server, so you install no local program.

Claude Code:

```bash
claude mcp add --transport http everyinfra https://api.everyinfra.com/mcp --header "Authorization: Bearer <API Key>"
```

Cursor and other clients that read `mcp.json` ([examples/mcp.json](examples/mcp.json)):

```json
{
  "mcpServers": {
    "everyinfra": {
      "url": "https://api.everyinfra.com/mcp",
      "headers": {
        "Authorization": "Bearer <API Key>"
      }
    }
  }
}
```

Custom connectors in Claude on the web and desktop, and ChatGPT, accept only a URL. Enter <https://api.everyinfra.com/mcp/all>, sign in to EveryInfra when asked, and allow access. You do not need to enter a key. Full steps: <https://everyinfra.com/en/mcp-server?utm_source=github&utm_medium=example_repo&utm_campaign=nodeseek-api&utm_content=en_mcp>

### Price

| `action` | Per 1,000 calls |
|---|---|
| `latest_posts` | $0.79 |
| `category_posts` | $0.79 |
| `post_detail` | $0.79 |
| `comments` | $0.79 |

- Billing is per call, about $0.00079 each. Failed calls, empty results, parameter errors, and authentication failures are not charged.
- Each page fetched with `--pages` counts as one call.
- A new account gets a $1 trial allowance, valid for 24 hours. No credit card is needed. How to claim it: <https://everyinfra.com/en/pricing?utm_source=github&utm_medium=example_repo&utm_campaign=nodeseek-api&utm_content=en_pricing>

### Fields

These are the fields that the 4 capabilities returned in our test. Each meaning is the first sentence of the field's entry in the API documentation. The link under each table has the full text.

#### `latest_posts` (latest posts)

| Field | Meaning |
|---|---|
| `id` | Post number on `latest_posts`, `category_posts` and `post_detail`; on `comments`, the reply's number. |
| `url` | Link to the record on the platform. |
| `title` | Title. null when the platform has no titles (for example text-only posts). |
| `excerpt` | The post summary shown in the site's lists; absent for some posts. |
| `posted_at` | Publish time in ISO 8601, UTC (for example 2026-08-07T12:34:56+00:00). |
| `author_username` | Author's username (@handle), usually usable in URLs. |
| `category` | On `latest_posts` and `category_posts`, the category slug (such as daily); on `post_detail`, the category name as the site shows it. |
| `rank` | Position of the row in this response, from 1. |
| `collected_at` | When this data was collected (ISO 8601, UTC). |
| `platform` | Source platform identifier, the same as platform in the request (for example xiaohongshu, tiktok). |

All parameters and fields: <https://everyinfra.com/en/nodeseek-api/latest_posts?utm_source=github&utm_medium=example_repo&utm_campaign=nodeseek-api&utm_content=en_fields_latest_posts>

#### `category_posts` (category posts)

| Field | Meaning |
|---|---|
| `id` | Post number on `latest_posts`, `category_posts` and `post_detail`; on `comments`, the reply's number. |
| `url` | Link to the record on the platform. |
| `title` | Title. null when the platform has no titles (for example text-only posts). |
| `rank` | Position of the row in this response, from 1. |
| `collected_at` | When this data was collected (ISO 8601, UTC). |
| `platform` | Source platform identifier, the same as platform in the request (for example xiaohongshu, tiktok). |

All parameters and fields: <https://everyinfra.com/en/nodeseek-api/category_posts?utm_source=github&utm_medium=example_repo&utm_campaign=nodeseek-api&utm_content=en_fields_category_posts>

#### `post_detail` (post details)

| Field | Meaning |
|---|---|
| `id` | Post number on `latest_posts`, `category_posts` and `post_detail`; on `comments`, the reply's number. |
| `url` | Link to the record on the platform. |
| `title` | Title. null when the platform has no titles (for example text-only posts). |
| `text` | Body text with HTML removed, returned in full and never cut short (on a few platforms the list results themselves carry only an excerpt; the platform's field notes say so). |
| `posted_at` | Publish time in ISO 8601, UTC (for example 2026-08-07T12:34:56+00:00). |
| `author_username` | Author's username (@handle), usually usable in URLs. |
| `author_id` | Numeric ID of the author. |
| `category` | On `latest_posts` and `category_posts`, the category slug (such as daily); on `post_detail`, the category name as the site shows it. |
| `category_id` | Category slug of the post, such as review; pass it as `category` to `category_posts`. |
| `comment_count` | Number of replies, present only when all replies fit on one page; for longer threads use `post_page_count` from `comments`. |
| `like_count` | Likes. null means the platform or this capability does not disclose it; it is not 0. |
| `view_count` | Views or plays. null means not disclosed, not 0. |
| `collected_at` | When this data was collected (ISO 8601, UTC). |
| `platform` | Source platform identifier, the same as platform in the request (for example xiaohongshu, tiktok). |

All parameters and fields: <https://everyinfra.com/en/nodeseek-api/post_detail?utm_source=github&utm_medium=example_repo&utm_campaign=nodeseek-api&utm_content=en_fields_post_detail>

#### `comments` (comments)

| Field | Meaning |
|---|---|
| `id` | Post number on `latest_posts`, `category_posts` and `post_detail`; on `comments`, the reply's number. |
| `post_id` | Number of the post this reply belongs to. |
| `post_url` | Link to the post this reply belongs to. |
| `text` | Body text with HTML removed, returned in full and never cut short (on a few platforms the list results themselves carry only an excerpt; the platform's field notes say so). |
| `posted_at` | Publish time in ISO 8601, UTC (for example 2026-08-07T12:34:56+00:00). |
| `author_username` | Author's username (@handle), usually usable in URLs. |
| `author_id` | Numeric ID of the author. |
| `author_avatar_url` | Link to the reply author's avatar image. |
| `floor_number` | Floor number of the reply, from 1; the opening post is floor 0 and is not included. |
| `like_count` | Likes. null means the platform or this capability does not disclose it; it is not 0. |
| `rank` | Position of the row in this response, from 1. |
| `post_page_count` | How many reply pages the post has, up to 10 replies per page. |
| `collected_at` | When this data was collected (ISO 8601, UTC). |
| `platform` | Source platform identifier, the same as platform in the request (for example xiaohongshu, tiktok). |

All parameters and fields: <https://everyinfra.com/en/nodeseek-api/comments?utm_source=github&utm_medium=example_repo&utm_campaign=nodeseek-api&utm_content=en_fields_comments>

### FAQ

**Do I need a NodeSeek account or cookie to call the API?**

No. Send the `Authorization: Bearer` header with your API key. The request body holds `platform`, `action`, and the capability parameters. You do not scan a QR code, keep a login session, or open a browser.

**How much does it cost? Are failed calls charged? Is there a free allowance?**

Billing is per call, from $0.79 per 1,000 calls. Failed calls, empty results, parameter errors, and authentication failures are not charged. A new account gets a $1 trial allowance, valid for 24 hours. No credit card is needed. How to claim it: <https://everyinfra.com/en/pricing?utm_source=github&utm_medium=example_repo&utm_campaign=nodeseek-api&utm_content=en_faq>

**Can I connect the NodeSeek API to Claude or Cursor?**

Yes. The remote MCP URL is <https://api.everyinfra.com/mcp>. Add the `Authorization: Bearer` header with your API key. You install no local program. Setup for Claude, Cursor, ChatGPT, and Claude Code: <https://everyinfra.com/en/mcp-server?utm_source=github&utm_medium=example_repo&utm_campaign=nodeseek-api&utm_content=en_faq>.

**What legal points apply when I use NodeSeek data?**

The EveryInfra Terms of Service require you to make sure your use of the data follows applicable law and the terms of the relevant platform. Do not use the data for anything illegal or anything that violates privacy or intellectual property rights. Do not use bulk scraping for harassment, fraud, or other abuse. When you use personal information such as nicknames and avatars, keep only the fields your business needs.

**Which NodeSeek data can I get?**

The EveryInfra NodeSeek API has 4 capabilities:

- latest posts
- category posts
- post details
- comments

Parameters and return fields for each capability are on the platform page: <https://everyinfra.com/en/nodeseek-api?utm_source=github&utm_medium=example_repo&utm_campaign=nodeseek-api&utm_content=en_faq>

### Tested

Before release, we ran the 4 commands in Quick start against the live API with this repo's code.

| Command | Time (Singapore, UTC+8) | Rows | Charged |
|---|---|---|---|
| `python main.py latest --out latest.csv` | 2026-12-06 01:27 | 20 | $0.000792 |
| `python main.py board daily --out board.csv` | 2026-12-06 01:27 | 104 | $0.000792 |
| `python main.py post "<post url>" --out post.json` | 2026-12-06 01:28 | 1 | $0.000792 |
| `python main.py comments https://www.nodeseek.com/post-1098962-1 --out comments.csv` | 2026-12-06 01:35 | 9 | $0.000792 |

## 中文

本仓库用 Python 或 curl 读 NodeSeek 公开数据：读最新帖子和板块下的帖子，帖子正文和评论。只需一把 EveryInfra API Key，不用 NodeSeek 账号和 Cookie，也能作为 MCP 工具接进 Claude、Cursor。按调用次数计费，这 4 个能力每千次 $0.79（每次约 $0.00079），失败和空结果不收费。NodeSeek 共 4 个能力：<https://everyinfra.com/nodeseek-api?utm_source=github&utm_medium=example_repo&utm_campaign=nodeseek-api&utm_content=zh_intro>

### 快速开始

```bash
git clone https://github.com/everyinfra/nodeseek-api.git
cd nodeseek-api
pip install -r requirements.txt
export EVERYINFRA_API_KEY=<你的 API Key>
python main.py latest --out latest.csv
python main.py board daily --out board.csv
python main.py post "<帖子链接>" --out post.json
python main.py comments https://www.nodeseek.com/post-1098962-1 --out comments.csv
```

- `board` 传板块 slug，如 daily、trade。
- `post` 和 `comments` 传 https://www.nodeseek.com/post-<编号>-1 形式的链接，也可以只传编号；可用列表结果里的 `url`。
- 不加 `--out` 时打印前 3 条 JSON；加 `--out` 存成 .csv 或 .json。CSV 带 BOM，Excel 直接打开不乱码。
- `--pages N` 按 `next_page_token` 翻页，每翻一页算一次调用。
- API Key 在 everyinfra.com 注册后到控制台创建，步骤见 <https://everyinfra.com/docs?utm_source=github&utm_medium=example_repo&utm_campaign=nodeseek-api&utm_content=zh_quickstart#quickstart>

### 用 curl 调

```bash
curl -X POST https://api.everyinfra.com/api/v1/social \
  -H "Authorization: Bearer $EVERYINFRA_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"platform":"nodeseek","action":"latest_posts","params":{}}'
```

所有能力都发到同一个地址，换 `action` 和 `params` 就行；`category_posts`、`post_detail`、`comments` 的写法见 [examples/curl.sh](examples/curl.sh)。

### 接进 Claude、Cursor（MCP）

远程 MCP 地址是 <https://api.everyinfra.com/mcp>，请求头加 `Authorization: Bearer` 和 API Key；服务器由 EveryInfra 运行，不用装本地程序。

Claude Code：

```bash
claude mcp add --transport http everyinfra https://api.everyinfra.com/mcp --header "Authorization: Bearer <API Key>"
```

Cursor 等读 `mcp.json` 的客户端（[examples/mcp.json](examples/mcp.json)）：

```json
{
  "mcpServers": {
    "everyinfra": {
      "url": "https://api.everyinfra.com/mcp",
      "headers": {
        "Authorization": "Bearer <API Key>"
      }
    }
  }
}
```

Claude 网页版和桌面版的自定义连接器、ChatGPT 只能填网址：填 <https://api.everyinfra.com/mcp/all>，连接时登录 EveryInfra 并允许，不用填 Key。完整步骤见 <https://everyinfra.com/mcp-server?utm_source=github&utm_medium=example_repo&utm_campaign=nodeseek-api&utm_content=zh_mcp>

### 价格

| 能力 | `action` | 每千次 |
|---|---|---|
| 最新帖子 | `latest_posts` | $0.79 |
| 板块下的帖子 | `category_posts` | $0.79 |
| 内容详情 | `post_detail` | $0.79 |
| 评论 | `comments` | $0.79 |

- 按调用次数计费，每次约 $0.00079；失败、空结果、参数错误和鉴权失败都不收费。
- `--pages` 翻的每一页算一次调用。
- 新账号有 $1 试用额度，24 小时内有效，不用信用卡，领取方式见 <https://everyinfra.com/pricing?utm_source=github&utm_medium=example_repo&utm_campaign=nodeseek-api&utm_content=zh_pricing>

### 返回字段

下面是这 4 个能力实测返回的字段，含义取自接口文档每条说明的第一句，完整说明在每张表下面的链接里。

#### `latest_posts`（最新帖子）

| 字段 | 含义 |
|---|---|
| `id` | 编号：帖子编号（latest_posts、category_posts、post_detail），或回帖的楼层编号（comments），一串数字。 |
| `url` | 该记录在原平台上的可访问链接。 |
| `title` | 标题。 |
| `excerpt` | 帖子摘要（latest_posts、category_posts），站内列表上显示的那一段；有的帖子没有。 |
| `posted_at` | 发布时间，ISO 8601 格式、UTC 时区（如 2026-08-07T12:34:56+00:00）。 |
| `author_username` | 作者用户名（@handle），通常可用于拼 URL。 |
| `category` | 板块：latest_posts、category_posts 里是板块 slug（如 daily），post_detail 里是板块名（如 测评）；置顶帖可能没有。 |
| `rank` | 这一行在这一次结果里的位置，从 1 开始（latest_posts、category_posts、comments）。 |
| `collected_at` | 这条数据的抓取时刻（ISO 8601，UTC）。 |
| `platform` | 数据来源平台标识，与请求里的 platform 一致（如 xiaohongshu、tiktok）。 |

完整参数和字段：<https://everyinfra.com/nodeseek-api/latest_posts?utm_source=github&utm_medium=example_repo&utm_campaign=nodeseek-api&utm_content=zh_fields_latest_posts>

#### `category_posts`（板块下的帖子）

| 字段 | 含义 |
|---|---|
| `id` | 编号：帖子编号（latest_posts、category_posts、post_detail），或回帖的楼层编号（comments），一串数字。 |
| `url` | 该记录在原平台上的可访问链接。 |
| `title` | 标题。 |
| `rank` | 这一行在这一次结果里的位置，从 1 开始（latest_posts、category_posts、comments）。 |
| `collected_at` | 这条数据的抓取时刻（ISO 8601，UTC）。 |
| `platform` | 数据来源平台标识，与请求里的 platform 一致（如 xiaohongshu、tiktok）。 |

完整参数和字段：<https://everyinfra.com/nodeseek-api/category_posts?utm_source=github&utm_medium=example_repo&utm_campaign=nodeseek-api&utm_content=zh_fields_category_posts>

#### `post_detail`（内容详情）

| 字段 | 含义 |
|---|---|
| `id` | 编号：帖子编号（latest_posts、category_posts、post_detail），或回帖的楼层编号（comments），一串数字。 |
| `url` | 该记录在原平台上的可访问链接。 |
| `title` | 标题。 |
| `text` | 正文内容，已去除 HTML 标签，全文返回、不截断（个别平台的列表结果本身只有摘要，以该平台的字段说明为准）。 |
| `posted_at` | 发布时间，ISO 8601 格式、UTC 时区（如 2026-08-07T12:34:56+00:00）。 |
| `author_username` | 作者用户名（@handle），通常可用于拼 URL。 |
| `author_id` | 作者的数字编号（post_detail、comments）。 |
| `category` | 板块：latest_posts、category_posts 里是板块 slug（如 daily），post_detail 里是板块名（如 测评）；置顶帖可能没有。 |
| `category_id` | 板块 slug（post_detail），如 review，可以原样传给 category_posts 的 category。 |
| `comment_count` | 回帖数（post_detail）；回帖不止一页时没有这个字段，总页数看 comments 的 post_page_count。 |
| `like_count` | 点赞数。 |
| `view_count` | 浏览/播放数。 |
| `collected_at` | 这条数据的抓取时刻（ISO 8601，UTC）。 |
| `platform` | 数据来源平台标识，与请求里的 platform 一致（如 xiaohongshu、tiktok）。 |

完整参数和字段：<https://everyinfra.com/nodeseek-api/post_detail?utm_source=github&utm_medium=example_repo&utm_campaign=nodeseek-api&utm_content=zh_fields_post_detail>

#### `comments`（评论）

| 字段 | 含义 |
|---|---|
| `id` | 编号：帖子编号（latest_posts、category_posts、post_detail），或回帖的楼层编号（comments），一串数字。 |
| `post_id` | 回帖所在帖子的编号（comments）。 |
| `post_url` | 回帖所在帖子的链接（comments）。 |
| `text` | 正文内容，已去除 HTML 标签，全文返回、不截断（个别平台的列表结果本身只有摘要，以该平台的字段说明为准）。 |
| `posted_at` | 发布时间，ISO 8601 格式、UTC 时区（如 2026-08-07T12:34:56+00:00）。 |
| `author_username` | 作者用户名（@handle），通常可用于拼 URL。 |
| `author_id` | 作者的数字编号（post_detail、comments）。 |
| `author_avatar_url` | 作者头像图片链接（多数平台带签名、会过期）。 |
| `floor_number` | 回帖的楼层号（comments），从 1 开始；首帖是 0 楼，不在回帖里。 |
| `like_count` | 点赞数。 |
| `rank` | 这一行在这一次结果里的位置，从 1 开始（latest_posts、category_posts、comments）。 |
| `post_page_count` | 这个帖子的回帖一共几页（comments），每页最多 10 楼。 |
| `collected_at` | 这条数据的抓取时刻（ISO 8601，UTC）。 |
| `platform` | 数据来源平台标识，与请求里的 platform 一致（如 xiaohongshu、tiktok）。 |

完整参数和字段：<https://everyinfra.com/nodeseek-api/comments?utm_source=github&utm_medium=example_repo&utm_campaign=nodeseek-api&utm_content=zh_fields_comments>

### 常见问题

**调用时要不要提供 NodeSeek 账号或 Cookie？**

不用，请求头带 `Authorization: Bearer` 和 API Key 就能调，请求体写 `platform`、`action` 和能力参数。不用扫码、维护登录状态，也不用开浏览器。

**怎么收费？失败了收不收钱？有免费额度吗？**

按调用次数计费，每千次 $0.79 起。失败、空结果、参数错误和鉴权失败都不收费。新账号有 $1 试用额度，24 小时内有效，不用信用卡，领取方式见定价页 <https://everyinfra.com/pricing?utm_source=github&utm_medium=example_repo&utm_campaign=nodeseek-api&utm_content=zh_faq>

**能把 NodeSeek 接口接进 Claude、Cursor 吗？**

能，远程 MCP 地址是 <https://api.everyinfra.com/mcp>，请求头加 `Authorization: Bearer` 和 API Key，不用装本地程序。Claude、Cursor、ChatGPT、Claude Code 配置见 <https://everyinfra.com/mcp-server?utm_source=github&utm_medium=example_repo&utm_campaign=nodeseek-api&utm_content=zh_faq>。

**用 NodeSeek 数据要注意哪些合规问题？**

EveryInfra 服务条款要求你自行确保数据用法符合适用法律和相关平台条款，禁止用于违法、侵犯隐私或知识产权，或批量抓取用于骚扰、欺诈等恶意用途。用到昵称、头像等个人信息时，只留业务用得上的字段。

**可以拿到 NodeSeek 的哪些数据？**

NodeSeek 有 4 个能力：最新帖子、板块下的帖子、内容详情、评论。每个能力的参数和返回字段见平台页 <https://everyinfra.com/nodeseek-api?utm_source=github&utm_medium=example_repo&utm_campaign=nodeseek-api&utm_content=zh_faq>

### 实测记录

发布前用本仓的代码对线上接口跑过一遍，命令就是「快速开始」里的 4 条。

| 命令 | 时间（新加坡时间） | 返回条数 | 扣费 |
|---|---|---|---|
| `python main.py latest --out latest.csv` | 2026-12-06 01:27 | 20 | $0.000792 |
| `python main.py board daily --out board.csv` | 2026-12-06 01:27 | 104 | $0.000792 |
| `python main.py post "<帖子链接>" --out post.json` | 2026-12-06 01:28 | 1 | $0.000792 |
| `python main.py comments https://www.nodeseek.com/post-1098962-1 --out comments.csv` | 2026-12-06 01:35 | 9 | $0.000792 |

`post_detail` 返回的一条（正文截到 60 字，作者字段没放进来）：

```json
{
  "id": "1109490",
  "title": "[出]20出一个V6VPS 0.48",
  "text": "配置\n1 核 · 512 MB · 1 GB · 200 Mbps\n本期流量\n44.34 GB / 1000 GB\n20…",
  "posted_at": "2026-12-05T17:27:42+00:00",
  "category": "交易",
  "comment_count": 0,
  "like_count": 0,
  "view_count": 1
}
```

<!-- company-info -->
## Company

EveryInfra LLC · 30 N Gould St, Ste N, Sheridan, WY 82801, USA · +1 (307) 418-3419 · [everyinfra.com](https://everyinfra.com)
<!-- /company-info -->

## License

MIT
