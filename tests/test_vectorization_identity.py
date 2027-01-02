"""Extra targets must not change the ordinary package or its baseline variant."""
import importlib.util
import os
from pathlib import Path
import subprocess
import sys
import unittest
from unittest.mock import patch
import yaml

ROOT = Path(__file__).resolve().parents[1]


def variables():
    return yaml.safe_load((ROOT / 'defaults-release.sh').read_text().split('\n---', 1)[0])['variables']


class VectorizationIdentityTest(unittest.TestCase):
    def registry(self, targets=None, baseline='x86-64-v2'):
        values = variables()
        values['override_microarch_name'] = baseline
        if targets is not None:
            values.update(vectorization_enabled=True, package_vectorization=targets)
        spec = importlib.util.spec_from_file_location('vector_packages', ROOT / 'vectorization/packages.py')
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        registry = {}
        with patch.object(sys, 'argv', [str(ROOT.parent / 'bits/bitsBuild')]):
            module.getPackagesWithDefaults(registry, str(ROOT), values)
        return registry

    def recipe(self, registry, package):
        return subprocess.check_output(['bash', '-c', registry[package]['command']], text=True,
                                       env={**os.environ, 'PYTHONDONTWRITEBYTECODE': '1'})

    def test_extra_targets_preserve_wrapper_and_baseline_recipe(self):
        base = self.registry()
        for targets in ('x86-64-v3', 'x86-64-v2 x86-64-v3', 'x86-64-v3 x86-64-v4'):
            other = self.registry(targets)
            for name in ('openblas', 'fastjet', 'rivet', 'opencv'):
                with self.subTest(targets=targets, package=name):
                    self.assertEqual(self.recipe(base, name), self.recipe(other, name))
                    variant = name + '_x86-64-v2'
                    self.assertEqual(self.recipe(base, variant), self.recipe(other, variant))
                    header = yaml.safe_load(self.recipe(other, name).split('\n---', 1)[0])
                    self.assertEqual(header['requires'], [variant])

    def test_scram_uses_effective_baseline(self):
        lines = (ROOT / 'scram-project-build.file').read_text().splitlines()
        index = next(i for i, line in enumerate(lines) if line.startswith('DEFAULT_MICROARCH_NAME='))
        template = '\n'.join(lines[index:index + 2])
        for selected, fallback in [('x86-64-v2', 'x86-64-v3'), ('', 'armv8-a')]:
            body = template % {'override_microarch_name': selected, 'default_microarch_name': fallback}
            result = subprocess.check_output(['bash', '-c', body + '\necho "$DEFAULT_MICROARCH_NAME"'], text=True)
            self.assertEqual(result.strip(), selected or fallback)

    def test_changing_baseline_changes_wrapper(self):
        v2 = self.recipe(self.registry(), 'openblas')
        v3 = self.recipe(self.registry(baseline='x86-64-v3'), 'openblas')
        self.assertNotEqual(v2, v3)
        self.assertEqual(yaml.safe_load(v3.split('\n---', 1)[0])['requires'], ['openblas_x86-64-v3'])

    def test_non_x86_defaults_keep_original_packages(self):
        values = variables()
        values.update(default_microarch_name='armv8-a', override_microarch_name='')
        spec = importlib.util.spec_from_file_location('arm_vector_packages', ROOT / 'vectorization/packages.py')
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        registry = {}
        module.getPackagesWithDefaults(registry, str(ROOT), values)
        self.assertEqual(registry, {})


if __name__ == '__main__':
    unittest.main()
