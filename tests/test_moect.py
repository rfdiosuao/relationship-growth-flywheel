import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'wechat-growth-flywheel-tutorial' / 'scripts'))
import moect_sync as sync


class SyncTest(unittest.TestCase):
    def test_pages_and_minimization(self):
        def fetch(name, **args):
            if name == 'list_conversations':
                if args['offset']:
                    return dict(conversations=[], next_offset=None)
                return dict(conversations=[dict(category='group'),
                    dict(category='friend', session_id='hidden-id', name='示例')], next_offset=2)
            self.assertEqual(args['session_id'], 'hidden-id')
            old = 'cursor' in args
            msg = dict(time='2026-01-02T00:00:00+08:00', sender='示例' if old else '本人',
                       kind='text', text='建站细节' if old else '培训')
            return dict(session_id='hidden-id', messages=[msg], next_cursor=None if old else 'older')
        result = sync.render(sync.pages(fetch), {'本人'})
        self.assertIn('独立站 2026-01-02', result)
        for excluded in ['培训','细节','hidden-id']:
            self.assertNotIn(excluded, result)

    def test_write(self):
        rows = [(dict(session_id=i, name='同名'), []) for i in ['a','b']]
        result = sync.render(rows, {'本人'})
        self.assertEqual(result.count('同名待核'), 2)
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            folder = root / '01_人物库'
            folder.mkdir()
            (folder / '候选池.md').write_text('notes')
            path = folder / 'Moect好友信号.md'
            for _ in range(2):
                sync.write(root, result)
            self.assertEqual(path.read_text('utf8'), result)
            path.write_text('manual')
            with self.assertRaises(ValueError):
                sync.write(root, result)
            self.assertEqual(path.read_text(), 'manual')
            self.assertEqual((folder / '候选池.md').read_text(), 'notes')


if __name__ == '__main__':
    unittest.main()
