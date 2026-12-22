import os
from pathlib import Path
import subprocess
import tempfile
import unittest

REPO = Path(os.environ.get('AGENTS_REPO', Path(__file__).resolve().parents[1]))


class MarketplaceTest(unittest.TestCase):
    def test_install_registers_official_marketplace_before_plugins(self):
        source = (REPO / 'scripts' / 'install.sh').read_text()
        self.assertNotIn('superpowers@claude-plugins-official', source)
        section = source.split('# --- 3.')[1].split('# --- 4.')[0]
        section = section[section.index('\n') + 1:]
        with tempfile.TemporaryDirectory() as directory:
            mock = Path(directory) / 'claude'
            mock.write_text('''#!/usr/bin/env python3
import os, pathlib, sys
args = sys.argv[1:]
state = pathlib.Path(os.environ['MARKETPLACE_STATE'])
if args[:3] == ['plugin', 'marketplace', 'list']:
    print('litestar\\nelastic-agent-skills')
elif args[:3] == ['plugin', 'marketplace', 'add']:
    if args[3] == 'anthropics/claude-plugins-official':
        state.touch()
elif args[:2] == ['plugin', 'install']:
    if args[2].endswith('@claude-plugins-official') and not state.exists():
        print('Plugin not found in marketplace claude-plugins-official', file=sys.stderr)
        sys.exit(1)
''')
            mock.chmod(0o755)
            env = dict(os.environ, PATH=directory + os.pathsep + os.environ['PATH'],
                       MARKETPLACE_STATE=str(Path(directory) / 'registered'))
            result = subprocess.run(['bash', '-euo', 'pipefail', '-c', section],
                                    env=env, capture_output=True, text=True)
            self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
            self.assertTrue(Path(env['MARKETPLACE_STATE']).exists())


if __name__ == '__main__':
    unittest.main()
