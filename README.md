# Problem_solving
randomly problem solving and contest related problem solving .

## Quick commands

From the project folder, load the commands once per terminal session:

```bash
source commands.sh
```

```bash
runcode
runcode another.cpp
push this
push "Solved Binary Search"
```

On macOS, install GNU GCC with `brew install gcc` for `bits/stdc++.h` support. On Ubuntu, install `g++` with `sudo apt install g++`. GitHub authentication must already be configured. `push` stages all changes in this repository and pushes the current branch to origin.

## First-time compiler and VS Code setup

On macOS (Homebrew required) run `bash setup.sh`. This installs GCC if necessary and generates the VS Code C/C++ IntelliSense configuration using the installed compiler version. On Ubuntu install `g++` and `python3` first, then run the same setup. Install the recommended Microsoft C/C++ extension and reload VS Code if necessary. Run `source commands.sh` in each new terminal. Save your C++ file before using `runcode`.
