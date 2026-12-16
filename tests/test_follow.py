from pathlib import Path
import sys
import unittest
from unittest.mock import Mock
sys.path.insert(0, str(Path(__file__).resolve().parents[1]/'followup'))
import follow as f


class TestFollow(unittest.TestCase):
    def setUp(self):
        self.db=f.connect(':memory:')
        self.now=f.datetime(2026,12,10,11,tzinfo=f.TZ)
        self.row=dict(session_id='local', category='friend', name='示例')
        self.msg=dict(message_id='1', time=self.now.isoformat(), sender='示例',
                      kind='text',text='建站怎么收费？')
        self.rows=self.scan()
        self.person=next(iter(self.rows.values()))
        self.send=Mock()

    def scan(self):
        return f.scan(self.db, [(self.row,[self.msg])], '本人', self.now)

    def test_filters(self):
        for text in ['建站暂时不考虑','报价不用了','我在找工作，会建站','你好']:
            self.msg['text']=text
            self.assertFalse(self.scan())
        self.msg.update(text='建站可以考虑一下')
        self.assertFalse(next(iter(self.scan().values()))['ready'])
        self.msg['text_truncated']=True
        self.assertFalse(self.scan())

    def test_approval(self):
        def issue():
            return f.draft(self.db,self.person,'想先展示哪款产品？',self.now)
        def submit(d,now=None):
            f.deliver(self.db,self.scan(),d['code'],d['name'],d['body'],now or self.now,self.send)
        old=issue()
        d=issue()
        for invalid in [old,dict(d,body='其他'),dict(d,name='另一人')]:
            self.assertRaises(ValueError,submit,invalid)
        self.assertRaises(ValueError,submit,d,self.now+f.timedelta(days=2))
        self.msg['message_id']='2'
        self.assertRaises(ValueError,submit,d)
        self.msg['message_id']='1'
        self.send.assert_not_called()
        submit(d)
        self.assertRaises(ValueError,submit,d)
        self.send.assert_called_once()

    def test_timeout_never_retries(self):
        d=f.draft(self.db,self.person,'示例',self.now)
        self.send.side_effect=TimeoutError()
        args=(self.db,self.rows,d['code'],d['name'],d['body'],self.now,self.send)
        self.assertRaises(TimeoutError,f.deliver,*args)
        self.assertRaises(ValueError,f.deliver,*args)
        self.send.assert_called_once()

    def test_delay(self):
        reply=dict(self.msg,message_id='2',sender='本人',text='回复')
        choice=f.decide([self.msg,reply],'示例','本人',self.now)
        self.assertEqual(choice[0],self.now+f.timedelta(hours=72))
        self.assertIsNone(f.decide([self.msg,reply,reply],'示例','本人',self.now))


if __name__=='__main__':
    unittest.main()
