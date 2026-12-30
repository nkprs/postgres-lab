"""Проверка состава программы без запуска PostgreSQL."""
from pathlib import Path
import re

counts = [10, 10, 12, 10, 12, 10, 10, 15, 8, 12, 10, 8, 5]
ids = [f"SQL-{stage:02}-{i:03}" for stage, count in enumerate(counts)
       for i in range(1, count + 1)]
tasks = []
for chapter in sorted(Path("tasks").glob("*/README.md")):
    body = chapter.read_text()
    chapter_ids = re.findall(r"^## (SQL-\d+-\d+)", body, re.M)
    assert len(chapter_ids) == body.count("**Приёмка**") == body.count("**Результат**"), chapter
    tasks.extend(chapter_ids)
assert ids == tasks == re.findall(r"^(SQL-\d+-\d+) ", Path("PROGRESS.md").read_text(), re.M)
assert ids == sorted(p.stem for p in Path("solutions").glob("*/SQL-*"))
assert sorted(p.stem for p in Path("checks").glob("*.csv")) == [
    task for task in ids if task < "SQL-06" and task not in ("SQL-00-010", "SQL-04-009")]
for path in Path(".").rglob("*.md"):
    for link in re.findall(r"\]\(([^)]+)\)", path.read_text()):
        if "://" not in link:
            assert (path.parent / link).exists(), (path, link)
print("Каталог, ссылки, прогресс, решения и эталоны согласованы.")
