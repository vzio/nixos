{ config, ... }:
let
  # The G6 KF is a Clevo ODM board, but upstream only loads on TUXEDO-branded DMI.
  tuxedo-drivers = config.boot.kernelPackages.tuxedo-drivers.overrideAttrs (old: {
    postPatch = (old.postPatch or "") + ''
      substituteInPlace src/tuxedo_compatibility_check/tuxedo_compatibility_check.c \
        --replace-fail \
          'static const struct dmi_system_id tuxedo_dmi_string_match[] = {' \
          'static const struct dmi_system_id tuxedo_dmi_string_match[] = {
          { .matches = { DMI_MATCH(DMI_SYS_VENDOR, "GIGABYTE"), DMI_MATCH(DMI_PRODUCT_NAME, "G6 KF") } },'
    '';
  });
in
{
  boot.extraModulePackages = [ tuxedo-drivers ];
  boot.kernelModules = [ "clevo_wmi" ];
  boot.blacklistedKernelModules = [ "tuxedo_io" ];

  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="leds", KERNEL=="rgb:kbd_backlight", ATTR{multi_intensity}="255 0 0", ATTR{brightness}="255"
  '';
}
