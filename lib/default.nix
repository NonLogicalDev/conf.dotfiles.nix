{ ... }:

# Blueprint imports this directory as the flake's `lib` output.
# In Nix, importing a directory means evaluating its `default.nix`.
#
# Expose shared data and helpers through inputs.self.lib.
{
  nl-scm.identities = import ./nl-scm/identities.nix;

  nl-home = {
    # Helpers for Home Manager modules and activation scripts.
    #
    # These are functions that still need to be called with the caller's
    # `lib`, for example:
    #
    #   inputs.self.lib.nl-home.managedBlock {
    #     inherit lib;
    #     awk = "${pkgs.gawk}/bin/awk";
    #   }
    #
    # Passing `lib` at the call site keeps these helpers usable from the
    # exact Nixpkgs/Home Manager library instance that is evaluating the
    # module. Passing tool paths such as `awk` keeps activation scripts from
    # depending on whatever happens to be in the user's shell PATH.
    managedBlock = import ./nl-home/managed-block.nix;
    unmanagedProgram = import ./nl-home/unmanaged-program.nix;
  };
}
