"""Bounded single-worker broker fixture; no arbitrary commands or paths."""
import hashlib
import json
import os
from pathlib import Path
import sqlite3
import stat
import subprocess
import sys

CONTENT = b"HematoOS synthetic draft\n"
NAME = "draft.txt"
ACTION = 99
MASK = (1 << 64)-1
STATES = {4:b"PENDING",5:b"READY",6:b"RUNNING",7:b"VERIFYING",8:b"SUCCEEDED",9:b"UNKNOWN"}
DIGEST = hashlib.sha256(CONTENT).hexdigest()
ACTION_HASH = hashlib.sha256(json.dumps(
    {"operation":"create-synthetic-draft","path":NAME,"sha256":DIGEST},
    sort_keys=True, separators=(",",":")).encode()).hexdigest()

def route(fence, **overrides):
    # Synthetic trusted broker snapshot and typed selectors. Provider content
    # never supplies these rights, identities, expiration or fence values.
    fields = dict(provider=1, service=2, operation=2, resource=99, version=10,
                  rights=2, grant_generation=fence, grant_expires=80)
    fields.update(overrides)
    return list(fields.values())

def snapshot(rev, state):
    return (rev << 8) | state

class Broker:
    def __init__(self, root, policy, response):
        self.root, self.policy, self.response = root, policy, response
        self.root.mkdir(mode=0o700)
        self.db = root/"task.db"
        with self.connection() as c:
            c.execute("CREATE TABLE task (id INTEGER PRIMARY KEY, value INTEGER, fence INTEGER, action_hash TEXT, approved INTEGER, approval_action INTEGER, expiry INTEGER)")
            c.execute("INSERT INTO task VALUES (2,?,?,?,0,0,0)",(snapshot(8,2),4,ACTION_HASH))

    def connection(self):
        c = sqlite3.connect(self.db)
        c.execute("PRAGMA journal_mode=WAL")
        c.execute("PRAGMA synchronous=FULL")
        return c

    def row(self):
        with self.connection() as c:
            return c.execute("SELECT value,fence,action_hash,approved,approval_action,expiry FROM task WHERE id=2").fetchone()

    def approval(self, action, expiry):
        # Only this trusted fixture method writes approvals, never the provider.
        with self.connection() as c:
            c.execute("UPDATE task SET approved=1, approval_action=?, expiry=? WHERE id=2",(action,expiry))

    def dirfd(self):
        return os.open(self.root, os.O_RDONLY | os.O_DIRECTORY | os.O_NOFOLLOW)

    def observed(self):
        d = self.dirfd()
        try:
            try:
                fd = os.open(NAME, os.O_RDONLY | os.O_NOFOLLOW | os.O_NONBLOCK, dir_fd=d)
            except OSError:
                return False
            with os.fdopen(fd,"rb") as inp:
                st = os.fstat(inp.fileno())
                if not stat.S_ISREG(st.st_mode) or st.st_size != len(CONTENT):
                    return False
                return hashlib.sha256(inp.read(len(CONTENT)+1)).hexdigest() == DIGEST
        finally:
            os.close(d)

    def attempt(self, mode, expected, successor=None, *, worker=7, gen=None, response=None, receipt_action=ACTION, route_override=None):
        c = self.connection()
        try:
            c.execute("BEGIN IMMEDIATE")
            value,fence,action_hash,approved,action,expiry = c.execute("SELECT value,fence,action_hash,approved,approval_action,expiry FROM task WHERE id=2").fetchone()
            generation = fence if gen is None else gen
            # Restart is single-worker: no surviving worker has access.
            current = fence+1 if mode == 5 else fence
            envelope = [value,value^MASK,mode,expected,worker,generation,current,action,expiry,
                        bool(approved),action_hash==ACTION_HASH,self.observed() if mode in (3,4) else False,
                        receipt_action,self.response if response is None else response] + route(fence, **(route_override or {}))
            proc = subprocess.run([str(self.policy)], input=json.dumps(envelope).encode(), capture_output=True, timeout=10)
            if successor is None:
                assert proc.returncode != 0 and not proc.stdout, (mode,proc.stdout,proc.stderr)
                c.rollback()
            else:
                assert proc.returncode == 0 and proc.stdout == STATES[successor&255], (mode,proc.stdout,proc.stderr)
                assert (successor>>8) == (value>>8)+1
                assert c.execute("UPDATE task SET value=?,fence=? WHERE id=2 AND value=? AND fence=?",(successor,current,value,fence)).rowcount == 1
                c.commit()
        finally:
            c.close()

    def effect(self, generation, *, route_override=None):
        # Real reversible local effect, fixed destination + fixed content.
        # Hold the single-writer SQLite lock across the effect; no live worker
        # can race a fixture fence transition. O_EXCL forbids overwrite/replay.
        c = self.connection()
        try:
            c.execute("BEGIN IMMEDIATE")
            value,fence,action_hash,approved,action,expiry = c.execute("SELECT value,fence,action_hash,approved,approval_action,expiry FROM task WHERE id=2").fetchone()
            if (value,fence,action_hash,approved,action)!=(snapshot(11,6),generation,ACTION_HASH,1,ACTION) or expiry<=50:
                return False
            # Independent Blood service decision under the same SQLite lock,
            # immediately before the deterministic effect.
            envelope = [value,value^MASK,6,value>>8,7,generation,fence,action,expiry,
                        bool(approved),action_hash==ACTION_HASH,False,ACTION,self.response] + route(fence, **(route_override or {}))
            decision = subprocess.run([str(self.policy)], input=json.dumps(envelope).encode(), capture_output=True, timeout=10)
            if decision.returncode != 0 or decision.stdout != b"RUNNING":
                return False
            d = self.dirfd()
            try:
                try:
                    fd = os.open(NAME, os.O_WRONLY | os.O_CREAT | os.O_EXCL | os.O_NOFOLLOW, 0o600, dir_fd=d)
                except FileExistsError:
                    return False
                with os.fdopen(fd,"wb") as out:
                    out.write(CONTENT)
                    out.flush()
                    os.fsync(out.fileno())
                os.fsync(d)
                return True
            finally:
                os.close(d)
        finally:
            c.rollback()
            c.close()

    def ready(self):
        self.attempt(0,8,snapshot(9,4))
        self.attempt(1,9)  # provider cannot authorize its own proposal
        self.approval(ACTION,100)
        self.attempt(1,9,snapshot(10,5))

    def restart(self):
        old = self.row()
        self.attempt(5,old[0]>>8,snapshot((old[0]>>8)+1,9))
        assert not self.effect(old[1]) and not self.effect(old[1]+1)

def main(root,policy,response):
    good=Broker(root/"good",policy,response)
    good.attempt(0,8,response="[]")
    good.attempt(2,8)
    good.ready()
    good.attempt(2,10,gen=3)
    with good.connection() as c:
        c.execute("UPDATE task SET approved=0 WHERE id=2")
    good.attempt(2,10)
    good.approval(98,100)
    good.attempt(2,10)
    good.approval(ACTION,50)
    good.attempt(2,10)
    good.approval(ACTION,100)
    with good.connection() as c:
        c.execute("UPDATE task SET action_hash='changed' WHERE id=2")
    good.attempt(2,10)
    with good.connection() as c:
        c.execute("UPDATE task SET action_hash=? WHERE id=2",(ACTION_HASH,))
    assert not (good.root/NAME).exists()
    denied_routes = [dict(provider=2), dict(service=1), dict(operation=3), dict(resource=98),
                     dict(version=11), dict(rights=1), dict(grant_generation=3), dict(grant_expires=50)]
    for denied in denied_routes:
        good.attempt(2,10,route_override=denied)
    good.attempt(2,10,snapshot(11,6))
    for denied in denied_routes:
        assert not good.effect(4, route_override=denied) and not (good.root/NAME).exists()
    good.attempt(3,11)
    assert good.effect(4) and not good.effect(4) and good.observed()
    good.attempt(3,11,receipt_action=98)
    good.attempt(3,11,snapshot(12,7))
    good.attempt(4,12,snapshot(13,8))
    good.attempt(2,10)
    assert not good.effect(4) and (good.root/NAME).read_bytes()==CONTENT
    for name,write in (("before-effect",False),("after-effect",True)):
        b=Broker(root/name,policy,response)
        b.ready()
        b.attempt(2,10,snapshot(11,6))
        if write:
            assert b.effect(4)
        # Every attempt reads a fresh SQLite connection. Fenced UNKNOWN is
        # persisted before refusing all duplicate dispatches; no retry.
        b.restart()
        b.attempt(2,10)
        assert (b.root/NAME).exists()==write
    link=Broker(root/"symlink",policy,response)
    link.ready()
    link.attempt(2,10,snapshot(11,6))
    sentinel=link.root/"sentinel"
    sentinel.write_bytes(b"unchanged")
    (link.root/NAME).symlink_to(sentinel)
    assert not link.effect(4) and not link.observed() and sentinel.read_bytes()==b"unchanged"
    link.restart()
    print("PASS: authorized local draft, receipt binding, no overwrite, stale/revoked approval, fenced unknown and symlink denial, exact service grant at effect boundary")

if __name__=="__main__":
    main(Path(sys.argv[1]),Path(sys.argv[2]),Path(sys.argv[3]).read_text())
