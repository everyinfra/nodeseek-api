"""NodeSeek API 示例（NodeSeek API in Python）。

  python main.py latest --out latest.csv                                             # 最新帖子 / latest
  python main.py board daily --out board.csv                                         # 板块帖子 / board
  python main.py post "<帖子链接>" --out post.json                                   # 帖子正文 / post
  python main.py comments https://www.nodeseek.com/post-1098962-1 --out comments.csv # 评论 / comments
"""
import argparse

from everyinfra import fetch, report


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = p.add_subparsers(dest="cmd", required=True)
    l = sub.add_parser("latest", help="最新帖子 / latest posts")
    b = sub.add_parser("board", help="板块下的帖子 / a board")
    b.add_argument("category")
    po = sub.add_parser("post", help="帖子正文 / one post")
    po.add_argument("url")
    c = sub.add_parser("comments", help="帖子评论 / comments")
    c.add_argument("url")
    for x in (b, c):
        x.add_argument("--pages", type=int, default=1, help="最多翻几页，每页算一次调用 / max pages, one call each")
    for x in (l, b, po, c):
        x.add_argument("--out", help="存成 .csv 或 .json / write .csv or .json")
    a = p.parse_args()

    if a.cmd == "latest":
        rows, charged = fetch("latest_posts", {})
    elif a.cmd == "board":
        rows, charged = fetch("category_posts", {"category": a.category}, a.pages)
    elif a.cmd == "post":
        rows, charged = fetch("post_detail", {"url": a.url})
    else:
        rows, charged = fetch("comments", {"url": a.url}, a.pages)
    report(rows, charged, a.out)


if __name__ == "__main__":
    main()
