# Dymola won't start, or refuses models, from WSL

Check the environment before you debug the model. Each item here has been mistaken for a
model or solver problem.

## The licence is down (most often: after the computer slept)

When the computer sleeps, WSL can lose its network route to the licence server (a VPN or
routing change). Dymola then starts **unlicensed**, and that looks like this:

- **Every start takes ~21–23 s longer than usual** (the licence check waits out a TCP
  connect timeout) before anything happens.
- The Python interface's start gives up or reports that Dymola never came up (a harness
  may word it "Dymola had not come up"); `DymolaInterface(...)` raises or hangs.
- Models that translated yesterday now fail with **"model is too complex for the current
  license"**: unlicensed Dymola refuses anything beyond a small number of states (about ten,
  observed).
- Nothing in the model or the library changed.

**Probe the route first**, before any Dymola run or gate:

```bash
timeout 6 bash -c "echo > /dev/tcp/$LICENSE_HOST/$PORT" && echo reachable || echo UNREACHABLE
```

Fill in `LICENSE_HOST` and `PORT` with your licence server's address and port (Dymola's
licence setup shows them: the `dymola.lic` / FlexNet server line, or ask whoever runs the
server). Run the probe at the start of any session that needs Dymola, and before trusting
a failure as real.

**Recovery.** Reconnecting the VPN may be enough; if not, restart the computer, which is what
brought the route back where this was seen. **Never run `wsl --shutdown` yourself:** it kills every WSL session on the machine,
other agents' and the user's included. Tell the user it is a last resort that only they can
choose to run.

## The Python interface does not match the Dymola executable

- Dymola ships its Python package inside each install:
  `<install>/Modelica/Library/python_interface/` holds `dymola-<version>-py3-none-any.whl`
  (2025x and newer) or `dymola.egg` (older). Use the archive **from the same install as the
  `dymola` executable you start**. A wheel from another version can start and then fail in
  odd ways.
- An `.egg` imports directly from `sys.path` (zipimport). A `.whl` must be installed or
  extracted first; extract it once to a cache directory and put that on `sys.path`.
- **One interface per Python process.** Every version's package is named `dymola`; a second
  `import dymola` is answered from `sys.modules` by the first. To switch versions, start a
  new process.
- On Linux, pass `dymolapath=<install>/bin64/dymola` to `DymolaInterface` explicitly; the
  automatic search does not find it.
- Harnesses that wrap Dymola often take an override for the archive's location. DSTF reads
  **`DYMOLA_INTERFACE_PATH`** (the archive itself or the directory holding it). That variable is
  the harness's, not Dymola's: check what your harness reads, and set it to the archive of the
  install you run.

## Driving Windows Dymola from WSL

When the model needs the Windows Dymola (a library or licence only set up there), run a
**Windows** Python, not WSL's:

1. Make a Windows virtual environment in a Windows-visible folder, e.g. from WSL:
   `cd /mnt/<drive>/<work> && cmd.exe /c "py -3 -m venv .venv-win"`. (A `uv venv` has no
   pip: install with `uv pip install --python .venv-win\Scripts\python.exe <wheel>` instead
   of step 2's `-m pip`.)
2. Install the Windows install's wheel into it:
   ```bash
   cmd.exe /c '.venv-win\Scripts\python.exe -m pip install "<Dymola install>\Modelica\Library\python_interface\dymola-<version>-py3-none-any.whl"'
   ```
   Single quotes for bash keep the backslashes; the double quotes are cmd's, around a path
   with spaces that is not the first token. A Windows program needs a Windows-visible working
   folder (one under `/mnt/<drive>`); started from a Linux-disk folder, `cmd.exe` falls back to
   its own default folder.
3. Run the driver from a Windows-visible cwd: `cmd.exe /c '.venv-win\Scripts\python.exe driver.py'`.
   Inside the script every path is a Windows path (`wslpath -w` converts). Pass any
   environment variables the script needs through `WSLENV`: Windows processes see a WSL
   variable only if it is listed there, e.g. `export WSLENV="${WSLENV:+$WSLENV:}MYVAR/w"`
   (`/w`: into Windows processes; `/wp` also translates a path).
4. Write results under the same Windows-visible folder and read them back from WSL through
   `/mnt/<drive>/...`.

The Windows side has its own route to the licence server; probe it from Windows with
`powershell.exe -NoProfile -Command "Test-NetConnection -ComputerName <host> -Port <port>"`.

## The licence is shared with your interactive session

A headless driver competes for the same seat as the Dymola GUI you have open, and
another session on the same machine may be running Dymola too. Poll and retry before
translating rather than failing on the first refusal. `ps -C dymola` lists every
session's Dymola, not just yours — see `references/forensics.md` before killing one.

## Linux Dymola rewrites line endings

Opening or translating a `.mo` file authored on Windows (CRLF) with Linux Dymola
rewrites it with LF. One `openModel` + `translateModel` showed ~300 library files as
modified. Review with `git diff -w` (or `--shortstat -w`), which shows only the real
changes, and commit only files with real changes. A `.gitattributes` rule
(`*.mo text eol=lf`) would stop it, but changes every file's bytes for every user —
decide that deliberately.

## Running DSTF tests from WSL

The Linux lane is in SKILL.md Step 0. The other lanes:

- **Windows Dymola.** Linux DSTF cannot drive Windows Dymola: run DSTF natively on Windows through a batch file
  (cmd.exe mangles the quotes in a Dymola path with a space when called inline). In the batch file: call
  `uv.exe` by its full path (`%USERPROFILE%\.local\bin` is not on the PATH cmd.exe sees from WSL); pass
  `--native-tls` if uv fails with "client error (Connect)" while curl works (a network that inspects TLS);
  use `uv run --frozen` so uv does not re-lock the checkout. If WSL and Windows share one DSTF checkout, set
  `UV_PROJECT_ENVIRONMENT` to a Windows-only venv folder, or Windows uv overwrites the Linux `.venv`; afterwards
  check that the checkout's `.venv/bin/python` still points at the Linux interpreter and `uv.lock` is unchanged.
- **OpenModelica.** Pass `--source-path` to a copy of the library on the Linux disk
  (`git archive <ref> TRANSFORM | tar -x -C ~/.cache/<dir>`). With the library on `/mnt/<drive>`, every omc
  process loads it from there and a full run times out by the hundred. After a `--batch` run, a timed-out
  test's `result` executable can keep running: find them by their working folder under your own work dir and
  kill those PIDs only.
- **Baselines** are named from the model id: `ref_<first 12 hex of sha256(model id)>.json`
  (`printf %s <model id> | sha256sum | cut -c1-12`), the same in every `<Backend>/<os>/` folder.

## Other environment facts

- `/mnt/<drive>` is slow: a work directory there made translation several times
  slower and pushed long tests past their time limits. Keep Dymola's working directory on the
  Linux disk. A time measured on the Linux disk is not the cost for a user whose files are on
  the Windows drive: measure where the data lives before setting a time limit.
- `OutputCPUtime := true;` and `Advanced.UI.TranslationInCommandLog := true;` make the
  diagnostics in SKILL.md visible; set them in the driver, not by hand.
