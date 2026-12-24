import json
import os
from pathlib import Path
import subprocess
import tempfile
import tomllib
import unittest

REPO = Path(os.environ.get('AGENTS_REPO', Path(__file__).resolve().parents[1]))


class RecapTest(unittest.TestCase):
    def test_install_disables_recaps_and_preserves_settings(self):
        source = (REPO / 'scripts' / 'install.sh').read_text()
        section = source.split('# --- 5.')[1].split('# --- 6.')[0]
        section = section[section.index('\n') + 1:]
        for config in (
            '',
            '[other]\nauto_recap = true\n',
            '[tui]\nanimations = false\n',
            ' [tui] # terminal\nauto_recap = true\nanimations = false\n'
            '[other]\nauto_recap = true\n',
        ):
            with self.subTest(config=config), tempfile.TemporaryDirectory() as directory:
                root = Path(directory)
                (root / '.claude').mkdir()
                (root / '.codex').mkdir()
                settings_path = root / '.claude/settings.json'
                settings_path.write_text(json.dumps({
                    'awaySummaryEnabled': True, 'theme': 'dark',
                }))
                config_path = root / '.codex/config.toml'
                config_path.write_text(config)
                for command in ('claude', 'codex'):
                    mock = root / command
                    mock.write_text('#!/bin/sh\nexit 0\n')
                    mock.chmod(0o755)
                env = dict(os.environ, HOME=directory, REPO=str(REPO),
                           PATH=directory + os.pathsep + os.environ['PATH'])
                script = 'link() { ln -sfn "$1" "$2"; };\n' + section
                for _ in range(2):
                    result = subprocess.run(
                        ['bash', '-euo', 'pipefail', '-c', script],
                        env=env, capture_output=True, text=True,
                    )
                    self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
                    settings = json.loads(settings_path.read_text())
                    self.assertIs(settings['awaySummaryEnabled'], False)
                    self.assertEqual(settings['theme'], 'dark')
                    actual = tomllib.loads(config_path.read_text())
                    self.assertIs(actual['tui']['auto_recap'], False)
                    original = tomllib.loads(config)
                    for table, values in original.items():
                        for key, value in values.items():
                            if (table, key) != ('tui', 'auto_recap'):
                                self.assertEqual(actual[table][key], value)
