def getPackages(virtual_packages, configDir, *args):
  return getPackagesWithDefaults(virtual_packages, configDir, {})


def getPackagesWithDefaults(virtual_packages, configDir, default_vars):
  import os, re, sys
  from os.path import dirname, join
  from datetime import datetime, timezone
  from shlex import quote

  pkg_dir = dirname(__file__)
  lto_env = ""
  if "enable_lto" in default_vars:
    lto_env = "CMS_BITS_ENABLE_LTO=" + quote(str(default_vars["enable_lto"])) + " "
  vectorization_env = "CMS_BITS_VECTORIZATION='{}' "
  if default_vars.get('vectorization_enabled'):
    from runpy import run_path
    helper = run_path(join(dirname(pkg_dir), "vectorization", "vectorization_config.py"))
    vectorization_env = helper['command_config'](helper['load_config'](default_vars))

  if os.environ.get("IB_DATE_TIME"):
    date_time = os.environ["IB_DATE_TIME"]
  else:
    date    = os.environ.get("IB_DATE", datetime.now(timezone.utc).strftime("%Y-%m-%d"))
    ib_time = os.environ.get("IB_TIME", "2300")
    date_time = "%s-%s" % (date, ib_time)

  pattern = re.compile(r'^(CMSSW_(\d+(?:_\d+)?)(_[A-Za-z][A-Za-z0-9_]*))$', re.IGNORECASE)

  releases = [match for arg in sys.argv if (match := pattern.fullmatch(arg))]
  if not releases or "cmssw" in sys.argv:
    configured_release = default_vars.get("cmssw_release")
    if configured_release:
      match = pattern.fullmatch(configured_release)
      if not match:
        raise ValueError("Invalid cmssw_release: %s" % configured_release)
      if not any(m.group(1).lower() == configured_release.lower() for m in releases):
        releases.append(match)

  found_queues = []
  for m in releases:
    ib_name       = m.group(1).upper()
    release_queue = m.group(2)
    suffix        = m.group(3).upper()
    pkg_key       = ib_name.lower()
    if release_queue not in found_queues:
      found_queues.append(release_queue)
    if pkg_key in virtual_packages:
      continue
    branch = os.environ.get("CMSSW_BRANCH")
    if not branch and ib_name == default_vars.get("cmssw_release", "").upper():
      branch = default_vars.get("cmssw_branch")
    branch = branch or "CMSSW_%s_X" % release_queue
    full_version = "%s_%s" % (ib_name, date_time)

    virtual_packages[pkg_key] = {
      "version": full_version,
      "pkgdir":  configDir,
      "url":     ib_name + ".sh",
      "command": lto_env + vectorization_env + 'PYTHONPATH=%s %s/package.py "cmssw" "%s" "%s" "%s" "%s" "%s"' % (
        dirname(sys.argv[0]), pkg_dir,
        ib_name, release_queue, suffix, date_time, branch,
      ),
    }

  # Determine release_queue: prefer argv match, then env var, then empty string
  release_queue = found_queues[0] if found_queues else os.environ.get("CMSSW_QUEUE", "")

  # Always register cmssw-tools so it is resolvable as a dependency of any CMSSW IB.
  # Unlike CMSSW_* IBs it is not driven by argv — it must always be available.
  if "cmssw-tools" not in virtual_packages:
    version = "vCMS_%s" % release_queue if release_queue else "vCMS"
    virtual_packages["cmssw-tools"] = {
      "version": version,
      "pkgdir":  configDir,
      "url":     "cmssw-tools.sh",
      "command": vectorization_env + 'PYTHONPATH=%s %s/package.py "cmssw-tools" "%s"' % (
        dirname(sys.argv[0]), pkg_dir, release_queue,
      ),
    }

  # CORAL and its tool configuration share the SCRAM project workflow with
  # CMSSW. Generate full recipes from their specs/build bodies in this
  # directory so their dependencies resolve through this provider too.
  for pkg_name, version in (("coral", "CORAL_2_3_21"), ("coral-tools", "v1")):
    spec_file = join(pkg_dir, pkg_name + ".yaml")
    body_file = join(pkg_dir, pkg_name + "-build.sh")
    if pkg_name not in virtual_packages and os.path.isfile(spec_file) and os.path.isfile(body_file):
      virtual_packages[pkg_name] = {
        "version": version,
        "pkgdir": configDir,
        "url": pkg_name + ".yaml",
        "command": lto_env + 'PYTHONPATH=%s %s/package.py "%s"' % (
          dirname(sys.argv[0]), pkg_dir, pkg_name,
        ),
      }
