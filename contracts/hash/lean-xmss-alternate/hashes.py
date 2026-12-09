"""Experimental substitutions for the pinned leanXMSS H function."""
import hashlib
from poseidon_py.poseidon_hash import poseidon_hash_many

def shake256(m):
    return hashlib.shake_256(m).digest(32)

def sha3_256(m):
    return hashlib.sha3_256(m).digest()

def poseidon(m):
    # Distinct fixed ASCII tags select the two halves, each from its own Poseidon span.
    # The byte length removes ambiguity in a zero-padded final little-endian limb.
    limbs=[int.from_bytes(m[i:i+16],'little') for i in range(0,len(m),16)]
    def half(tag):
        h=poseidon_hash_many([int.from_bytes(tag,'big'),len(m),*limbs])
        return (h & ((1<<128)-1)).to_bytes(16,'little')
    return half(b'LXMSS_P0_V1') + half(b'LXMSS_P1_V1')

HASHES={'poseidon':poseidon,'shake256':shake256,'sha3_256':sha3_256}


def poseidon_message_prefix(prefix):
    """Preabsorb tag, length, P, address, and the two message limbs for WOTS+C search."""
    from poseidon_py.poseidon_hash import poseidon_perm
    if len(prefix)!=64:
        raise ValueError('Unexpected message prefix')
    state=[0,0,0]
    limbs=[int.from_bytes(b'LXMSS_P0_V1','big'),80]+[int.from_bytes(prefix[i:i+16],'little') for i in range(0,64,16)]
    for i in range(0,len(limbs),2):
        state=poseidon_perm(state[0]+limbs[i],state[1]+limbs[i+1],state[2])
    def candidate(r):
        # Hash-many appends the terminator 1 in the remaining lane.
        return poseidon_perm(state[0]+r,state[1]+1,state[2])[0]&((1<<128)-1)
    return candidate
