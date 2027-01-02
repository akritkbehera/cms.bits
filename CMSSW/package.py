#!/usr/bin/env python3
"""
Virtual package generator for CMSSW, cmssw-tools, coral, and coral-tools.

Command-line usage:
  cmssw:       package.py cmssw <ib_name> <release_queue> <branch> <version_override>
  cmssw-tools: package.py cmssw-tools <release_queue>
  coral:       package.py coral
  coral-tools: package.py coral-tools

Generates YAML recipe to stdout in the format:
  <yaml header>
  ---
  <bash body>
"""
import sys
from os.path import dirname, join, exists

from bits_helpers.utilities import yamlLoad, yamlDump
from logging import debug

from config_loader import ConfigLoader


def apply_override(spec, body, override_file, variables):
    """
    Merge <pkg>.file overrides into spec; prepend body if the file has one.

    Args:
        spec: Package specification dictionary
        body: Build body script
        override_file: Path to override file (e.g., cmssw.file)
        variables: Current variables dictionary

    Returns:
        Tuple of (updated_spec, updated_body)
    """
    if not override_file or not exists(override_file):
        return spec, body

    with open(override_file) as f:
        content = f.read()
    parts = content.split('---', 1)
    override_header = parts[0].strip()
    override_body = parts[1].strip() if len(parts) > 1 else ''

    if override_header:
        override_spec = yamlLoad(override_header)
        # Merge variables separately so they combine rather than replace
        merged_vars = variables.copy()
        merged_vars.update(override_spec.pop('variables', {}))
        spec.update(override_spec)
        spec['variables'] = merged_vars
        import pprint
        debug("Final spec: \n%s" % (pprint.pformat(spec)))

    if override_body:
        body = override_body + '\n' + body
        debug("Final body after applying override from %s:\n%s" % (override_file, body))

    return spec, body


def build_spec(yaml_file, body_file, override_file, package, version,
               extra_vars=None, body_prefix='', config=None, base_variables=None):
    """
    Build the complete package specification.

    Args:
        yaml_file: Path to package YAML spec (e.g., cmssw.yaml)
        body_file: Path to build body template
        override_file: Optional path to override file (e.g., cmssw.file)
        package: Package name
        version: Package version
        extra_vars: Additional variables to merge
        body_prefix: Prefix to prepend to body
        config: Configuration from ConfigLoader
        base_variables: Defaults applied before variables from the recipe

    Returns:
        Tuple of (spec_dict, body_string)
    """
    with open(yaml_file) as f:
        spec = yamlLoad(f.read())
    spec['package'] = package
    if version is not None:
        spec['version'] = version

    # Start with variables from spec, then layer config, then extra_vars
    recipe_variables = spec.pop('variables', {})
    variables = type(recipe_variables)(base_variables or {})
    variables.update(recipe_variables)
    variables.update((config or {}).get('variables', {}))

    if extra_vars:
        variables.update(extra_vars)

    spec['variables'] = variables

    with open(body_file) as f:
        body = body_prefix + f.read().strip()

    return apply_override(spec, body, override_file, variables)


# Parse command-line arguments
pkg_type = sys.argv[1]
pkg_dir = dirname(__file__)

# Initialize ConfigLoader
loader = ConfigLoader(pkg_dir)

if pkg_type == 'cmssw':
    # argv: package.py cmssw <ib_name> <release_queue> <branch> <version_override>
    ib_name, release_queue, branch, version_override = sys.argv[2:6]

    config = loader.load_config(queue=release_queue)

    spec, body = build_spec(
        yaml_file=join(pkg_dir, 'cmssw.yaml'),
        body_file=join(dirname(pkg_dir), 'scram-project-build.file'),
        override_file=join(pkg_dir, 'cmssw.file'),
        package='cmssw',
        version=version_override or None,
        extra_vars={'branch': branch, 'cmssw_release': ib_name},
        body_prefix='source $WORK_DIR/cmsset_default.sh\nexport CMSSW_USE_SCCACHE=1\n',
        config=config,
    )

    # Also check for release_queue specific override
    queue_override = join(pkg_dir, '%s.file' % release_queue)
    if exists(queue_override):
        spec, body = apply_override(spec, body, queue_override, spec.get('variables', {}))

    # Dynamic CMSSW recipes are materialized outside cms.bits, so nested
    # #!include paths cannot be resolved relative to this template directory.
    with open(join(dirname(pkg_dir), 'scram-sccache.file')) as f:
        body = body.replace('#!include <scram-sccache.file>', f.read().rstrip())

elif pkg_type == 'cmssw-tools':
    # argv: package.py cmssw-tools <release_queue>
    release_queue = sys.argv[2]

    config = loader.load_config(queue=release_queue)

    spec, body = build_spec(
        yaml_file=join(pkg_dir, pkg_type + '.yaml'),
        body_file=join(dirname(pkg_dir), 'tool-conf-src.file'),
        override_file=None,
        package=pkg_type,
        version='100',
        config=config,
    )

elif pkg_type in ('coral', 'coral-tools'):
    # These recipes share the SCRAM project build workflow but are kept as
    # generated packages under CMSSW/ so the CMSSW provider owns their specs.
    version = 'CORAL_2_3_21' if pkg_type == 'coral' else 'v1'
    spec, body = build_spec(
        yaml_file=join(pkg_dir, pkg_type + '.yaml'),
        body_file=join(pkg_dir, pkg_type + '-build.sh'),
        override_file=None,
        package=pkg_type,
        version=version,
        base_variables=loader.base_build_variables() if pkg_type == 'coral' else None,
    )

else:
    raise ValueError("Unknown generated package type: %s" % pkg_type)

# Feed the same targets into SCRAM and the generated external packages.
if pkg_type in ('cmssw', 'cmssw-tools'):
    sys.path.insert(0, join(dirname(pkg_dir), 'vectorization'))
    from vectorization_config import read_command_config
    vectorization = read_command_config()
    variables = spec.setdefault('variables', {})
    variables.setdefault('package_vectorization', ' '.join(vectorization.get('build_targets', [])))
    variables.setdefault('scram_target_default', 'auto' if vectorization else '')
    if pkg_type == 'cmssw-tools':
        tools = []
        for name in vectorization.get('enabled_packages', []):
            recipe = join(dirname(pkg_dir), name.lower() + '.sh')
            with open(recipe) as f:
                tool_spec = yamlLoad(f.read().split('---', 1)[0])
            tools.append(tool_spec['package'])
        variables.setdefault('vectorized_packages', ' '.join(tools))
        targets = variables['package_vectorization'].split()
        if targets not in (['0'], ['--']):
            for tool in variables['vectorized_packages'].split():
                for target in targets:
                    dependency = '%s_%s' % (tool.lower(), target)
                    if dependency not in spec['requires']:
                        spec['requires'].append(dependency)

if pkg_type in ('cmssw', 'cmssw-tools', 'coral'):
    from os import environ
    for variable in ('enable_lto', 'lto_build_flags'):
        key = 'CMS_BITS_' + variable.upper()
        if key in environ:
            spec['variables'][variable] = environ[key]

# Compiler selection belongs to the CMSSW release, not the shared CORAL build.
if pkg_type == 'cmssw':
    from os import environ
    for variable in ('scram_compiler', 'extra_tools', 'release_usercxxflags'):
        key = 'CMS_BITS_' + variable.upper()
        if key in environ:
            spec['variables'][variable] = environ[key]

# Output the recipe
print(yamlDump(spec).strip())
print('---')
print(body)
