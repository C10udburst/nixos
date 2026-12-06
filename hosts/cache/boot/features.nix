# Boot loader & kernel worker: 32-bit GRUB plus the surface-go kernel that
# the hardware module below pulls in.
_: {
  features = {
    gui.enable = false;
    shell.utils.llm.enable = false;

    core.boot.grub32 = true;
  };
}
