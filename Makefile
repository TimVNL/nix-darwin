# Host to deploy — a key from the `hosts` inventory in flake.nix.
# Override on another machine: make deploy HOST=<hostname>
HOST := TB50141

.PHONY: deploy update rollback

# Build and activate the current configuration
deploy:
	nix build .#darwinConfigurations.$(HOST).system \
		--extra-experimental-features 'nix-command flakes'

	sudo -E ./result/sw/bin/darwin-rebuild switch --flake .#$(HOST)

# Update flake inputs (nixpkgs, nix-darwin) to their latest revision
update:
	nix flake update

# Roll back to the previous system generation (if a deploy misbehaved)
rollback:
	sudo /run/current-system/sw/bin/darwin-rebuild rollback
