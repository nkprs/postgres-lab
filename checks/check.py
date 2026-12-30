"""Сверка одного доверенного SELECT с результатом Small."""
import csv
import io
import os
from pathlib import Path
import re
import subprocess
import sys


def check(task, sql):
    expected = Path("checks", task + ".csv").read_text(encoding="utf-8")
    sql = sql.strip().removesuffix(";")
    if not re.search(r"\b(select|with)\b", sql, re.I):
        sys.exit("Запишите запрос в файл решения.")
    command = [
        "docker", "compose", "exec", "-T", "db", "psql", "-Xq",
        "-U", "student", "-d", "practice", "-v", "ON_ERROR_STOP=1",
        "-c", "BEGIN ISOLATION LEVEL REPEATABLE READ READ ONLY",
        "-c", "SET LOCAL statement_timeout='10s'",
        "-c", "SET LOCAL timezone='UTC'",
        "-c", """DO $$ BEGIN IF (SELECT count(*) FROM users) <> 100 THEN
        RAISE EXCEPTION 'Требуется Small'; END IF; END $$""",
        "-c", "COPY (\n" + sql + "\n) TO STDOUT WITH (FORMAT CSV, NULL '\\N')",
        "-c", "ROLLBACK",
    ]
    result = subprocess.run(command, stdout=subprocess.PIPE, encoding="utf-8")
    if result.returncode:
        sys.exit("Ошибка выполнения запроса.")
    if result.stdout != expected:
        ref, actual = [list(csv.reader(io.StringIO(s))) for s in (expected, result.stdout)]
        for n, (a, b) in enumerate(zip(ref, actual), 1):
            if a != b:
                sys.exit(f"Строка {n}. Ожидалось {a}, получено {b}")
        sys.exit(f"Проверьте формат CSV и число строк. Ожидалось {len(ref)}, получено {len(actual)}")
    print(task, "— результат совпал со Small.")


if __name__ == "__main__":
    task = os.getenv("TASK", "")
    if not re.fullmatch(r"SQL-\d{2}-\d{3}", task):
        sys.exit("Пример запуска — make check TASK=SQL-01-001")
    paths = list(Path("solutions").glob("*/" + task + ".*"))
    if len(paths) != 1:
        sys.exit("Проверьте ID и наличие файла решения.")
    if not Path("checks", task + ".csv").is_file():
        sys.exit("Ручная проверка по критериям этапа. См. checks/README.md")
    check(task, paths[0].read_text(encoding="utf-8"))
