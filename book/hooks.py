"""MkDocs hook: links to code files open on GitHub instead of on the site.

The site's pages are the repository's own Markdown files, so their relative
links are written for browsing on GitHub.  Links to other pages and to
images work on the site unchanged.  Links to everything else (.pl, .sql,
folders such as .vscode/) point outside the book: GitHub Pages would offer a
.pl file as a download, so those links go to GitHub's file viewer instead.
"""
import posixpath
import re
from pathlib import Path

BRANCH = "main"
STAYS_ON_SITE = {".md", ".webp", ".png", ".jpg", ".jpeg", ".gif", ".svg"}
RELATIVE_LINK = re.compile(r"\]\((?!https?:|mailto:|#)([^)\s]+)\)")


def on_page_markdown(markdown, page, config, files):
    repo_root = Path(config.config_file_path).parent
    github = config.repo_url.rstrip("/")
    page_dir = posixpath.dirname(page.file.src_uri)

    def to_github(match):
        target, _, anchor = match.group(1).partition("#")
        if Path(target).suffix.lower() in STAYS_ON_SITE:
            return match.group(0)
        path = posixpath.normpath(posixpath.join(page_dir, target))
        kind = "tree" if (repo_root / path).is_dir() else "blob"
        fragment = f"#{anchor}" if anchor else ""
        return f"]({github}/{kind}/{BRANCH}/{path}{fragment})"

    return RELATIVE_LINK.sub(to_github, markdown)
