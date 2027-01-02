#!/usr/bin/env python3
"""
Layered configuration loader for CMSSW virtual packages.

Layer order (later wins):
  base -> queue -> overrides

Usage:
    loader = ConfigLoader('/path/to/CMSSW')
    config = loader.load_config(
        queue='14_2'
    )
"""

import os
import re
import sys
import warnings
from os.path import dirname, exists, join
from copy import deepcopy


def _yaml_load(content):
    """Load YAML content, with fallback to bits_helpers if available."""
    try:
        from bits_helpers.utilities import yamlLoad
        return yamlLoad(content)
    except ImportError:
        import yaml
        return yaml.safe_load(content)


def _yaml_dump(data):
    """Dump data to YAML string."""
    try:
        from bits_helpers.utilities import yamlDump
        return yamlDump(data)
    except ImportError:
        import yaml
        return yaml.safe_dump(data, default_flow_style=False)


class ConfigLoader:
    """
    Loads and merges configuration from a layered directory structure.

    Shared build variables are resolved by Bits from the active defaults chain.
    Base defaults are read here only when identifying source archives.
    """

    def __init__(self, pkg_dir):
        """
        Initialize ConfigLoader.

        Args:
            pkg_dir: Path to the CMSSW directory containing config layers
        """
        self.pkg_dir = pkg_dir
        self._cache = {}

    def _load_yaml_file(self, path, recipe_header=False):
        """Load a YAML file, returning empty dict if not found."""
        if path in self._cache:
            return deepcopy(self._cache[path])

        if not exists(path):
            return {}

        try:
            with open(path) as f:
                content = f.read()
            if recipe_header:
                content = content.split('\n---', 1)[0]
            data = _yaml_load(content)
            self._cache[path] = data or {}
            return deepcopy(self._cache[path])
        except Exception as e:
            warnings.warn(f"Failed to load {path}: {e}")
            return {}

    def _deep_merge(self, base, override):
        """
        Deep merge override into base.

        - Dictionaries are merged recursively
        - Lists are replaced (not concatenated)
        - Keys starting with 'remove_' delete corresponding keys
        - None values in override delete the key from base

        Args:
            base: Base dictionary
            override: Override dictionary

        Returns:
            Merged dictionary
        """
        result = deepcopy(base)

        for key, value in override.items():
            # Handle remove_ prefix - delete key from result
            if key.startswith('remove_'):
                target_key = key[7:]  # Remove 'remove_' prefix
                if target_key in result:
                    del result[target_key]
                continue

            # Handle None value - delete key
            if value is None:
                if key in result:
                    del result[key]
                continue

            # Handle nested dict - recursive merge
            if isinstance(value, dict) and key in result and isinstance(result[key], dict):
                result[key] = self._deep_merge(result[key], value)
            else:
                result[key] = deepcopy(value)

        return result

    def merge_layers(self, *layers):
        """
        Merge multiple configuration layers.

        Args:
            *layers: Variable number of config dictionaries

        Returns:
            Merged configuration dictionary
        """
        result = {}
        for layer in layers:
            if layer:
                result = self._deep_merge(result, layer)
        return result

    def resolve_variables(self, config, max_passes=10):
        """
        Resolve %(varname)s placeholders in config values.

        Performs multiple passes to handle nested references.
        Uses variables from the 'variables' key in the config.

        Args:
            config: Configuration dictionary
            max_passes: Maximum resolution passes (default 10)

        Returns:
            Config with resolved variable references
        """
        result = deepcopy(config)
        variables = result.get('variables', {})

        # Resolve variables within themselves first
        for _ in range(max_passes):
            changed = False
            new_vars = {}
            for key, value in variables.items():
                if isinstance(value, str) and '%(' in value:
                    try:
                        new_value = value % variables
                        if new_value != value:
                            changed = True
                        new_vars[key] = new_value
                    except (KeyError, ValueError):
                        new_vars[key] = value
                else:
                    new_vars[key] = value
            variables = new_vars
            if not changed:
                break

        result['variables'] = variables

        # Now resolve variables in other config values
        def resolve_value(val):
            if isinstance(val, str) and '%(' in val:
                try:
                    return val % variables
                except (KeyError, ValueError):
                    return val
            elif isinstance(val, dict):
                return {k: resolve_value(v) for k, v in val.items()}
            elif isinstance(val, list):
                return [resolve_value(item) for item in val]
            return val

        for key in result:
            if key != 'variables':
                result[key] = resolve_value(result[key])

        return result

    def base_build_variables(self):
        path = join(self.pkg_dir, '..', 'defaults-cmssw.sh')
        return self._load_yaml_file(path, recipe_header=True).get('variables', {})

    def load_config(self, queue=None):
        """Load recipe-specific layers; Bits supplies shared defaults at resolution."""
        base = {'variables': {}}
        if not queue:
            return self.resolve_variables(base)

        layer = self._load_yaml_file(join(self.pkg_dir, 'queue', queue, 'vars.yaml'))
        if layer and not any(
            key in layer for key in ('variables', 'requires', 'sources', 'build_requires', 'env')
        ):
            layer = {'variables': layer}
        return self.resolve_variables(self.merge_layers(base, layer))

    def load_spec(self, pkg_type, spec_file=None):
        """
        Load the package specification (yaml) file.

        Args:
            pkg_type: Package type ('cmssw' or 'cmssw-tools')
            spec_file: Optional path to spec file, defaults to {pkg_type}.yaml

        Returns:
            Package specification dictionary
        """
        if spec_file is None:
            spec_file = join(self.pkg_dir, f'{pkg_type}.yaml')

        return self._load_yaml_file(spec_file)

    def load_body(self, body_file):
        """
        Load a build body template file.

        Args:
            body_file: Path to the body template file

        Returns:
            Body template as a string
        """
        if not exists(body_file):
            return ''

        with open(body_file) as f:
            return f.read().strip()
