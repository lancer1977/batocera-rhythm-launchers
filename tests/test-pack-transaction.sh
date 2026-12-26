#!/usr/bin/env bash
set -euo pipefail
repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
export REPO="$repo" FIXTURE_ROOT="$tmp"
python3 - <<'PY'
import hashlib, json, os, pathlib, shutil, sys
sys.path.insert(0, os.environ['REPO'])
import rhythm_pack_preview as preview
import rhythm_pack_transaction as tx
try:
 tx.parser().parse_args(['apply'])
 raise AssertionError('CLI accepted apply without --apply or other required inputs')
except SystemExit:
 pass
base=pathlib.Path(os.environ['FIXTURE_ROOT'])
validator=base/'validator'/'stepmania_song_validator'; validator.mkdir(parents=True)
(validator/'__init__.py').write_text('__version__ = "0.1.0"\n')
(validator/'cli.py').write_text('''import json\nfrom pathlib import Path\ndef main(argv):\n p=Path(argv[0]); charts=list(p.rglob("*.sm")); bad=[x for x in charts if not x.read_text().rstrip().endswith(";")]\n findings=[{"category":"fixture","severity":"error","code":"BAD","message":"fixture","path":str(x)} for x in bad]\n print(json.dumps({"library_path":str(p),"songs_scanned":len(charts),"charts_scanned":len(charts),"error_count":len(bad),"warning_count":0,"ok":not bad,"findings":findings}))\n return int(bool(bad))\n''')
def setup(name,songs=('Song',)):
 root=base/name; source=root/'source'; target=root/'target'; inv=root/'inventory.json'; planfile=root/'plan.json'
 target.mkdir(parents=True)
 for song in songs:
  (source/'Group'/song).mkdir(parents=True); (source/'Group'/song/'chart.sm').write_text('synthetic chart fixture;\n')
 h=hashlib.sha256(b'synthetic chart fixture;\n').hexdigest()
 inv.write_text(json.dumps({"schemaVersion":1,"identityVersion":1,"installationRoot":str(source),"diagnostics":[],"packs":[{"packId":"pack:Group","relativeLocation":"Group","diagnostics":[],"assets":[],"songs":[{"relativeLocation":"Group/"+song,"diagnostics":[],"assets":[],"charts":[{"sourceRelativeLocation":"Group/"+song+"/chart.sm","sourceRevision":h}]} for song in songs]}]}))
 ns=type('A',(),dict(source=str(source),target=str(target),inventory=str(inv),validator_report=None,validator_source=str(base/'validator'),validator_version=None,pack='pack:Group',runtime='stepmania-flatpak',profile='fixture'))()
 plan=preview.preview(ns); assert plan['status']=='READY',plan; planfile.write_text(json.dumps(plan))
 args=type('A',(),dict(plan=str(planfile),source=str(source),target=str(target),inventory=str(inv),validator_source=str(base/'validator'),pack='pack:Group',runtime='stepmania-flatpak',profile='fixture',game_stopped=True))()
 return root,source,target,plan,args
def invoke(target,tid): return type('A',(),dict(target=str(target),transaction=tid))()
def recover_args(target,tid,source=None,validator_source=None,game_stopped=True):
 return type('A',(),dict(target=str(target),transaction=tid,game_stopped=game_stopped,source=str(source) if source else None,
                          validator_source=str(validator_source) if validator_source else None))()

# Apply, receipt ownership, recover idempotence, and rollback.
r,s,t,p,a=setup('success'); source_before=preview.source_snapshot(s); rec=tx.apply(a); assert rec['status']=='active' and (t/'Group'/'Song'/'chart.sm').is_file()
assert preview.source_snapshot(s)==source_before
assert tx.recover(invoke(t,rec['id']))['status']=='active'
assert tx.recover(invoke(t,rec['id']),rollback=True)['status']=='rolled-back' and not (t/'Group').exists()
assert tx.recover(invoke(t,rec['id']),rollback=True)['status']=='rolled-back'

# Stale/edited plan, source hash drift, and missing stopped acknowledgement.
r,s,t,p,a=setup('edited'); doc=json.loads(pathlib.Path(a.plan).read_text()); doc['packId']='edited'; pathlib.Path(a.plan).write_text(json.dumps(doc))
try: tx.apply(a); raise AssertionError('edited plan accepted')
except RuntimeError: pass
r,s,t,p,a=setup('drift'); (s/'Group'/'Song'/'chart.sm').write_text('different;\n')
try: tx.apply(a); raise AssertionError('source drift accepted')
except RuntimeError: pass
r,s,t,p,a=setup('ack'); a.game_stopped=False
try: tx.apply(a); raise AssertionError('missing acknowledgement accepted')
except RuntimeError: pass
r,s,t,p,a=setup('runtime'); a.runtime='itgmania-portable'
try: tx.apply(a); raise AssertionError('runtime mismatch accepted')
except RuntimeError: pass
r,s,t,p,a=setup('itg-runtime'); a.runtime='itgmania-portable'; a.profile='fixture-portable'
doc=json.loads(pathlib.Path(a.plan).read_text()); doc['runtime']=a.runtime; doc['profile']=a.profile; pathlib.Path(a.plan).write_text(json.dumps(doc))
assert tx.apply(a)['runtime']=='itgmania-portable'

# Existing pack and insufficient space are refused.
r,s,t,p,a=setup('existing'); (t/'Group').mkdir(); (t/'Group'/'keep').write_text('unrelated')
try: tx.apply(a); raise AssertionError('existing pack accepted')
except RuntimeError: pass
r,s,t,p,a=setup('space'); old=tx.shutil.disk_usage; tx.shutil.disk_usage=lambda _:type('U',(),dict(free=0))()
try:
 try: tx.apply(a); raise AssertionError('space shortage accepted')
 except RuntimeError: pass
finally: tx.shutil.disk_usage=old

# Rollback leaves modified owned data and unrelated content, and reports conflict.
r,s,t,p,a=setup('modified'); rec=tx.apply(a); owned=t/'Group'/'Song'/'chart.sm'; owned.write_text('operator edit\n'); unrelated=t/'Group'/'Song'/'keep.txt'; unrelated.write_text('unrelated\n')
out=tx.recover(invoke(t,rec['id']),rollback=True); assert out['status']=='rollback-conflict' and out['conflicts']==['Song/chart.sm','Song/keep.txt']
assert owned.read_text()=='operator edit\n' and unrelated.read_text()=='unrelated\n'

# Fixture interruption before activation leaves a durable stage that can be completed.
r,s,t,p,a=setup('crash-before')
def before(point):
 if point=='before-activation': raise OSError('fixture interruption')
try: tx.apply(a,before); raise AssertionError('fault injection did not fire')
except OSError: pass
tid=next((t/tx.STATE_DIR).glob('*.json')).stem
assert tx.recover(invoke(t,tid))['status']=='staging-ready'
assert tx.recover(recover_args(t,tid,s,base/'validator'))['status']=='active'

# Issue 20: a rejected apply cannot be completed later after live-source drift.
r,s,t,p,a=setup('issue20-rejected-apply-source-drift')
def drift_after_live_validation(point):
 if point=='before-activation':
  (s/'Group'/'Song'/'chart.sm').write_text('now invalid')
  raise OSError('fixture interruption after source drift')
try: tx.apply(a,drift_after_live_validation); raise AssertionError('fixture interruption did not fire')
except OSError: pass
tid=next((t/tx.STATE_DIR).glob('*.json')).stem
assert tx.recover(invoke(t,tid))['status']=='staging-ready'
try: tx.recover(recover_args(t,tid,s,base/'validator')); raise AssertionError('drifted stage activated')
except RuntimeError: pass
assert (t/(tx.STAGE_PREFIX+tid)).is_dir() and not (t/'Group').exists()
assert tx.recover(recover_args(t,tid,s,base/'validator'),rollback=True)['status']=='rolled-back'

# Staged recovery requires explicit live source and validator evidence; rollback stays independent.
r,s,t,p,a=setup('issue20-recovery-requires-validation')
def stop_for_validation(point):
 if point=='before-activation': raise OSError('fixture interruption')
try: tx.apply(a,stop_for_validation); raise AssertionError('fixture interruption did not fire')
except OSError: pass
tid=next((t/tx.STATE_DIR).glob('*.json')).stem
assert tx.recover(invoke(t,tid))['status']=='staging-ready'
try: tx.recover(invoke(t,tid)); raise AssertionError('recovery without live inputs activated')
except RuntimeError: pass
assert (t/(tx.STAGE_PREFIX+tid)).is_dir() and not (t/'Group').exists()
assert tx.recover(recover_args(t,tid,s,base/'validator'))['status']=='active'
r,s,t,p,a=setup('issue20-recovery-rollback-without-validation')
try: tx.apply(a,stop_for_validation); raise AssertionError('fixture interruption did not fire')
except OSError: pass
tid=next((t/tx.STATE_DIR).glob('*.json')).stem
assert tx.recover(invoke(t,tid),rollback=True)['status']=='rolled-back'

# Simulate interruption after activation rename while the receipt remains staging-ready.
r,s,t,p,a=setup('crash-receipt')
def pause(point):
 if point=='before-activation': raise OSError('fixture interruption')
try: tx.apply(a,pause); raise AssertionError('fixture interruption did not fire')
except OSError: pass
tid=next((t/tx.STATE_DIR).glob('*.json')).stem
assert tx.recover(invoke(t,tid))['status']=='staging-ready'
td1=tx.open_directory_walk(str(t)); td2=tx.open_directory_walk(str(t))
try: tx.rename_noreplace(tx.STAGE_PREFIX+tid,'Group',td1,td2)
finally: os.close(td1); os.close(td2)
assert tx.recover(invoke(t,tid))['status']=='active'

# Fixture interruption after rename is recognized by exact hashes on recovery.
r,s,t,p,a=setup('crash-after')
def after(point):
 if point=='after-activation': raise OSError('fixture interruption')
try: tx.apply(a,after); raise AssertionError('post-activation fault injection did not fire')
except OSError: pass
tid=next((t/tx.STATE_DIR).glob('*.json')).stem
assert tx.recover(invoke(t,tid))['status']=='active'

# Exact review regression: an absent owned stage plus a byte-matching unrelated
# destination is never adopted or deleted by recovery or rollback.
r,s,t,p,a=setup('review-unrelated-destination')
def stop_before(point):
 if point=='before-activation': raise OSError('fixture interruption')
try: tx.apply(a,stop_before); raise AssertionError('fixture interruption did not fire')
except OSError: pass
tid=next((t/tx.STATE_DIR).glob('*.json')).stem
stage=t/(tx.STAGE_PREFIX+tid); shutil.rmtree(stage)
destination=t/'Group'; (destination/'Song').mkdir(parents=True)
(destination/'Song'/'chart.sm').write_bytes((s/'Group'/'Song'/'chart.sm').read_bytes())
snapshot={str(x.relative_to(t)):x.read_bytes() for x in destination.rglob('*') if x.is_file()}
for rollback in (False, True):
 try: tx.recover(invoke(t,tid),rollback=rollback); raise AssertionError('unowned matching destination adopted')
 except RuntimeError: pass
assert {str(x.relative_to(t)):x.read_bytes() for x in destination.rglob('*') if x.is_file()}==snapshot

# An active directory replaced by a byte-identical copy is not the owned inode.
r,s,t,p,a=setup('review-identical-replacement'); rec=tx.apply(a); destination=t/'Group'
replacement=r/'replacement'; shutil.copytree(destination,replacement)
shutil.rmtree(destination); shutil.copytree(replacement,destination)
snapshot={str(x.relative_to(t)):x.read_bytes() for x in destination.rglob('*') if x.is_file()}
for rollback in (False, True):
 try: tx.recover(invoke(t,rec['id']),rollback=rollback); raise AssertionError('replacement adopted')
 except RuntimeError: pass
assert {str(x.relative_to(t)):x.read_bytes() for x in destination.rglob('*') if x.is_file()}==snapshot

# Missing and false ownership evidence fail closed without changing the stage.
for label, change in [('missing',lambda receipt: receipt.pop('ownership')),
                      ('false',lambda receipt: receipt['ownership'].__setitem__('inode',receipt['ownership']['inode']+1))]:
 r,s,t,p,a=setup('review-ownership-'+label)
 try: tx.apply(a,stop_before); raise AssertionError('fixture interruption did not fire')
 except OSError: pass
 receipt_path=next((t/tx.STATE_DIR).glob('*.json')); receipt=json.loads(receipt_path.read_text())
 tid=receipt['id']; change(receipt); receipt_path.write_text(json.dumps(receipt))
 stage=t/(tx.STAGE_PREFIX+tid); snapshot={str(x.relative_to(stage)):x.read_bytes() for x in stage.rglob('*') if x.is_file()}
 try: tx.recover(invoke(t,tid),rollback=True); raise AssertionError(label+' ownership evidence accepted')
 except RuntimeError: pass
 assert {str(x.relative_to(stage)):x.read_bytes() for x in stage.rglob('*') if x.is_file()}==snapshot

# The reserved ownership marker path cannot be supplied by a source plan.
r,s,t,p,a=setup('review-marker-collision'); altered=dict(p); altered['files']=[dict(p['files'][0],destination='Group/'+tx.OWNER_MARKER)]
old_fresh_plan=tx.fresh_plan; tx.fresh_plan=lambda _: (altered,altered)
try:
 try: tx.apply(a); raise AssertionError('reserved ownership marker collision accepted')
 except RuntimeError: pass
finally: tx.fresh_plan=old_fresh_plan

# Symlink target ancestry is refused.
r,s,t,p,a=setup('symlink'); outside=r/'outside'; outside.mkdir(); shutil.rmtree(t); t.symlink_to(outside)
try: tx.apply(a); raise AssertionError('target symlink accepted')
except (RuntimeError,OSError): pass

# An operator-added empty directory is a rollback conflict; ownership evidence survives until it is removed.
r,s,t,p,a=setup('review-empty-dir'); rec=tx.apply(a); empty=t/'Group'/'operator-empty-dir'; empty.mkdir()
out=tx.recover(invoke(t,rec['id']),rollback=True); assert out['status']=='rollback-conflict' and out['conflicts']==['operator-empty-dir'], out
assert (t/'Group'/tx.OWNER_MARKER).exists() and (t/'Group').exists()
empty.rmdir()
out=tx.recover(invoke(t,rec['id']),rollback=True); assert out['status']=='rolled-back' and not (t/'Group').exists(), out

# A staging name replaced before the activation boundary is refused before any rename.
r,s,t,p,a=setup('review-stage-replaced')
def replace_stage(point):
 if point=='before-activation':
  stage=next(x for x in t.iterdir() if x.name.startswith(tx.STAGE_PREFIX)); stage.rename(t/'aside'); stage.mkdir(); (stage/'unrelated.txt').write_text('unrelated\n')
try: tx.apply(a,hook=replace_stage); raise AssertionError('replaced stage activated')
except RuntimeError as exc: assert 'replaced before activation' in str(exc), exc
assert not (t/'Group').exists()

# A FIFO in an installed pack cannot block recovery or rollback.
import signal
r,s,t,p,a=setup('review-fifo'); rec=tx.apply(a); chart=t/'Group'/'Song'/'chart.sm'; chart.unlink(); os.mkfifo(chart)
def timed_out(*_): raise TimeoutError('recovery blocked on FIFO')
signal.signal(signal.SIGALRM, timed_out); signal.alarm(5)
try:
 try: tx.recover(invoke(t,rec['id'])); raise AssertionError('fifo accepted')
 except RuntimeError: pass
 out=tx.recover(invoke(t,rec['id']),rollback=True); assert out['status']=='rollback-conflict' and 'Song/chart.sm' in out['conflicts'], out
finally: signal.alarm(0)
assert chart.exists()

# Issue 20 finding 1: staging-ready receipts must retain the live activation validation contract.
r,s,t,p,a=setup('issue20-validator-recovery')
def stop_before_activation(point):
 if point=='after-activation': raise OSError('fixture interruption')
try: tx.apply(a,stop_before_activation); raise AssertionError('fixture interruption did not fire')
except OSError: pass
tid=next((t/tx.STATE_DIR).glob('*.json')).stem
receipt=json.loads(next((t/tx.STATE_DIR).glob('*.json')).read_text())
assert receipt.get('activationValidation') == p['provenance']['validator'], receipt

# Issue 20 finding 2: unrelated nested empty directories remain conflicts.
r,s,t,p,a=setup('issue20-nested-empty'); rec=tx.apply(a); empty=t/'Group'/'operator'/'empty'; empty.mkdir(parents=True)
out=tx.recover(invoke(t,rec['id']),rollback=True)
assert out['status']=='rollback-conflict' and 'operator/empty' in out['conflicts'], out
assert (t/'Group'/tx.OWNER_MARKER).exists() and empty.is_dir()

# Issue 20 finding 3: normalize --target before recording it in the receipt.
r,s,t,p,a=setup('issue20-target-dotdot'); normalized=t/'normalized'; normalized.mkdir(); a.target=str(normalized/'..'/'normalized')
try: tx.apply(a); raise AssertionError('target containing dot-dot accepted')
except RuntimeError: pass

# Issue 20 finding 4: replacing the stage pathname before activation is rejected.
r,s,t,p,a=setup('issue20-stage-swap')
def swap_stage(point):
 if point=='before-activation':
  stage=next(x for x in t.iterdir() if x.name.startswith(tx.STAGE_PREFIX)); stage.rename(t/'saved'); stage.mkdir(); (stage/'intruder').write_text('x')
try: tx.apply(a,swap_stage); raise AssertionError('swapped stage pathname activated')
except RuntimeError: pass
assert not (t/'Group').exists()

# Issue 20 finding 5: mutating staged bytes after tree verification is rejected.
r,s,t,p,a=setup('issue20-stage-content')
def mutate_stage(point):
 if point=='before-activation':
  stage=next(x for x in t.iterdir() if x.name.startswith(tx.STAGE_PREFIX)); (stage/'Song'/'chart.sm').write_text('changed;')
try: tx.apply(a,mutate_stage); raise AssertionError('changed staged content activated')
except RuntimeError: pass
assert not (t/'Group').exists()

# Issue 20 finding 6: a non-directory destination does not prevent staged recovery or rollback.
r,s,t,p,a=setup('issue20-nondir-candidate')
def stop_for_candidate(point):
 if point=='before-activation': raise OSError('fixture interruption')
try: tx.apply(a,stop_for_candidate); raise AssertionError('fixture interruption did not fire')
except OSError: pass
tid=next((t/tx.STATE_DIR).glob('*.json')).stem; (t/'Group').write_text('operator file')
assert tx.recover(invoke(t,tid))['status']=='staging-ready'
out=tx.recover(invoke(t,tid),rollback=True)
assert out['status']=='rolled-back' and (t/'Group').read_text()=='operator file', out

# Issue 20 finding 7: FIFO recovery and rollback return under a subprocess timeout.
import subprocess, sys
r,s,t,p,a=setup('issue20-fifo'); rec=tx.apply(a); chart=t/'Group'/'Song'/'chart.sm'; chart.unlink(); os.mkfifo(chart)
code='import sys; sys.path.insert(0,sys.argv[1]); import rhythm_pack_transaction as tx; root=sys.argv[2]; args=type("A",(),dict(target=root,transaction=sys.argv[3]))();\nfor rollback in (False,True):\n try: tx.recover(args,rollback=rollback)\n except RuntimeError: pass'
subprocess.run([sys.executable,'-c',code,os.environ['REPO'],str(t),rec['id']],timeout=3,check=True)
assert chart.exists()
# PR 22 review: recovery activation needs the stopped-runtime acknowledgment.
r,s,t,p,a=setup('recover-needs-game-stopped')
def stop_before(point):
 if point=='before-activation': raise OSError('fixture interruption')
try: tx.apply(a,stop_before); raise AssertionError('fixture interruption did not fire')
except OSError: pass
tid=next((t/tx.STATE_DIR).glob('*.json')).stem
assert tx.recover(invoke(t,tid))['status']=='staging-ready'
try: tx.recover(recover_args(t,tid,s,base/'validator',game_stopped=False)); raise AssertionError('activated without acknowledgment')
except RuntimeError as exc: assert '--game-stopped' in str(exc), exc
assert not (t/'Group').exists()

# PR 22 review: a preserved-content rollback exits nonzero; a clean one exits zero.
r,s,t,p,a=setup('rollback-exit-code'); rec=tx.apply(a)
keep=t/'Group'/'keep.txt'; keep.write_text('operator file')
cli=['rollback','--target',str(t),'--transaction',rec['id']]
assert tx.main(cli)==1
keep.unlink(); r,s,t,p,a=setup('rollback-exit-code-clean'); rec=tx.apply(a)
assert tx.main(['rollback','--target',str(t),'--transaction',rec['id']])==0

# PR 22 review: preview blocks a target inside the source and a file where a target directory must go.
r,s,t,p,a=setup('preview-target-blockers')
def blockers(target):
 ns=type('A',(),dict(source=str(s),target=str(target),inventory=a.inventory,validator_report=None,validator_source=a.validator_source,validator_version=None,pack='pack:Group',runtime='stepmania-flatpak',profile='fixture'))()
 out=preview.preview(ns); assert out['status']!='READY', out; return out['blockers']
(s/'nested').mkdir(); assert 'target-inside-source' in blockers(s/'nested')
(t/'Group').write_text('operator file'); assert 'target-conflict-unsupported-entry' in blockers(t)

# PR 22: entries written after a directory descriptor is opened are listed (btrfs fixes the range at open).
late=base/'late-listing'; late.mkdir(); fd=os.open(late,os.O_RDONLY|os.O_DIRECTORY)
try: (late/'written-after-open').write_text('x'); assert tx.list_fd(fd)==['written-after-open']
finally: os.close(fd)

# Issue 36: stop the process at every rollback step, run rollback again, check the final state.
def two_songs(name, stage_only):
 root,source,target,plan,args=setup(name,songs=('Song','Song2'))
 if stage_only:
  try: tx.apply(args,stop_before); raise AssertionError('fixture interruption did not fire')
  except OSError: pass
  tid=next((target/tx.STATE_DIR).glob('*.json')).stem
 else: tid=tx.apply(args)['id']
 (target/'Other').mkdir(); (target/'Other'/'keep.txt').write_text('unrelated\n')
 return source,target,tid
def receipt_of(target,tid): return json.loads((target/tx.STATE_DIR/(tid+'.json')).read_text())
def interrupted_rollback(target,tid,stop_at):
 """Run rollback in a child that dies, with no cleanup, at the stop_at-th step."""
 pid=os.fork()
 if pid==0:
  seen=[0]
  def die(point):
   seen[0]+=1
   if seen[0]==stop_at: os._exit(42)
  try: tx.recover(invoke(target,tid),rollback=True,hook=die)
  except BaseException: os._exit(1)
  os._exit(0)
 code=os.waitstatus_to_exitcode(os.waitpid(pid,0)[1]); assert code in (0,42),code
 return code==42
def assert_gone(target,tid):
 assert sorted(x.name for x in target.iterdir())==[tx.STATE_DIR,'Other'], list(target.iterdir())
 assert (target/'Other'/'keep.txt').read_text()=='unrelated\n'
 receipt=receipt_of(target,tid)
 assert receipt['status']=='rolled-back' and not {'conflicts','remaining','rollbackPhase'} & set(receipt), receipt

for stage_only in (False,True):
 label='staged' if stage_only else 'active'
 source,target,tid=two_songs('issue36-points-'+label,stage_only); points=[]
 tx.recover(invoke(target,tid),rollback=True,hook=points.append); assert_gone(target,tid)
 expected={'rollback-started','rollback-file-removed','rollback-directory-removed','rollback-retiring','rollback-marker-removed','rollback-directory-retired'}
 if not stage_only: expected.add('rollback-directory-renamed')
 assert set(points)==expected and points.count('rollback-file-removed')==2, points
 for stop_at,point in enumerate(points,1):
  # Rerun once, and also interrupt the rerun at its own first step.
  for twice in (False,True):
   source,target,tid=two_songs(f'issue36-{label}-{stop_at}-{twice}',stage_only)
   assert interrupted_rollback(target,tid,stop_at), point
   assert receipt_of(target,tid)['status']=='rolling-back', point
   try: tx.recover(recover_args(target,tid,source,base/'validator')); raise AssertionError('recover resumed an interrupted rollback at '+point)
   except RuntimeError as exc: assert 'run rollback again' in str(exc), exc
   if twice: interrupted_rollback(target,tid,1)
   assert tx.main(['rollback','--target',str(target),'--transaction',tid])==0, point
   assert_gone(target,tid)

  # Content that appears after the interruption is kept, located and explained.
  source,target,tid=two_songs(f'issue36-{label}-{stop_at}-added',stage_only)
  assert interrupted_rollback(target,tid,stop_at)
  stage=target/(tx.STAGE_PREFIX+tid); pack=target/'Group'
  home=stage if stage.is_dir() else pack
  if not home.is_dir(): home=pack; home.mkdir()  # tool directory already removed
  added=home/'operator.txt'; added.write_text('operator file\n')
  out=tx.recover(invoke(target,tid),rollback=True)
  assert added.read_text()=='operator file\n', point
  if point=='rollback-directory-retired':
   assert out['status']=='rolled-back', out
  else:
   assert out['status']=='rollback-conflict', (point,out)
   where=str(added.relative_to(target))
   assert [x['path'] for x in out['remaining']]==[where] and out['remaining'][0]['reason'], (point,out)
   assert tx.main(['rollback','--target',str(target),'--transaction',tid])==1
   added.unlink()
   assert tx.recover(invoke(target,tid),rollback=True)['status']=='rolled-back', point
   assert_gone(target,tid)

# Issue 36: a file restored after its removal was recorded is not removed again.
source,target,tid=two_songs('issue36-restored',False)
points=[]; s2,t2,tid2=two_songs('issue36-restored-probe',False); tx.recover(invoke(t2,tid2),rollback=True,hook=points.append)
assert interrupted_rollback(target,tid,points.index('rollback-retiring')+1)
restored=target/'Group'/'Song'/'chart.sm'; restored.parent.mkdir(); restored.write_bytes((source/'Group'/'Song'/'chart.sm').read_bytes())
out=tx.recover(invoke(target,tid),rollback=True)
assert out['status']=='rollback-conflict' and restored.is_file(), out
assert 'Group/Song/chart.sm' in [x['path'] for x in out['remaining']], out

# Issue 36: a replacement at the pack or private name is never removed.
for name_of in (lambda target,tid: target/'Group', lambda target,tid: target/(tx.STAGE_PREFIX+tid)):
 source,target,tid=two_songs('issue36-replaced-'+name_of(pathlib.Path('.'),'x').name,False)
 assert interrupted_rollback(target,tid,points.index('rollback-marker-removed')+1)
 stage=target/(tx.STAGE_PREFIX+tid); aside=target.parent/'aside'; stage.rename(aside)
 replacement=name_of(target,tid); replacement.mkdir()
 out=tx.recover(invoke(target,tid),rollback=True)
 assert replacement.is_dir(), out
 if replacement.name=='Group': assert out['status']=='rolled-back', out
 else: assert out['status']=='rollback-conflict' and out['remaining'][0]['path']==replacement.name, out

# Issue 36: with no progress record (older tool), a markerless directory is reported, not removed.
source,target,tid=two_songs('issue36-legacy',False)
for path in sorted((target/'Group').rglob('*'),key=lambda x:len(x.parts),reverse=True):
 path.rmdir() if path.is_dir() else path.unlink()
try: tx.recover(invoke(target,tid),rollback=True); raise AssertionError('unproven directory removed')
except RuntimeError as exc: assert 'left untouched' in str(exc) and 'Group' in str(exc), exc
assert (target/'Group').is_dir() and receipt_of(target,tid)['remaining'][0]['path']=='Group'

print('PASS: staged pack transaction fixture cases')
PY
