"""Claude Code Stop hook: checks the project after code has changed.

1. Syntax: Python files compile and Robot files pass a dry run.
2. Test documentation: every test case has the required sections.
3. Coding standards from CLAUDE.md.
4. Sanity tests (tag "sanity"), only if 1 to 3 pass.

It does nothing when no code changed since the last successful check.
Run it by hand with: python .claude/hooks/check_project.py --force
"""

import ast
import hashlib
import json
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
STAMP = ROOT / "results" / ".check_stamp"
SECTIONS = ["Purpose", "Preconditions", "Test data", "Steps", "Expected result",
            "Priority", "Type"]
BROWSER_KEYWORDS = ("Input Into|Click On|Choose Option|Upload File|Read Text|"
                    "Read All Texts|Count Elements")


def files(*patterns):
    return sorted(p for pattern in patterns for p in ROOT.glob(pattern))


def python_files():
    return files("libraries/*.py", "resources/*.py", ".claude/hooks/*.py")


def robot_files():
    return files("tests/*.robot", "resources/*.robot")


def fingerprint():
    digest = hashlib.sha256()
    for path in python_files() + robot_files() + files("requirements.txt"):
        digest.update(path.name.encode() + path.read_bytes())
    return digest.hexdigest()


def run_robot(*args):
    env = {**os.environ, "PYTHONDONTWRITEBYTECODE": "1"}
    env.pop("PYTHONIOENCODING", None)  # a value set by some shells crashes Robot
    return subprocess.run(
        [sys.executable, "-m", "robot", *args, "tests"], cwd=ROOT, env=env,
        capture_output=True, text=True, errors="replace", timeout=480,
    )


def check_syntax():
    problems = []
    for path in python_files():
        try:
            compile(path.read_text(encoding="utf-8"), str(path), "exec")
        except SyntaxError as error:
            problems.append(f"{path.relative_to(ROOT)}:{error.lineno}: {error.msg}")
    with tempfile.TemporaryDirectory() as out:
        run = run_robot("--dryrun", "--outputdir", out)
    output = run.stdout + run.stderr
    if run.returncode != 0 or "[ ERROR ]" in output:
        problems.append("Robot dry run failed:\n" + output[-3000:])
    return problems


def check_documentation():
    from robot.api import TestSuite

    problems, numbers = [], {}
    suite = TestSuite.from_file_system(ROOT / "tests")
    for test in suite.all_tests:
        missing = [s for s in SECTIONS if f"*{s}:*" not in test.doc]
        if missing:
            problems.append(f"{test.name}: documentation is missing {', '.join(missing)}")
        if Path(test.source).name.startswith("ae_"):
            match = re.match(r"TC_(\d\d) ", test.name)
            if not match:
                problems.append(f"{test.name}: the name must start with TC_<number>")
            elif match[1] in numbers:
                problems.append(f"{test.name}: TC_{match[1]} is already used")
            else:
                numbers[match[1]] = test.name
    return problems


def check_python_standards(path):
    problems, name = [], path.relative_to(ROOT).as_posix()
    tree = ast.parse(path.read_text(encoding="utf-8"))
    docstrings = {id(n.value) for n in ast.walk(tree)
                  if isinstance(n, ast.Expr) and isinstance(n.value, ast.Constant)}
    for node in ast.walk(tree):
        modules = []
        if isinstance(node, ast.Import):
            modules = [alias.name for alias in node.names]
        elif isinstance(node, ast.ImportFrom):
            modules = [node.module or ""]
        for module in (m.split(".")[0] for m in modules):
            if module in ("pytest", "playwright"):
                problems.append(f"{name}:{node.lineno}: {module} is not used in this project")
            if module == "selenium" and path.name != "BrowserLibrary.py":
                problems.append(f"{name}:{node.lineno}: only BrowserLibrary.py imports Selenium")
        if (isinstance(node, ast.Call) and path.name != "BrowserLibrary.py"
                and ast.unparse(node.func) in ("time.sleep", "sleep")):
            problems.append(f"{name}:{node.lineno}: use an explicit wait, not sleep")
        if (isinstance(node, ast.Constant) and isinstance(node.value, str)
                and id(node) not in docstrings
                and re.match(r"https?://.", node.value)):
            problems.append(f"{name}:{node.lineno}: put URLs in .env")
    return problems


def check_robot_standards(path):
    problems, name = [], path.relative_to(ROOT).as_posix()
    for number, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
        where = f"{name}:{number}"
        if line.lstrip().startswith("#"):
            continue
        if name.startswith("tests/") and line.startswith("*** Keywords"):
            problems.append(f"{where}: keywords belong in resources/")
        if re.match(r"\s+Sleep(\s{2,}|$)", line):
            problems.append(f"{where}: use an explicit wait, not Sleep")
        if re.search(r"https?://", line):
            problems.append(f"{where}: put URLs in .env")
        if re.match(rf"\s+({BROWSER_KEYWORDS})\s{{2,}}(?!\$\{{)\S", line):
            problems.append(f"{where}: pass a named locator from resources/locators.py")
    return problems


def check_standards():
    problems = []
    for path in python_files():
        if path.parent.name != "hooks":
            problems += check_python_standards(path)
    for path in robot_files():
        problems += check_robot_standards(path)
    return problems


def check_sanity():
    run = run_robot("--include", "sanity", "--variable", "HEADLESS:true",
                    "--variable", "AE_STEP_DELAY:1", "--outputdir", "results/sanity")
    if run.returncode != 0:
        return ["Sanity tests failed (see results/sanity/log.html):\n" + run.stdout[-3000:]]
    return []


def main():
    force = "--force" in sys.argv
    event = {}
    if not force and not sys.stdin.isatty():
        event = json.loads(sys.stdin.read() or "{}")

    current = fingerprint()
    if not force and STAMP.exists() and STAMP.read_text() == current:
        return 0

    problems = check_syntax()
    if not problems:  # the other checks need files that parse
        problems = check_documentation() + check_standards()
    if not problems:
        problems = check_sanity()

    if problems:
        print("Project checks failed:\n- " + "\n- ".join(problems), file=sys.stderr)
        # Exit 2 sends this back to Claude. After one retry, only report it.
        return 1 if event.get("stop_hook_active") else 2

    STAMP.parent.mkdir(exist_ok=True)
    STAMP.write_text(current)
    if force:
        print("All checks passed: syntax, test documentation, coding standards, sanity tests.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
