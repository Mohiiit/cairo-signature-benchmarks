"""RFC 9858 LMS-SHAKE H10/W2 laboratory signer with exclusive, durable leaf reservation."""
import argparse
import fcntl
import json
import os
import secrets
from hashlib import shake_256
from pathlib import Path
from struct import pack

N=1024
FIELD=2**251+17*2**192+1
SUITES={'shake32':(32,16,10,133),'shake24':(24,21,14,101)}

def word(value):
    return value.to_bytes(32,'big')

def u32(x):
    return x.to_bytes(4,'big')

def limbs(x, width):
    assert len(x)%width==0
    return [int.from_bytes(x[i:i+width],'little') for i in range(0,len(x),width)]

class Lms:
    def __init__(self, scheme, material):
        self.n,self.typ,self.ots,self.p=SUITES[scheme]
        self.seed=material[:self.n]
        self.identifier=material[self.n:]
        assert len(self.identifier)==16
        self.width=16 if self.n==32 else 24

    def h(self,data):
        return shake_256(data).digest(self.n)

    def parent(self, r, left, right):
        return self.h(self.identifier + u32(r) + b'\x83\x83' + left + right)

    def lmots(self,q,lengths):
        assert len(lengths)==self.p
        parts=[]
        for i,length in enumerate(lengths):
            addr=self.identifier+pack('>IH',q,i)
            value=self.h(addr+b'\xff'+self.seed)
            for j in range(length):
                value=self.h(addr+bytes([j])+value)
            parts.append(value)
        return b''.join(parts)

    def leaf(self, q):
        ends=self.lmots(q,[3]*self.p)
        public=self.h(self.identifier+u32(q)+b'\x80\x80'+ends)
        return self.h(self.identifier+u32(q+N)+b'\x82\x82'+public)

    def public(self,root):
        return [self.typ,self.ots,*limbs(self.identifier,16),*limbs(root,self.width)]

    def sign(self,q,root,message,path):
        c=secrets.token_bytes(self.n)
        msg=self.h(self.identifier+u32(q)+b'\x81\x81'+c+message)
        digits=[(b>>s)&3 for b in msg for s in (6,4,2,0)]
        checksum=sum(3-v for v in digits)
        digits+=[(checksum>>s)&3 for s in (8,6,4,2,0)]
        return [q,self.ots,*limbs(c+self.lmots(q,digits),self.width),self.typ,*limbs(path,self.width)]

def instance(scheme,material):
    return Lms(scheme,material)

def save(path, data):
    with path.open('xb') as handle:
        handle.write(data)
        handle.flush()
        os.fsync(handle.fileno())


def flush_directory(path):
    fd = os.open(path, os.O_RDONLY | os.O_DIRECTORY)
    try:
        os.fsync(fd)
    finally:
        os.close(fd)


def generate(scheme, directory):
    directory.mkdir(mode=0o700, exist_ok=False)
    material = secrets.token_bytes(SUITES[scheme][0]+16)
    key = instance(scheme, material)
    nodes = [bytes(key.n)] * (2 * N)
    for q in range(N):
        nodes[N + q] = key.leaf(q)
    for r in range(N - 1, 0, -1):
        nodes[r] = key.parent(r, nodes[2 * r], nodes[2 * r + 1])
    save(directory / 'tree', b''.join(nodes))
    save(directory / 'next', u32(0))
    save(directory / 'key', scheme.encode() + b'\n' + material)
    flush_directory(directory)
    flush_directory(directory.parent)
    return key.public(nodes[1])


def reserve(directory):
    # Lock the stable key inode, not the atomically replaced counter.
    raw = (directory / 'next').read_bytes()
    if len(raw) != 4:
        raise ValueError('corrupt index')
    q = int.from_bytes(raw, 'big')
    if q >= N:
        raise ValueError('key exhausted')
    tmp = directory / ('next-' + secrets.token_hex(8))
    save(tmp, u32(q + 1))
    os.replace(tmp, directory / 'next')
    flush_directory(directory)
    return q


def sign(scheme, directory, value):
    if not 0 <= value < FIELD:
        raise ValueError('invalid Stark field element')
    with (directory / 'key').open('rb') as handle:
        fcntl.flock(handle, fcntl.LOCK_EX)
        if handle.readline().strip().decode() != scheme:
            raise ValueError('wrong scheme')
        material = handle.read()
        tree = (directory / 'tree').read_bytes()
        if len(tree) != 2 * N * SUITES[scheme][0] or len(material) != (SUITES[scheme][0]+16):
            raise ValueError('corrupt key material')
        q = reserve(directory)
    key = instance(scheme, material)
    root = tree[key.n:2*key.n]
    r = N + q
    path = []
    while r > 1:
        sibling = r ^ 1
        path.append(tree[key.n * sibling:key.n * (sibling + 1)])
        r //= 2
    return key.public(root) + key.sign(q, root, word(value), b''.join(path))


if __name__ == '__main__':
    os.umask(0o077)
    parser = argparse.ArgumentParser()
    parser.add_argument('scheme', choices=list(SUITES))
    parser.add_argument('op', choices=['keygen', 'sign'])
    parser.add_argument('path', type=Path)
    parser.add_argument('message', nargs='?', type=lambda v: int(v, 0))
    args = parser.parse_args()
    if (args.op == 'sign') != (args.message is not None):
        parser.error('sign requires a hash and keygen takes none')
    result = (generate(args.scheme, args.path) if args.op == 'keygen'
              else sign(args.scheme, args.path, args.message))
    print(json.dumps([hex(v) for v in result]))
