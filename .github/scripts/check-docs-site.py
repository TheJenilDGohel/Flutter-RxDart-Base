"""Check the built static Pages subtree, real links/anchors, and search coverage."""
from html.parser import HTMLParser
from pathlib import Path
from urllib.parse import urljoin, urlsplit, unquote
import json
import sys

root = Path(sys.argv[1] if len(sys.argv) > 1 else "site").resolve()
base = "https://thejenildgohel.github.io/Flutter-RxDart-Base/"
prefix = urlsplit(base).path

class Document(HTMLParser):
    def __init__(self):
        super().__init__()
        self.ids = set()
        self.links = []
        self.images = []
        self.viewport = False

    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        if a.get("id"):
            self.ids.add(a["id"])
        if tag == "meta" and a.get("name") == "viewport":
            self.viewport = True
        for key in ("href", "src"):
            if a.get(key):
                self.links.append(a[key])
        if tag == "img":
            self.images.append(a)

docs = {}
for html in root.rglob("*.html"):
    p = Document()
    p.feed(html.read_text(encoding="utf-8"))
    docs[html.resolve()] = p

errors = []
count = 0
for path, doc in docs.items():
    rel = path.relative_to(root).as_posix()
    page = base + (rel[:-10] if rel.endswith("index.html") else rel)
    if not doc.viewport:
        errors.append(f"{rel}: missing viewport")
    for img in doc.images:
        if "alt" not in img:
            errors.append(f"{rel}: image missing alt attribute")
    for link in doc.links:
        if link.startswith(("mailto:", "tel:", "data:", "javascript:")) or link == "#":
            continue
        url = urlsplit(urljoin(page, link))
        if (url.scheme, url.netloc) != ("https", "thejenildgohel.github.io"):
            continue
        if not url.path.startswith(prefix):
            errors.append(f"{rel}: internal link escapes Pages subpath: {link}")
            continue
        target = (root / unquote(url.path[len(prefix):])).resolve()
        if not target.is_relative_to(root):
            errors.append(f"{rel}: link escapes build: {link}")
            continue
        if target.is_dir():
            target = target / "index.html"
        if not target.is_file():
            errors.append(f"{rel}: missing target: {link}")
            continue
        count += 1
        if url.fragment and target in docs and unquote(url.fragment) not in docs[target].ids:
            errors.append(f"{rel}: missing anchor: {link}")

# Existing public deep routes must remain present, with no redirects required.
legacy = ["", "architecture/", "bricks/project/", "bricks/bloc/", "bricks/harness/",
          "packages/adaptive_units/", "packages/redux_rxdart_lints/", "packages/snap_logger/",
          "ai-harness-rnd/", "roadmap/", "contributing/"]
for route in legacy:
    if not (root / route / "index.html").is_file():
        errors.append(f"Former public route missing: {route}")
home_ids = docs[(root / "index.html").resolve()].ids
for anchor in ["flutter-rxdart-base", "quick-start", "whats-in-the-box", "the-architecture-in-one-minute",
               "the-opinionated-ai-agent-setup-harness-v310", "1-progressive-disclosure-skills-path-scoped-rules",
               "2-flutter-native-testing-test-integration_test", "3-production-repository-recipes",
               "4-git-tracked-task-specs-specs", "upgrading-the-harness-in-an-app", "documentation", "contributing"]:
    if anchor not in home_ids:
        errors.append(f"Former home anchor missing: {anchor}")

index = json.loads((root / "search/search_index.json").read_text(encoding="utf-8"))["docs"]
for route in legacy + ["getting-started/", "compatibility/", "guides/state/", "guides/networking/",
                      "guides/first-feature/", "guides/recipes/", "guides/troubleshooting/"]:
    if not any(d["location"] == route for d in index):
        errors.append(f"Search page missing: {route}")
for phrase, route in [("logcat", "packages/snap_logger/"), ("cancel", "guides/networking/"),
                      ("showcase", "getting-started/"), ("golden", "packages/redux_rxdart_lints/")]:
    if not any(d["location"].startswith(route) and phrase in d.get("text", "").lower() for d in index):
        errors.append(f"Search content missing: {phrase} on {route}")

if errors:
    print("\n".join(errors))
    sys.exit(1)
print(f"Checked {len(docs)} built HTML routes, {count} internal links/assets, {len(legacy)} legacy routes, "
      f"12 legacy home anchors and {len(index)} searchable entries.")
