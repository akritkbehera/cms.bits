def getPackages(virtual_packages, configDir, *args):
  return getPackagesWithDefaults(virtual_packages, configDir, {})


def getPackagesWithDefaults(virtual_packages, configDir, default_vars):
  import re
  import sys
  import shlex
  from os.path import dirname, join, exists
  from runpy import run_path

  # Baseline wrappers exist independently of optional extra targets.
  if not str(default_vars.get('default_microarch_name', '')).startswith('x86-64-'):
    return
  pkg_dir = dirname(__file__)
  helper = run_path(join(pkg_dir, 'vectorization_config.py'))
  config = helper['load_config'](default_vars, baseline=True)
  if not config:
    return
  valid_targets = {name: '-march=' + name for name in config['supported_targets']}
  default_target = config['default_target'][0]
  def command(script, *arguments):
    return helper['command_config'](config) + 'PYTHONPATH=%s %s %s %s' % (
      shlex.quote(dirname(sys.argv[0])), shlex.quote(sys.executable),
      shlex.quote(join(pkg_dir, script)),
      ' '.join(shlex.quote(str(arg)) for arg in arguments))
  enabled = {name.lower() for name in config['enabled_packages']}
  for pkg in config['supported_packages']:
    recipe_name = pkg.lower()
    base_recipe = join(configDir, recipe_name + '.sh')
    if not exists(base_recipe):
      continue
    with open(base_recipe) as f:
      content = f.read()
    m = re.search(r'^version:\s*["\']?([^"\'\n]+)', content, re.MULTILINE)
    if not m:
      continue
    version = m.group(1).strip()
    for target, march_flag in valid_targets.items():
      name = '%s-%s' % (recipe_name, target)
      for alias in (name, '%s_%s' % (recipe_name, target)):
        if alias not in virtual_packages:
          virtual_packages[alias] = {
            'version': version, 'pkgdir': configDir, 'url': recipe_name + '.sh',
            'command': command('package.py', base_recipe, alias, target, march_flag),
          }
    if recipe_name not in enabled:
      continue
    wrapper = '%s_%s' % (recipe_name, default_target)
    virtual_packages.setdefault(recipe_name, {
      'version': version, 'pkgdir': configDir, 'url': recipe_name + '.sh',
      'command': command('wrapper.py', base_recipe, recipe_name, wrapper),
    })
