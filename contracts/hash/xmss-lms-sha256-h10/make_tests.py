"""Build tests which call the library's real external entrypoint and retain its nested trace."""
import json
from pathlib import Path
import sys

out = '''use core::poseidon::poseidon_hash_span;
use snforge_std::{declare, DeclareResultTrait};
use starknet::SyscallResultTrait;

fn check(name: ByteArray, expected: felt252, hash: felt252, sig: Span<felt252>, verdict: felt252) {
    let class = declare(name).unwrap().contract_class();
    let mut data: Array<felt252> = array![expected, hash, sig.len().into()];
    data.append_span(sig);
    let answer = starknet::syscalls::library_call_syscall(
        *class.class_hash, selector!("verify_falcon"), data.span()
    ).unwrap_syscall();
    assert(answer.len() == 1 && *answer.at(0) == verdict, 'unexpected verdict');
}

'''
for scheme in sys.argv[1:] or ['lms', 'xmss']:
    name = scheme.capitalize() + 'Library'
    for i in range(3):
        case = json.loads(Path(f'fixtures/{scheme}{i}.json').read_text())
        sig = case['signature']
        msg = case['hash']
        out += f'fn {scheme}{i}_input() -> Array<felt252> {{ array![{", ".join(sig)}] }}\n'
        tests = [(f'positive_{i}', 'expected', msg, 's', 1)]
        if i == 0:
            tests += [('bad_msg', 'expected', msg+' + 1', 's', 0),
                      ('bad_key', 'expected + 1', msg, 's', 0),
                      ('truncated', 'expected', msg, 's.slice(0, s.len()-1)', 0),
                      ('bad_path', 'expected', msg, 'm', 0),
                      ('bad_ots', 'expected', msg, 'm', 0),
                      ('bad_type', 'poseidon_hash_span(m.slice(0,5))', msg, 'm', 0),
                      ('wide', 'expected', msg, 'm', 0),
                      ('exhausted', 'expected', msg, 'm', 0)]
        for suffix, expected, h, span, verdict in tests:
            out += f'#[test]\n#[available_gas(l2_gas: 100000000000)]\nfn {scheme}_{suffix}() {{\n'
            out += f'    let input = {scheme}{i}_input();\n    let s = input.span();\n'
            if expected.startswith('expected'):
                out += '    let expected = poseidon_hash_span(s.slice(0,5));\n'
            if span == 'm':
                k = {'bad_path':len(sig)-1,'bad_ots':10,'bad_type':0,'wide':7,'exhausted':5}[suffix]
                replacement = {'wide':'0x100000000000000000000000000000000','exhausted':'1024'}.get(suffix, f'*s.at({k}) + 1')
                out += f'''    let mut edited = array![];
    edited.append_span(s.slice(0, {k}));
    edited.append({replacement});
    edited.append_span(s.slice({k+1}, s.len()-{k+1}));
    let m = edited.span();
'''
            out += f'    check("{name}", {expected}, {h}, {span}, {verdict});\n}}\n\n'
Path('tests/probe.cairo').write_text(out)
