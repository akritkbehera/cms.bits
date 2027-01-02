"""Standard and ASAN profiles supported by the g15 build map."""
import importlib.util
import os
from pathlib import Path
import subprocess
import sys
import unittest
from unittest.mock import patch

import yaml

ROOT = Path(__file__).resolve().parents[1]
BITS = ROOT.parent / 'bits'


def profile(name):
    return yaml.safe_load((ROOT / ('defaults-' + name + '.sh')).read_text().split('\n---', 1)[0])['variables']


class CMSSWProfilesTest(unittest.TestCase):
    def generate(self, package='cmssw', variant=None):
        variables = profile('cmssw')
        if variant:
            variables.update(profile('cmssw-' + variant))
        module_spec = importlib.util.spec_from_file_location('cmssw_packages', ROOT / 'CMSSW/packages.py')
        module = importlib.util.module_from_spec(module_spec)
        registry = {}
        with patch.dict(os.environ, {'BITS_CMSSW_TAG': '', 'CMSSW_BRANCH': ''}), \
                patch.object(sys, 'argv', [str(BITS / 'bitsBuild')]), \
                patch.object(sys, 'path', [str(ROOT / 'CMSSW')] + sys.path):
            module_spec.loader.exec_module(module)
            module.getPackagesWithDefaults(registry, str(ROOT), variables)
            result = subprocess.run(['bash', '-c', registry[package]['command']],
                                    capture_output=True, text=True, check=True)
        spec = yaml.safe_load(result.stdout.split('\n---', 1)[0])
        spec['variables'] = dict(variables, **spec.get('variables', {}))
        return spec, registry[package]

    def test_standard_and_asan_native_defaults(self):
        for variant, release, lto in [(None, 'CMSSW_20_1_X', '1'), ('asan', 'CMSSW_20_1_ASAN_X', '0')]:
            with self.subTest(variant=variant):
                spec, _ = self.generate(variant=variant)
                self.assertEqual(spec['variables']['cmssw_release'], release)
                self.assertEqual(spec['variables']['enable_lto'], lto)
                self.assertEqual(spec['variables']['scram_compiler'], 'gcc')
                if variant:
                    self.assertEqual(spec['variables']['lto_build_flags'], '')

    def test_coral_keeps_compiler_settings_under_asan(self):
        base, _ = self.generate(package='coral')
        asan, _ = self.generate(variant='asan', package='coral')
        for key in ('scram_compiler', 'extra_tools', 'release_usercxxflags'):
            self.assertEqual(base['variables'][key], asan['variables'][key])


if __name__ == '__main__':
    unittest.main()
