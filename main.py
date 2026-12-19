"""Script entry point: run from a source checkout without installing."""
from __future__ import annotations

import sys
from pathlib import Path

_ROOT = Path(__file__).resolve().parent
if str(_ROOT) not in sys.path:
    sys.path.insert(0, str(_ROOT))

from iphone_install.cli import main  # noqa: E402

if __name__ == "__main__":
    sys.exit(main())
