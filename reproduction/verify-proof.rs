use cairo_air::{verifier::verify_cairo, CairoProofForRustVerifier};
use stwo::core::vcs_lifted::blake2_merkle::{Blake2sMerkleChannel, Blake2sMerkleHasher};

fn main() {
    let path = std::env::args_os().nth(1).expect("specify a JSON proof path");
    let bytes = std::fs::read(path).expect("read proof");
    let proof: CairoProofForRustVerifier<Blake2sMerkleHasher> =
        sonic_rs::from_slice(&bytes).expect("deserialize proof at the benchmark revision");
    if let Err(error) = verify_cairo::<Blake2sMerkleChannel>(proof) {
        eprintln!("proof verification failed: {error:?}");
        std::process::exit(1);
    }
}
