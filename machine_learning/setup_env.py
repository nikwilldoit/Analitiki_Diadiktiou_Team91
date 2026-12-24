"""Create ROAM's local Python environment and (by default) install CPU ML libraries.

Run: python setup_env.py
Data-only mode (no network or external packages): python setup_env.py --data-only
"""
from pathlib import Path
import argparse
import os
import subprocess
import sys
import venv

ROOT = Path(__file__).resolve().parent
ENV = ROOT / ".venv"
TORCH_CPU_INDEX = "https://download.pytorch.org/whl/cpu"

def run(*args):
    print(">", subprocess.list2cmdline([str(arg) for arg in args]), flush=True)
    subprocess.run([str(arg) for arg in args], cwd=ROOT, check=True)

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--data-only", action="store_true",
                        help="Create only the standard-library environment for Step 1")
    args = parser.parse_args()
    if sys.version_info < (3, 10):
        parser.error("Use Python 3.10 or later (3.11 or 3.12 recommended).")
    if not args.data_only and sys.maxsize <= 2**32:
        parser.error("Use a 64-bit Python installation for PyTorch.")
    python = ENV / ("Scripts/python.exe" if os.name == "nt" else "bin/python")
    if not python.is_file():
        print(f"Creating environment: {ENV}", flush=True)
        venv.EnvBuilder(with_pip=True).create(ENV)
    else:
        print(f"Reusing environment: {ENV}", flush=True)
    run(python, "-c", "import sys; assert sys.version_info >= (3, 10), 'Python 3.10+ required'; print(sys.version)")
    if args.data_only:
        print("Data-only environment ready. Step 1 needs only the Python standard library.")
    else:
        run(python, "-m", "pip", "install", "--upgrade", "pip")
        run(python, "-m", "pip", "install", "-r", ROOT / "requirements.txt")
        # Use the dedicated CPU wheel index; no CUDA toolkit or GPU driver required.
        run(python, "-m", "pip", "install", "torch", "--index-url", TORCH_CPU_INDEX)
        run(python, "-c", "import numpy, pandas, sklearn, torch; "
            "assert torch.version.cuda is None, 'Expected a CPU-only PyTorch installation'; "
            "print('PyTorch:', torch.__version__, '| CPU smoke test:', torch.ones(3).sum().item())")
        run(python, "-m", "pip", "check")
        print("ML environment ready.")
    executable = r".\.venv\Scripts\python.exe" if os.name == "nt" else "./.venv/bin/python"
    print(f"Use this environment without activation:\n  {executable} generate_data.py --profiles 2000 --seed 42\n  {executable} validate_data.py")

if __name__ == "__main__":
    try:
        main()
    except (subprocess.CalledProcessError, OSError) as exc:
        print(f"Setup failed: {exc}", file=sys.stderr)
        print("Check your Python version and Internet connection. Resolve the error and rerun setup_env.py.", file=sys.stderr)
        sys.exit(1)
