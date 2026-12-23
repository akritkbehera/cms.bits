"""Check that CMSSW's clean SCRAM build reaches the Bits sccache server."""

import json
import os
from pathlib import Path
import socket
import subprocess
import tempfile
import unittest


ROOT = Path(__file__).resolve().parents[1]


class ScramSccacheTest(unittest.TestCase):
    def test_clean_release_build_keeps_sccache_connection(self):
        body = (ROOT / 'scram-project-build.file').read_text()
        helper = (ROOT / 'scram-sccache.file').read_text().replace('%%', '%')
        self.assertIn('#!include <scram-sccache.file>', body)
        start = body.index('run_scram_build() {')
        end = body.index('\n}\n', start) + 2
        run_build = body[start:end]
        select_start = body.index('# Select the compiler cache for the CMSSW release build.')
        select_end = body.index('# Keep going by default', select_start)
        select_cache = body[select_start:select_end]

        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            scram_root = root / 'scram'
            (scram_root / 'bin').mkdir(parents=True)
            (root / 'logs').mkdir()
            build_dir = root / 'build'
            build_dir.mkdir()
            config = root / 'config.toml'
            config.write_text('[cache.s3]\n')
            socket_path = root / 's'
            server_socket = socket.socket(socket.AF_UNIX)
            self.addCleanup(server_socket.close)
            server_socket.bind(str(socket_path))

            calls = root / 'calls.json'
            scram = scram_root / 'bin' / 'scram'
            scram.write_text('''#!/usr/bin/env python3
import json, os, pathlib, subprocess, sys
args = sys.argv[1:]
prefix = next(arg.split('=', 1)[1] for arg in args if arg.startswith('SCRAM_PREFIX_COMPILER_COMMAND='))
subprocess.check_call([prefix, '/bin/gcc', '-c', 'x.c'])
subprocess.check_call([prefix, '/bin/true'])
pathlib.Path(%r).write_text(json.dumps({'args': args, 'env': dict(os.environ)}))
''' % str(calls))
            scram.chmod(0o755)

            compiler_calls = root / 'compiler-calls'
            cache = root / 'sccache'
            cache.write_text('''#!/usr/bin/env python3
import os, pathlib, sys
if '--show-stats' in sys.argv:
    if '--stats-format=json' in sys.argv:
        print('{"effective_cache_mode":"ReadWrite"}')
    else:
        print('Cache location                s3, name: bitsrep, prefix: /compiler-cache/')
else:
    pathlib.Path(%r).write_text(os.environ['SCCACHE_SERVER_UDS'] + '\\n' + ' '.join(sys.argv[1:]))
''' % str(compiler_calls))
            cache.chmod(0o755)

            script = '''#!/bin/bash
set -e
log_err() { echo "$*" >&2; }
log_cmd() { :; }
''' + helper + '\n' + run_build + '\nSCRAM_B_EXTRA=()\n' + select_cache + '''
run_scram_build build "${SCRAM_B_EXTRA[@]}" -j 1 release-build
'''
            env = dict(os.environ, SCRAMV1_ROOT=str(scram_root), ARCHITECTURE='test_arch',
                       WORK_DIR=str(root), LOG_WEB_DIR=str(root), BUILDDIR=str(build_dir),
                       PKGNAME='CMSSW_20_1_X',
                       UCPROJTYPE='CMSSW', BUILDTARGET='release-build', CMSSW_USE_SCCACHE='1',
                       BITS_SCCACHE_BINARY=str(cache), SCCACHE_SERVER_UDS=str(socket_path),
                       SCCACHE_CONF=str(config), SCCACHE_BASEDIRS=str(build_dir),
                       SCCACHE_CLIENT_SIDE='1', SCCACHE_MAX_FRAME_LENGTH='134217728')
            result = subprocess.run(['bash', '-c', script], env=env,
                                    text=True, capture_output=True)
            self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
            record = json.loads(calls.read_text())
            clean_env = record['env']
            for key in ('SCCACHE_SERVER_UDS', 'SCCACHE_CONF', 'SCCACHE_BASEDIRS',
                        'SCCACHE_CLIENT_SIDE', 'SCCACHE_MAX_FRAME_LENGTH'):
                self.assertEqual(clean_env[key], env[key])
            self.assertEqual(clean_env['BUILD_LOG'], 'yes')
            self.assertEqual(clean_env['TMPDIR'], '/tmp')
            self.assertNotIn('BITS_SCCACHE_BINARY', clean_env)
            self.assertIn('SCRAM_PREFIX_COMPILER_COMMAND=' + str(build_dir / 'scram-sccache'),
                          record['args'])
            self.assertEqual(compiler_calls.read_text(), str(socket_path) + '\n/bin/gcc -c x.c')


if __name__ == '__main__':
    unittest.main()
