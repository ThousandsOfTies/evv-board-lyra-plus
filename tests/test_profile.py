import json
from pathlib import Path
import subprocess
import unittest

ROOT = Path(__file__).resolve().parents[1]


class BoardProfileTests(unittest.TestCase):
    def test_independent_lyra_plus_profile(self):
        board = json.loads((ROOT / 'board.json').read_text())
        profile = json.loads((ROOT / board['profiles']['buildroot-spinand']).read_text())
        self.assertEqual('lyra-plus', profile['board'])
        self.assertEqual('Luckfox Lyra Plus', profile['identity']['model'])
        self.assertEqual(('armv7l', 'gnueabihf'), (profile['architecture'], profile['abi']))
        self.assertEqual({2: 20, 3: 19, 8: 12, 9: 11, 10: 10},
                         {int(key): value for key, value in profile['gpio'][0]['line_pins'].items()})
        spi = profile['spi'][0]
        self.assertEqual({'mosi': 15, 'miso': 16, 'sclk': 14, 'cs': 17}, spi['pins'])
        self.assertEqual(set(spi['routing']), set(spi['iomux_functions']))
        self.assertTrue(set(spi['routing'].values()).isdisjoint(profile['gpio'][0]['lines']))
        self.assertNotIn('gar-stream-rx', json.dumps(profile))
        for path in (profile['toolchain']['cmake'], profile['kernel']['module_builder'], profile['preparation']['script']):
            self.assertTrue((ROOT / path).is_file(), path)

    def test_reusable_shell_syntax(self):
        for script in (ROOT / 'scripts').glob('*.sh'):
            result = subprocess.run(['bash', '-n', str(script)], capture_output=True, text=True)
            self.assertEqual(0, result.returncode, result.stderr)


if __name__ == '__main__':
    unittest.main()
