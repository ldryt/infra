{ pkgsCross }:
with pkgsCross.aarch64-multiplatform-musl.pkgsStatic;
(python3Minimal.override { stripTests = false; }).overrideAttrs {
  buildInputs = [ zlib ];
  propagatedBuildInputs = [ ];
  postPatch = "";
}
