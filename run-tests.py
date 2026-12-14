#!/usr/bin/env python3
"""Run only the bundled, synthetic Luau fixtures. A failure stops release validation."""
import argparse, json, shutil, subprocess, sys
from pathlib import Path
base=Path(__file__).resolve().parent
p=argparse.ArgumentParser(); p.add_argument('--luau',default='luau'); p.add_argument('--compiler',default='luau-compile'); p.add_argument('--quick',action='store_true'); p.add_argument('--output',default='tests/reports/local'); a=p.parse_args()
vm=shutil.which(a.luau); compiler=shutil.which(a.compiler)
if not vm or not compiler: p.error('Provide paths to official luau and luau-compile binaries.')
out=(base/a.output).resolve(); out.mkdir(parents=True,exist_ok=True)
subprocess.run([sys.executable,'build.py'],cwd=base,check=True)
def run(name,cmd):
    print('Running '+name,flush=True)
    with (out/(name+'.log')).open('w') as f:
        result=subprocess.run(cmd,cwd=base,stdout=f,stderr=subprocess.STDOUT)
    if result.returncode: raise SystemExit(f'FAIL {name}; inspect {out/(name+".log")}')
    print('PASS '+name,flush=True)
    return (out/(name+'.log')).read_text()
fixed=run('fixed-tests',[vm,'tests/semantic.luau','tests/behavior.luau','tests/regressions.luau','tests/v6.luau'])
run('api-catalog',[vm,'tests/api-catalog.luau'])
run('batch-tests',[vm,'tests/batches.luau'])
for name in ['Studio','Mobile','SIRE']:
    run('compile-'+name,[compiler,'dist/'+name+'.luau'])
batches=[('small',['240','small']),('large',['240','large']),('composite-1-43',['240','composite','1','43']),('composite-44-86',['240','composite','44','86']),('composite-87-96',['240','composite','87','96']),('composite-97-128',['240','composite','97','128'])]
if a.quick: batches=[('small',['4','small']),('composite-87',['4','composite','87','87'])]
summary=[]
for name,args in batches:
    log=run('stress-'+name,[vm,'tests/stress.luau','-a',*args]); line=next((l for l in log.splitlines() if l.startswith('SUMMARY\t')),None)
    if not line: raise SystemExit('Missing summary: '+name)
    _,cases,passed,failed,rewritten,unchanged,source_bytes,max_bytes,edits,max_ms=line.split('\t')
    vals=dict(zip(['cases','passed','failed','rewritten','unchanged','source_bytes','max_bytes','edits'],map(int,[cases,passed,failed,rewritten,unchanged,source_bytes,max_bytes,edits])))
    if vals['failed'] or vals['cases']!=vals['passed']: raise SystemExit('Validation failed: '+name)
    summary.append(dict(batch=name,**vals,max_analysis_ms=float(max_ms)))
(out/'summary.json').write_text(json.dumps(summary,indent=2)+'\n')
print('Stress cases passed:',sum(x['passed'] for x in summary))
