#!/usr/bin/env python3
"""Post-generation hook: set permissions and create workspace dirs."""

import os
import stat

# Make run.sh executable
run_sh = os.path.join(os.getcwd(), "run.sh")
st = os.stat(run_sh)
os.chmod(run_sh, st.st_mode | stat.S_IEXEC | stat.S_IXGRP | stat.S_IXOTH)

# Ensure workspace directories exist
os.makedirs(os.path.join(os.getcwd(), "workspace", "research"), exist_ok=True)
