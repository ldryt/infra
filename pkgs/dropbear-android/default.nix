{ pkgsCross }:

pkgsCross.aarch64-multiplatform-musl.pkgsStatic.dropbear.overrideAttrs {
  pname = "dropbear-android";

  postPatch = ''
    cat > localoptions.h <<'EOF'
    #define DROPBEAR_SVR_PASSWORD_AUTH 0
    #define DROPBEAR_SVR_AGENTFWD 0
    #define DROPBEAR_SVR_LOCALTCPFWD 0
    #define DROPBEAR_SVR_REMOTETCPFWD 0
    #define DROPBEAR_SVR_LOCALSTREAMFWD 0
    #define DROPBEAR_SVR_REMOTESTREAMFWD 0
    EOF
  '';
}
