"""Resolve the vectorization settings shared by package and SCRAM generators."""
import json
import os
import re
from shlex import quote


def load_config(variables, baseline=False):
    enabled = str(variables.get('vectorization_enabled', '')).lower() in ('true', 'yes', 'on', '1')
    if not enabled and not baseline:
        return {}
    keys = ('supported_packages', 'enabled_packages', 'supported_targets', 'build_targets', 'default_target')
    config = {}
    for key in keys:
        name = 'package_vectorization' if key == 'build_targets' else 'vectorization_' + key
        values = variables.get(name, [])
        if isinstance(values, str):
            values = values.split()
        if values in (['0'], ['--']):
            values = []
        config[key] = [re.sub(r'%\(([^)]+)\)s', lambda m: str(variables[m.group(1)]), value)
                       for value in values]

    if not enabled:
        config['build_targets'] = []
    config['build_targets'] = list(dict.fromkeys(config['build_targets']))
    if config['default_target'] == [] or config['default_target'] == ['']:
        config['default_target'] = [variables.get('default_microarch_name', '')]
    supported = set(config['supported_targets'])
    default = config['default_target']
    if len(default) != 1 or default[0] not in supported:
        raise ValueError('vectorization default_target must be a supported target')
    if not set(config['build_targets']).issubset(supported):
        raise ValueError('vectorization build_targets must be selected from supported_targets')
    supported = {name.lower() for name in config['supported_packages']}
    if any(name.lower() not in supported for name in config['enabled_packages']):
        raise ValueError('vectorization enabled_packages must be selected from supported_packages')
    return config


def command_config(config):
    return 'CMS_BITS_VECTORIZATION=' + quote(json.dumps(config)) + ' '


def read_command_config():
    return json.loads(os.environ.get('CMS_BITS_VECTORIZATION', '{}'))
