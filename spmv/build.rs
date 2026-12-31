use std::path::PathBuf;

fn main() {
    let out_dir = PathBuf::from(std::env::var("OUT_DIR").expect("OUT_DIR"));
    let cu = PathBuf::from("cuda/ref.cu");
    common::nvcc::compile_ptx(&cu, &out_dir, common::ARCH);
}
