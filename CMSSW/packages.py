def getPackages(virtual_packages, configDir, *args):
  return getPackagesWithDefaults(virtual_packages, configDir, {})


def getPackagesWithDefaults(virtual_packages, configDir, default_vars):
  import os, re, sys
  from os.path import dirname, join
  from shlex import quote
  from config_loader import ConfigLoader

  pkg_dir = dirname(__file__)
  lto_env = ""
  for variable in ("enable_lto", "lto_build_flags"):
    if variable in default_vars:
      lto_env += "CMS_BITS_" + variable.upper() + "=" + quote(str(default_vars[variable])) + " "
  cmssw_env = lto_env
  for variable in ('scram_compiler', 'extra_tools', 'release_usercxxflags'):
    if variable in default_vars:
      cmssw_env += "CMS_BITS_" + variable.upper() + "=" + quote(str(default_vars[variable])) + " "
  vectorization_env = "CMS_BITS_VECTORIZATION='{}' "
  if default_vars.get('vectorization_enabled'):
    from runpy import run_path
    helper = run_path(join(dirname(pkg_dir), "vectorization", "vectorization_config.py"))
    vectorization_env = helper['command_config'](helper['load_config'](default_vars))

  cmssw_spec = ConfigLoader(pkg_dir).load_spec('cmssw')
  ib_name = default_vars.get('cmssw_release')
  if not ib_name:
    raise ValueError("cmssw_release is required; select --defaults release::cmssw "
                     "or another defaults profile that defines it")
  match = re.fullmatch(r'CMSSW_(\d+(?:_\d+)?)(_[A-Za-z][A-Za-z0-9_]*)', ib_name, re.IGNORECASE)
  if not match:
    raise ValueError("Invalid cmssw_release: %s" % ib_name)
  release_queue = match.group(1)
  branch = os.environ.get('CMSSW_BRANCH') or default_vars.get('cmssw_branch') or 'CMSSW_%s_X' % release_queue
  version_override = os.environ.get('BITS_CMSSW_TAG', '')

  if 'cmssw' not in virtual_packages:
    virtual_packages['cmssw'] = {
      'version': version_override or cmssw_spec['version'],
      'pkgdir': configDir,
      'url': 'cmssw.sh',
      'command': cmssw_env + vectorization_env + 'PYTHONPATH=%s %s %s' % (
        quote(dirname(sys.argv[0])),
        quote(join(pkg_dir, 'package.py')),
        ' '.join(quote(arg) for arg in ('cmssw', ib_name, release_queue, branch, version_override)),
      ),
    }

  # Always register cmssw-tools so it is resolvable as a dependency of CMSSW.
  if "cmssw-tools" not in virtual_packages:
    version = "vCMS_%s" % release_queue if release_queue else "vCMS"
    virtual_packages["cmssw-tools"] = {
      "version": version,
      "pkgdir":  configDir,
      "url":     "cmssw-tools.sh",
      "command": lto_env + vectorization_env + 'PYTHONPATH=%s %s/package.py "cmssw-tools" "%s"' % (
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
