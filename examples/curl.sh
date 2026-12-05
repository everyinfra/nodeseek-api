#!/usr/bin/env bash
# NodeSeek API 的 curl 示例：所有能力都发到同一个地址，只换 action 和 params。
# curl examples for the NodeSeek API: every capability uses the same URL; only action and params change.
#
#   export EVERYINFRA_API_KEY=<your API key>
#   bash examples/curl.sh latest_posts
#   bash examples/curl.sh category_posts daily
#   bash examples/curl.sh post_detail "<post url>"                         # https://www.nodeseek.com/post-<编号>-1 / a post url
#   bash examples/curl.sh comments https://www.nodeseek.com/post-1098962-1 # 帖子链接 / a post url
#
# 翻页：把响应里的 next_page_token 放进 params.page_token 再调一次，每页算一次调用。
# Next page: send the response's next_page_token back as params.page_token. Each page is one call.
set -euo pipefail
: "${EVERYINFRA_API_KEY:?Set EVERYINFRA_API_KEY first: https://everyinfra.com/docs#quickstart}"
action=${1:?"usage: bash examples/curl.sh <latest_posts|category_posts|post_detail|comments> <value>"}
value=${2:-}
need() { [ -n "$value" ] || { echo "value: a board slug or a post url" >&2; exit 2; }; }

case "$action" in
  latest_posts)           params="{}" ;;
  category_posts)         need; params="{\"category\":\"$value\"}" ;;
  post_detail | comments) need; params="{\"url\":\"$value\"}" ;;
  *) echo "unknown action: $action (use latest_posts, category_posts, post_detail or comments)" >&2; exit 2 ;;
esac

curl -sS -X POST https://api.everyinfra.com/api/v1/social \
  -H "Authorization: Bearer $EVERYINFRA_API_KEY" \
  -H "Content-Type: application/json" \
  -d "{\"platform\":\"nodeseek\",\"action\":\"$action\",\"params\":$params}"
echo
