{ pkgs, ... }:
{
  programs.git = {
    enable = true;
    lfs.enable = true;
    attributes = [ "*.sops.yaml diff=sopsdiffer" ];
    signing.key = "gerald@geraldwu.com";
    settings = {
      user = {
        name = "geraldwuhoo";
        email = "gerald@geraldwu.com";
      };
      # signing.signByDefault would also force tag.gpgSign on lightweight tags
      commit.gpgSign = true;
      tag.forceSignAnnotated = true;
      format.signoff = true;
      pull.rebase = false;
      url."git@github.com:".insteadOf = "https://github.com/";
      # gitFull is cached; git with withLibsecret is not
      credential.helper = "${pkgs.gitFull}/bin/git-credential-libsecret";
      diff.sopsdiffer.textconv = "${pkgs.sops}/bin/sops -d";
    };
  };

  # First `gh auth login` errors on read-only config.yml after hosts.yml is already written
  programs.gh = {
    enable = true;
    # GitHub remotes go over SSH via insteadOf above
    gitCredentialHelper.enable = false;
    settings = {
      git_protocol = "ssh";
      telemetry = "disabled";
    };
  };
}
