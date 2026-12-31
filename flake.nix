{
  description = "oxide-numerics: a scientific-computing torture suite for cuda-oxide";

  inputs = {
    cuda-oxide.url = "github:NVlabs/cuda-oxide?dir=cuda-oxide";
    nixpkgs.follows = "cuda-oxide/nixpkgs";
    flake-utils.follows = "cuda-oxide/flake-utils";
  };

  outputs =
    {
      cuda-oxide,
      nixpkgs,
      flake-utils,
      ...
    }:
    flake-utils.lib.eachSystem [ "x86_64-linux" "aarch64-linux" ] (
      system:
      let
        pkgs = import nixpkgs { inherit system; config.allowUnfree = true; };

        # Inputs of the `host` shell only; the default shell does not use them.
        hostPkgs = import nixpkgs {
          inherit system;
          config.allowUnfree = true;
          overlays = [ (import cuda-oxide.inputs.rust-overlay) ];
        };
        # The channel of rust-toolchain.toml, without rustc-dev, rust-src,
        # llvm-tools and rust-analyzer: `just check-host` needs none of them.
        hostRust =
          hostPkgs.rust-bin.stable.${(fromTOML (builtins.readFile ./rust-toolchain.toml)).toolchain.channel}.minimal.override
            { extensions = [ "clippy" "rustfmt" ]; };
        hostLlvm = hostPkgs.llvmPackages_22;
        # What the host build reads from the toolkit: nvcc (every rung's build
        # script compiles its .cu to PTX, also under clippy) and the cuda.h and
        # curand.h that cuda-bindings runs bindgen over. No driver library.
        hostCuda = hostPkgs.symlinkJoin {
          name = "cuda-host-only";
          paths = with hostPkgs.cudaPackages_13; [
            cuda_nvcc
            cuda_cudart
            cuda_crt
            cuda_cccl
            libnvvm
            libcurand.include
          ];
        };
      in
      {
        devShells.default = pkgs.mkShell {
          inputsFrom = [ cuda-oxide.devShells.${system}.default ];
          packages = [ pkgs.just ] ++ (with pkgs.cudaPackages_13; [
            cuda_cuobjdump # SASS dumps for the codegen-diff workflow
            cuda_nvdisasm
          ]);
          shellHook = ''
            # WSL2 ships nvidia-smi outside PATH; cargo-oxide and the harness shell out to it.
            if [ -x /usr/lib/wsl/lib/nvidia-smi ]; then
              export PATH="/usr/lib/wsl/lib:$PATH"
            fi
          '';
        };

        # `nix develop .#host -c just check-host`: fmt, clippy and the host unit
        # tests without cargo-oxide, Lean, Python or the CUDA libraries, for
        # machines with no GPU (CI). It cannot build or run a rung.
        devShells.host = hostPkgs.mkShell {
          packages = [
            hostRust
            hostLlvm.clang
            hostLlvm.libclang
            hostCuda
            hostPkgs.just
          ];
          shellHook = ''
            export CUDA_HOME="${hostCuda}"
            export LIBCLANG_PATH="${hostLlvm.libclang.lib}/lib"
            export RUSTC_BOOTSTRAP="1"
          '';
        };
      }
    );
}
