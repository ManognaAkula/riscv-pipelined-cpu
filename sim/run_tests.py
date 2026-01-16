import os
import sys
import difflib

LOG_DIR = "logs"
EXP_DIR = "expected"

pass_count = 0
fail_count = 0


def read_file(path):
    try:
        with open(path, "r") as f:
            return [line.strip() for line in f.readlines()]
    except FileNotFoundError:
        return None


def extract_result(lines):
    return [line for line in lines if line.startswith("RESULT:")]


def compare_test(test_name):
    log_file = os.path.join(LOG_DIR, test_name + ".log")
    exp_file = os.path.join(EXP_DIR, test_name + ".exp")

    log_lines = read_file(log_file)
    exp_lines = read_file(exp_file)

    if log_lines is None or exp_lines is None:
        print(f"[ERROR] Missing log or expected file for {test_name}")
        return False

    actual = extract_result(log_lines)
    expected = extract_result(exp_lines)

    if actual == expected:
        print(f"[PASS] {test_name}")
        return True
    else:
        print(f"[FAIL] {test_name}")
        print("---- DIFF ----")
        diff = difflib.unified_diff(
            expected,
            actual,
            fromfile="EXPECTED",
            tofile="ACTUAL",
            lineterm=""
        )
        for line in diff:
            print(line)
        print("--------------")
        return False


def main():
    global pass_count, fail_count

    print("Running regression tests...\n")

    tests = [
        f.replace(".log", "")
        for f in os.listdir(LOG_DIR)
        if f.endswith(".log")
    ]

    if not tests:
        print("No tests found in logs directory.")
        sys.exit(1)

    for test in tests:
        if compare_test(test):
            pass_count += 1
        else:
            fail_count += 1

    print("\n==============================")
    print(f"TOTAL TESTS : {pass_count + fail_count}")
    print(f"PASSED      : {pass_count}")
    print(f"FAILED      : {fail_count}")
    print("==============================")

    if fail_count > 0:
        sys.exit(1)


if __name__ == "__main__":
    main()

