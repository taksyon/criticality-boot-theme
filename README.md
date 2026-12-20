<!-- README.md -->
# criticality-boot-theme
A radioactive boot sequence: GRUB, Plymouth and SDDM themes that hand off to
each other. See [criticality-boot/README.md](criticality-boot/README.md).

On NixOS it's a flake with a module (`criticality-boot.enable = true;`) and a
package with an output per stage; see "Install on NixOS" there.
