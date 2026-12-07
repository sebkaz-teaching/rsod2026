"""Verify combined final snapshots, teacher isolation, and revision semantics."""
import base64
import copy
import http.client
import json
from pathlib import Path
import shutil
import socket
import sqlite3
import subprocess
import tempfile
import time
import unittest
import urllib.error
import urllib.request
import uuid

SOURCE = Path(__file__).resolve().parents[1]
ORIGIN = 'https://sebkaz-teaching.github.io'


class FinalExamTests(unittest.TestCase):
    def test_final_snapshot_and_private_review(self):
        with tempfile.TemporaryDirectory(prefix='rsod-final-') as directory:
            root = Path(directory)
            for name in ('db.php','schema.sql','results.php','exam-submit.php','exam-panel.php'):
                shutil.copy(SOURCE/name,root/name)
            (root/'config.php').write_text("<?php return ['db_path'=>__DIR__.'/test.db','allowed_origin'=>'" + ORIGIN + "','answer_keys'=>[]];")
            (root/'router.php').write_text('''<?php
if (parse_url($_SERVER['REQUEST_URI'],PHP_URL_PATH)==='/results.php' &&
    (($_SERVER['PHP_AUTH_USER']??'')!=='teacher'||($_SERVER['PHP_AUTH_PW']??'')!=='test-password')) {
    header('WWW-Authenticate: Basic realm="Test"'); http_response_code(401); exit;
}
return false;
''')
            with socket.socket() as sock:
                sock.bind(('127.0.0.1',0)); port=sock.getsockname()[1]
            server=subprocess.Popen(['php','-S',f'127.0.0.1:{port}','-t',directory,str(root/'router.php')],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
            def request(path='exam-submit.php',body=None,teacher=False,origin=ORIGIN,method=None):
                headers={'Origin':origin}
                if teacher:
                    headers['Authorization']='Basic '+base64.b64encode(b'teacher:test-password').decode()
                data=None if body is None else json.dumps(body).encode()
                if data is not None: headers['Content-Type']='application/json'
                req=urllib.request.Request(f'http://127.0.0.1:{port}/'+path,data=data,headers=headers,method=method)
                try:
                    with urllib.request.urlopen(req,timeout=5) as response:
                        return response.status,response.read().decode(),response.headers
                except urllib.error.HTTPError as response:
                    with response: return response.code,response.read().decode(),response.headers
            try:
                for _ in range(100):
                    try: request(); break
                    except (urllib.error.URLError, http.client.RemoteDisconnected): time.sleep(.05)
                else: self.fail('PHP fixture did not start')
                payload={'request_id':str(uuid.uuid4()),'email':'Exam@STUDENT.WAT.EDU.PL','group':'2',
                    'answers':dict(zip([f'q{i}' for i in range(1,9)],'BDACBADC')),
                    'sql_code':"SELECT '<script>alert(1)</script>'; -- A",'plpgsql_code':'DROP TABLE submissions; -- text, never executed',
                    'test_code':'-- Expected error 22023; observed 22023\nSELECT 1;','score':999,'closed_score':999}
                self.assertEqual(request(method='OPTIONS')[0],204)
                self.assertEqual(request()[0],405)
                self.assertEqual(request(body=payload,origin='https://evil.example')[0],403)
                self.assertEqual(request(body=payload,method='PUT')[0],405)
                self.assertEqual(request('exam-panel.php',teacher=True)[0],404)
                panel='results.php?view=exam'
                self.assertEqual(request(panel)[0],401)
                code,body,headers=request(body=payload)
                self.assertEqual(code,200,body)
                saved=json.loads(body)
                self.assertEqual(saved['closed_score'],8)
                self.assertEqual(saved['closed_max'],8)
                self.assertEqual(saved['manual_status'],'pending')
                self.assertEqual(headers['Access-Control-Allow-Origin'],ORIGIN)
                again=json.loads(request(body=payload)[1])
                self.assertEqual(again['id'],saved['id'])
                with sqlite3.connect(root/'test.db') as db:
                    rows=db.execute('SELECT course,lecture,email,answers FROM assignment_submissions').fetchall()
                    self.assertEqual(len(rows),1)
                    self.assertEqual(rows[0][:3],('rsod2026','final-lab10','exam@student.wat.edu.pl'))
                    answers=json.loads(rows[0][3])
                    self.assertEqual(answers['group'],'2')
                    for field in ('sql_code','plpgsql_code','test_code'): self.assertEqual(answers[field],payload[field])
                    self.assertEqual(db.execute('SELECT count(*) FROM submissions').fetchone()[0],0)
                conflict={**payload,'sql_code':'SELECT 2;'}
                self.assertEqual(request(body=conflict)[0],409)
                revised={**conflict,'request_id':str(uuid.uuid4()),'answers':{**payload['answers'],'q1':'A'}}
                result=json.loads(request(body=revised)[1])
                self.assertEqual(result['closed_score'],7)
                self.assertNotEqual(result['id'],saved['id'])
                code,page,_=request(panel,teacher=True)
                self.assertEqual(code,200,page)
                self.assertIn('exam@student.wat.edu.pl',page)
                self.assertIn('&lt;script&gt;alert(1)&lt;/script&gt;',page)
                self.assertNotIn('<script>alert(1)</script>',page)
                self.assertIn('Najnowsza widoczna wersja',page)
                self.assertIn('Wcześniejsza wersja',page)
                self.assertIn('7 / 8',page)
                self.assertNotIn('exam@student.wat.edu.pl',request(panel+'&group=1',teacher=True)[1])
                self.assertIn('exam@student.wat.edu.pl',request(panel+'&group=2',teacher=True)[1])
                self.assertNotIn('exam@student.wat.edu.pl',request(panel+'&date=2000-01-01',teacher=True)[1])
                self.assertEqual(request(panel+'&date=2026-02-30',teacher=True)[0],422)
                self.assertEqual(request(panel+'&group=4',teacher=True)[0],422)
                self.assertEqual(request(panel,body={},teacher=True)[0],405)
                for field,value in [('email','bad@example.org'),('email','x@evilwat.edu.pl'),('group','4'),
                    ('sql_code',' '),('plpgsql_code',''),('test_code','\0'),('sql_code','x'*48001),('request_id','wrong'),
                    ('answers',{}),('answers',{**payload['answers'],'q9':'A'}),('answers',{**payload['answers'],'q1':'X'})]:
                    bad=copy.deepcopy(payload);bad[field]=value
                    self.assertEqual(request(body=bad)[0],422,(field,value[:50] if isinstance(value,str) else value))
                self.assertEqual(request(body={**payload,'sql_code':'x'*200000})[0],413)
                with sqlite3.connect(root/'test.db') as db:
                    self.assertEqual(db.execute('SELECT count(*) FROM assignment_submissions').fetchone()[0],2)
                    self.assertEqual(db.execute('SELECT count(*) FROM lab_confirmations').fetchone()[0],0)
                # Local configuration overrides remain authoritative.
                (root/'config.local.php').write_text("<?php return ['db_path'=>__DIR__.'/test.db','allowed_origin'=>'"+ORIGIN+"','answer_keys'=>['rsod2026'=>['final-lab10'=>[]]]];")
                self.assertEqual(request(body={**payload,'request_id':str(uuid.uuid4())})[0],503)
            finally:
                server.terminate()
                try: server.wait(timeout=10)
                except subprocess.TimeoutExpired: server.kill();server.wait()


if __name__=='__main__':
    unittest.main()
